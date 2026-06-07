import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';
import '../utils/mood_style.dart';
import '../l10n/app_localizations.dart';
import 'mood_icon.dart';

class MoodTagSelector extends StatefulWidget {
  final int selectedMood;
  final List<String> selectedTags;
  final ValueChanged<int> onMoodChanged;
  final ValueChanged<List<String>> onTagsChanged;
  final ValueChanged<String>? onEmojiSelected;

  const MoodTagSelector({
    super.key,
    required this.selectedMood,
    required this.selectedTags,
    required this.onMoodChanged,
    required this.onTagsChanged,
    this.onEmojiSelected,
  });

  @override
  State<MoodTagSelector> createState() => _MoodTagSelectorState();
}

class _MoodTagSelectorState extends State<MoodTagSelector> {
  int _state = 0;
  final TextEditingController _tagInputController = TextEditingController();
  final List<String> _customTags = [];

  List<String> _defaultTags(AppLocalizations l10n) => [
    l10n.tagWork, l10n.tagLife, l10n.tagStudy, l10n.tagTravel, l10n.tagFood,
    l10n.tagSport, l10n.tagReading, l10n.tagMusic, l10n.tagMovie, l10n.tagMood,
  ];

  @override
  void dispose() {
    _tagInputController.dispose();
    super.dispose();
  }

  List<String> _allTags(AppLocalizations l10n) => [..._defaultTags(l10n), ..._customTags];

  void _addCustomTag(String tag) {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;
    if (!widget.selectedTags.contains(trimmed)) {
      widget.onTagsChanged([...widget.selectedTags, trimmed]);
      if (!_customTags.contains(trimmed)) setState(() => _customTags.add(trimmed));
    }
    _tagInputController.clear();
    setState(() => _state = 0);
    HapticFeedback.lightImpact();
  }

  void _toggleTag(String tag) {
    final newTags = [...widget.selectedTags];
    newTags.contains(tag) ? newTags.remove(tag) : newTags.add(tag);
    widget.onTagsChanged(newTags);
    HapticFeedback.lightImpact();
  }

  Color _mc(int m) => MoodStyle.colorFor(m);

  String _ml(int m, AppLocalizations l) {
    switch (m) {
      case 1: return l.moodVeryBad;
      case 2: return l.moodBad;
      case 3: return l.moodNeutral;
      case 4: return l.moodGood;
      case 5: return l.moodVeryGood;
      default: return l.moodNeutral;
    }
  }

  // 心情按钮：收起→横向→多行→收起
  void _toggleMood() {
    setState(() {
      if (_state == 0) { _state = 1; }
      else if (_state == 1) { _state = 2; }
      else if (_state == 2) { _state = 0; }
      else { _state = 1; } // 从标签切到心情
    });
  }

  // 标签按钮：收起→横向→多行→收起
  void _toggleTagPanel() {
    setState(() {
      if (_state == 0) { _state = 3; }
      else if (_state == 3) { _state = 4; }
      else if (_state == 4) { _state = 0; }
      else { _state = 3; } // 从心情切到标签
    });
  }

