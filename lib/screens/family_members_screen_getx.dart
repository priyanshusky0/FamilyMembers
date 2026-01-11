import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/family_members.dart';
import '../controllers/family_member_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/member_detail_widgets.dart';
import 'add_family_member_screen.dart';

class FamilyMembersScreenGetX extends StatelessWidget {
  const FamilyMembersScreenGetX({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final controller = Get.put(FamilyMemberController());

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
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        ),
        title: const Text(
          'Family Members',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Obx(() {
            if (controller.familyMembers.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha:0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${controller.familyMembers.length} members',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (controller.familyMembers.isEmpty) {
          return _buildEmptyState(controller);
        }
        
        return _buildMembersList(controller);
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMemberForm(controller),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text(
          'Add Member',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(FamilyMemberController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.group_outlined,
                size: 80,
                color: AppColors.primary.withValues(alpha:0.6),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Family Members Yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add your family members to manage their health records and send invites',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showAddMemberForm(controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.person_add),
              label: const Text(
                'Add First Member',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembersList(FamilyMemberController controller) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.familyMembers.length,
      itemBuilder: (context, index) {
        final member = controller.familyMembers[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primaryLight,
              child: Text(
                member.fullName[0].toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
            ),
            title: Text(
              member.fullName,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        member.relation,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${member.age} years',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (member.bloodGroup != null) ...[ 
                      const SizedBox(width: 8),
                      Text(
                        '• ${member.bloodGroup}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  member.gender,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
            trailing: PopupMenuButton(
              icon: Icon(Icons.more_vert, color: Colors.grey[400]),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Row(
                    children: [
                      Icon(Icons.visibility, size: 20, color: Colors.grey[700]),
                      const SizedBox(width: 12),
                      const Text('View Details'),
                    ],
                  ),
                  onTap: () {
                    Future.delayed(Duration.zero, () => _showMemberDetails(member));
                  },
                ),
                PopupMenuItem(
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20, color: Colors.grey[700]),
                      const SizedBox(width: 12),
                      const Text('Edit'),
                    ],
                  ),
                  onTap: () {
                    Future.delayed(Duration.zero, () => _editMember(member, controller));
                  },
                ),
                PopupMenuItem(
                  child: const Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  onTap: () {
                    Future.delayed(Duration.zero, () => _deleteMember(member, controller));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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
                        member.fullName[0].toUpperCase(),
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
