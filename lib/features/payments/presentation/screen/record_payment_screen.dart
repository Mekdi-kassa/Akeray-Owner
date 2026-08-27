import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/payment_provider.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'package:akeray_owners/core/utils/date_formatter.dart';
import 'package:akeray_owners/core/widgets/app_button.dart';
import 'package:akeray_owners/core/widgets/app_text_field.dart';

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key});

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _fsNumberController = TextEditingController();
  String _paymentMethod = 'Bank Transfer';
  DateTime _paymentDate = DateTime.now();

  final List<String> _methods = ['Bank Transfer', 'Telebirr', 'CBE Birr', 'Cash', 'Cheque'];

  @override
  void dispose() {
    _amountController.dispose();
    _fsNumberController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<PaymentProvider>(context, listen: false);

    final payload = {
      'ownerId': auth.activeOwnerId,
      'amount': double.tryParse(_amountController.text.trim()) ?? 0,
      'paymentDate': DateFormatter.toIso(_paymentDate),
      'paymentMethod': _paymentMethod,
      'paymentStatus': 'Success',
      'fsNumber': _fsNumberController.text.trim(),
    };

    final success = await provider.recordPayment(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded successfully!')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Record Payment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                controller: _amountController,
                label: 'Payment Amount (ETB)',
                hintText: 'e.g. 25000',
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Please enter amount' : null,
              ),
              const SizedBox(height: 16),
              Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(filled: true),
                items: _methods.map((m) {
                  return DropdownMenuItem(value: m, child: Text(m));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _paymentMethod = val);
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _fsNumberController,
                label: 'FS / Reference Number (Optional)',
                hintText: 'e.g. FS-9823412',
              ),
              const SizedBox(height: 16),
              Text(
                'Payment Date',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _paymentDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() => _paymentDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormatter.format(_paymentDate),
                        style: TextStyle(
                          fontSize: 15,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Consumer<PaymentProvider>(
                builder: (context, provider, _) {
                  return AppButton(
                    text: 'Save Payment Record',
                    isLoading: provider.isLoading,
                    onPressed: _handleSubmit,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