  // 面板内展开/收起按钮
  void _panelToggle(int section) {
    setState(() {
      if (section == 1) {
        _state = _state == 1 ? 2 : 1;
      } else {
        _state = _state == 3 ? 4 : 3;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBar(l10n),
        if (_state == 1) _buildMoodRow(l10n),
        if (_state == 2) _buildMoodWrap(l10n),
        if (_state == 3) _buildTagRow(l10n),
        if (_state == 4) _buildTagWrap(l10n),
        if (_state == 5) _buildTagInput(l10n),
        if (_state == 6) _buildEmojiPanel(l10n),
      ],
    );
  }

  // ── 紧凑栏 ──
  Widget _buildBar(AppLocalizations l10n) {
    final moodOpen = _state == 1 || _state == 2;
    final tagOpen = _state == 3 || _state == 4 || _state == 5;
    final emojiOpen = _state == 6;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          // 心情按钮
          GestureDetector(
            onTap: _toggleMood,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MoodIcon(mood: widget.selectedMood, size: MoodIconSizes.bar, showBackdrop: true),
                  Icon(
                    moodOpen ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 13, color: _mc(widget.selectedMood),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          // 表情按钮
          GestureDetector(
            onTap: () {
              setState(() {
                _state = _state == 6 ? 0 : 6;
              });
              HapticFeedback.lightImpact();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: emojiOpen
                    ? AppTheme.accentColor.withValues(alpha: 0.15)
                    : Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: emojiOpen
                      ? AppTheme.accentColor.withValues(alpha: 0.3)
                      : Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.emoji_emotions_outlined,
                size: 16,
                color: emojiOpen ? AppTheme.accentColor : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(width: 1, height: 20, color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15)),
          const SizedBox(width: 8),
          // 标签区域
          Expanded(
            child: SizedBox(
              height: 28,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  if (widget.selectedTags.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Center(
                        child: Text(
                          l10n.noTags,
                          style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                        ),
                      ),
                    ),
                  ...widget.selectedTags.take(4).map((t) => Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: GestureDetector(
                      onTap: () => _toggleTag(t),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('#$t', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
                            const SizedBox(width: 2),
                            Icon(Icons.close_rounded, size: 10, color: AppTheme.primaryColor),
                          ],
                        ),
                      ),
                    ),
                  )),
                  if (widget.selectedTags.length > 4)
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Text('+${widget.selectedTags.length - 4}', style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ),
                  GestureDetector(
                    onTap: _toggleTagPanel,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15), width: 1),
                      ),
                      child: Icon(
                        tagOpen ? Icons.keyboard_arrow_up_rounded : Icons.unfold_more_rounded,
                        size: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 心情横向 ──
  Widget _buildMoodRow(AppLocalizations l10n) {
    return _panel(
      showBorder: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(l10n.mood, section: 1),
          const SizedBox(height: 8),
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _moodItem(i + 1, l10n),
            ),
          ),
        ],
      ),
    );
  }

  // ── 心情多行（可滚动） ──
  Widget _buildMoodWrap(AppLocalizations l10n) {
    return _panel(
      showBorder: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(l10n.mood, section: 1),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 120),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8, runSpacing: 8,
                children: List.generate(5, (i) => _moodItem(i + 1, l10n)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodItem(int mood, AppLocalizations l10n) {
    final sel = widget.selectedMood == mood;
    return GestureDetector(
      onTap: () {
        widget.onMoodChanged(mood);
        HapticFeedback.lightImpact();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sel ? 10 : 6, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoodIcon(
              mood: mood,
              size: sel ? MoodIconSizes.pickerSelected : MoodIconSizes.picker,
              showBackdrop: true,
              backdropEmphasis: sel,
            ),
            const SizedBox(height: 4),
            Text(
              _ml(mood, l10n),
              style: TextStyle(
                fontSize: sel ? 10 : 9,
                fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                color: sel ? _mc(mood) : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 标签横向 ──
  Widget _buildTagRow(AppLocalizations l10n) {
    return _panel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(l10n.addTags, section: 2, showCustom: true, l10n: l10n),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _allTags(l10n).length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _tagItem(_allTags(l10n)[i], i),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 标签多行（可滚动） ──
  Widget _buildTagWrap(AppLocalizations l10n) {
    return _panel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(l10n.addTags, section: 2, showCustom: true, l10n: l10n),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 120),
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8, runSpacing: 8,
                children: List.generate(_allTags(l10n).length, (i) => _tagItem(_allTags(l10n)[i], i)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tagItem(String tag, int index) {
    final sel = widget.selectedTags.contains(tag);
    final color = AppTheme.tagColors[index % AppTheme.tagColors.length];
    return GestureDetector(
      onTap: () => _toggleTag(tag),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: sel ? color.withValues(alpha: 0.12) : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(7),
          border: sel ? Border.all(color: color.withValues(alpha: 0.3), width: 1) : null,
        ),
        child: Text('#$tag', style: TextStyle(fontSize: 12, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: sel ? color : Theme.of(context).colorScheme.onSurfaceVariant)),
      ),
    );
  }

  // ── 自定义标签输入 ──
  Widget _buildTagInput(AppLocalizations l10n) {
    return _panel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.label_outline_rounded, size: 14, color: AppTheme.accentColor),
              const SizedBox(width: 5),
              Text(l10n.enterCustomTag, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() { _state = 3; _tagInputController.clear(); }),
                child: Icon(Icons.arrow_back_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() { _state = 0; _tagInputController.clear(); }),
                child: Icon(Icons.close_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
                  child: TextField(
                    controller: _tagInputController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: l10n.tagNameHint,
                      hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5), fontSize: 13),
                      prefixIcon: Icon(Icons.tag_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
                    onSubmitted: _addCustomTag,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _addCustomTag(_tagInputController.text),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(7)),
                  child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
          if (_customTags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 5, runSpacing: 5,
              children: _customTags.map((t) {
                final sel = widget.selectedTags.contains(t);
                return GestureDetector(
                  onTap: () => _toggleTag(t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: sel ? AppTheme.accentColor.withValues(alpha: 0.12) : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(5),
                      border: sel ? Border.all(color: AppTheme.accentColor.withValues(alpha: 0.3), width: 1) : null,
                    ),
                    child: Text('#$t', style: TextStyle(fontSize: 11, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: sel ? AppTheme.accentColor : Theme.of(context).colorScheme.onSurfaceVariant)),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ── 面板容器 ──
  Widget _panel({required Widget child, bool showBorder = true}) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: showBorder ? 1 : 0.72),
        borderRadius: BorderRadius.circular(10),
        border: showBorder ? Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1), width: 1) : null,
        boxShadow: showBorder
            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 2))]
            : null,
      ),
      child: child,
    );
  }

  // ── 面板标题 ──
  Widget _header(String title, {required int section, bool showCustom = false, AppLocalizations? l10n}) {
    final isRow = section == 1 ? _state == 1 : _state == 3;
    return Row(
      children: [
        Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const Spacer(),
        if (showCustom)
          GestureDetector(
            onTap: () => setState(() => _state = 5),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppTheme.accentColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(5)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_outlined, size: 11, color: AppTheme.accentColor),
                  const SizedBox(width: 3),
                  Text((l10n ?? AppLocalizations.of(context)).custom, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.accentColor)),
                ],
              ),
            ),
          ),
        if (showCustom) const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _panelToggle(section),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              isRow ? Icons.unfold_more_rounded : Icons.keyboard_arrow_up_rounded,
              size: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  // ── 表情面板（独立，可滚动） ──
  Widget _buildEmojiPanel(AppLocalizations l10n) {
    return _panel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_emotions_outlined, size: 14, color: AppTheme.accentColor),
              const SizedBox(width: 5),
              Text(
                l10n.insertEmoji,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _state = 0),
                child: Icon(Icons.keyboard_arrow_up_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: _emojiList.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    if (widget.onEmojiSelected != null) {
                      widget.onEmojiSelected!(_emojiList[index]);
                    }
                    HapticFeedback.lightImpact();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(_emojiList[index], style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static const List<String> _emojiList = [
    '😊', '😄', '🥰', '😆', '🤣', '😂', '🙂', '😇',
    '❤️', '💕', '💖', '💗', '💓', '💘', '💝', '💟',
    '🌟', '✨', '💫', '⭐', '🎉', '🎊', '🎀', '🎁',
    '🐱', '🐶', '🐰', '🐻', '🐼', '🦊', '🐨', '🦋',
    '🍰', '🧁', '🍩', '🍪', '🍓', '🍑', '🍵', '☕',
    '🌸', '🌺', '🌷', '🌹', '🍀', '🌈', '☀️', '🌙',
    '👍', '👏', '🙌', '💪', '🤝', '✌️', '🤞', '👋',
    '💯', '✅', '🔥', '⚡', '🎵', '📌', '📝', '🏷️',
  ];
}
