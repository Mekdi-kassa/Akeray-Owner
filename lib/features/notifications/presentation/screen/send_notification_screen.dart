import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/notification_provider.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/features/properties/presentation/provider/property_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedMethod = 'Both';
  final _titleController = TextEditingController();
  String? _selectedPropertyId;
  String? _selectedUnitType;
  final _bodyController = TextEditingController();

  final List<String> _methods = ['Both', 'Notification', 'SMS'];
  final List<String> _unitTypes = ['All Types', 'Commercial', 'Residential', 'Office', 'Retail', 'Apartment'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PropertyProvider>(context, listen: false).fetchProperties();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _handleReset() {
    setState(() {
      _selectedMethod = 'Both';
      _titleController.clear();
      _selectedPropertyId = null;
      _selectedUnitType = null;
      _bodyController.clear();
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<NotificationProvider>(context, listen: false);

    final payload = {
      'title': _titleController.text.trim(),
      'body': _bodyController.text.trim(),
      'method': _selectedMethod,
      'receiver': '',
      'receivers': <String>[],
      'ownerId': auth.activeOwnerId ?? '',
      'type': 'General',
      'status': 'Pending',
      'isSeen': false,
      'forceSend': true,
      'property': '',
      'smsToken': '',
      'propertyIds': _selectedPropertyId != null ? [_selectedPropertyId!] : <String>[],
      'unitTypes': _selectedUnitType != null && _selectedUnitType != 'All Types' ? [_selectedUnitType!] : <String>[],
    };

    final success = await provider.sendBroadcast(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Notification sent successfully!'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final propertyProvider = Provider.of<PropertyProvider>(context);
    final properties = propertyProvider.properties;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0D131F) : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Notification',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF131B2A) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF223048) : AppColors.lightBorder,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Title from screenshot: Notification
                Text(
                  'Notification',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 20),

                // Row 1: Method * and Title *
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Method *
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Method', isRequired: true, isDark: isDark),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedMethod,
                            dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                            icon: const Icon(Icons.unfold_more_rounded, size: 18),
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(hint: 'Method', isDark: isDark),
                            items: _methods.map((m) {
                              return DropdownMenuItem(value: m, child: Text(m));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedMethod = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title *
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Title', isRequired: true, isDark: isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _titleController,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(hint: 'Title', isDark: isDark),
                            validator: (val) =>
                                val == null || val.trim().isEmpty ? 'Title is required' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Field 2: Properties
                _buildLabel('Properties', isDark: isDark),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedPropertyId,
                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: _inputDecoration(hint: 'Properties', isDark: isDark),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Properties')),
                    ...properties.map((p) {
                      return DropdownMenuItem(value: p.id, child: Text(p.name));
                    }),
                  ],
                  onChanged: (val) => setState(() => _selectedPropertyId = val),
                ),
                const SizedBox(height: 16),

                // Field 3: Unit Types
                _buildLabel('Unit Types', isDark: isDark),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedUnitType,
                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: _inputDecoration(hint: 'Unit Types', isDark: isDark),
                  items: _unitTypes.map((u) {
                    return DropdownMenuItem(value: u, child: Text(u));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedUnitType = val),
                ),
                const SizedBox(height: 16),

                // Field 4: Body *
                _buildLabel('Body', isRequired: true, isDark: isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _bodyController,
                  maxLines: 4,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: _inputDecoration(hint: 'Body', isDark: isDark),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Body is required' : null,
                ),
                const SizedBox(height: 24),

                // Action Buttons: [Reset] [Submit]
                Consumer<NotificationProvider>(
                  builder: (context, provider, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: provider.isLoading ? null : _handleReset,
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                isDark ? const Color(0xFF1E2638) : Colors.grey.shade100,
                            side: BorderSide(
                              color: isDark ? const Color(0xFF334155) : Colors.grey.shade300,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.cleaning_services_outlined,
                                size: 16,
                                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Reset',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: provider.isLoading ? null : _handleSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: provider.isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.save_rounded, size: 16, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text(
                                      'Submit',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false, required bool isDark}) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
          ),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(color: Color(0xFFEF4444), fontSize: 13, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required bool isDark,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF111827) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFF3B82F6),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFFEF4444),
        ),
      ),
    );
  }
}
