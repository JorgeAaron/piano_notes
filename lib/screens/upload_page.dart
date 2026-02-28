import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/api_services.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  bool loading = false;
  String status = "Selecciona un archivo de audio";
  File? selectedFile;

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
        status = "Archivo seleccionado:\n${result.files.single.name}";
      });
    }
  }

  Future<void> uploadFile() async {
    if (selectedFile == null) return;

    setState(() {
      loading = true;
      status = "Procesando audio...";
    });

    try {
      final result = await ApiService.convertAudio(selectedFile!);

      if (result != null) {
        setState(() {
          status = "✅ MIDI guardado en:\n${result.path}";
        });
      } else {
        setState(() {
          status = "❌ Error al procesar archivo";
        });
      }
    } catch (e) {
      setState(() {
        status = "❌ Error de conexión:\n$e";
      });
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Audio → MIDI"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(status, textAlign: TextAlign.center),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: loading ? null : pickFile,
                child: const Text("Seleccionar audio"),
              ),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: loading ? null : uploadFile,
                child: loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Convertir a MIDI"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}