import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/document_controller.dart';

class TextInputPanel extends StatefulWidget {
  const TextInputPanel({super.key});

  @override
  State<TextInputPanel> createState() => _TextInputPanelState();
}

class _TextInputPanelState extends State<TextInputPanel> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Adiciona um listener para atualizar o contador de caracteres em tempo real
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _processText() async {
    final String text = _controller.text;
    if (text.isEmpty) return;

    // Integração com o controlador para processar o texto
    final docController = context.read<DocumentController>();
    docController.loadText(text);
    
    debugPrint("Texto enviado para processamento: ${text.length} caracteres");
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          maxLines: 5, // Melhor UX para colar grandes volumes de texto
          decoration: const InputDecoration(
            hintText: "Cole seu texto aqui",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _processText,
          child: Text("Transformar texto (${_controller.text.length} caracteres)"),
        ),
      ],
    );
  }
}