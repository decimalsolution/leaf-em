import 'package:flutter/material.dart';

enum AppointmentStatusType {
  waiting,
  accepted,
  negotiated,
  info,
  success,
  warning,
  error,
}

class AppointmentStatusMessageWidget extends StatelessWidget {
  final AppointmentStatusType type;
  final String message;
  final IconData? customIcon;
  final Color? customColor;
  final EdgeInsets? padding;

  const AppointmentStatusMessageWidget({
    super.key,
    required this.type,
    required this.message,
    this.customIcon,
    this.customColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig();

    return Container(
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: config.borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: config.iconBackgroundColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              customIcon ?? config.icon,
              color: customColor ?? config.iconColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: config.textColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig() {
    switch (type) {
      case AppointmentStatusType.waiting:
        return _StatusConfig(
          backgroundColor: Colors.blue[50]!,
          borderColor: Colors.blue[100]!,
          iconBackgroundColor: Colors.blue[100]!,
          icon: Icons.info_outline,
          iconColor: Colors.blue[700]!,
          textColor: Colors.blue[800]!,
        );
      case AppointmentStatusType.accepted:
        return _StatusConfig(
          backgroundColor: Colors.green[50]!,
          borderColor: Colors.green[100]!,
          iconBackgroundColor: Colors.green[100]!,
          icon: Icons.check_circle_outline,
          iconColor: Colors.green[700]!,
          textColor: Colors.green[800]!,
        );
      case AppointmentStatusType.negotiated:
        return _StatusConfig(
          backgroundColor: Colors.orange[50]!,
          borderColor: Colors.orange[100]!,
          iconBackgroundColor: Colors.orange[100]!,
          icon: Icons.handshake_outlined,
          iconColor: Colors.orange[700]!,
          textColor: Colors.orange[800]!,
        );
      case AppointmentStatusType.info:
        return _StatusConfig(
          backgroundColor: Colors.blue[50]!,
          borderColor: Colors.blue[100]!,
          iconBackgroundColor: Colors.blue[100]!,
          icon: Icons.info_outline,
          iconColor: Colors.blue[700]!,
          textColor: Colors.blue[800]!,
        );
      case AppointmentStatusType.success:
        return _StatusConfig(
          backgroundColor: Colors.green[50]!,
          borderColor: Colors.green[100]!,
          iconBackgroundColor: Colors.green[100]!,
          icon: Icons.check_circle,
          iconColor: Colors.green[700]!,
          textColor: Colors.green[800]!,
        );
      case AppointmentStatusType.warning:
        return _StatusConfig(
          backgroundColor: Colors.amber[50]!,
          borderColor: Colors.amber[100]!,
          iconBackgroundColor: Colors.amber[100]!,
          icon: Icons.warning_outlined,
          iconColor: Colors.amber[700]!,
          textColor: Colors.amber[800]!,
        );
      case AppointmentStatusType.error:
        return _StatusConfig(
          backgroundColor: Colors.red[50]!,
          borderColor: Colors.red[100]!,
          iconBackgroundColor: Colors.red[100]!,
          icon: Icons.error_outline,
          iconColor: Colors.red[700]!,
          textColor: Colors.red[800]!,
        );
    }
  }
}

class _StatusConfig {
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final IconData icon;
  final Color iconColor;
  final Color textColor;

  const _StatusConfig({
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.icon,
    required this.iconColor,
    required this.textColor,
  });
}
