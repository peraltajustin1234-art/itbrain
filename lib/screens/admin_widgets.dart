import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The rounded white card look used across the app.
BoxDecoration adminCardDecoration({Color? color, Color? borderColor}) {
  return BoxDecoration(
    color: color ?? Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: borderColor ?? AppColors.border),
    boxShadow: const [
      BoxShadow(
        color: Color(0x145A9FE8),
        blurRadius: 20,
        offset: Offset(0, 4),
      ),
    ],
  );
}

/// "5 min ago", "3 h ago", "2 days ago".
String timeAgo(DateTime? time) {
  if (time == null) return 'just now';
  final d = DateTime.now().difference(time);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  return '${d.inDays} days ago';
}

/// A small colored label such as ADMIN or BANNED.
class AdminTag extends StatelessWidget {
  final String text;
  final Color color;
  const AdminTag({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

/// The announcement shown at the top of the lobby (also used as a preview).
class AnnouncementBanner extends StatelessWidget {
  final String text;
  final VoidCallback? onClose;
  const AnnouncementBanner({super.key, required this.text, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: adminCardDecoration(
        color: AppColors.amber.withValues(alpha: 0.18),
        borderColor: AppColors.amber,
      ),
      child: Row(
        children: [
          const Icon(Icons.campaign_outlined, color: AppColors.navy),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.close, size: 18, color: AppColors.navy),
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}
