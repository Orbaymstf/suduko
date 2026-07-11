import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        final state = provider.gameState;
        if (state == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: List.generate(9, (i) {
              final n = i + 1;
              final count = state.numberCounts[n] ?? 0;
              final done = count >= 9;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: _NumBtn(
                    number: n,
                    isDone: done,
                    onTap: done ? null : () {
                      HapticFeedback.selectionClick();
                      provider.inputNumber(n);
                    },
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _NumBtn extends StatefulWidget {
  final int number;
  final bool isDone;
  final VoidCallback? onTap;

  const _NumBtn({
    required this.number,
    required this.isDone,
    required this.onTap,
  });

  @override
  State<_NumBtn> createState() => _NumBtnState();
}

class _NumBtnState extends State<_NumBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
      lowerBound: 0.82,
      upperBound: 1.0,
    )..value = 1.0;
    _scale = _ctrl;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final c = settings.colors;

    return AnimatedBuilder(
      animation: _scale,
      builder: (_, child) =>
          Transform.scale(scale: _scale.value, child: child),
      child: GestureDetector(
        onTapDown: widget.isDone ? null : (_) => _ctrl.reverse(),
        onTapUp: widget.isDone
            ? null
            : (_) {
                _ctrl.forward();
                widget.onTap?.call();
              },
        onTapCancel: () => _ctrl.forward(),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: widget.isDone ? 0.25 : 1.0,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: widget.isDone
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: c.numBtnGradient,
                    ),
              color: widget.isDone ? c.glassBg : null,
              border: Border.all(
                color: widget.isDone ? c.glassBorder : c.numBtnBorder,
                width: 1,
              ),
              boxShadow: widget.isDone
                  ? null
                  : [
                      BoxShadow(
                        color: c.numBtnGlow,
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Center(
              child: Text(
                '${widget.number}',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: widget.isDone ? c.hintText : c.numBtnText,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
