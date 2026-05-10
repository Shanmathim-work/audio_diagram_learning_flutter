import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'upload_page.dart';
import 'app_background.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final FlutterTts tts = FlutterTts();
  final SpeechToText speech = SpeechToText();

  @override
  void initState() {
    super.initState();
    startVoice();
  }

  Future<void> startVoice() async {
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.45);
    await tts.awaitSpeakCompletion(true);

    await tts.speak("Welcome to AI Learning Assistant");
    await tts.speak("Say start to begin");

    listen();
  }

  Future<void> listen() async {
    bool available = await speech.initialize();

    if (available) {
      speech.listen(onResult: (result) {
        String text = result.recognizedWords.toLowerCase();
        if (text.contains("start")) {
          speech.stop();
          goNext();
        }
      });
    }
  }

  void goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const UploadPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Center(
          child: ElevatedButton(
            onPressed: goNext,
            child: const Text("Start Learning"),
          ),
        ),
      ),
    );
  }
}