import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../widgets/grid_background.dart';
import 'onboarding_state.dart';

class StepName extends ConsumerStatefulWidget {
  final VoidCallback onNext;

  const StepName({super.key, required this.onNext});

  @override
  ConsumerState<StepName> createState() => _StepNameState();
}

class _StepNameState extends ConsumerState<StepName> {
  late final TextEditingController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(onboardingNameProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(onboardingNameProvider).trim();
    final canProceed = name.length >= 2;
    final welcomeName = name.isEmpty ? '' : '$name.';
    final topHeight = MediaQuery.of(context).size.height * 0.35;

    return SingleChildScrollView(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: topHeight,
            child: GridBackground(
              lineColor: Colors.white.withAlpha(10),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: AppColors.navy),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'STEADY',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              letterSpacing: 2,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'You already know what\nyou need to do.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 32,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: Text(
                          name.isEmpty
                              ? "Let's make it easier."
                              : "Let's make it\neasier, $welcomeName",
                          key: ValueKey(welcomeName),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 30,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'steady helps you show up — for yourself, every day.',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          color: Colors.white.withAlpha(153),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "WHAT SHOULD WE CALL YOU?",
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    letterSpacing: 1,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.done,
                  style: GoogleFonts.dmSans(
                    fontSize: 24,
                    color: AppColors.forest,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: AppColors.accent,
                  decoration: InputDecoration(
                    hintText: 'Your name...',
                    hintStyle: GoogleFonts.dmSans(color: AppColors.textMuted),
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(onboardingNameProvider.notifier).state = value;
                  },
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _MetricPill(text: 'Day 1'),
                    _MetricPill(text: '0 streak'),
                    _MetricPill(text: '0 habits done'),
                  ],
                ),
                const SizedBox(height: 18),
                GestureDetector(
                  onTapDown: canProceed
                      ? (_) => setState(() => _isPressed = true)
                      : null,
                  onTapUp: canProceed
                      ? (_) => setState(() => _isPressed = false)
                      : null,
                  onTapCancel: canProceed
                      ? () => setState(() => _isPressed = false)
                      : null,
                  child: AnimatedScale(
                    scale: _isPressed ? 0.98 : 1,
                    duration: const Duration(milliseconds: 120),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: canProceed ? widget.onNext : null,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.navy,
                          disabledBackgroundColor: AppColors.navy.withAlpha(76),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Continue →',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  final String text;

  const _MetricPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navyLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          color: AppColors.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
