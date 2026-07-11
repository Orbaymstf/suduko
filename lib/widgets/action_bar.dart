import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';

class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final s = settings.strings;
    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        final state = provider.gameState;
        if (state == null) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _ActionBtn(
                icon: Icons.undo_rounded,
                label: s.undo,
                color: const Color(0xFF92EFFD),
                onTap: () {
                  HapticFeedback.lightImpact();
                  provider.undo();
                },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                icon: Icons.backspace_outlined,
                label: s.erase,
                color: const Color(0xFFFF6584),
                onTap: () {
                  HapticFeedback.lightImpact();
                  provider.eraseCell();
                },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                icon: state.isNoteMode
                    ? Icons.edit_note_rounded
                    : Icons.edit_off_outlined,
                label: s.note,
                color: const Color(0xFFFFD700),
                isActive: state.isNoteMode,
                onTap: () {
                  HapticFeedback.selectionClick();
                  provider.toggleNoteMode();
                },
              ),
              const SizedBox(width: 10),
              _ActionBtn(
                icon: Icons.lightbulb_outline_rounded,
                label: s.hint,
                color: const Color(0xFF43E97B),
                onTap: () {
                  HapticFeedback.lightImpact();
                  provider.useHint();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionBtn extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isActive;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isActive = false,
  });

  @override
  State<_ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<_ActionBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.88,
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

    return Expanded(
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
        child: GestureDetector(
          onTapDown: (_) => _ctrl.reverse(),
          onTapUp: (_) {
            _ctrl.forward();
            widget.onTap();
          },
          onTapCancel: () => _ctrl.forward(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: widget.isActive
                  ? widget.color.withValues(alpha: 0.18)
                  : c.actionBg,
              border: Border.all(
                color: widget.isActive
                    ? widget.color.withValues(alpha: 0.6)
                    : c.actionBorder,
                width: 1.2,
              ),
              boxShadow: widget.isActive
                  ? [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.28),
                        blurRadius: 12,
                        spreadRadius: 0,
                      )
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: widget.isActive ? widget.color : c.secondaryText,
                  size: 24,
                ),
                const SizedBox(height: 3),
                Text(
                  widget.label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: widget.isActive ? widget.color : c.hintText,
                    fontWeight: widget.isActive
                        ? FontWeight.w600
                        : FontWeight.w400,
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
