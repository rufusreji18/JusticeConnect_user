import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/case_model.dart';
import '../../providers/case_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterCaseScreen extends StatefulWidget {
  const RegisterCaseScreen({super.key});

  @override
  State<RegisterCaseScreen> createState() => _RegisterCaseScreenState();
}

class _RegisterCaseScreenState extends State<RegisterCaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _oppositePartyController = TextEditingController();
  final _locationController = TextEditingController();

  String _category = 'Family';
  String _priority = 'Medium';

  final List<String> _categories = [
    'Family', 'Criminal', 'Corporate', 'Real Estate', 'Labor', 'Civil', 'Consumer', 'Other'
  ];

  final List<String> _priorities = ['Low', 'Medium', 'High'];

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final userId = Provider.of<AuthProvider>(context, listen: false).userProfile?.id ?? '';
      final newCase = CaseModel(
        id: '',
        caseId: 'CASE${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        userId: userId,
        caseTitle: _titleController.text,
        description: _descriptionController.text,
        category: _category,
        status: 'Pending',
        priority: _priority,
      );

      Provider.of<CaseProvider>(context, listen: false).createCase(newCase);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Your case has been registered successfully. You can track its status in the Cases tab.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Case'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Case Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Case Title',
              controller: _titleController,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            
            // Category Dropdown
            const Text('Category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _category,
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _category = val!),
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.defaultRadius)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            
            // Priority Dropdown
            const Text('Priority', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _priority,
              items: _priorities.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (val) => setState(() => _priority = val!),
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.defaultRadius)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Opposite Party (If known)',
              controller: _oppositePartyController,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Location / Court',
              controller: _locationController,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Description',
              controller: _descriptionController,
              maxLines: 4,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 32),
            
            CustomButton(
              text: 'Register Case',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
