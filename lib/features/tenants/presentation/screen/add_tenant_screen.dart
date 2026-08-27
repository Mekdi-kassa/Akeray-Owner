import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/tenant_provider.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/core/theme/app_colors.dart';
import 'package:akeray_owners/core/utils/phone_formatter.dart';

class AddTenantScreen extends StatefulWidget {
  const AddTenantScreen({super.key});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _formKey = GlobalKey<FormState>();

  // Basic Information Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _tinNumberController = TextEditingController();
  String _gender = 'male';
  String? _identificationFileName;
  String? _documentsFileName;

  // Address Controllers
  String _selectedCountry = 'Ethiopia';
  String _selectedCity = 'Addis Ababa';
  final _subCityController = TextEditingController();
  final _woredaController = TextEditingController(text: '7');
  final _houseNumberController = TextEditingController();

  // Emergency Contact Controllers
  final _emNameController = TextEditingController();
  final _emPhoneController = TextEditingController();

  // Section collapse states
  bool _isBasicInfoExpanded = true;
  bool _isAddressExpanded = true;
  bool _isEmergencyExpanded = true;

  final List<String> _countries = [
    'Ethiopia',
    'Kenya',
    'Djibouti',
    'Somalia',
    'Eritrea',
    'Sudan',
    'Uganda',
  ];

  final List<String> _cities = [
    'Addis Ababa',
    'Hawassa',
    'Dire Dawa',
    'Adama',
    'Bahir Dar',
    'Mekelle',
    'Gondar',
    'Jimma',
    'Bishoftu',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _tinNumberController.dispose();
    _subCityController.dispose();
    _woredaController.dispose();
    _houseNumberController.dispose();
    _emNameController.dispose();
    _emPhoneController.dispose();
    super.dispose();
  }

