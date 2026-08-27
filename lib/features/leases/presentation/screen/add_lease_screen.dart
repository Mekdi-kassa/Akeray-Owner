import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/lease_provider.dart';
import 'package:akeray_owners/features/properties/presentation/provider/property_provider.dart';
import 'package:akeray_owners/features/tenants/presentation/provider/tenant_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';

class AddLeaseScreen extends StatefulWidget {
  const AddLeaseScreen({super.key});

  @override
  State<AddLeaseScreen> createState() => _AddLeaseScreenState();
}

class _AddLeaseScreenState extends State<AddLeaseScreen> {
  final _formKey = GlobalKey<FormState>();

  // 1. Lease Information
  String? _selectedTenantId;
  String? _selectedPropertyId;
  String? _selectedUnitId;
  String _paymentFrequency = 'Monthly';
  final _terminationNoticeController = TextEditingController(text: '0');

  // 2. Lease Financials & Dates
  final _startDateController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _endDateController = TextEditingController(
    text: DateTime.now().add(const Duration(days: 365)).toIso8601String().substring(0, 10),
  );
  final _internalStartDateController = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _internalEndDateController = TextEditingController(
    text: DateTime.now().add(const Duration(days: 365)).toIso8601String().substring(0, 10),
  );
  final _rentAmountController = TextEditingController(text: '0');
  final _adminFeeController = TextEditingController(text: '0');
  String _lateFeeType = 'Flat';
  final _lateFeeController = TextEditingController(text: '0');
  final _gracePeriodController = TextEditingController(text: '10');
  String _securityDepositType = 'Flat';
  final _securityDepositController = TextEditingController(text: '0');
  String _discountType = 'None';
  final _discountAmountController = TextEditingController(text: '0');
  final _discountEndDateController = TextEditingController();
  final _paymentDueDateController = TextEditingController(
    text: DateTime.now().add(const Duration(days: 5)).toIso8601String().substring(0, 10),
  );
  final _notesController = TextEditingController();

  // Collapsible States
  bool _isLeaseInfoExpanded = true;
  bool _isLeaseTermsExpanded = true;

  final List<String> _paymentFrequencies = [
    'Monthly',
    'Quarterly',
    'Semi-Annually',
    'Annually',
  ];

