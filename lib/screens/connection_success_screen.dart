import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/horizontal_speed_dial.dart';

class ConnectionSuccessScreen extends StatelessWidget {
  const ConnectionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final channelName = ModalRoute.of(context)?.settings.arguments as String? ?? 'Migro_CH1';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
              child: Column(
                children: [
                  Text(channelName,
                      style: const TextStyle(color: AppColors.primaryDark, fontSize: 20, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Icon(Icons.electrical_services, color: AppColors.primaryMid, size: 100),
                  const SizedBox(height: 28),
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.green, width: 2.5),
                    ),
                    child: const Icon(Icons.check, color: AppColors.green, size: 36),
                  ),
                  const SizedBox(height: 16),
                  const Text('Channel Connected!',
                      style: TextStyle(color: AppColors.primaryDark, fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  const Text('Remote Access Enabled',
                      style: TextStyle(color: AppColors.textLight, fontSize: 14)),
                  const SizedBox(height: 32),
                  OutlinedButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      minimumSize: const Size(200, 50),
                    ),
                    child: const Text('Done, take me Home',
                        style: TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w500)),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/add-channel-qr'),
                        icon: const Icon(Icons.add, color: AppColors.primary, size: 16),
                        label: const Text('Add more channels',
                            style: TextStyle(color: AppColors.primary, fontSize: 13)),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/add-device'),
                        icon: const Icon(Icons.add, color: AppColors.primary, size: 16),
                        label: const Text('Add devices',
                            style: TextStyle(color: AppColors.primary, fontSize: 13)),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
            // Bottom nav
            Positioned(
              left: 16, right: 16, bottom: 14,
              child: Row(children: [
                const Spacer(),
                HorizontalSpeedDial(actions: buildStandardQuickActions(context)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
