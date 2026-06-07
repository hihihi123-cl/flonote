import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class InlineImageEmbed extends StatelessWidget {
  final String path;
  final bool block;

  const InlineImageEmbed({super.key, required this.path, this.block = false});

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.sizeOf(context).width - 96;
    final width = block ? maxW.clamp(160.0, 320.0) : 120.0;
    final height = block ? 120.0 : 72.0;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: block ? 4 : 2),
      child: GestureDetector(
        onTap: () => _preview(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(
            File(path),
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: width,
              height: height,
              color: Colors.black12,
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }

  void _preview(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(path), fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InlineAudioEmbed extends StatefulWidget {
  final String path;
  final String label;
  final bool compact;

  const InlineAudioEmbed({
    super.key,
    required this.path,
    required this.label,
    this.compact = false,
  });

  @override
  State<InlineAudioEmbed> createState() => _InlineAudioEmbedState();
}

class _InlineAudioEmbedState extends State<InlineAudioEmbed> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  StreamSubscription<void>? _completeSub;

  @override
  void dispose() {
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    await _completeSub?.cancel();
    await _player.play(DeviceFileSource(widget.path));
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
    setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconSize = widget.compact ? 22.0 : 28.0;
    final fontSize = widget.compact ? 12.0 : 13.0;
    final vPad = widget.compact ? 4.0 : 8.0;
    final hPad = widget.compact ? 8.0 : 10.0;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.compact ? 2 : 4),
      child: Material(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(widget.compact ? 8 : 10),
        child: InkWell(
          onTap: _toggle,
          borderRadius: BorderRadius.circular(widget.compact ? 8 : 10),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _playing ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                  color: const Color(0xFF6A1B9A),
                  size: iconSize,
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: widget.compact ? 160 : 220),
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
