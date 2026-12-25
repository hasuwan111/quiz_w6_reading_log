import 'package:flutter/material.dart';
import '../models/book.dart';
import '../validators.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _pagesController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _pagesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final pages = int.parse(_pagesController.text.trim());
    Navigator.pop(context, Book(title, pages));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เพิ่มหนังสือ')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(limitsText()),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'ชื่อหนังสือ'),
              validator: validateTitle,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pagesController,
              decoration: const InputDecoration(labelText: 'จำนวนหน้า'),
              keyboardType: TextInputType.number,
              validator: validatePages,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _save,
              child: const Text('บันทึก'),
            ),
          ],
        ),
      ),
    );
  }
}
