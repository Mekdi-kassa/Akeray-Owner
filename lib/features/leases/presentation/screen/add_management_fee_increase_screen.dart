import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/lease_provider.dart';
import 'package:akeray_owners/features/properties/presentation/provider/property_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';

class AddManagementFeeIncreaseScreen extends StatefulWidget {
  const AddManagementFeeIncreaseScreen({super.key});

  @override
  State<AddManagementFeeIncreaseScreen> createState() =>
      _AddManagementFeeIncreaseScreenState();
}

class _AddManagementFeeIncreaseScreenState
    extends State<AddManagementFeeIncreaseScreen> {
  final _formKey = GlobalKey<FormState>();

  // State selections
  String? _selectedPropertyId;
  String? _selectedUnitId;
  final _floorController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  String _selectedUnitType = 'All Types';
  String _increaseType = 'Amount';
  final _increaseAmountController = TextEditingController(text: '0');
  final _reasonController = TextEditingController();
  final _increaseDateController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  bool _notifyTenant = true;
  final _notesController = TextEditingController();

  final List<String> _unitTypes = [
    'All Types',
    'Commercial',
    'Residential',
    'Office',
    'Warehouse',
    'Mixed-use',
    'Apartment',
    'Mall',
  ];

  final List<String> _increaseTypes = ['Amount', 'Percentage'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PropertyProvider>(context, listen: false).fetchProperties();
    });
  }

  @override
  void dispose() {
    _floorController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _increaseAmountController.dispose();
    _reasonController.dispose();
    _increaseDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleReset() {
    setState(() {
      _selectedPropertyId = null;
      _selectedUnitId = null;
      _floorController.clear();
      _startDateController.clear();
      _endDateController.clear();
      _selectedUnitType = 'All Types';
      _increaseType = 'Amount';
      _increaseAmountController.text = '0';
      _reasonController.clear();
      _increaseDateController.text =
          DateTime.now().toIso8601String().substring(0, 10);
      _notifyTenant = true;
      _notesController.clear();
    });
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        controller.text = picked.toIso8601String().substring(0, 10);
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<LeaseProvider>(context, listen: false);

    final payload = {
      'propertyIds': _selectedPropertyId != null ? [_selectedPropertyId] : [],
      'unitIds': _selectedUnitId != null ? [_selectedUnitId] : [],
      'floor': _floorController.text.trim().isNotEmpty
          ? [_floorController.text.trim()]
          : [],
      'type': _selectedUnitType != 'All Types' ? [_selectedUnitType] : [],
      'startDate':
          _startDateController.text.isNotEmpty ? [_startDateController.text] : [],
      'endDate':
          _endDateController.text.isNotEmpty ? [_endDateController.text] : [],
      'increaseType': _increaseType,
      'increaseAmount': num.tryParse(_increaseAmountController.text) ?? 0,
      'reasonForIncrease': _reasonController.text.trim(),
      'increaseDate': _increaseDateController.text.trim(),
      'notifyTenant': _notifyTenant,
      'notes': _notesController.text.trim(),
      'status': 'Pending',
    };

    final success = await provider.createManagementFeeIncrease(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Management fee increase recorded successfully!'),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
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

    // Filter units if property selected
    final selectedProp =
        properties.where((p) => p.id == _selectedPropertyId).toList();
    final availableUnits =
        selectedProp.isNotEmpty ? selectedProp.first.units : [];

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D131F) : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Add Management Fee Increase',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
                // 1. Properties Selector
                _buildLabel('Properties', isDark: isDark),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedPropertyId,
                  dropdownColor:
                      isDark ? const Color(0xFF1E293B) : Colors.white,
                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration:
                      _inputDecoration(hint: 'Select Property', isDark: isDark),
                  items: properties.map((p) {
                    return DropdownMenuItem(value: p.id, child: Text(p.name));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedPropertyId = val;
                      _selectedUnitId = null;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // 2. Floors Selector
                _buildLabel('Floors', isDark: isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _floorController,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: _inputDecoration(
                      hint: 'e.g. 1st Floor, 2nd Floor', isDark: isDark),
                ),
                const SizedBox(height: 16),

                // 3. Units Selector
                _buildLabel('Units', isDark: isDark),
                const SizedBox(height: 6),
                if (_selectedPropertyId == null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF111827)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                    child: Text(
                      'Please select at least 1 property before selecting a unit',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? const Color(0xFF64748B)
                            : const Color(0xFF94A3B8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: _selectedUnitId,
                    dropdownColor:
                        isDark ? const Color(0xFF1E293B) : Colors.white,
                    icon: const Icon(Icons.unfold_more_rounded, size: 18),
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration:
                        _inputDecoration(hint: 'Select Unit', isDark: isDark),
                    items: availableUnits.map<DropdownMenuItem<String>>((u) {
                      return DropdownMenuItem<String>(
                          value: u.id, child: Text(u.name));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedUnitId = val),
                  ),
                const SizedBox(height: 16),

                // 4. Unit Types Selector
                _buildLabel('Unit Types', isDark: isDark),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedUnitType,
                  dropdownColor:
                      isDark ? const Color(0xFF1E293B) : Colors.white,
                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration:
                      _inputDecoration(hint: 'Unit Types', isDark: isDark),
                  items: _unitTypes.map((t) {
                    return DropdownMenuItem(value: t, child: Text(t));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedUnitType = val);
                  },
                ),
                const SizedBox(height: 16),

                // 5. Start Date & End Date Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Start Date', isDark: isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _startDateController,
                            readOnly: true,
                            onTap: () => _selectDate(_startDateController),
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(
                              hint: 'YYYY-MM-DD',
                              isDark: isDark,
                              suffixIcon: Icons.calendar_today_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('End Date', isDark: isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _endDateController,
                            readOnly: true,
                            onTap: () => _selectDate(_endDateController),
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(
                              hint: 'YYYY-MM-DD',
                              isDark: isDark,
                              suffixIcon: Icons.calendar_today_rounded,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 6. Increase Type
                _buildLabel('Increase Type', isDark: isDark),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _increaseType,
                  dropdownColor:
                      isDark ? const Color(0xFF1E293B) : Colors.white,
                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration:
                      _inputDecoration(hint: 'Increase Type', isDark: isDark),
                  items: _increaseTypes.map((t) {
                    return DropdownMenuItem(value: t, child: Text(t));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _increaseType = val);
                  },
                ),
                const SizedBox(height: 16),

                // 7. Increase Amount * & Increase Date * Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Increase Amount',
                              isRequired: true, isDark: isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _increaseAmountController,
                            keyboardType: TextInputType.number,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration:
                                _inputDecoration(hint: '0', isDark: isDark),
                            validator: (val) => val == null ||
                                    val.trim().isEmpty
                                ? 'Amount is required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Increase date',
                              isRequired: true, isDark: isDark),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _increaseDateController,
                            readOnly: true,
                            onTap: () => _selectDate(_increaseDateController),
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(
                              hint: 'YYYY-MM-DD',
                              isDark: isDark,
                              suffixIcon: Icons.calendar_today_rounded,
                            ),
                            validator: (val) => val == null ||
                                    val.trim().isEmpty
                                ? 'Date is required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 8. Reason for increase *
                _buildLabel('Reason for increase',
                    isRequired: true, isDark: isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _reasonController,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: _inputDecoration(
                    hint:
                        'e.g. Facility upgrade, security & cleaning service adjustment',
                    isDark: isDark,
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Reason is required' : null,
                ),
                const SizedBox(height: 16),

                // 9. Should we notify the tenant? Switch
                Row(
                  children: [
                    Transform.scale(
                      scale: 0.85,
                      child: Switch(
                        value: _notifyTenant,
                        activeThumbColor: const Color(0xFF3B82F6),
                        onChanged: (val) => setState(() => _notifyTenant = val),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Should we notify the tenant?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 10. Notes
                _buildLabel('Notes', isDark: isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: _inputDecoration(
                    hint: 'Additional comments or management terms...',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(height: 24),

                // 11. Bottom Action Buttons: [Reset] [Submit]
                Consumer<LeaseProvider>(
                  builder: (context, provider, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: provider.isLoading ? null : _handleReset,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF1E2638)
                                : Colors.grey.shade100,
                            side: BorderSide(
                              color: isDark
                                  ? const Color(0xFF334155)
                                  : Colors.grey.shade300,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 12),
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
                                color: isDark
                                    ? const Color(0xFFCBD5E1)
                                    : const Color(0xFF334155),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Reset',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? const Color(0xFFCBD5E1)
                                      : const Color(0xFF334155),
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 12),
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
                                    Icon(Icons.save_rounded,
                                        size: 16, color: Colors.white),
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

  Widget _buildLabel(String text,
      {bool isRequired = false, required bool isDark}) {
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
            style: TextStyle(
                color: Color(0xFFEF4444),
                fontSize: 13,
                fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required bool isDark,
    IconData? suffixIcon,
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
      suffixIcon: suffixIcon != null
          ? Icon(suffixIcon,
              size: 18,
              color: isDark ? const Color(0xFF94A3B8) : Colors.grey)
          : null,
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
