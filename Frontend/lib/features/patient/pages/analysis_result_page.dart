import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class AnalysisResultPage extends StatelessWidget {
  final Map<String, dynamic> data;

  const AnalysisResultPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String urgency = (data["urgency"] ?? "LOW").toString().toUpperCase();
    final String message = (data["analysis"] ?? "").toString();

    final Map<String, dynamic> diseaseRisk =
        data["disease_risk"] is Map<String, dynamic>
            ? Map<String, dynamic>.from(data["disease_risk"])
            : {};

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Health Report"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // URGENCY
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: urgency == "CRITICAL"
                    ? Colors.red.shade100
                    : urgency == "MEDIUM"
                        ? Colors.orange.shade100
                        : Colors.green.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Urgency Level:"),
                  Text(
                    urgency,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: urgency == "CRITICAL"
                          ? Colors.red.shade800
                          : urgency == "MEDIUM"
                              ? Colors.orange.shade800
                              : Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // DISEASE RISK
            const Text(
              "Disease Risk Probability:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            if (diseaseRisk.isEmpty)
              const Text("No disease-specific risk percentages available."),
            ...diseaseRisk.entries.map(
              (e) => Row(
                children: [
                  Expanded(child: Text(e.key)),
                  Text(
                    "${e.value == null ? '-' : e.value}%",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // AI MESSAGE
            const Text(
              "AI Interpretation:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(height: 1.35, fontSize: 15),
            ),

            // Optional APPOINTMENT section UI
            if (data["appointment_message"] != null)
              Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Appointment Scheduled",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (data["appointment_time"] != null)
                      Text("🕒 Time: ${data["appointment_time"]}",
                          style: const TextStyle(fontSize: 16)),
                    if (data["assigned_doctor"] != null)
                      Text("👨‍⚕️ Doctor: ${data["assigned_doctor"]}",
                          style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      data["appointment_message"],
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

            // SHARE BUTTON
            ElevatedButton.icon(
              onPressed: message.isEmpty ? null : () => Share.share(message),
              icon: const Icon(Icons.share),
              label: const Text("Share Report"),
            ),
          ],
        ),
      ),
    );
  }
}
