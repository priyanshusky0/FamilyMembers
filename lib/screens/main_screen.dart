import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'family_members_screen_getx.dart';
import '../controllers/invite_controller.dart';
import '../controllers/family_member_controller.dart';
import '../models/family_members.dart';
import '../theme/app_colors.dart';
import '../widgets/member_detail_widgets.dart';
import 'add_family_member_screen.dart';

class ManageFamilyScreen extends StatelessWidget {

  const ManageFamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final familyController = Get.put(FamilyMemberController());

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha:.9),
                AppColors.primaryDark.withValues(alpha:.85)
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
        title: const Text(
          'Manage Family',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Family Group Section (Dynamic) - NOW FIRST
            Obx(() {
              if (familyController.familyMembers.isEmpty) {
                // Show "Create Family Group" button
                return InkWell(
                  onTap: () {
                    // Navigate to add member form or the list screen
                   _showAddMemberForm(familyController);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.group_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Create Family Group',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.grey[400],
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                );
              } else {
                // Show "Family Group" Unified Card
                return _buildFamilyGroupCard(context, familyController);
              }
            }),

            const SizedBox(height: 14),

            // Invite Family Using Section - NOW SECOND
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.group_add_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Invite Family Using',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Divider
                  Divider(
                    color: Colors.grey[100],
                    height: 1,
                    thickness: 1,
                  ),

                  // Content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Info Box
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primarySoft,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha:.9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.verified_user_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Your family can accept a connection request once they download MediCord',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Invite Methods
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildInviteMethod(
                              context: context,
                              icon: Icons.qr_code_scanner_rounded,
                              label: 'QR code',
                              onTap: () {
                                final controller = Get.put(InviteController());
                                controller.showQRCode(context);
                              },
                            ),
                            _buildInviteMethod(
                              context: context,
                              icon: Icons.phone_rounded,
                              label: 'Phone',
                              onTap: () {
                                final controller = Get.put(InviteController());
                                controller.showPhoneDialog(context);
                              },
                            ),
                            _buildInviteMethod(
                              context: context,
                              icon: Icons.contacts_rounded,
                              label: 'Contacts',
                              onTap: () {
                                final controller = Get.put(InviteController());
                                controller.shareViaContacts();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Family Logo Container - Expanded
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  // Logo Image
                  Container(
                    width: 200,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primaryLight,
                          Colors.white,
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/logo.jpeg',
                        width: 150,
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Description
                  const Text(
                    'Share medical records securely\nwith your family',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyGroupCard(BuildContext context, FamilyMemberController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                   Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.group_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Family Members (${controller.familyMembers.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
               // Add Member Icon Button
              InkWell(
                onTap: () => _showAddMemberForm(controller),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                   decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                  child: const Icon(Icons.add, color: AppColors.primary, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[100]),
          const SizedBox(height: 8),

          // List of members
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.familyMembers.length,
            separatorBuilder: (context, index) => Divider(height: 16, color: Colors.grey[50]),
            itemBuilder: (context, index) {
              final member = controller.familyMembers[index];
              return InkWell(
                onTap: () => _showMemberDetails(member),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          member.fullName.isNotEmpty ? member.fullName[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                             Text(
                              member.relation,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            if (member.insuranceName != null) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.shield, size: 12, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      member.insuranceName!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Edit/More Actions
                      PopupMenuButton(
                        icon: Icon(Icons.more_vert, size: 20, color: Colors.grey[400]),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: Row(
                              children: [
                                Icon(Icons.visibility, size: 18, color: Colors.grey[700]),
                                const SizedBox(width: 8),
                                const Text('View', style: TextStyle(fontSize: 14)),
                              ],
                            ),
                            onTap: () {
                               Future.delayed(Duration.zero, () => _showMemberDetails(member));
                            },
                          ),
                           PopupMenuItem(
                            child: Row(
                              children: [
                                Icon(Icons.edit, size: 18, color: Colors.grey[700]),
                                const SizedBox(width: 8),
                                const Text('Edit', style: TextStyle(fontSize: 14)),
                              ],
                            ),
                            onTap: () {
                              Future.delayed(Duration.zero, () => _editMember(member, controller));
                            },
                          ),
                          PopupMenuItem(
                            child: const Row(
                              children: [
                                Icon(Icons.delete, size: 18, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete', style: TextStyle(color: Colors.red, fontSize: 14)),
                              ],
                            ),
                            onTap: () {
                              Future.delayed(Duration.zero, () => _deleteMember(member, controller));
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          if(controller.familyMembers.length > 3)
           Padding(
             padding: const EdgeInsets.only(top: 8.0),
             child: Center(
               child: TextButton(
                 onPressed: () {
                    Get.to(() => const FamilyMembersScreenGetX());
                 },
                 child: Text("View all", style: TextStyle(color: AppColors.primary, fontSize: 12),)
               ),
             ),
           )

        ],
      ),
    );
  }

  Widget _buildInviteMethod({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Methods (Adapted from FamilyMembersScreenGetX) ---

  void _showAddMemberForm(FamilyMemberController controller) async {
    final result = await Get.to(() => const AddFamilyMemberForm());
    if (result != null && result is Map<String, dynamic>) {
      await controller.addFamilyMember(result);
    }
  }

  void _editMember(FamilyMember member, FamilyMemberController controller) async {
    final result = await Get.to(() => AddFamilyMemberForm(existingMember: member));
     if (result != null && result is Map<String, dynamic>) {
      await controller.updateFamilyMember(result);
    }
  }

  void _deleteMember(FamilyMember member, FamilyMemberController controller) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Member'),
        content: Text('Are you sure you want to remove ${member.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await controller.deleteFamilyMember(member.id);
    }
  }


  void _showMemberDetails(FamilyMember member) {
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.9),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha:.9),
                      AppColors.primaryDark.withValues(alpha:.85)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: Text(
                        member.fullName.isNotEmpty ? member.fullName[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 32,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.fullName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha:0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              member.relation,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information
                    MemberDetailSection(
                      title: 'Basic Information',
                      icon: Icons.person,
                      children: [
                        MemberDetailRow(label: 'Gender', value: member.gender, icon: Icons.wc),
                        MemberDetailRow(
                          label: 'Date of Birth',
                          value: '${member.dateOfBirth.day}/${member.dateOfBirth.month}/${member.dateOfBirth.year}',
                          icon: Icons.cake,
                        ),
                        MemberDetailRow(
                          label: 'Age',
                          value: '${member.age} years',
                          icon: Icons.calendar_today,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Medical Information
                    MemberDetailSection(
                      title: 'Medical Information',
                      icon: Icons.local_hospital,
                      children: [
                        if (member.bloodGroup != null)
                          MemberDetailRow(
                            label: 'Blood Group',
                            value: member.bloodGroup!,
                            icon: Icons.water_drop,
                          ),
                        if (member.knownAllergies.isNotEmpty)
                          MemberDetailRow(
                            label: 'Known Allergies',
                            value: member.knownAllergies.join(', '),
                            icon: Icons.warning_amber_rounded,
                          ),
                        if (member.chronicConditions.isNotEmpty)
                          MemberDetailRow(
                            label: 'Chronic Conditions',
                            value: member.chronicConditions.join(', '),
                            icon: Icons.medical_information,
                          ),
                        if (member.bloodGroup == null &&
                            member.knownAllergies.isEmpty &&
                            member.chronicConditions.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'No medical information available',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Insurance Information
                    if (member.insuranceName != null || member.tpaName != null)
                      MemberDetailSection(
                        title: 'Insurance Information',
                        icon: Icons.shield,
                        children: [
                          if (member.insuranceName != null)
                            MemberDetailRow(
                              label: 'Insurance Name',
                              value: member.insuranceName!,
                              icon: Icons.business,
                            ),
                          if (member.tpaName != null)
                            MemberDetailRow(
                              label: 'TPA Name',
                              value: member.tpaName!,
                              icon: Icons.local_hospital,
                            ),
                        ],
                      ),

                    if (member.insuranceName != null || member.tpaName != null)
                      const SizedBox(height: 20),

                    // Emergency & Additional Info
                    MemberDetailSection(
                      title: 'Emergency & Additional Info',
                      icon: Icons.phone_in_talk,
                      children: [
                        MemberDetailRow(
                          label: 'Phone Number',
                          value: member.phoneNumber,
                          icon: Icons.phone,
                        ),
                        if (member.emergencyContact != null)
                          MemberDetailRow(
                            label: 'Emergency Contact',
                            value: member.emergencyContact!,
                            icon: Icons.phone,
                          ),
                        if (member.healthId != null)
                          MemberDetailRow(
                            label: 'ABHA ID',
                            value: member.healthId!,
                            icon: Icons.credit_card,
                          ),
                        MemberDetailRow(
                          label: 'Date Added',
                          value: '${member.dateAdded.day}/${member.dateAdded.month}/${member.dateAdded.year}',
                          icon: Icons.event,
                        ),
                        if (member.emergencyContact == null &&
                            member.healthId == null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'No contact information available',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}