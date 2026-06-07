import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/journal_provider.dart';
import '../utils/theme.dart';
import '../l10n/app_localizations.dart';

class TimelineFilterWidget extends StatefulWidget {
  final String? selectedDateKey;
  final ValueChanged<String?> onDateSelected;

  const TimelineFilterWidget({
    super.key,
    required this.selectedDateKey,
    required this.onDateSelected,
  });

  @override
  State<TimelineFilterWidget> createState() => _TimelineFilterWidgetState();
}

class _TimelineFilterWidgetState extends State<TimelineFilterWidget> {
  late int _selectedYear;
  late int _selectedMonth;
  late FixedExtentScrollController _dayController;
  List<DropdownMenuItem<int>>? _yearMonthItems;
  int _cachedYearMonthItemsVersion = -1;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedYear = now.year;
    _selectedMonth = now.month;
    _dayController = FixedExtentScrollController(initialItem: (now.day - 1) + _daysInMonth(now.year, now.month) * 500);
  }

  @override
  void dispose() {
    _dayController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TimelineFilterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final key = widget.selectedDateKey;
    if (key != null && key != oldWidget.selectedDateKey) {
      _syncCalendarToDateKey(key);
    }
  }

  void _syncCalendarToDateKey(String dateKey) {
    final date = DateTime.parse(dateKey);
    if (_selectedYear == date.year && _selectedMonth == date.month) return;
    setState(() {
      _selectedYear = date.year;
      _selectedMonth = date.month;
    });
    if (_dayController.hasClients) {
      _dayController.jumpToItem((date.day - 1) + _daysInMonth(date.year, date.month) * 500);
    }
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _weekdayShort(int weekday, AppLocalizations l10n) {
    switch (weekday) {
      case 1: return l10n.monday;
      case 2: return l10n.tuesday;
      case 3: return l10n.wednesday;
      case 4: return l10n.thursday;
      case 5: return l10n.friday;
      case 6: return l10n.saturday;
      case 7: return l10n.sunday;
      default: return '';
    }
  }

  String _dateKeyForDay(int day) {
    final m = _selectedMonth;
    final d = day;
    return '$_selectedYear-${m < 10 ? '0$m' : m}-${d < 10 ? '0$d' : d}';
  }

  List<DropdownMenuItem<int>> _yearMonthItemsFor(JournalProvider provider) {
    if (_yearMonthItems != null && _cachedYearMonthItemsVersion == provider.entriesVersion) {
      return _yearMonthItems!;
    }

    final now = DateTime.now();
    final items = <DropdownMenuItem<int>>[];
    for (int y = now.year - 3; y <= now.year + 1; y++) {
      for (int m = 1; m <= 12; m++) {
        final val = y * 100 + m;
        final count = provider.entryCountForMonth(y, m);
        items.add(DropdownMenuItem(
          value: val,
          child: Text(
            '${_yearMonthLabel(y, m)}${count > 0 ? ' ($count)' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11),
          ),
        ));
      }
    }

    _yearMonthItems = items;
    _cachedYearMonthItemsVersion = provider.entriesVersion;
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Selector<JournalProvider, int>(
      selector: (_, provider) => provider.entriesVersion,
      builder: (context, _, child) {
        final provider = context.read<JournalProvider>();
        if (provider.currentEntries.isEmpty) return const SizedBox.shrink();

        final dateCounts = provider.dateEntryCounts;
        final totalCount = provider.currentEntries.length;

        return Container(
          width: 96,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              right: BorderSide(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.06),
                width: 1,
              ),
            ),
          ),
          child: _buildCalendarMode(l10n, dateCounts, totalCount, provider),
        );
      },
    );
  }

  Widget _buildCalendarMode(
    AppLocalizations l10n,
    Map<String, int> dateCounts,
    int totalCount,
    JournalProvider provider,
  ) {
    final daysInMonth = _daysInMonth(_selectedYear, _selectedMonth);
    final now = DateTime.now();

    return CustomPaint(
      painter: _ArcPainter(color: AppTheme.primaryColor.withValues(alpha: 0.06)),
      child: Column(
        children: [
          _buildYearMonthSelector(l10n, provider),
          const SizedBox(height: 4),
          _buildAllDayRow(l10n, totalCount),
          const SizedBox(height: 4),
          Expanded(
            child: ListWheelScrollView.useDelegate(
              controller: _dayController,
              itemExtent: 40,
              diameterRatio: 3.0,
              perspective: 0.003,
              physics: const FixedExtentScrollPhysics(),
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: daysInMonth * 1000,
                builder: (context, index) {
                  final day = (index % daysInMonth) + 1;
                  final dateKey = _dateKeyForDay(day);
                  final count = dateCounts[dateKey] ?? 0;
                  final isSelected = widget.selectedDateKey == dateKey;
                  final isToday = _selectedYear == now.year && _selectedMonth == now.month && day == now.day;
                  final date = DateTime(_selectedYear, _selectedMonth, day);
                  final weekday = _weekdayShort(date.weekday, l10n);

                  return GestureDetector(
                    onTap: () {
                      widget.onDateSelected(dateKey);
                      HapticFeedback.lightImpact();
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withValues(alpha: 0.12)
                            : isToday
                                ? AppTheme.accentColor.withValues(alpha: 0.06)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.25), width: 1)
                            : isToday
                                ? Border.all(color: AppTheme.accentColor.withValues(alpha: 0.15), width: 1)
                                : null,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            child: Text(
                              '$day',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isSelected ? 15 : 13,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : isToday
                                        ? AppTheme.accentColor
                                        : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              weekday,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 8,
                                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                          if (count > 0)
                            Container(
                              constraints: const BoxConstraints(minWidth: 14),
                              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '$count',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllDayRow(AppLocalizations l10n, int totalCount) {
    final isSelected = widget.selectedDateKey == null;

    return GestureDetector(
      onTap: () {
        widget.onDateSelected(null);
        HapticFeedback.lightImpact();
      },
      child: Container(
        height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withValues(alpha: 0.12)
              : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.25), width: 1)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              Icons.apps_rounded,
              size: 14,
              color: isSelected ? AppTheme.primaryColor : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                l10n.all,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? AppTheme.primaryColor
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            if (totalCount > 0)
              Container(
                constraints: const BoxConstraints(minWidth: 14),
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$totalCount',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: AppTheme.primaryColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildYearMonthSelector(AppLocalizations l10n, JournalProvider provider) {
    final items = _yearMonthItemsFor(provider);
    final selected = _selectedYear * 100 + _selectedMonth;

    return Container(
      height: 28,
      margin: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selected,
          isDense: true,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, size: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          iconSize: 12,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
          selectedItemBuilder: (context) => items.map((item) {
            final val = item.value!;
            return Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _yearMonthLabel(val ~/ 100, val % 100, compact: true),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
              ),
            );
          }).toList(),
          items: items,
          onChanged: (val) {
            if (val == null) return;
            setState(() {
              _selectedYear = val ~/ 100;
              _selectedMonth = val % 100;
              final dim = _daysInMonth(_selectedYear, _selectedMonth);
              _dayController = FixedExtentScrollController(initialItem: dim * 500);
            });
            HapticFeedback.lightImpact();
          },
        ),
      ),
    );
  }

  String _yearMonthLabel(int year, int month, {bool compact = false}) {
    return AppLocalizations.of(context).yearMonthLabel(year, month, compact: compact);
  }
}

class _ArcPainter extends CustomPainter {
  final Color color;
  _ArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, 0);
    path.quadraticBezierTo(
      size.width * 0.15, size.height * 0.3,
      size.width * 0.05, size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * -0.05, size.height * 0.7,
      0, size.height,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
