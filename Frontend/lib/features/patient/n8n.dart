// lib/features/patient/n8n.dart
import 'package:flutter/material.dart';
import 'package:chronocancer_ai/features/services/n8n_service.dart';

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  String result = "Press the button to test";
  final TextEditingController _controller = TextEditingController(
    text:
        "Sample backend analysis text. HEALTH_SCORE = 35. Kidney stress possible. Lung Cancer Risk: 10%.",
  );

  Future<void> testWorkflow() async {
    try {
      final data = await N8NService.classifyReport(
        analysis: _controller.text,
        healthScore: 35,
        diseaseRisk: const {
          "lung_cancer": 10,
          "brain_cancer": 5,
          "anemia": 20,
          "colon_cancer": 15,
          "heart_disease": 30,
        },
      );

      setState(() {
        result = "✔ SUCCESS:\n${data.toString()}";
      });
    } catch (e) {
      setState(() {
        result = "❗ Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Test n8n Workflow"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Analysis text to send to n8n",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: testWorkflow,
              child: const Text("Run n8n Workflow"),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  result,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
