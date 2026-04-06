import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../controllers/app_flow_controller.dart';
import '../models/app_store.dart';

class SetupWizardScreen extends StatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  State<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends State<SetupWizardScreen> {
  final _store = AppStore.instance;
  final _ssidCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _channelCtrl = TextEditingController(text: 'Migro_CH1');
  final _deviceNameCtrl = TextEditingController(text: 'Living Room Light');

  int _step = 0;
  bool _isConnecting = false;
  bool _connectionFailed = false;
  String? _connectionError;
  int _selectedPlug = 1;
  String? _selectedChannelName;
  IconData _selectedIcon = Icons.lightbulb_outline;

  static const _deviceIcons = <IconData>[
    Icons.lightbulb_outline,
    Icons.air,
    Icons.tv,
    Icons.desktop_windows,
    Icons.kitchen,
    Icons.speaker,
  ];

  @override
  void dispose() {
    _ssidCtrl.dispose();
    _passwordCtrl.dispose();
    _channelCtrl.dispose();
    _deviceNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _startConnection() async {
    final ssid = _ssidCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final channelName = _channelCtrl.text.trim();

    if (ssid.isEmpty || password.isEmpty || channelName.isEmpty) {
      _showMessage('Please fill channel name, WiFi SSID, and password.');
      return;
    }

    setState(() {
      _step = 2;
      _isConnecting = true;
      _connectionFailed = false;
      _connectionError = null;
    });

    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final shouldFail = password.toLowerCase().contains('wrong') ||
        password.toLowerCase().contains('fail');

    if (shouldFail) {
      setState(() {
        _isConnecting = false;
        _connectionFailed = true;
        _connectionError =
            'Connection failed. Check the device WiFi and verify the password.';
      });
      return;
    }

    _store.addChannel(channelName, room: 'Setup Room');
    _selectedChannelName = channelName;
    setState(() {
      _isConnecting = false;
      _step = 3;
    });
  }

  Future<void> _finishSetup({bool addDevice = false}) async {
    if (addDevice) {
      setState(() {
        _step = 4;
      });
      return;
    }

    await context.read<AppFlowController>().completeSetup();
  }

  Future<void> _saveFirstDevice() async {
    final deviceName = _deviceNameCtrl.text.trim();
    final channelName = _selectedChannelName ?? _channelCtrl.text.trim();

    if (deviceName.isEmpty || channelName.isEmpty) {
      _showMessage('Enter a device name before saving.');
      return;
    }

    _store.addDeviceToChannel(
      channelName,
      DeviceItem(
        name: deviceName,
        channelName: channelName,
        plug: 'Plug $_selectedPlug',
        icon: _selectedIcon,
      ),
    );

    await context.read<AppFlowController>().completeSetup();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: Padding(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WizardHeader(currentStep: _step + 1),
                const SizedBox(height: 24),
                Expanded(child: _buildStepContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildChannelStep();
      case 2:
        return _buildConnectingStep();
      case 3:
        return _buildSuccessStep();
      case 4:
        return _buildAddDeviceStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWelcomeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Center(
          child: Container(
            width: 188,
            height: 188,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.18),
                  AppColors.pink.withValues(alpha: 0.18),
                ],
              ),
            ),
            child: const Icon(
              Icons.home_work_outlined,
              size: 86,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(height: 36),
        const Text(
          "Let's setup your smart home",
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'We will guide you through connecting your first channel, adding your first device, and getting your dashboard ready.',
          style: TextStyle(color: AppColors.textLight, fontSize: 15, height: 1.5),
        ),
        const Spacer(),
        GradientButton(
          text: 'Get Started',
          onPressed: () {
            setState(() {
              _step = 1;
            });
          },
        ),
      ],
    );
  }