  void _handleReset() {
    setState(() {
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _tinNumberController.clear();
      _gender = 'male';
      _identificationFileName = null;
      _documentsFileName = null;
      _selectedCountry = 'Ethiopia';
      _selectedCity = 'Addis Ababa';
      _subCityController.clear();
      _woredaController.text = '7';
      _houseNumberController.clear();
      _emNameController.clear();
      _emPhoneController.clear();
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final provider = Provider.of<TenantProvider>(context, listen: false);

    final payload = {
      'ownerId': auth.activeOwnerId ?? auth.userProfile?.id ?? '',
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phoneNumber': PhoneFormatter.format(_phoneController.text.trim()),
      'gender': _gender,
      'tinNumber': _tinNumberController.text.trim(),
      'address': {
        'country': _selectedCountry,
        'city': _selectedCity,
        'subCity': _subCityController.text.trim(),
        'woreda': _woredaController.text.trim(),
        'houseNumber': _houseNumberController.text.trim(),
        'commonName': _subCityController.text.trim(),
      },
      'emergencyContact': {
        'name': _emNameController.text.trim(),
        'phoneNumber': PhoneFormatter.format(_emPhoneController.text.trim()),
      },
    };

    final success = await provider.createTenant(payload);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Tenant created successfully!'),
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
          'New Tenant',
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
                // Top Step Tab: Basic Tenant Information
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Basic Tenant Information',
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
                          width: 180,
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

                // 1. Collapsible Card: Basic Tenant Information
                _buildSectionContainer(
                  title: 'Basic Tenant Information',
                  isExpanded: _isBasicInfoExpanded,
                  onToggle: () => setState(() => _isBasicInfoExpanded = !_isBasicInfoExpanded),
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name & Email Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildFormField(
                              label: 'Name',
                              isRequired: true,
                              isDark: isDark,
                              child: TextFormField(
                                controller: _nameController,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration: _inputDecoration(hint: 'Name', isDark: isDark),
                                validator: (val) =>
                                    val == null || val.trim().isEmpty ? 'Name is required' : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFormField(
                              label: 'Email',
                              isRequired: false,
                              isDark: isDark,
                              child: TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration:
                                    _inputDecoration(hint: 'email@example.com', isDark: isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Phone Number & Gender Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildFormField(
                              label: 'Phone Number',
                              isRequired: true,
                              isDark: isDark,
                              child: TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration:
                                    _inputDecoration(hint: 'Phone Number', isDark: isDark),
                                validator: (val) =>
                                    val == null || val.trim().isEmpty ? 'Phone is required' : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Gender',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? const Color(0xFFCBD5E1)
                                            : const Color(0xFF475569),
                                      ),
                                    ),
                                    const Text(
                                      ' *',
                                      style: TextStyle(
                                          color: Color(0xFFEF4444),
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    _buildGenderRadio('male', 'Male', isDark),
                                    const SizedBox(width: 12),
                                    _buildGenderRadio('female', 'Female', isDark),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Identification & Documents Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildFormField(
                              label: 'Identification',
                              isRequired: true,
                              isDark: isDark,
                              child: InkWell(
                                onTap: () {
                                  setState(() => _identificationFileName = 'id_document.pdf');
                                },
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF111827) : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.file_upload_outlined, size: 18, color: Color(0xFF94A3B8)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _identificationFileName ?? 'Identification',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: _identificationFileName != null
                                                ? (isDark ? Colors.white : Colors.black87)
                                                : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFormField(
                              label: 'Documents',
                              isRequired: false,
                              isDark: isDark,
                              child: InkWell(
                                onTap: () {
                                  setState(() => _documentsFileName = 'lease_agreements.pdf');
                                },
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF111827) : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.file_upload_outlined, size: 18, color: Color(0xFF94A3B8)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _documentsFileName ?? 'Documents',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: _documentsFileName != null
                                                ? (isDark ? Colors.white : Colors.black87)
                                                : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // TIN Number Field
                      _buildFormField(
                        label: 'TIN Number',
                        isRequired: true,
                        isDark: isDark,
                        child: TextFormField(
                          controller: _tinNumberController,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: _inputDecoration(hint: 'TIN Number', isDark: isDark),
                          validator: (val) =>
                              val == null || val.trim().isEmpty ? 'TIN Number is required' : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 2. Collapsible Card: Address
                _buildSectionContainer(
                  title: 'Address',
                  isExpanded: _isAddressExpanded,
                  onToggle: () => setState(() => _isAddressExpanded = !_isAddressExpanded),
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Country & City Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildFormField(
                              label: 'Country',
                              isRequired: true,
                              isDark: isDark,
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedCountry,
                                dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                icon: Icon(
                                  Icons.unfold_more_rounded,
                                  size: 18,
                                  color: isDark ? const Color(0xFF64748B) : Colors.grey,
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration: _inputDecoration(hint: 'Country', isDark: isDark),
                                items: _countries.map((c) {
                                  return DropdownMenuItem(value: c, child: Text(c));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedCountry = val);
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFormField(
                              label: 'City',
                              isRequired: true,
                              isDark: isDark,
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedCity,
                                dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                                icon: Icon(
                                  Icons.unfold_more_rounded,
                                  size: 18,
                                  color: isDark ? const Color(0xFF64748B) : Colors.grey,
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration: _inputDecoration(hint: 'City', isDark: isDark),
                                items: _cities.map((c) {
                                  return DropdownMenuItem(value: c, child: Text(c));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedCity = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Sub City & Woreda Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildFormField(
                              label: 'Sub City',
                              isRequired: false,
                              isDark: isDark,
                              child: TextFormField(
                                controller: _subCityController,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration: _inputDecoration(hint: 'Sub City', isDark: isDark),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFormField(
                              label: 'Woreda',
                              isRequired: false,
                              isDark: isDark,
                              child: TextFormField(
                                controller: _woredaController,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                                decoration: _inputDecoration(hint: '7', isDark: isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // House Number
                      _buildFormField(
                        label: 'House Number',
                        isRequired: false,
                        isDark: isDark,
                        child: TextFormField(
                          controller: _houseNumberController,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: _inputDecoration(hint: 'House Number', isDark: isDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // 3. Collapsible Card: Emergency Contact Person
                _buildSectionContainer(
                  title: 'Emergency Contact Person',
                  isExpanded: _isEmergencyExpanded,
                  onToggle: () => setState(() => _isEmergencyExpanded = !_isEmergencyExpanded),
                  isDark: isDark,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildFormField(
                          label: 'Name',
                          isRequired: true,
                          isDark: isDark,
                          child: TextFormField(
                            controller: _emNameController,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(hint: 'Name', isDark: isDark),
                            validator: (val) =>
                                val == null || val.trim().isEmpty ? 'Name is required' : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildFormField(
                          label: 'Phone Number',
                          isRequired: true,
                          isDark: isDark,
                          child: TextFormField(
                            controller: _emPhoneController,
                            keyboardType: TextInputType.phone,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            decoration: _inputDecoration(hint: 'Phone Number', isDark: isDark),
                            validator: (val) =>
                                val == null || val.trim().isEmpty ? 'Phone is required' : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Bottom Action Buttons: [Reset] [Submit]
                Consumer<TenantProvider>(
                  builder: (context, provider, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Reset Button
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

                        // Submit Button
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

  Widget _buildGenderRadio(String value, String label, bool isDark) {
    final isSelected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFF64748B),
                width: 1.5,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF3B82F6),
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
            ),
          ),
        ],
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

  Widget _buildFormField({
    required String label,
    required bool isRequired,
    required Widget child,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style:
                    TextStyle(color: Color(0xFFEF4444), fontSize: 13, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  InputDecoration _inputDecoration({required String hint, required bool isDark}) {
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
