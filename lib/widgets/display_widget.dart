import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DisplayWidget extends StatelessWidget {
  final String display;
  final String expression;
  final bool isError;
  final String? badge;
  final Color? badgeColor;

  const DisplayWidget({
    super.key,
    required this.display,
    required this.expression,
    this.isError = false,
    this.badge,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: display));
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Copied to clipboard'),
            duration: const Duration(seconds: 1),
            backgroundColor: const Color(0xFFFF8C00),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Badge row (DEG/RAD + INV)
            if (badge != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (badgeColor ?? const Color(0xFFFF8C00))
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: (badgeColor ?? const Color(0xFFFF8C00))
                          .withOpacity(0.35),
                    ),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      color: badgeColor ?? const Color(0xFFFF8C00),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(height: 20),

            const Spacer(),

            // Expression (small, grey, top)
            if (expression.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  expression,
                  style: const TextStyle(
                    color: Color(0xFFAAAAAA),
                    fontSize: 22,
                    fontWeight: FontWeight.w300,
                  ),
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // Main display number (large)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                display,
                style: TextStyle(
                  color: isError
                      ? Colors.redAccent
                      : const Color(0xFF1A1A1A),
                  fontSize: 72,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}