  Widget _buildChannelStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Channel',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Follow these steps before connecting your IoT controller.',
            style: TextStyle(color: AppColors.textLight, fontSize: 14),
          ),
          const SizedBox(height: 20),
          const _InstructionCard(
            title: '1. Turn off mobile data',
            subtitle: 'Use WiFi only during initial device pairing.',
            icon: Icons.signal_cellular_off,
          ),
          const SizedBox(height: 12),
          const _InstructionCard(
            title: '2. Connect to device WiFi',
            subtitle: 'Join the temporary WiFi broadcast by the channel.',
            icon: Icons.wifi_tethering,
          ),
          const SizedBox(height: 12),
          const _InstructionCard(
            title: '3. Enter home WiFi credentials',
            subtitle: 'We will send these details to the controller securely.',
            icon: Icons.lock_outline,
          ),
          const SizedBox(height: 24),
          _LabeledField(
            label: 'Channel Name',
            controller: _channelCtrl,
            hint: 'Migro_CH1',
          ),
          const SizedBox(height: 18),
          _LabeledField(
            label: 'WiFi SSID',
            controller: _ssidCtrl,
            hint: 'MyHomeWiFi',
          ),
          const SizedBox(height: 18),
          _LabeledField(
            label: 'WiFi Password',
            controller: _passwordCtrl,
            hint: 'Enter WiFi password',
            obscureText: true,
          ),
          const SizedBox(height: 28),
          GradientButton(text: 'Next', onPressed: _startConnection),
        ],
      ),
    );
  }

  Widget _buildConnectingStep() {
    if (_connectionFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.wifi_off_rounded, color: AppColors.red, size: 42),
            ),
          ),
          const SizedBox(height: 28),
          const Center(
            child: Text(
              'Connection failed',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              _connectionError ?? 'Unable to connect to the device.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textLight, fontSize: 14, height: 1.5),
            ),
          ),
          const Spacer(),
          GradientButton(text: 'Retry', onPressed: _startConnection),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _step = 1;
                _connectionFailed = false;
              });
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            ),
            child: const Text('Edit WiFi Details', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      );
    }

    return Column(
      children: [
        const Spacer(),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.2, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
          builder: (context, value, child) => Transform.scale(scale: value, child: child),
          child: Container(
            width: 98,
            height: 98,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.08),
            ),
            child: const Padding(
              padding: EdgeInsets.all(22),
              child: CircularProgressIndicator(
                strokeWidth: 5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'Connecting to device...',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isConnecting
              ? 'Setting up ${_channelCtrl.text.trim()} on ${_ssidCtrl.text.trim()}.'
              : 'Preparing connection...',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textLight, fontSize: 14, height: 1.5),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Center(
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.green.withValues(alpha: 0.12),
            ),
            child: const Icon(Icons.check_rounded, color: AppColors.green, size: 54),
          ),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'Channel Connected Successfully',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '${_channelCtrl.text.trim()} is now linked to your home WiFi.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textLight, fontSize: 14, height: 1.5),
          ),
        ),
        const Spacer(),
        GradientButton(text: 'Add More Devices', onPressed: () => _finishSetup(addDevice: true)),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _finishSetup,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          ),
          child: const Text('Go to Home', style: TextStyle(color: AppColors.primary)),
        ),
      ],
    );
  }

  Widget _buildAddDeviceStep() {
    final channelName = _selectedChannelName ?? _channelCtrl.text.trim();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add First Device',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Name your first device and map it to a plug on the connected channel.',
            style: TextStyle(color: AppColors.textLight, fontSize: 14),
          ),
          const SizedBox(height: 24),
          _LabeledField(
            label: 'Device Name',
            controller: _deviceNameCtrl,
            hint: 'Living Room Light',
          ),
          const SizedBox(height: 18),
          _LabeledValue(label: 'Channel', value: channelName),
          const SizedBox(height: 18),
          const Text('Select Plug Number', style: TextStyle(color: AppColors.textLight, fontSize: 14)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: List.generate(4, (index) {
              final plug = index + 1;
              final isSelected = _selectedPlug == plug;
              return ChoiceChip(
                label: Text('Plug $plug'),
                selected: isSelected,
                onSelected: (_) {
                  setState(() {
                    _selectedPlug = plug;
                  });
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.18),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primaryDark : AppColors.textLight,
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          const Text('Choose Device Icon', style: TextStyle(color: AppColors.textLight, fontSize: 14)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _deviceIcons.map((icon) {
              final isSelected = _selectedIcon == icon;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIcon = icon;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.14)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.lightGrey,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: AppColors.primaryMid),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 30),
          GradientButton(text: 'Save Device', onPressed: _saveFirstDevice),
        ],
      ),
    );
  }
}

class _WizardHeader extends StatelessWidget {
  final int currentStep;

  const _WizardHeader({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    const totalSteps = 5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Smart Home Setup',
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text('Step $currentStep of $totalSteps', style: const TextStyle(color: AppColors.textLight, fontSize: 13)),
        const SizedBox(height: 14),
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index < currentStep;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index == totalSteps - 1 ? 0 : 8),
                height: 7,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.lightGrey.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _InstructionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _InstructionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textLight,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;

  const _LabeledField({
    required this.label,
    required this.controller,
    required this.hint,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.lightGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _LabeledValue extends StatelessWidget {
  final String label;
  final String value;

  const _LabeledValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textLight, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.lightGrey),
          ),
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
