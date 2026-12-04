import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AiService {
  static const String _configuredUrl = String.fromEnvironment('AI_BASE_URL');

  // Adresse du backend IA
  String get baseUrl {
    if (_configuredUrl.isNotEmpty) {
      return _configuredUrl;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://127.0.0.1:8000';
  }

  // Verifier la disponibilite du serveur
  Future<bool> checkHealth() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return false;
      }

      final data = jsonDecode(response.body);

      return data['model_loaded'] == true;
    } catch (_) {
      return false;
    }
  }

  // Envoyer une image au modele IA
  Future<AiClassificationResult> classifyImage({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    if (imageBytes.isEmpty) {
      throw Exception('Veuillez selectionner une image.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/classify'),
    );

    final lowerName = fileName.toLowerCase();

    final subtype = lowerName.endsWith('.png')
        ? 'png'
        : lowerName.endsWith('.webp')
        ? 'webp'
        : 'jpeg';

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: fileName,
        contentType: http.MediaType('image', subtype),
      ),
    );

    final response = await request.send().timeout(const Duration(seconds: 90));

    final body = await response.stream.bytesToString().timeout(
      const Duration(seconds: 90),
    );

    final data = jsonDecode(body);

    if (response.statusCode != 200) {
      throw Exception(data['detail'] ?? 'Erreur du serveur IA.');
    }

    if (data['success'] != true) {
      throw Exception('Classification impossible.');
    }

    return AiClassificationResult.fromJson(Map<String, dynamic>.from(data));
  }
}

// Resultat de la classification IA
class AiClassificationResult {
  final String category;
  final double confidence;
  final Map<String, double> scores;
  final String model;

  const AiClassificationResult({
    required this.category,
    required this.confidence,
    required this.scores,
    required this.model,
  });

  factory AiClassificationResult.fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'] as Map<String, dynamic>? ?? {};

    return AiClassificationResult(
      category: json['category'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      scores: rawScores.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
      model: json['model'] as String,
    );
  }
}
