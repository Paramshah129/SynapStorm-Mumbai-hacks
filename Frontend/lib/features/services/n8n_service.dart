import 'dart:convert';
import 'package:http/http.dart' as http;

class N8NService {
  static final Uri _webhookUrl =
      Uri.parse("https://synapstorm.app.n8n.cloud/webhook/post-ai-report");

  /// Sends already-generated backend report to n8n
  /// for urgency + harmony_score classification.
  static Future<Map<String, dynamic>> classifyReport({
    required String analysis,
    required int healthScore,
    required Map<String, dynamic> diseaseRisk,
  }) async {
    print("📤 Sending POST to n8n: $_webhookUrl");

    try {
      final response = await http.post(
        _webhookUrl,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "analysis": analysis,
          "health_score": healthScore,
          "disease_risk": diseaseRisk,
        }),
      );

      print("🟦 n8n STATUS: ${response.statusCode}");
      print("🟦 n8n BODY: ${response.body}");

      if (response.statusCode != 200) {
        return {
          "error": true,
          "status": response.statusCode,
          "message": "Server returned status ${response.statusCode}",
          "response": response.body,
        };
      }

      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print("❗ EXCEPTION calling n8n: $e");
      return {
        "error": true,
        "exception": e.toString(),
      };
    }
  }
}