  final List<String> _lateFeeTypes = ['Flat', 'Percentage', 'None'];
  final List<String> _depositTypes = ['Flat', 'Months of Rent'];
  final List<String> _discountTypes = ['None', 'Percentage', 'Flat'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PropertyProvider>(context, listen: false).fetchProperties();
      Provider.of<TenantProvider>(context, listen: false).fetchTenants();
    });
  }

  @override
  void dispose() {
    _terminationNoticeController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _internalStartDateController.dispose();
    _internalEndDateController.dispose();
    _rentAmountController.dispose();
    _adminFeeController.dispose();
    _lateFeeController.dispose();
    _gracePeriodController.dispose();
    _securityDepositController.dispose();
    _discountAmountController.dispose();
    _discountEndDateController.dispose();
    _paymentDueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleReset() {
    setState(() {
      _selectedTenantId = null;
      _selectedPropertyId = null;
      _selectedUnitId = null;
      _paymentFrequency = 'Monthly';
      _terminationNoticeController.text = '0';
      _startDateController.text = DateTime.now().toIso8601String().substring(0, 10);
      _endDateController.text =
          DateTime.now().add(const Duration(days: 365)).toIso8601String().substring(0, 10);
      _internalStartDateController.text = DateTime.now().toIso8601String().substring(0, 10);
      _internalEndDateController.text =
          DateTime.now().add(const Duration(days: 365)).toIso8601String().substring(0, 10);
      _rentAmountController.text = '0';
      _adminFeeController.text = '0';
      _lateFeeType = 'Flat';
      _lateFeeController.text = '0';
      _gracePeriodController.text = '10';
      _securityDepositType = 'Flat';
      _securityDepositController.text = '0';
      _discountType = 'None';
      _discountAmountController.text = '0';
      _discountEndDateController.clear();
      _paymentDueDateController.text =
          DateTime.now().add(const Duration(days: 5)).toIso8601String().substring(0, 10);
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

    if (_selectedPropertyId == null || _selectedTenantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Property and Tenant.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final provider = Provider.of<LeaseProvider>(context, listen: false);

    final payload = {
      'name': 'Lease Contract',
      'propertyId': _selectedPropertyId,
      'tenantId': _selectedTenantId,
      'unitId': _selectedUnitId ?? '',
      'paymentFrequency': _paymentFrequency,
      'terminationNotice': int.tryParse(_terminationNoticeController.text) ?? 0,
      'startDate': _startDateController.text.trim(),
      'endDate': _endDateController.text.trim(),
      'internalStartDate': _internalStartDateController.text.trim(),
      'internalEndDate': _internalEndDateController.text.trim(),
      'rentAmount': num.tryParse(_rentAmountController.text) ?? 0,
      'totalRentAmount': num.tryParse(_rentAmountController.text) ?? 0,
      'utilityFee': num.tryParse(_adminFeeController.text) ?? 0,
      'lateFeeType': _lateFeeType,
      'lateFeeAmount': num.tryParse(_lateFeeController.text) ?? 0,
      'gracePeriod': int.tryParse(_gracePeriodController.text) ?? 10,
      'securityDepositType': _securityDepositType,
      'securityDepositAmount': num.tryParse(_securityDepositController.text) ?? 0,
      'securityDepositFilename': [],
      'discountType': _discountType,
      'discountAmount': num.tryParse(_discountAmountController.text) ?? 0,
      'discountEndDate': _discountEndDateController.text.isNotEmpty
          ? _discountEndDateController.text.trim()
          : _endDateController.text.trim(),
      'paymentDueDate': _paymentDueDateController.text.trim(),
      'leaseStatus': 'Active',
      'leaseType': 'Fixed-term',
      'autoRenewal': false,
      'terminatedAt': _endDateController.text.trim(),
      'notes': _notesController.text.trim(),
    };

    final success = await provider.createLease(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Lease created successfully!'),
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
    final tenantProvider = Provider.of<TenantProvider>(context);

    final properties = propertyProvider.properties;
    final tenants = tenantProvider.tenants;

    // Filter units if property selected
    final selectedProp = properties.where((p) => p.id == _selectedPropertyId).toList();
    final availableUnits = selectedProp.isNotEmpty ? selectedProp.first.units : [];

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
          'New Lease',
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
                // Top Stepper / Tab: Lease Information
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 16,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Lease Information',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : AppColors.lightTextPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 2.5,
                          width: 140,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 1. Collapsible Card: Lease Information
                _buildSectionContainer(
                  title: 'Lease Information',
                  isExpanded: _isLeaseInfoExpanded,
                  onToggle: () => setState(() => _isLeaseInfoExpanded = !_isLeaseInfoExpanded),
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tenant *
                      _buildLabel('Tenant', isRequired: true, isDark: isDark),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedTenantId,
                        dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        icon: const Icon(Icons.unfold_more_rounded, size: 18),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        decoration: _inputDecoration(hint: 'Select Tenant', isDark: isDark),
                        items: tenants.map((t) {
                          return DropdownMenuItem(value: t.id, child: Text(t.name));
                        }).toList(),
                        validator: (val) => val == null ? 'Tenant is required' : null,
                        onChanged: (val) => setState(() => _selectedTenantId = val),
                      ),
                      const SizedBox(height: 14),

                      // Property *
                      _buildLabel('Property', isRequired: true, isDark: isDark),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedPropertyId,
                        dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                        icon: const Icon(Icons.unfold_more_rounded, size: 18),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        decoration: _inputDecoration(hint: 'Select Property', isDark: isDark),
                        items: properties.map((p) {
                          return DropdownMenuItem(value: p.id, child: Text(p.name));
                        }).toList(),
                        validator: (val) => val == null ? 'Property is required' : null,
                        onChanged: (val) {
                          setState(() {
                            _selectedPropertyId = val;
                            _selectedUnitId = null;
                          });
                        },
                      ),
                      const SizedBox(height: 14),

                      // Unit *
                      _buildLabel('Unit', isRequired: true, isDark: isDark),
                      const SizedBox(height: 6),
                      if (_selectedPropertyId == null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF111827) : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                            ),
                          ),
                          child: Text(
                            'Select a property before selecting a unit.',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      else
                        DropdownButtonFormField<String>(
                          initialValue: _selectedUnitId,
                          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                          icon: const Icon(Icons.unfold_more_rounded, size: 18),
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: _inputDecoration(hint: 'Select Unit', isDark: isDark),
                          items: availableUnits.map<DropdownMenuItem<String>>((u) {
                            return DropdownMenuItem<String>(value: u.id, child: Text(u.name));
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedUnitId = val),
                        ),
                      const SizedBox(height: 14),

                      // Payment Frequency * & Termination Notice Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Payment Frequency', isRequired: true, isDark: isDark),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _paymentFrequency,
                                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration:
                                      _inputDecoration(hint: 'Payment Frequency', isDark: isDark),
                                  items: _paymentFrequencies.map((f) {
                                    return DropdownMenuItem(value: f, child: Text(f));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _paymentFrequency = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Termination Notice', isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _terminationNoticeController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '0', isDark: isDark),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Collapsible Card: Lease Terms & Financials
                _buildSectionContainer(
                  title: 'Lease',
                  isExpanded: _isLeaseTermsExpanded,
                  onToggle: () => setState(() => _isLeaseTermsExpanded = !_isLeaseTermsExpanded),
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Start Date & End Date Row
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
                      const SizedBox(height: 14),

                      // Internal Start Date * & Internal End Date * Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Internal Start Date', isRequired: true, isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _internalStartDateController,
                                  readOnly: true,
                                  onTap: () => _selectDate(_internalStartDateController),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(
                                    hint: 'YYYY-MM-DD',
                                    isDark: isDark,
                                    suffixIcon: Icons.calendar_today_rounded,
                                  ),
                                  validator: (val) =>
                                      val == null || val.isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Internal End Date', isRequired: true, isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _internalEndDateController,
                                  readOnly: true,
                                  onTap: () => _selectDate(_internalEndDateController),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(
                                    hint: 'YYYY-MM-DD',
                                    isDark: isDark,
                                    suffixIcon: Icons.calendar_today_rounded,
                                  ),
                                  validator: (val) =>
                                      val == null || val.isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Rent Amount * & Administrative Fee Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Rent Amount', isRequired: true, isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _rentAmountController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '0', isDark: isDark),
                                  validator: (val) =>
                                      val == null || val.trim().isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Administrative Fee', isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _adminFeeController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '0', isDark: isDark),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Late Fee Type & Late Fee Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Late Fee Type', isDark: isDark),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _lateFeeType,
                                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: 'Late Fee Type', isDark: isDark),
                                  items: _lateFeeTypes.map((t) {
                                    return DropdownMenuItem(value: t, child: Text(t));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _lateFeeType = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Late fee', isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _lateFeeController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '0', isDark: isDark),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Grace Period & Security Deposit Type Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Grace Period', isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _gracePeriodController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '10', isDark: isDark),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Security Deposit Type', isDark: isDark),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _securityDepositType,
                                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration:
                                      _inputDecoration(hint: 'Security Deposit Type', isDark: isDark),
                                  items: _depositTypes.map((t) {
                                    return DropdownMenuItem(value: t, child: Text(t));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _securityDepositType = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Security Deposit * & Discount Type Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Security Deposit', isRequired: true, isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _securityDepositController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '0', isDark: isDark),
                                  validator: (val) =>
                                      val == null || val.trim().isEmpty ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Discount Type', isDark: isDark),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _discountType,
                                  dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                  icon: const Icon(Icons.unfold_more_rounded, size: 18),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: 'Discount Type', isDark: isDark),
                                  items: _discountTypes.map((t) {
                                    return DropdownMenuItem(value: t, child: Text(t));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _discountType = val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Discount Amount & Discount End Date Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Discount Amount', isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _discountAmountController,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDark ? Colors.white : Colors.black87,
                                  ),
                                  decoration: _inputDecoration(hint: '0', isDark: isDark),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Discount End Date', isDark: isDark),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _discountEndDateController,
                                  readOnly: true,
                                  onTap: () => _selectDate(_discountEndDateController),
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
                      const SizedBox(height: 14),

                      // Payment Due Date
                      _buildLabel('Payment Due Date', isDark: isDark),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _paymentDueDateController,
                        readOnly: true,
                        onTap: () => _selectDate(_paymentDueDateController),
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
                      const SizedBox(height: 14),

                      // Notes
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
                          hint: 'Special conditions, utilities included, etc.',
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Action Buttons: [Reset] [Submit]
                Consumer<LeaseProvider>(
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

  Widget _buildSectionContainer({
    required String title,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF182234) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF28364F) : AppColors.lightBorder,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.lightTextPrimary,
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: child,
            ),
          ],
        ],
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
          ? Icon(suffixIcon, size: 18, color: isDark ? const Color(0xFF94A3B8) : Colors.grey)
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
