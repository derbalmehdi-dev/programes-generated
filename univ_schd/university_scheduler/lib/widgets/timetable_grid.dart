// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../models/session.dart';
import '../utils/constants.dart';
import 'session_cell.dart';

class TimetableGrid extends StatelessWidget {
  final List<Session> sessions;
  final String viewType; // 'class', 'professor', or 'master'
  final String? filterBy; // ID to filter by
  final Function(Session)? onSessionTap;

  const TimetableGrid({
    super.key,
    required this.sessions,
    this.viewType = 'master',
    this.filterBy,
    this.onSessionTap,
  });

  List<Session> get filteredSessions {
    if (filterBy == null) return sessions;

    return sessions.where((s) {
      if (viewType == 'class') return s.classId == filterBy;
      if (viewType == 'professor') return s.professorId == filterBy;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(child: _buildGrid(context)),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context) {
    return Table(
      defaultColumnWidth: const FixedColumnWidth(AppConstants.cellWidth),
      border: TableBorder.all(color: Colors.grey.shade300, width: 1),
      children: [
        // Header row with days
        TableRow(
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.1),
          ),
          children: [
            _buildHeaderCell('Time'),
            ...AppConstants.weekDays.map((day) => _buildHeaderCell(day)),
          ],
        ),
        // Data rows with time slots
        ...AppConstants.timeSlots.map((time) => _buildTimeRow(time)),
      ],
    );
  }

  Widget _buildHeaderCell(String text) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        textAlign: TextAlign.center,
      ),
    );
  }

  TableRow _buildTimeRow(String time) {
    return TableRow(
      children: [
        // Time column
        Container(
          width: AppConstants.timeColumnWidth,
          height: AppConstants.cellHeight,
          padding: const EdgeInsets.all(8),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.grey.shade100),
          child: Text(
            time,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          ),
        ),
        // Session cells for each day
        ...AppConstants.weekDays.map((day) => _buildDayCell(day, time)),
      ],
    );
  }

  Widget _buildDayCell(String day, String time) {
    final sessionsAtSlot = _findSessionsAtSlot(day, time);

    return Container(
      width: AppConstants.cellWidth,
      height: AppConstants.cellHeight,
      padding: const EdgeInsets.all(2),
      child: sessionsAtSlot.isEmpty
          ? const SizedBox()
          : sessionsAtSlot.length == 1
              ? SessionCell(
                  session: sessionsAtSlot.first,
                  onTap: onSessionTap != null
                      ? () => onSessionTap!(sessionsAtSlot.first)
                      : null,
                )
              : Column(
                  children: sessionsAtSlot
                      .take(2)
                      .map(
                        (s) => Expanded(
                          child: SessionCell(
                            session: s,
                            isCompact: true,
                            onTap: onSessionTap != null
                                ? () => onSessionTap!(s)
                                : null,
                          ),
                        ),
                      )
                      .toList(),
                ),
    );
  }

  List<Session> _findSessionsAtSlot(String day, String time) {
    return filteredSessions.where((session) {
      if (session.day != day) return false;

      // Check if the time slot falls within the session duration
      final sessionStartHour =
          int.tryParse(session.startTime.split(':')[0]) ?? 0;
      final sessionEndHour = int.tryParse(session.endTime.split(':')[0]) ?? 0;
      final slotHour = int.tryParse(time.split(':')[0]) ?? 0;

      return slotHour >= sessionStartHour && slotHour < sessionEndHour;
    }).toList();
  }
}
