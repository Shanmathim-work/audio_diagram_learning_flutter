import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter/services.dart';
import 'upload_page.dart';
import 'app_background.dart';

class ResultPage extends StatefulWidget {
  final int score;
  final int total;

  const ResultPage({
    super.key,
    required this.score,
    required this.total,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final FlutterTts tts = FlutterTts();
  final SpeechToText speech = SpeechToText();

  String feedback = "";

  @override
  void initState() {
    super.initState();
    startResultFlow();
  }

  // 🎤 VOICE FLOW
  Future<void> startResultFlow() async {
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.45);
    await tts.awaitSpeakCompletion(true);

    // ✅ FEEDBACK LOGIC
    if (widget.score >= 4) {
      feedback = "Good job, keep it up";
    } else {
      feedback = "Learn and concentrate more";
    }

    // 🎤 SPEAK RESULT
    await tts.speak(
        "You scored ${widget.score} out of ${widget.total}");

    await Future.delayed(const Duration(seconds: 1));

    await tts.speak(feedback);

    await Future.delayed(const Duration(seconds: 1));

    await tts.speak(
        "Say next to continue learning or say exit to close");

    startListening();
  }

  // 🎤 VOICE INPUT
  Future<void> startListening() async {
    bool available = await speech.initialize();

    if (available) {
      speech.listen(
        onResult: (result) {
          String text = result.recognizedWords.toLowerCase();

          if (text.contains("next") || text.contains("learn")) {
            speech.stop();
            goNext();
          }

          if (text.contains("exit") || text.contains("thank")) {
            speech.stop();
            SystemNavigator.pop();
          }
        },
      );
    }
  }

  void goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const UploadPage()),
    );
  }

  @override
  void dispose() {
    speech.stop();
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text("Result")),
      body: AppBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              // 🎯 SCORE
              Text(
                "Score: ${widget.score} / ${widget.total}",
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // 💬 FEEDBACK
              Text(
                feedback,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18),
              ),

              const SizedBox(height: 30),

              // 🔘 BUTTONS
              ElevatedButton(
                onPressed: goNext,
                child: const Text("Learn Next Diagram"),
              ),

              ElevatedButton(
                onPressed: () => SystemNavigator.pop(),
                child: const Text("Exit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}