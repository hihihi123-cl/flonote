import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/journal_provider.dart';
import '../utils/theme.dart';
import '../l10n/app_localizations.dart';
import 'auto_scroll_text.dart';

class StatisticsDialog extends StatefulWidget {
  const StatisticsDialog({super.key});

  @override
  State<StatisticsDialog> createState() => _StatisticsDialogState();
}

class _StatisticsDialogState extends State<StatisticsDialog> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<int> _getWeeklyData(JournalProvider provider) {
    final entries = provider.currentEntries;
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartDay = DateTime(weekStart.year, weekStart.month, weekStart.day);

    List<int> counts = List.filled(7, 0);
    for (final entry in entries) {
      final entryDay = DateTime(entry.createdAt.year, entry.createdAt.month, entry.createdAt.day);
      final diff = entryDay.difference(weekStartDay).inDays;
      if (diff >= 0 && diff < 7) {
        counts[diff]++;
      }
    }
    return counts;
  }

  String _formatNumber(int num, AppLocalizations l10n) => l10n.formatLargeNumber(num);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.72,
            maxWidth: MediaQuery.of(context).size.width * 0.92,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(l10n),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Consumer<JournalProvider>(
                        builder: (context, provider, child) {
                          final stats = provider.getStatistics();
                          final weeklyData = _getWeeklyData(provider);
                          return Column(
                            children: [
                              _buildStatsSection(stats, l10n),
                              const SizedBox(height: 14),
                              _buildWeeklyChart(l10n, weeklyData),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.successColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.bar_chart_rounded, color: AppTheme.successColor, size: 18),
        ),
        const SizedBox(width: 10),
          Expanded(
            child: AutoScrollText(
              text: l10n.statistics,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.close_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  // 统计数据：两行，每行两个
  Widget _buildStatsSection(Map<String, int> stats, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatRow(Icons.folder_rounded, l10n.totalBooks, '${stats['totalBooks']}', AppTheme.primaryColor)),
            const SizedBox(width: 8),
            Expanded(child: _buildStatRow(Icons.description_outlined, l10n.totalEntries, '${stats['totalEntries']}', AppTheme.secondaryColor)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildStatRow(Icons.bookmark_rounded, l10n.pinnedEntries, '${stats['pinnedEntries']}', AppTheme.accentColor)),
            const SizedBox(width: 8),
            Expanded(child: _buildStatRow(Icons.text_snippet_outlined, l10n.totalCharacters, _formatNumber(stats['totalCharacters'] ?? 0, l10n), AppTheme.successColor)),
          ],
        ),
      ],
    );
  }

  // 横向统计行：图标 + 标题 + 数值
  Widget _buildStatRow(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.1), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                  AutoScrollText(
                    text: title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 周活动图
  Widget _buildWeeklyChart(AppLocalizations l10n, List<int> weeklyData) {
    final now = DateTime.now();
    final days = [
      l10n.monday, l10n.tuesday, l10n.wednesday,
      l10n.thursday, l10n.friday, l10n.saturday, l10n.sunday,
    ];
    final maxCount = weeklyData.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, color: AppTheme.primaryColor, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: AutoScrollText(
                  text: l10n.weeklyActivity,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final isToday = index == now.weekday - 1;
              final count = weeklyData[index];
              final barHeight = maxCount > 0 ? (count / maxCount) * 50.0 : 0.0;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (count > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                              color: isToday ? AppTheme.primaryColor : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      Container(
                        width: double.infinity,
                        height: barHeight < 3 && count > 0 ? 3 : barHeight,
                        decoration: BoxDecoration(
                          color: isToday ? AppTheme.primaryColor : AppTheme.primaryColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        days[index],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday ? AppTheme.primaryColor : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
