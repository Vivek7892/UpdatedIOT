import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

List<SpeedDialActionItem> buildStandardQuickActions(BuildContext context) {
  return [
    SpeedDialActionItem(
      icon: Icons.nightlight_round,
      tooltip: 'Scenes',
      onTap: () => Navigator.pushNamed(context, '/my-scenes'),
    ),
    SpeedDialActionItem(
      icon: Icons.casino_rounded,
      tooltip: 'Channels',
      onTap: () => Navigator.pushNamed(context, '/my-channels'),
    ),
    SpeedDialActionItem(
      icon: Icons.electrical_services_rounded,
      tooltip: 'Devices',
      onTap: () => Navigator.pushNamed(context, '/my-devices'),
    ),
    SpeedDialActionItem(
      icon: Icons.accessibility_new_rounded,
      tooltip: 'Users',
      onTap: () => Navigator.pushNamed(context, '/users'),
    ),
  ];
}

class SpeedDialActionItem {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const SpeedDialActionItem({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });
}

class HorizontalSpeedDial extends StatefulWidget {
  final List<SpeedDialActionItem> actions;
  final IconData mainIcon;
  final Color mainButtonColor;
  final Color actionButtonColor;
  final double mainButtonSize;
  final double actionButtonSize;
  final double spacing;

  const HorizontalSpeedDial({
    super.key,
    required this.actions,
    this.mainIcon = Icons.close,
    this.mainButtonColor = AppColors.red,
    this.actionButtonColor = AppColors.primaryDark,
    this.mainButtonSize = AppFabMetrics.mainButtonSize,
    this.actionButtonSize = AppFabMetrics.actionButtonSize,
    this.spacing = AppFabMetrics.actionSpacing,
  });

  @override
  State<HorizontalSpeedDial> createState() => _HorizontalSpeedDialState();
}

class _HorizontalSpeedDialState extends State<HorizontalSpeedDial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isOpen = !_isOpen;
    });

    if (_isOpen) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _handleActionTap(VoidCallback onTap) {
    if (_isOpen) {
      _toggleMenu();
    }
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _expandAnimation,
      builder: (context, child) {
        final slideOffset = (1 - _expandAnimation.value) * 16;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRect(
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: _expandAnimation.value,
                child: Opacity(
                  opacity: _expandAnimation.value,
                  child: Transform.translate(
                    offset: Offset(slideOffset, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < widget.actions.length; i++) ...[
                          _ActionButton(
                            item: widget.actions[i],
                            size: widget.actionButtonSize,
                            color: widget.actionButtonColor,
                            onTap: () => _handleActionTap(widget.actions[i].onTap),
                          ),
                          SizedBox(width: widget.spacing),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _MainButton(
              size: widget.mainButtonSize,
              color: widget.mainButtonColor,
              icon: widget.mainIcon,
              onTap: _toggleMenu,
            ),
          ],
        );
      },
    );
  }
}

class _MainButton extends StatelessWidget {
  final double size;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _MainButton({
    required this.size,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final SpeedDialActionItem item;
  final double size;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.item,
    required this.size,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x24000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(item.icon, color: Colors.white, size: 20),
        ),
      ),
    );

    if (item.tooltip == null || item.tooltip!.isEmpty) {
      return button;
    }

    return Tooltip(message: item.tooltip!, child: button);
  }
}
