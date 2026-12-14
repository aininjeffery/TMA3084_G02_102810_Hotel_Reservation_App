import 'package:material_ui/material_ui.dart'
    show
        AppBar,
        BuildContext,
        CircularProgressIndicator,
        Column,
        CrossAxisAlignment,
        EdgeInsets,
        Expanded,
        FilledButton,
        InputDecoration,
        OutlineInputBorder,
        Padding,
        Scaffold,
        SingleChildScrollView,
        SizedBox,
        State,
        StatefulWidget,
        Text,
        TextEditingController,
        TextField,
        TextStyle,
        Theme,
        Widget,
        debugPrint;

import 'ai_service.dart';

enum AiStatus { empty, loading, success, error }

class AiScreen extends StatefulWidget {
  const AiScreen({super.key, required this.service});

  final AiService service;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _prompt = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _prompt.text.trim();
    if (question.isEmpty) {
      _fail('Type a question first.');
      return;
    }
    setState(() => _status = AiStatus.loading);
    try {
      final a = await widget.service.ask(question);
      if (!mounted) return;
      setState(() {
        _answer = a;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (e) {
      debugPrint('AiScreen error: $e');
      _fail('Something went wrong: $e');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _body() => switch (_status) {
    AiStatus.empty => const Text('Ask a question to begin.'),
    AiStatus.loading => const CircularProgressIndicator(),
    AiStatus.success => Text(_answer),
    AiStatus.error => Text(
      _error,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask the AI')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _prompt,
              decoration: const InputDecoration(
                labelText: 'Your question',
                hintText: 'What can I do in Kuching for a weekend?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _status == AiStatus.loading ? null : _ask,
              child: const Text('Ask'),
            ),
            const SizedBox(height: 24),
            Expanded(child: SingleChildScrollView(child: _body())),
          ],
        ),
      ),
    );
  }
}
