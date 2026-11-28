import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import '../services/ad_service.dart';

class ActionBar extends StatelessWidget {
  const ActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final s = settings.strings;
    final c = settings.colors;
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
                label: '${s.hint} (${settings.hintsCount})',
                color: const Color(0xFF43E97B),
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (settings.hintsCount <= 0) {
                    _showNoHintsDialog(context, settings, s, c);
                  } else {
                    provider.useHint();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showNoHintsDialog(
      BuildContext context, SettingsProvider settings, dynamic s, dynamic c) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              colors: c.dialogGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: const Color(0xFF43E97B).withValues(alpha: 0.4), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF43E97B).withValues(alpha: 0.2),
                blurRadius: 36,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF43E97B), Color(0xFF38F9D7)]),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF43E97B).withValues(alpha: 0.5),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: const Icon(Icons.lightbulb_outline_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 18),
              Text(
                s.noHintsTitle,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: c.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.noHintsMsg,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: c.secondaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () {
                  AdService.instance.showRewardedAd(
                    onRewarded: () {
                      settings.addHint(1);
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                    },
                    onFailedOrSkipped: () {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.adNotReady)),
                        );
                      }
                    },
                  );
                },
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_circle_fill_rounded,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        s.watchAdForHint,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => Navigator.pop(dialogContext),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: c.glassBg,
                    border: Border.all(color: c.glassBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    s.cancel,
                    style: GoogleFonts.poppins(
                      color: c.primaryText,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
