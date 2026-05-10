import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'result_page.dart';

class QuestionPage extends StatefulWidget {
  final String explanation;

  const QuestionPage({super.key, required this.explanation});

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  final FlutterTts tts = FlutterTts();
  final SpeechToText speech = SpeechToText();

  List<Map<String, dynamic>> questions = [];
  int currentQuestion = 0;
  int score = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    initTTS();
    generateOfflineQuestions();
  }

  Future<void> initTTS() async {
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.45);
    await tts.awaitSpeakCompletion(true);
  }

  // 🔥 OFFLINE QUESTION GENERATION
  void generateOfflineQuestions() {
    String text = widget.explanation.toLowerCase();

    questions = [
      {
        "question": "What is the main concept of the diagram?",
        "options": ["Process", "Structure", "System", "All of the above"],
        "answer": "All of the above",
        "explanation":
            "The diagram represents multiple aspects like process, structure and system."
      },
      {
        "question": "What does the diagram mainly show?",
        "options": ["Flow", "Components", "Random data", "Nothing"],
        "answer": text.contains("flow") ? "Flow" : "Components",
        "explanation":
            "The diagram explains how different parts are connected."
      },
      {
        "question": "Why is this diagram useful?",
        "options": [
          "Easy understanding",
          "Confusing",
          "Not useful",
          "Time waste"
        ],
        "answer": "Easy understanding",
        "explanation":
            "Diagrams help visualize concepts clearly and quickly."
      },
      {
        "question": "What is the benefit of using diagrams?",
        "options": [
          "Visual learning",
          "Hard learning",
          "No learning",
          "Text only"
        ],
        "answer": "Visual learning",
        "explanation":
            "Visual representation improves memory and understanding."
      },
      {
        "question": "How are elements arranged in diagram?",
        "options": ["Random", "Structured", "Hidden", "Unclear"],
        "answer": "Structured",
        "explanation":
            "Most diagrams follow a structured format for clarity."
      }
    ];

    setState(() => isLoading = false);

    askQuestion();
  }

  // 🔊 ASK QUESTION
  Future<void> askQuestion() async {
    if (currentQuestion >= questions.length) {
      goToResult();
      return;
    }

    var q = questions[currentQuestion];

    await tts.stop();

    await tts.speak("Question ${currentQuestion + 1}");
    await tts.speak(q["question"]);

    for (int i = 0; i < q["options"].length; i++) {
      await tts.speak("Option ${i + 1} ${q["options"][i]}");
    }

    await tts.speak("Say option number or tap");

    startListening();

    setState(() {});
  }

  // 🎤 VOICE INPUT
  Future<void> startListening() async {
    bool available = await speech.initialize();

    if (available) {
      speech.listen(
        listenMode: ListenMode.confirmation,
        onResult: (result) {
          String words = result.recognizedWords.toLowerCase();

          if (words.contains("1") || words.contains("one")) checkAnswer(0);
          else if (words.contains("2") || words.contains("two")) checkAnswer(1);
          else if (words.contains("3") || words.contains("three")) checkAnswer(2);
          else if (words.contains("4") || words.contains("four")) checkAnswer(3);
        },
      );
    }
  }

  // ✅ CHECK ANSWER
  Future<void> checkAnswer(int index) async {
    speech.stop();

    var q = questions[currentQuestion];
    String selected = q["options"][index];

    if (selected == q["answer"]) {
      score++;
      await tts.speak("Correct answer");
    } else {
      await tts.speak("Wrong answer");
      await tts.speak("Correct answer is ${q["answer"]}");
    }

    await tts.speak(q["explanation"]);

    await Future.delayed(const Duration(seconds: 2));

    currentQuestion++;
    askQuestion();
  }

  void goToResult() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ResultPage(score: score, total: questions.length),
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
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    var q = questions[currentQuestion];

    return Scaffold(
      appBar: AppBar(title: const Text("Questions")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "Q${currentQuestion + 1}. ${q["question"]}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            ...List.generate(q["options"].length, (i) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: ElevatedButton(
                  onPressed: () => checkAnswer(i),
                  child: Text("Option ${i + 1}: ${q["options"][i]}"),
                ),
              );
            }),

            const SizedBox(height: 20),
            Text("Score: $score"),
          ],
        ),
      ),
    );
  }
}