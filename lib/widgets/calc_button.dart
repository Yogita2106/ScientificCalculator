import 'package:flutter/material.dart';

enum BtnType { number, operator, function, equals, scientific, special, active }

class CalcButton extends StatefulWidget {
  final String label;
  final BtnType type;
  final VoidCallback onTap;
  final bool compact;

  const CalcButton({
    super.key,
    required this.label,
    required this.type,
    required this.onTap,
    this.compact = false,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
    );
    _scale = Tween(begin: 1.0, end: 0.90).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _bgColor {
    switch (widget.type) {
      case BtnType.equals:
        return const Color(0xFFFF8C00); // orange
      case BtnType.operator:
        return const Color(0xFFE8E8E8);
      case BtnType.function:
        return const Color(0xFFDEDEDE);
      case BtnType.scientific:
        return const Color(0xFFE8E8E8);
      case BtnType.special:
        return const Color(0xFFDEDEDE);
      case BtnType.active:
        return const Color(0xFFFF8C00);
      case BtnType.number:
      default:
        return const Color(0xFFF2F2F2);
    }
  }

  Color get _pressedColor {
    switch (widget.type) {
      case BtnType.equals:
      case BtnType.active:
        return const Color(0xFFE07800);
      case BtnType.operator:
        return const Color(0xFFD0D0D0);
      case BtnType.function:
      case BtnType.special:
        return const Color(0xFFC8C8C8);
      case BtnType.scientific:
        return const Color(0xFFD0D0D0);
      case BtnType.number:
      default:
        return const Color(0xFFE2E2E2);
    }
  }

  Color get _textColor {
    switch (widget.type) {
      case BtnType.equals:
      case BtnType.active:
        return Colors.white;
      case BtnType.operator:
        return const Color(0xFF1A1A1A);
      case BtnType.function:
        return const Color(0xFF1A1A1A);
      case BtnType.scientific:
        return const Color(0xFF333333);
      case BtnType.special:
        return const Color(0xFF333333);
      case BtnType.number:
      default:
        return const Color(0xFF1A1A1A);
    }
  }

  double get _fontSize {
    if (widget.type == BtnType.scientific || widget.type == BtnType.special) {
      return widget.compact ? 12 : 15;
    }
    if (widget.type == BtnType.function) return widget.compact ? 14 : 20;
    if (widget.type == BtnType.operator) return widget.compact ? 20 : 26;
    return widget.compact ? 18 : 28;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _ctrl.forward();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        _ctrl.reverse();
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () {
        _ctrl.reverse();
        setState(() => _pressed = false);
      },
      child: ScaleTransition(
        scale: _scale,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: _pressed ? _pressedColor : _bgColor,
              shape: BoxShape.circle,
              boxShadow: widget.type == BtnType.equals
                  ? [
                BoxShadow(
                  color: const Color(0xFFFF8C00).withOpacity(0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                )
              ]
                  : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Center(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: _textColor,
                  fontSize: _fontSize,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}