import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:image_picker/image_picker.dart';
import 'teaching_page.dart';
import 'app_background.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  final FlutterTts tts = FlutterTts();
  final SpeechToText speech = SpeechToText();

  @override
  void initState() {
    super.initState();
    speak();
  }

  Future<void> speak() async {
    await tts.setLanguage("en-US");
    await tts.speak("Say upload to select diagram");
    listen();
  }

  Future<void> listen() async {
    bool available = await speech.initialize();
    if (available) {
      speech.listen(onResult: (result) {
        if (result.recognizedWords.toLowerCase().contains("upload")) {
          speech.stop();
          pickImage();
        }
      });
    }
  }

  Future<void> pickImage() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TeachingPage(image: File(picked.path)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text("Upload")),
      body: AppBackground(
        child: Center(
          child: ElevatedButton(
            onPressed: pickImage,
            child: const Text("Upload Diagram"),
          ),
        ),
      ),
    );
  }
}