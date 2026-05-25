import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import 'add_class_screen.dart' show classColors; // Reuse colors

class EditClassScreen extends ConsumerStatefulWidget {
  final SchoolClass schoolClass;

  const EditClassScreen({
    super.key,
    required this.schoolClass,
  });

  @override
  ConsumerState<EditClassScreen> createState() => _EditClassScreenState();
}

class _EditClassScreenState extends ConsumerState<EditClassScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _subjectController;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  late String _selectedColorHex;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.schoolClass.name);
    _subjectController = TextEditingController(text: widget.schoolClass.subject);
    _selectedColorHex = widget.schoolClass.colorHex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    
    try {
      await ref.read(dashboardViewModelProvider).updateClass(
            widget.schoolClass.id,
            _nameController.text.trim(),
            _subjectController.text.trim(),
            _selectedColorHex,
          );
          
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update class: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Class'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Class Name',
                prefixIcon: Icon(Icons.class_outlined),
                hintText: 'e.g. Section A, Fall 2026',
              ),
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Class name is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                prefixIcon: Icon(Icons.subject_outlined),
                hintText: 'e.g. Mathematics',
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Subject is required' : null,
            ),
            const SizedBox(height: 24),
            Text(
              'Class Color',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: classColors.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final colorHex = classColors[index];
                  final isSelected = _selectedColorHex == colorHex;
                  final hex = colorHex.replaceAll('#', '').padLeft(8, 'F');
                  final color = Color(int.tryParse(hex, radix: 16) ?? 0xFF4285F4);
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColorHex = colorHex;
                      });
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: Theme.of(context).colorScheme.onSurface,
                                width: 3,
                              )
                            : null,
                        boxShadow: [
                          if (isSelected)
                            BoxShadow(
                              color: color.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
