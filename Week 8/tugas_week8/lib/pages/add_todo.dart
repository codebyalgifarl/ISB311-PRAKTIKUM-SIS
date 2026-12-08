import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const kPurple = Color(0xFF6F35A5);

/// Dekorasi kolom isian form To-Do (dipakai di Add & Update).
InputDecoration todoInputDecoration(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: kPurple),
    filled: true,
    fillColor: const Color(0xFFF6DBFA),
    contentPadding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: kPurple, width: 1.0),
      borderRadius: BorderRadius.circular(12.0),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: kPurple, width: 2.0),
      borderRadius: BorderRadius.circular(12.0),
    ),
  );
}

/// Mengubah DateTime menjadi teks format yyyy-MM-dd.
String formatTanggal(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

class AddTodo extends StatefulWidget {
  const AddTodo({super.key});

  @override
  State<AddTodo> createState() => _AddTodoState();
}

class _AddTodoState extends State<AddTodo> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _dateCreateController = TextEditingController();
  final _dueDateController = TextEditingController();

  final List<String> _priorities = ['High', 'Medium', 'Low'];
  String _priority = 'Medium';
  bool _isLoading = false;

  final CollectionReference _todo =
      FirebaseFirestore.instance.collection('todo');

  @override
  void initState() {
    super.initState();
    // Date Create otomatis terisi tanggal hari ini
    _dateCreateController.text = formatTanggal(DateTime.now());
  }

  @override
  void dispose() {
    _descController.dispose();
    _dateCreateController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => controller.text = formatTanggal(picked));
    }
  }

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      // CREATE: menambah dokumen baru ke koleksi 'todo'
      await _todo.add({
        'desc_task': _descController.text.trim(),
        'date_create': _dateCreateController.text,
        'due_date': _dueDateController.text,
        'priority': _priority,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('To-Do berhasil disimpan ke Firebase!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan To-Do: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Add To-Do'),
        backgroundColor: kPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _descController,
                maxLines: 2,
                minLines: 1,
                decoration: todoInputDecoration(
                    'Task Description', Icons.check_circle_outline),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task description wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _dateCreateController,
                readOnly: true,
                onTap: () => _pickDate(_dateCreateController),
                decoration:
                    todoInputDecoration('Date Create', Icons.calendar_month),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Date create wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _dueDateController,
                readOnly: true,
                onTap: () => _pickDate(_dueDateController),
                decoration: todoInputDecoration('Due Date', Icons.event),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Due date wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12.0),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: todoInputDecoration('Priority', Icons.flag),
                items: _priorities
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _priority = value);
                },
              ),
              const SizedBox(height: 28.0),
              _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: kPurple),
                    )
                  : ElevatedButton(
                      onPressed: _saveTodo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPurple,
                        foregroundColor: Colors.white,
                        elevation: 5.0,
                        padding: const EdgeInsets.symmetric(vertical: 14.0),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Save To-Do'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}