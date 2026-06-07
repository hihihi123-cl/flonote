import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/theme.dart';

class EditorTagPanel extends StatefulWidget {
  final List<String> selectedTags;
  final ValueChanged<List<String>> onTagsChanged;

  const EditorTagPanel({
    super.key,
    required this.selectedTags,
    required this.onTagsChanged,
  });

  @override
  State<EditorTagPanel> createState() => _EditorTagPanelState();
}

class _EditorTagPanelState extends State<EditorTagPanel> {
  final TextEditingController _tagInputController = TextEditingController();
  final FocusNode _tagInputFocus = FocusNode();
  final List<String> _customTags = [];
  late List<String> _selectedTags;
  bool _showInput = false;
  bool _customSeeded = false;

  List<String> _defaultTags(AppLocalizations l10n) => [
    l10n.tagWork, l10n.tagLife, l10n.tagStudy, l10n.tagTravel, l10n.tagFood,
    l10n.tagSport, l10n.tagReading, l10n.tagMusic, l10n.tagMovie, l10n.tagMood,
  ];

  @override
  void initState() {
    super.initState();
    _selectedTags = List.of(widget.selectedTags);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_customSeeded) return;
    _customSeeded = true;
    final defaults = _defaultTags(AppLocalizations.of(context)).toSet();
    for (final tag in widget.selectedTags) {
      if (!defaults.contains(tag) && !_customTags.contains(tag)) {
        _customTags.add(tag);
      }
    }
  }

  @override
  void dispose() {
    _tagInputController.dispose();
    _tagInputFocus.dispose();
    super.dispose();
  }

  void _syncTags(List<String> tags) {
    widget.onTagsChanged(tags);
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
    _syncTags(List.of(_selectedTags));
    HapticFeedback.lightImpact();
  }

  void _addCustomTag(String tag) {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;
    if (!_selectedTags.contains(trimmed)) {
      setState(() => _selectedTags = [..._selectedTags, trimmed]);
      _syncTags(List.of(_selectedTags));
    }
    if (!_customTags.contains(trimmed)) setState(() => _customTags.add(trimmed));
    _tagInputController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tagInputFocus.requestFocus();
    });
    HapticFeedback.lightImpact();
  }

  void _openCustomInput() {
    setState(() => _showInput = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tagInputFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.label_outline_rounded, size: 18, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            Text(
              l10n.addTags,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _showInput ? null : _openCustomInput,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: Text(l10n.custom),
              style: TextButton.styleFrom(foregroundColor: AppTheme.accentColor, visualDensity: VisualDensity.compact),
            ),
          ],
        ),
        if (_showInput) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tagInputController,
                  focusNode: _tagInputFocus,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: l10n.tagNameHint,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: _addCustomTag,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _addCustomTag(_tagInputController.text),
                icon: const Icon(Icons.check_rounded, size: 18),
                style: IconButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
              ),
              IconButton(
                onPressed: () => setState(() => _showInput = false),
                icon: const Icon(Icons.close_rounded, size: 18),
                tooltip: l10n.closePanel,
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Text(
          l10n.presetTags,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 0.4),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(_defaultTags(l10n).length, (i) {
            final tag = _defaultTags(l10n)[i];
            return _tagChip(tag, i, theme);
          }),
        ),
        if (_customTags.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            l10n.customTagsLabel,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 0.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _customTags.asMap().entries.map((e) => _tagChip(e.value, e.key + 10, theme)).toList(),
          ),
        ],
        if (_selectedTags.isNotEmpty) ...[
          const SizedBox(height: 16),
          Divider(height: 1, color: theme.colorScheme.outline.withValues(alpha: 0.1)),
          const SizedBox(height: 12),
          Text(
            l10n.selectedTagsLabel,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _selectedTags.map((tag) {
              final colorIndex = _selectedTags.indexOf(tag) % AppTheme.tagColors.length;
              final color = AppTheme.tagColors[colorIndex];
              return InputChip(
                label: Text('#$tag', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
                deleteIcon: Icon(Icons.close_rounded, size: 14, color: color),
                onDeleted: () => _toggleTag(tag),
                backgroundColor: color.withValues(alpha: 0.08),
                side: BorderSide(color: color.withValues(alpha: 0.2)),
                padding: EdgeInsets.zero,
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _tagChip(String tag, int colorIndex, ThemeData theme) {
    final sel = _selectedTags.contains(tag);
    final color = AppTheme.tagColors[colorIndex % AppTheme.tagColors.length];
    return GestureDetector(
      onTap: () => _toggleTag(tag),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? color.withValues(alpha: 0.18) : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: sel ? color.withValues(alpha: 0.5) : theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          '#$tag',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: sel ? color : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
