import 'package:flutter/material.dart';

class AutoScrollText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration pauseDuration;
  final Duration scrollDuration;
  final double velocity;

  const AutoScrollText({
    super.key,
    required this.text,
    this.style,
    this.pauseDuration = const Duration(seconds: 2),
    this.scrollDuration = const Duration(milliseconds: 40),
    this.velocity = 30,
  });

  @override
  State<AutoScrollText> createState() => _AutoScrollTextState();
}

class _AutoScrollTextState extends State<AutoScrollText> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animController;
  bool _needsScroll = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndStart());
  }

  @override
  void dispose() {
    _animController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AutoScrollText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndStart());
    }
  }

  void _checkAndStart() {
    if (!_scrollController.hasClients) return;
    _needsScroll = _scrollController.position.maxScrollExtent > 0;
    if (_needsScroll) {
      Future.delayed(widget.pauseDuration, _scrollForward);
    }
    setState(() {});
  }

  void _scrollForward() {
    if (!_scrollController.hasClients || !_needsScroll) return;
    final distance = _scrollController.position.maxScrollExtent - _scrollController.offset;
    final duration = Duration(milliseconds: (distance / widget.velocity * 1000).round());

    _animController.duration = duration;
    _animController.reset();

    final animation = Tween<double>(
      begin: _scrollController.offset,
      end: _scrollController.position.maxScrollExtent,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.linear));

    animation.addListener(() {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(animation.value);
      }
    });

    _animController.forward().then((_) {
      Future.delayed(widget.pauseDuration, _scrollBack);
    });
  }

  void _scrollBack() {
    if (!_scrollController.hasClients || !_needsScroll) return;
    final distance = _scrollController.offset;
    final duration = Duration(milliseconds: (distance / widget.velocity * 1000).round());

    _animController.duration = duration;
    _animController.reset();

    final animation = Tween<double>(
      begin: _scrollController.offset,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.linear));

    animation.addListener(() {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(animation.value);
      }
    });

    _animController.forward().then((_) {
      Future.delayed(widget.pauseDuration, _scrollForward);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        if (!maxWidth.isFinite) {
          return Text(
            widget.text,
            style: widget.style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          );
        }

        final style = widget.style ?? DefaultTextStyle.of(context).style;
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout();
        final fits = painter.width <= maxWidth;

        if (fits) {
          return SizedBox(
            width: maxWidth,
            child: Text(
              widget.text,
              style: widget.style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          );
        }

        return SizedBox(
          width: maxWidth,
          child: ClipRect(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Text(
                widget.text,
                style: widget.style,
                maxLines: 1,
              ),
            ),
          ),
        );
      },
    );
  }
}
