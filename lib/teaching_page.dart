import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'question_page.dart';
import 'app_background.dart';

class TeachingPage extends StatefulWidget {
  final File image;

  const TeachingPage({super.key, required this.image});

  @override
  State<TeachingPage> createState() => _TeachingPageState();
}

class _TeachingPageState extends State<TeachingPage> {
  final FlutterTts tts = FlutterTts();
  final SpeechToText speech = SpeechToText();

  String extractedText = "";
  String diagramType = "";
  String conceptExplanation = "";
  String usage = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    process();
  }

  // 🔍 OCR + CLEANING
  Future<void> process() async {
    final input = InputImage.fromFile(widget.image);
    final recognizer = TextRecognizer();

    final result = await recognizer.processImage(input);

    // ✅ CLEAN TEXT
    extractedText = result.text
        .replaceAll('\n', ' ')
        .replaceAll('ingut', 'input')
        .replaceAll('sturt', 'start')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    recognizer.close();

    detectType();
    generateExplanation();

    setState(() => loading = false);

    speakFlow();
  }

  // 🧠 TYPE DETECTION
  void detectType() {
    String text = extractedText.toLowerCase();

    if (text.contains("start") && text.contains("decision")) {
      diagramType = "Flowchart";
    } else if (text.contains("cell")) {
      diagramType = "Biology Diagram";
    } else if (text.contains("cycle")) {
      diagramType = "Cycle Diagram";
    } else {
      diagramType = "General Diagram";
    }
  }

  // 🧠 EXPLANATION GENERATION
  void generateExplanation() {
    conceptExplanation =
        "This diagram explains the concept in a structured way. It shows step by step flow and relationship between elements. $extractedText";

    usage =
        "This type of diagram is commonly used in education, system design, and problem solving to clearly represent concepts.";
  }

  // 🎤 VOICE FLOW (STEP BY STEP)
  Future<void> speakFlow() async {
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.4);
    await tts.awaitSpeakCompletion(true);

    String path = widget.image.path;

    await tts.speak("Selected file path is $path");

    await Future.delayed(const Duration(seconds: 2));

    await tts.speak("This is a $diagramType");

    await Future.delayed(const Duration(seconds: 1));

    await tts.speak("Extracted text is");
    await tts.speak(extractedText);

    await Future.delayed(const Duration(seconds: 1));

    await tts.speak("Explanation");
    await tts.speak(conceptExplanation);

    await Future.delayed(const Duration(seconds: 1));

    await tts.speak("Where it is used");
    await tts.speak(usage);

    await tts.speak("Say explain again or say start quiz");

    listen();
  }

  // 🎤 VOICE COMMAND
  Future<void> listen() async {
    bool available = await speech.initialize();

    if (available) {
      speech.listen(onResult: (r) {
        String text = r.recognizedWords.toLowerCase();

        if (text.contains("again")) {
          speech.stop();
          speakFlow();
        }

        if (text.contains("start")) {
          speech.stop();
          goQuiz();
        }
      });
    }
  }

  void goQuiz() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuestionPage(
          explanation: conceptExplanation,
        ),
      ),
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
    String fileName = widget.image.path.split('/').last;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text("Teaching")),
      body: AppBackground(
        child: loading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    // 📷 IMAGE CARD
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.file(widget.image, height: 220),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text("File: $fileName",
                        style: const TextStyle(color: Colors.white)),

                    const SizedBox(height: 20),

                    // 🧾 TYPE
                    buildCard("Diagram Type", diagramType),

                    // 📝 TEXT
                    buildCard("Extracted Text", extractedText),

                    // 🧠 EXPLANATION
                    buildCard("Explanation", conceptExplanation),

                    // 🌍 USAGE
                    buildCard("Usage", usage),

                    const SizedBox(height: 20),

                    // 🎤 BUTTONS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: speakFlow,
                          child: const Text("Explain Again"),
                        ),
                        ElevatedButton(
                          onPressed: goQuiz,
                          child: const Text("Start Quiz"),
                        ),
                      ],
                    )
                  ],
                ),
              ),
      ),
    );
  }

  Widget buildCard(String title, String content) {
    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(content),
          ],
        ),
      ),
    );
  }
}