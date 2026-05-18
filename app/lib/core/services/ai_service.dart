import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  static const _apiKey = 'AIzaSyAYj_U5zNEr_Bk9bGxVRPkeHfQoVC6ivvs';
  static const _model = 'gemini-2.0-flash';

  GenerativeModel _buildModel() {
    return GenerativeModel(model: _model, apiKey: _apiKey);
  }

  // ── 1. Style Advice ─────────────────────────────────────────────────────────
  Future<String> getStyleAdvice(String userPreferences, String query) async {
    try {
      final model = _buildModel();
      final prompt = '''
You are a professional luxury fashion stylist for the brand LUXE.
User preferences: $userPreferences
User question: $query

Give a concise, stylish recommendation in 2-3 sentences. Focus on specific items and combinations. Be elegant and confident in tone.
''';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text ??
          'I recommend a timeless classic look that suits your style perfectly.';
    } catch (e) {
      debugPrint('Gemini getStyleAdvice error: $e');
      return 'For a polished look, try pairing a well-fitted blazer with slim-fit trousers and clean white sneakers — effortless and chic.';
    }
  }

  // ── 2. Virtual Try-On ────────────────────────────────────────────────────────
  Future<String> tryOnVirtual(String imageUrl, String productId) async {
    await Future.delayed(const Duration(seconds: 3));
    return 'https://via.placeholder.com/400x600.png?text=Virtual+Try-On+Result';
  }

  // ── 3. AI Recommendations ───────────────────────────────────────────────────
  Future<List<String>> getRecommendations(String userId) async {
    try {
      final model = _buildModel();
      final prompt = '''
You are a fashion recommendation AI for LUXE luxury brand.
Return a JSON array of exactly 3 product IDs from this list that would be popular recommendations.
Available product IDs: prod_0, prod_1, prod_2, prod_3, prod_4, prod_5, prod_6, prod_7, prod_8, prod_9

Respond ONLY with a JSON array, e.g.: ["prod_0", "prod_3", "prod_7"]
''';
      final response = await model.generateContent([Content.text(prompt)]);
      final raw = response.text ?? '';
      final jsonStr = _extractJson(raw);
      final list = jsonDecode(jsonStr) as List;
      return list.cast<String>();
    } catch (e) {
      debugPrint('Gemini getRecommendations error: $e');
      return ['prod_0', 'prod_1', 'prod_3'];
    }
  }

  // ── 4. Smart Search ─────────────────────────────────────────────────────────
  Future<List<String>> smartSearch(String query) async {
    try {
      final model = _buildModel();
      final prompt = '''
You are a smart fashion search AI for LUXE luxury brand.
Query: "$query"

From the available product IDs: prod_0, prod_1, prod_2, prod_3, prod_4, prod_5, prod_6, prod_7, prod_8, prod_9
Return the 3 most relevant product IDs as a JSON array.
Respond ONLY with a JSON array, e.g.: ["prod_0", "prod_4", "prod_5"]
''';
      final response = await model.generateContent([Content.text(prompt)]);
      final raw = response.text ?? '';
      final jsonStr = _extractJson(raw);
      final list = jsonDecode(jsonStr) as List;
      return list.cast<String>();
    } catch (e) {
      debugPrint('Gemini smartSearch error: $e');
      return ['prod_0', 'prod_4', 'prod_5'];
    }
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  /// Extracts JSON from a possibly markdown-wrapped response
  String _extractJson(String raw) {
    final codeBlockRegex = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final codeMatch = codeBlockRegex.firstMatch(raw);
    if (codeMatch != null) return codeMatch.group(1)!.trim();

    final objMatch = RegExp(r'\{[\s\S]*\}').firstMatch(raw);
    if (objMatch != null) return objMatch.group(0)!;

    final arrMatch = RegExp(r'\[[\s\S]*\]').firstMatch(raw);
    if (arrMatch != null) return arrMatch.group(0)!;

    return raw.trim();
  }
}
