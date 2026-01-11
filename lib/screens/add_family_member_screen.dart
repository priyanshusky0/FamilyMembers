import 'package:add_family_member/models/family_members.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';

// Form for adding/editing family members
class AddFamilyMemberForm extends StatefulWidget {
  final FamilyMember? existingMember;
  
  const AddFamilyMemberForm({super.key, this.existingMember});

  @override
  State<AddFamilyMemberForm> createState() => _AddFamilyMemberFormState();
}

class _AddFamilyMemberFormState extends State<AddFamilyMemberForm> {

  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _fullNameController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _healthIdController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _insuranceNameController = TextEditingController();
  final _tpaNameController = TextEditingController();

  // Dropdown values
  String? _selectedRelation;
  String? _selectedGender;
  String? _selectedBloodGroup;
  DateTime? _selectedDateOfBirth;

  // Multi-select values
  final List<String> _selectedAllergies = [];
  final List<String> _selectedConditions = [];

  // Predefined options
  final List<String> _relations = [
    'Mother',
    'Father',
    'Child',
    'Spouse',
    'Sibling',
    'Grandparent',
    'Other'
  ];
  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-'
  ];
  final List<String> _commonAllergies = [
    'Penicillin',
    'Peanuts',
    'Shellfish',
    'Latex',
    'Pollen',
    'Dust',
    'Pet Dander',
    'Sulfa Drugs',
    'Aspirin',
  ];
  final List<String> _commonConditions = [
    'Diabetes',
    'High Blood Pressure',
    'Asthma',
    'Heart Disease',
    'Arthritis',
    'Thyroid Disorder',
    'Kidney Disease',
    'Cancer',
  ];

  @override
  void initState() {
    super.initState();
    
    // Pre-populate form if editing existing member
    if (widget.existingMember != null) {
      final member = widget.existingMember!;
      _fullNameController.text = member.fullName;
      _emergencyContactController.text = member.emergencyContact ?? '';
      _healthIdController.text = member.healthId ?? '';
      _phoneNumberController.text = member.phoneNumber;
      _insuranceNameController.text = member.insuranceName ?? '';
      _tpaNameController.text = member.tpaName ?? '';
      _selectedRelation = member.relation;
      _selectedGender = member.gender;
      _selectedBloodGroup = member.bloodGroup;
      _selectedDateOfBirth = member.dateOfBirth;
      _selectedAllergies.addAll(member.knownAllergies);
      _selectedConditions.addAll(member.chronicConditions);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emergencyContactController.dispose();
    _healthIdController.dispose();
    _phoneNumberController.dispose();
    _insuranceNameController.dispose();
    _tpaNameController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 30)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDateOfBirth = picked;
      });
    }
  }

  int? _calculateAge() {
    if (_selectedDateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - _selectedDateOfBirth!.year;
    if (now.month < _selectedDateOfBirth!.month ||
        (now.month == _selectedDateOfBirth!.month &&
            now.day < _selectedDateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  void _showMultiSelectDialog({
    required String title,
    required List<String> options,
    required List<String> selectedItems,
    required Function(List<String>) onConfirm,
  }) {
    final tempSelected = List<String>.from(selectedItems);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(title),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: options.map((option) {
                    return CheckboxListTile(
                      title: Text(option),
                      value: tempSelected.contains(option),
                      activeColor: AppColors.primary,
                      onChanged: (bool? value) {
                        setDialogState(() {
                          if (value == true) {
                            tempSelected.add(option);
                          } else {
                            tempSelected.remove(option);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    onConfirm(tempSelected);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _saveFamilyMember() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDateOfBirth == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date of birth')),
        );
        return;
      }

      // Create family member object using toJson format
      final familyMember = {
        'id': widget.existingMember?.id ?? const Uuid().v4(),
        'fullName': _fullNameController.text.trim(),
        'relation': _selectedRelation!,
        'dateOfBirth': _selectedDateOfBirth!.toIso8601String(),
        'gender': _selectedGender!,
        'bloodGroup': _selectedBloodGroup,
        'knownAllergies': _selectedAllergies,
        'chronicConditions': _selectedConditions,
        'emergencyContact': _emergencyContactController.text.trim().isEmpty 
            ? null 
            : _emergencyContactController.text.trim(),
        'healthId': _healthIdController.text.trim().isEmpty 
            ? null 
            : _healthIdController.text.trim(),
        'insuranceName': _insuranceNameController.text.trim().isEmpty 
            ? null 
            : _insuranceNameController.text.trim(),
        'tpaName': _tpaNameController.text.trim().isEmpty 
            ? null 
            : _tpaNameController.text.trim(),
        'dateAdded': widget.existingMember?.dateAdded.toIso8601String() ?? DateTime.now().toIso8601String(),
        'phoneNumber': _phoneNumberController.text.trim(),
        'inviteCode': widget.existingMember?.inviteCode ?? const Uuid().v4().substring(0, 8).toUpperCase(),
        'isInvitePending': widget.existingMember?.isInvitePending ?? true,
      };

      // Return to previous screen with data
      Navigator.pop(context, familyMember);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: .9),
                AppColors.primaryDark.withValues(alpha: .85)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        ),
        title: Text(
          widget.existingMember != null ? 'Edit Family Member' : 'Add Family Member',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSectionHeader('Basic Information', Icons.person),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Relation',
                icon: Icons.people_outline,
                value: _selectedRelation,
                items: _relations,
                onChanged: (value) => setState(() => _selectedRelation = value),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Gender',
                icon: Icons.wc,
                value: _selectedGender,
                items: _genders,
                onChanged: (value) => setState(() => _selectedGender = value),
              ),
              const SizedBox(height: 12),
              _buildDateField(),

              const SizedBox(height: 24),

              _buildSectionHeader('Medical Information', Icons.local_hospital),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Blood Group',
                icon: Icons.bloodtype,
                value: _selectedBloodGroup,
                items: _bloodGroups,
                onChanged: (value) =>
                    setState(() => _selectedBloodGroup = value),
                isRequired: false,
              ),
              const SizedBox(height: 12),
              _buildMultiSelectField(
                label: 'Known Allergies',
                icon: Icons.warning_amber,
                selectedItems: _selectedAllergies,
                onTap: () => _showMultiSelectDialog(
                  title: 'Select Allergies',
                  options: _commonAllergies,
                  selectedItems: _selectedAllergies,
                  onConfirm: (selected) {
                    setState(() {
                      _selectedAllergies.clear();
                      _selectedAllergies.addAll(selected);
                    });
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildMultiSelectField(
                label: 'Chronic Conditions',
                icon: Icons.healing,
                selectedItems: _selectedConditions,
                onTap: () => _showMultiSelectDialog(
                  title: 'Select Chronic Conditions',
                  options: _commonConditions,
                  selectedItems: _selectedConditions,
                  onConfirm: (selected) {
                    setState(() {
                      _selectedConditions.clear();
                      _selectedConditions.addAll(selected);
                    });
                  },
                ),
              ),

              const SizedBox(height: 24),

              _buildSectionHeader('Contact Information', Icons.phone_in_talk),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _phoneNumberController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                hintText: '+91 98765 43210',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone number is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _emergencyContactController,
                label: 'Emergency Contact (Optional)',
                icon: Icons.phone_in_talk,
                keyboardType: TextInputType.phone,
                hintText: '+91 98765 43210',
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _healthIdController,
                label: 'ABHA ID (Optional)',
                icon: Icons.credit_card,
              ),

              const SizedBox(height: 24),

              _buildSectionHeader('Insurance Information', Icons.shield),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _insuranceNameController,
                label: 'Insurance Name (Optional)',
                icon: Icons.business,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _tpaNameController,
                label: 'TPA Name (Optional)',
                icon: Icons.local_hospital,
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveFamilyMember,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    widget.existingMember != null ? 'Update Family Member' : 'Add Family Member',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    String? hintText,
    String? prefixText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: 14,
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14,
          color: Colors.grey[400],
        ),
        prefixText: prefixText,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    bool isRequired = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
        ),
        dropdownColor: Colors.white,
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        validator: isRequired ? (value) {
          if (value == null || value.isEmpty) {
            return 'Please select $label';
          }
          return null;
        } : null,
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _selectDateOfBirth,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date of Birth',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedDateOfBirth != null
                        ? '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}'
                        : 'Select date of birth',
                    style: TextStyle(
                      fontSize: 16,
                      color: _selectedDateOfBirth != null
                          ? Colors.black
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            if (_calculateAge() != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_calculateAge()} years',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMultiSelectField({
    required String label,
    required IconData icon,
    required List<String> selectedItems,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  selectedItems.isEmpty
                      ? Text(
                          'Tap to select',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        )
                      : Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: selectedItems.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.primarySoft),
                              ),
                              child: Text(
                                item,
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }
}

