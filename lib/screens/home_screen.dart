import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/entries_list_widget.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/auto_scroll_text.dart';
import '../widgets/labeled_icon_button.dart';
import '../widgets/flo_note_logo.dart';
import '../widgets/book_management_dialog.dart';
import '../widgets/search_dialog.dart';
import '../widgets/statistics_dialog.dart';
import '../l10n/app_localizations.dart';
import '../utils/theme.dart';
import '../utils/date_key.dart';
import '../services/screen_secure_service.dart';
import 'settings_screen.dart';
import 'entry_editor_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final GlobalKey<_HomeBodyState> _homeBodyKey = GlobalKey<_HomeBodyState>();
  final ValueNotifier<bool> _timelineCollapsed = ValueNotifier(false);

  bool _isPrivacyOverlayVisible = false;
  bool _isAuthenticating = false;
  bool _isAuthenticated = false;
  bool _isBookExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ScreenSecureService.setEnabled(true);
  }

  @override
  void dispose() {
    ScreenSecureService.setEnabled(false);
    _timelineCollapsed.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      setState(() {
        _isPrivacyOverlayVisible = true;
        _isAuthenticated = false;
      });
    } else if (state == AppLifecycleState.resumed) {
      if (_isPrivacyOverlayVisible && !_isAuthenticated) {
        _authenticateWithBiometrics();
      }
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
    });

    try {
      final bool canAuthenticate = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();

      if (canAuthenticate && isDeviceSupported) {
        if (!mounted) return;
        final localizedReason = AppLocalizations.of(context).authenticate;
        final bool didAuthenticate = await _localAuth.authenticate(
          localizedReason: localizedReason,
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: true,
          ),
        );

        if (didAuthenticate) {
          setState(() {
            _isPrivacyOverlayVisible = false;
            _isAuthenticated = true;
          });
        }
      } else {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          _isPrivacyOverlayVisible = false;
          _isAuthenticated = true;
        });
      }
    } catch (e) {
      setState(() {
        _isPrivacyOverlayVisible = false;
        _isAuthenticated = true;
      });
    } finally {
      setState(() {
        _isAuthenticating = false;
      });
    }
  }


  Future<void> _onSearchResult(JournalEntry entry) async {
    final provider = context.read<JournalProvider>();
    if (provider.currentBookId != entry.bookId) {
      await provider.setCurrentBook(entry.bookId);
    }
    if (!mounted) return;

    _homeBodyKey.currentState?.focusEntry(entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeProvider = context.watch<ThemeProvider>();
    final primaryColor = themeProvider.themeType == AppThemeType.blackGold
        ? AppTheme.goldPrimary
        : AppTheme.primaryColor;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 50),
        child: Material(
          color: Theme.of(context).appBarTheme.backgroundColor,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: SizedBox(
                  height: kToolbarHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        const FloNoteLogo(size: 32),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AutoScrollText(
                            text: l10n.appTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: Theme.of(context).appBarTheme.foregroundColor,
                            ),
                          ),
                        ),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              reverse: true,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: _buildNavActions(l10n),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ),
              _buildBookSelector(l10n, primaryColor),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          _HomeBody(
            key: _homeBodyKey,
            timelineCollapsed: _timelineCollapsed,
          ),
          if (_isPrivacyOverlayVisible) _buildPrivacyOverlay(primaryColor),
          // 集册展开面板（悬浮）
          if (_isBookExpanded) _buildBookExpandedPanel(l10n, primaryColor),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final selectedDate = _homeBodyKey.currentState?.selectedDateKey;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EntryEditorPage(
                initialDate: selectedDate != null ? DateTime.parse(selectedDate) : null,
              ),
            ),
          );
        },
        backgroundColor: primaryColor,
        icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
        label: Text(l10n.createEntry, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  List<Widget> _buildNavActions(AppLocalizations l10n) {
    return [
      LabeledIconButton(
        icon: Icons.manage_search_rounded,
        label: l10n.search,
        onTap: () async {
          final entry = await showDialog<JournalEntry>(
            context: context,
            builder: (_) => const SearchDialog(),
          );
          if (entry == null || !mounted) return;
          _onSearchResult(entry);
        },
      ),
      LabeledIconButton(
        icon: Icons.bar_chart_rounded,
        label: l10n.statistics,
        onTap: () => showDialog(context: context, builder: (_) => const StatisticsDialog()),
      ),
      LabeledIconButton(
        icon: Icons.settings_outlined,
        label: l10n.settings,
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
      ),
    ];
  }

  Widget _buildBookChip({
    required String name,
    required int count,
    required bool isSelected,
    required Color primaryColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final textColor = isSelected ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 8,
              child: Center(
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: textColor,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: primaryColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBookSelector(AppLocalizations l10n, Color primaryColor) {
    return Consumer<JournalProvider>(
      builder: (context, provider, child) {
        return Container(
          height: 50,
          color: Theme.of(context).appBarTheme.backgroundColor,
          child: Row(
            children: [
              // 展开时间轴按钮
              GestureDetector(
                onTap: () {
                  final collapsed = _timelineCollapsed.value;
                  _timelineCollapsed.value = !collapsed;
                  HapticFeedback.lightImpact();
                },
                child: Container(
                  margin: const EdgeInsets.only(left: 10, right: 4),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _timelineCollapsed,
                    builder: (context, collapsed, _) => Icon(
                      collapsed ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              // 集册列表
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: provider.books.length,
                  itemBuilder: (context, index) {
                    final book = provider.books[index];
                    final isSelected = provider.currentBookId == book.id;

                    final count = provider.getEntryCountForBook(book.id);

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildBookChip(
                        name: book.name,
                        count: count,
                        isSelected: isSelected,
                        primaryColor: primaryColor,
                        onTap: () {
                          provider.setCurrentBook(book.id);
                          _homeBodyKey.currentState?.clearDateFilter();
                          HapticFeedback.lightImpact();
                        },
                      ),
                    );
                  },
                ),
              ),
              // 添加集册按钮
              GestureDetector(
                onTap: () => showDialog(context: context, builder: (_) => const BookManagementDialog()),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: primaryColor.withValues(alpha: 0.2), width: 1),
                  ),
                  child: Icon(Icons.add_rounded, size: 18, color: primaryColor),
                ),
              ),
              const SizedBox(width: 6),
              // 展开按钮
              GestureDetector(
                onTap: () {
                  setState(() => _isBookExpanded = !_isBookExpanded);
                  HapticFeedback.lightImpact();
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _isBookExpanded ? Icons.keyboard_arrow_up_rounded : Icons.unfold_more_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookExpandedPanel(AppLocalizations l10n, Color primaryColor) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Material(
        elevation: 4,
        color: Theme.of(context).appBarTheme.backgroundColor,
        child: Consumer<JournalProvider>(
          builder: (context, provider, child) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: provider.books.map((book) {
                  final isSelected = provider.currentBookId == book.id;
                  final count = provider.getEntryCountForBook(book.id);
                  return _buildBookChip(
                    name: book.name,
                    count: count,
                    isSelected: isSelected,
                    primaryColor: primaryColor,
                    onTap: () {
                      provider.setCurrentBook(book.id);
                      _homeBodyKey.currentState?.clearDateFilter();
                      setState(() => _isBookExpanded = false);
                      HapticFeedback.lightImpact();
                    },
                  );
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPrivacyOverlay(Color primaryColor) {
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Stack(
      fit: StackFit.expand,
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(color: bg.withValues(alpha: 0.92)),
        ),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: FloNoteLogo(size: 56),
              ),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context).privacyProtection,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (_isAuthenticating) ...[
                const SizedBox(height: 16),
                CircularProgressIndicator(color: primaryColor),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeBody extends StatefulWidget {
  final ValueNotifier<bool> timelineCollapsed;

  const _HomeBody({
    super.key,
    required this.timelineCollapsed,
  });

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  final ScrollController _scrollController = ScrollController();
  String? _selectedDateKey;
  String? _focusEntryId;

  String? get selectedDateKey => _selectedDateKey;

  @override
  void initState() {
    super.initState();
    widget.timelineCollapsed.addListener(_onTimelineCollapsedChanged);
  }

  @override
  void dispose() {
    widget.timelineCollapsed.removeListener(_onTimelineCollapsedChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onTimelineCollapsedChanged() {
    if (mounted) setState(() {});
  }

  void clearDateFilter() {
    if (_selectedDateKey == null) return;
    setState(() => _selectedDateKey = null);
  }

  void focusEntry(JournalEntry entry) {
    setState(() {
      _selectedDateKey = entryDateKey(entry.createdAt);
      _focusEntryId = entry.id;
      widget.timelineCollapsed.value = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final collapsed = widget.timelineCollapsed.value;

    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: collapsed ? 0 : 96,
          child: collapsed
              ? const SizedBox.shrink()
              : ClipRect(
                  child: TimelineFilterWidget(
                    selectedDateKey: _selectedDateKey,
                    onDateSelected: (key) {
                      setState(() => _selectedDateKey = key);
                    },
                  ),
                ),
        ),
        Expanded(
          child: EntriesListWidget(
            scrollController: _scrollController,
            dateFilterKey: _selectedDateKey,
            focusEntryId: _focusEntryId,
            onFocusHandled: () {
              if (_focusEntryId != null) {
                setState(() => _focusEntryId = null);
              }
            },
          ),
        ),
      ],
    );
  }
}
