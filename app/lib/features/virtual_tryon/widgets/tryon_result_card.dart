import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../virtual_tryon_result_model.dart';

// ─── 👗 TRY-ON SUMMARY CARD ──────────────────────────────────────────────────

class TryOnSummaryCard extends StatelessWidget {
  final TryOnSummary data;
  const TryOnSummaryCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return _Card(
      icon: '👗',
      title: 'Overall Look',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.overallLook,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF333333),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                data.doesItSuit ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: data.doesItSuit ? AppColors.success : AppColors.destructive,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  data.whyOrWhyNot,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF555555),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── 📐 FIT ASSESSMENT CARD ─────────────────────────────────────────────────

class FitAssessmentCard extends StatelessWidget {
  final FitAssessment data;
  const FitAssessmentCard({super.key, required this.data});

  Color _confidenceColor() {
    switch (data.confidenceLevel.toLowerCase()) {
      case 'high':
        return AppColors.success;
      case 'medium':
        return AppColors.orange;
      default:
        return AppColors.destructive;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Card(
      icon: '📐',
      title: 'Fit Assessment',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  data.recommendedSize,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recommended Size',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          data.fitType,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _confidenceColor().withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            data.confidenceLevel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _confidenceColor(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (data.fitNotes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              data.fitNotes,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF555555),
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── 📊 SCORES CARD (ANIMATED BARS) ─────────────────────────────────────────

class ScoresCard extends StatelessWidget {
  final TryOnScores data;
  const ScoresCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return _Card(
      icon: '📊',
      title: 'Style Scores',
      child: Column(
        children: [
          _ScoreBar(
            label: 'Color Match',
            score: data.colorMatch.score,
            reason: data.colorMatch.reason,
            color: const Color(0xFFE11D48),
          ),
          const SizedBox(height: 16),
          _ScoreBar(
            label: 'Body Type Match',
            score: data.bodyTypeMatch.score,
            reason: data.bodyTypeMatch.reason,
            color: const Color(0xFF7C3AED),
          ),
          const SizedBox(height: 16),
          _ScoreBar(
            label: 'Style Match',
            score: data.styleMatch.score,
            reason: data.styleMatch.reason,
            color: const Color(0xFF0891B2),
          ),
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final String label;
  final int score;
  final String reason;
  final Color color;

  const _ScoreBar({
    required this.label,
    required this.score,
    required this.reason,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            Text(
              '$score/10',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.muted,
            borderRadius: BorderRadius.circular(4),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    width: constraints.maxWidth * (score / 10),
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )
                  .animate()
                  .scaleX(begin: 0, end: 1, duration: 800.ms, curve: Curves.easeOutCubic, alignment: Alignment.centerLeft),
                ],
              );
            },
          ),
        ),
        if (reason.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            reason,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.mutedForeground,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}

// ─── 💡 STYLING TIPS CARD ───────────────────────────────────────────────────

class StylingTipsCard extends StatelessWidget {
  final List<StylingTip> tips;
  const StylingTipsCard({super.key, required this.tips});

  IconData _categoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'pairing':
        return Icons.style_outlined;
      case 'occasion':
        return Icons.event_outlined;
      case 'improvement':
        return Icons.auto_awesome_outlined;
      default:
        return Icons.lightbulb_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();
    return _Card(
      icon: '💡',
      title: 'Styling Tips',
      child: Column(
        children: tips.asMap().entries.map((entry) {
          final i = entry.key;
          final tip = entry.value;
          return Container(
            margin: EdgeInsets.only(top: i == 0 ? 0 : 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9F7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF0EDE8)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _categoryIcon(tip.type),
                    size: 18,
                    color: AppColors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip.type.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orange,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tip.tip,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF444444),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── ⚠️ WARNINGS CARD ─────────────────────────────────────────────────

class WarningsCard extends StatelessWidget {
  final List<String> items;
  const WarningsCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return _Card(
      icon: '⚠️',
      title: 'Honest Warnings',
      child: Column(
        children: items
            .map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  ',
                          style: TextStyle(
                              color: AppColors.destructive,
                              fontWeight: FontWeight.bold)),
                      Expanded(
                        child: Text(
                          item,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFF555555),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

// ─── SHARED CARD WRAPPER ────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final String icon;
  final String title;
  final Widget child;

  const _Card({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0F0F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
