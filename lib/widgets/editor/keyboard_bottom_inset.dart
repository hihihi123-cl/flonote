import 'package:flutter/material.dart';

/// Keeps the bottom chrome pinned above the keyboard without jitter when
/// Android briefly changes [MediaQuery.viewInsets] during text selection.
class KeyboardBottomInset extends StatefulWidget {
  final Widget child;

  const KeyboardBottomInset({super.key, required this.child});

  @override
  State<KeyboardBottomInset> createState() => _KeyboardBottomInsetState();
}

class _KeyboardBottomInsetState extends State<KeyboardBottomInset> {
  double _stableInset = 0;

  void _syncInset(double raw) {
    var next = _stableInset;
    if (raw > next) {
      next = raw;
    } else if (raw == 0) {
      next = 0;
    } else if (next - raw >= 96) {
      // Keyboard actually closed or resized — not a transient selection toolbar dip.
      next = raw;
    }

    if (next != _stableInset) {
      setState(() => _stableInset = next);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncInset(MediaQuery.viewInsetsOf(context).bottom);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: _stableInset),
      child: widget.child,
    );
  }
}
