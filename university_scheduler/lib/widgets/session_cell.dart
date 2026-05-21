// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../models/session.dart';
import '../utils/constants.dart';

class SessionCell extends StatelessWidget {
  final Session session;
  final VoidCallback? onTap;
  final bool isCompact;

  const SessionCell({
    super.key,
    required this.session,
    this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        AppConstants.sessionTypeColors[session.moduleId.contains('lab')
                ? 'lab'
                : session.moduleId.contains('tut')
                    ? 'tutorial'
                    : 'lecture'] ??
            AppConstants.primaryColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.5), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              session.moduleName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isCompact ? 10 : 12,
                color: color.withOpacity(0.9),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (!isCompact) ...[
              const SizedBox(height: 2),
              Text(
                session.professorName,
                style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                session.className,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 2),
            Text(
              '${session.startTime} - ${session.endTime}',
              style: TextStyle(
                fontSize: isCompact ? 8 : 9,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
