import 'package:flutter/material.dart';

class NameDialog extends StatefulWidget {
  const NameDialog({super.key, this.initialName});

  final String? initialName; // null = first time

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, name); // sends the name back to whoever asked
  }

  @override
  Widget build(BuildContext context) {
    final isFirstTime = widget.initialName == null;

    return AlertDialog(
      title: Text(isFirstTime ? 'Welcome! What is your name?' : 'Change name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(hintText: 'Your name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(isFirstTime ? 'Skip' : 'Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
