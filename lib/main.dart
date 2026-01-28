import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PianoApp());
}

class PianoApp extends StatelessWidget {
  const PianoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: ConverterScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final controller = TextEditingController();
  String level = "beginner";
  String status = "";

  Future<void> convert() async {
    setState(() => status = "Procesando...");

    final response = await http.post(
      Uri.parse("http://127.0.0.1:8000/convert"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "youtube_url": controller.text,
        "level": level,
      }),
    );

    if (response.statusCode == 200) {
      setState(() => status = "¡MIDI generado!");
    } else {
      setState(() => status = "Error al convertir");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("YouTube → Piano MIDI")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Link de YouTube",
              ),
            ),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: level,
              items: const [
                DropdownMenuItem(value: "beginner", child: Text("Beginner")),
                DropdownMenuItem(value: "intermediate", child: Text("Intermediate")),
              ],
              onChanged: (v) => setState(() => level = v!),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: convert,
              child: const Text("Convertir"),
            ),
            const SizedBox(height: 20),
            Text(status),
          ],
        ),
      ),
    );
  }
}