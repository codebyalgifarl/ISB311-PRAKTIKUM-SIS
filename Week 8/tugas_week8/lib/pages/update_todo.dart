import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:tugas_week8/pages/add_todo.dart'
    show kPurple, todoInputDecoration, formatTanggal;

class UpdateTodo extends StatefulWidget {
  const UpdateTodo({super.key});

  @override
  State<UpdateTodo> createState() => _UpdateTodoState();
}

class _UpdateTodoState extends State<UpdateTodo> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _dateCreateController = TextEditingController();
  final _dueDateController = TextEditingController();

  final List<String> _priorities = ['High', 'Medium', 'Low'];
  String _priority = 'Medium';
  String _documentId = '';
  bool _isLoading = false;
  bool _isInitialized = false;

  final CollectionReference _todo =
      FirebaseFirestore.instance.collection('todo');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) return;

    // Ambil data lama yang dikirim dari ItemCard lewat arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _documentId = args['documentId']?.toString() ?? '';
      _descController.text = _bersihkan(args['desc_task']);
      _dateCreateController.text = _bersihkan(args['date_create']);
      _dueDateController.text = _bersihkan(args['due_date']);

      final oldPriority = _bersihkan(args['priority']);
      if (oldPriority.isNotEmpty) {
        // Jika prioritas lama tidak ada di daftar (misal 'Urgent'), tambahkan
        if (!_priorities.contains(oldPriority)) _priorities.add(oldPriority);
        _priority = oldPriority;
      }
    }
    _isInitialized = true;
  }

  /// Nilai 'N/A' dari halaman list dianggap kosong.
  String _bersihkan(dynamic value) {
    final text = value?.toString() ?? '';
    return text == 'N/A' ? '' : text;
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

  Future<void> _updateTodo() async {
    if (!_formKey.currentState!.validate()) return;
    if (_documentId.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      // UPDATE: memperbarui dokumen berdasarkan documentId
      await _todo.doc(_documentId).update({
        'desc_task': _descController.text.trim(),
        'date_create': _dateCreateController.text,
        'due_date': _dueDateController.text,
        'priority': _priority,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('To-Do berhasil diperbarui di Firebase!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui To-Do: $e'),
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
        title: const Text('Update To-Do'),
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
                      onPressed: _updateTodo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPurple,
                        foregroundColor: Colors.white,
                        elevation: 5.0,
                        padding: const EdgeInsets.symmetric(vertical: 14.0),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Update To-Do'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}