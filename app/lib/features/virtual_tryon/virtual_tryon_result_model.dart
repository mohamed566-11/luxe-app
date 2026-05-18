import 'dart:typed_data';

/// Typed result model for the TWO-PHASE AI Virtual Try-On analysis.
class VirtualTryOnResult {
  final Uint8List? generatedImageBytes;
  final TryOnSummary tryOnSummary;
  final FitAssessment fitAssessment;
  final TryOnScores scores;
  final Verdict verdict;
  final List<StylingTip> stylingTips;
  final List<String> warnings;
  final ImageContext? imageContext;
  final ProductCompatibility? productCompatibility;

  const VirtualTryOnResult({
    this.generatedImageBytes,
    required this.tryOnSummary,
    required this.fitAssessment,
    required this.scores,
    required this.verdict,
    required this.stylingTips,
    required this.warnings,
    this.imageContext,
    this.productCompatibility,
  });

  factory VirtualTryOnResult.fromJson(Map<String, dynamic> json, [Uint8List? imageBytes]) {
    return VirtualTryOnResult(
      generatedImageBytes: imageBytes,
      tryOnSummary: TryOnSummary.fromJson(json['tryOnSummary'] as Map<String, dynamic>? ?? {}),
      fitAssessment: FitAssessment.fromJson(json['fitAssessment'] as Map<String, dynamic>? ?? {}),
      scores: TryOnScores.fromJson(json['scores'] as Map<String, dynamic>? ?? {}),
      verdict: Verdict.fromJson(json['verdict'] as Map<String, dynamic>? ?? {}),
      stylingTips: (json['stylingTips'] as List<dynamic>? ?? [])
          .map((e) => StylingTip.fromJson(e as Map<String, dynamic>))
          .toList(),
      warnings: (json['warnings'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      imageContext: json['imageContext'] != null 
          ? ImageContext.fromJson(json['imageContext'] as Map<String, dynamic>) 
          : null,
      productCompatibility: json['productCompatibility'] != null 
          ? ProductCompatibility.fromJson(json['productCompatibility'] as Map<String, dynamic>) 
          : null,
    );
  }
}

class TryOnSummary {
  final String overallLook;
  final bool doesItSuit;
  final String whyOrWhyNot;

  const TryOnSummary({
    required this.overallLook,
    required this.doesItSuit,
    required this.whyOrWhyNot,
  });

  factory TryOnSummary.fromJson(Map<String, dynamic> json) {
    return TryOnSummary(
      overallLook: json['overallLook'] as String? ?? '',
      doesItSuit: json['doesItSuit'] as bool? ?? false,
      whyOrWhyNot: json['whyOrWhyNot'] as String? ?? '',
    );
  }
}

class FitAssessment {
  final String recommendedSize;
  final String fitType;
  final String confidenceLevel;
  final String fitNotes;

  const FitAssessment({
    required this.recommendedSize,
    required this.fitType,
    required this.confidenceLevel,
    required this.fitNotes,
  });

  factory FitAssessment.fromJson(Map<String, dynamic> json) {
    return FitAssessment(
      recommendedSize: json['recommendedSize'] as String? ?? '',
      fitType: json['fitType'] as String? ?? '',
      confidenceLevel: json['confidenceLevel'] as String? ?? '',
      fitNotes: json['fitNotes'] as String? ?? '',
    );
  }
}

class TryOnScores {
  final ScoreItem colorMatch;
  final ScoreItem bodyTypeMatch;
  final ScoreItem styleMatch;
  final int overallScore;

  const TryOnScores({
    required this.colorMatch,
    required this.bodyTypeMatch,
    required this.styleMatch,
    required this.overallScore,
  });

  factory TryOnScores.fromJson(Map<String, dynamic> json) {
    return TryOnScores(
      colorMatch: ScoreItem.fromJson(json['colorMatch'] as Map<String, dynamic>? ?? {}),
      bodyTypeMatch: ScoreItem.fromJson(json['bodyTypeMatch'] as Map<String, dynamic>? ?? {}),
      styleMatch: ScoreItem.fromJson(json['styleMatch'] as Map<String, dynamic>? ?? {}),
      overallScore: (json['overallScore'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScoreItem {
  final int score;
  final String reason;

  const ScoreItem({required this.score, required this.reason});

  factory ScoreItem.fromJson(Map<String, dynamic> json) {
    return ScoreItem(
      score: (json['score'] as num?)?.toInt() ?? 0,
      reason: json['reason'] as String? ?? '',
    );
  }
}

class Verdict {
  final String label;
  final String emoji;
  final String honestSummary;

  const Verdict({
    required this.label,
    required this.emoji,
    required this.honestSummary,
  });

  factory Verdict.fromJson(Map<String, dynamic> json) {
    return Verdict(
      label: json['label'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '',
      honestSummary: json['honestSummary'] as String? ?? '',
    );
  }
}

class StylingTip {
  final String tip;
  final String type;

  const StylingTip({required this.tip, required this.type});

  factory StylingTip.fromJson(Map<String, dynamic> json) {
    return StylingTip(
      tip: json['tip'] as String? ?? '',
      type: json['type'] as String? ?? '',
    );
  }
}

class ImageContext {
  final bool receivedUserImage;
  final bool receivedProductImage;

  const ImageContext({
    required this.receivedUserImage,
    required this.receivedProductImage,
  });

  factory ImageContext.fromJson(Map<String, dynamic> json) {
    return ImageContext(
      receivedUserImage: json['receivedUserImage'] as bool? ?? false,
      receivedProductImage: json['receivedProductImage'] as bool? ?? false,
    );
  }
}

class ProductCompatibility {
  final String targetGender;
  final String targetAgeGroup;
  final bool isCompatible;
  final String compatibilityReason;

  const ProductCompatibility({
    required this.targetGender,
    required this.targetAgeGroup,
    required this.isCompatible,
    required this.compatibilityReason,
  });

  factory ProductCompatibility.fromJson(Map<String, dynamic> json) {
    return ProductCompatibility(
      targetGender: json['targetGender'] as String? ?? 'Unknown',
      targetAgeGroup: json['targetAgeGroup'] as String? ?? 'Unknown',
      isCompatible: json['isCompatible'] as bool? ?? false,
      compatibilityReason: json['compatibilityReason'] as String? ?? '',
    );
  }
}
