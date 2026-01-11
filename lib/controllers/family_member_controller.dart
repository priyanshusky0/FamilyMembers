import 'package:get/get.dart';
import '../models/family_members.dart';
import '../services/family_storage_service.dart';
import '../services/invite_service.dart';

class FamilyMemberController extends GetxController {
  final FamilyStorageService _storageService = FamilyStorageService();
  final InviteService _inviteService = InviteService();

  // Observable list of family members
  final RxList<FamilyMember> familyMembers = <FamilyMember>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFamilyMembers();
  }

  /// Load all family members from storage
  Future<void> loadFamilyMembers() async {
    try {
      isLoading.value = true;
      final membersJson = await _storageService.getFamilyMembers();
      familyMembers.value = membersJson
          .map((json) => FamilyMember.fromJson(json))
          .toList();
    } catch (e) {
      print('Error loading family members: $e');
      Get.snackbar(
        'Error',
        'Failed to load family members',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Add a new family member
  Future<bool> addFamilyMember(Map<String, dynamic> memberData) async {
    try {
      // Generate invite code if not present
      if (!memberData.containsKey('inviteCode') || memberData['inviteCode'] == null) {
        memberData['inviteCode'] = _inviteService.generateInviteCode();
      }
      
      final success = await _storageService.addFamilyMember(memberData);
      if (success) {
        await loadFamilyMembers();
        Get.snackbar(
          'Success',
          'Family member added successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding family member: $e');
      Get.snackbar(
        'Error',
        'Failed to add family member',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Update an existing family member
  Future<bool> updateFamilyMember(Map<String, dynamic> memberData) async {
    try {
      final success = await _storageService.updateFamilyMember(memberData);
      if (success) {
        await loadFamilyMembers();
        Get.snackbar(
          'Success',
          'Family member updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating family member: $e');
      Get.snackbar(
        'Error',
        'Failed to update family member',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Delete a family member
  Future<bool> deleteFamilyMember(String memberId) async {
    try {
      final success = await _storageService.deleteFamilyMember(memberId);
      if (success) {
        await loadFamilyMembers();
        Get.snackbar(
          'Success',
          'Member deleted',
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting family member: $e');
      Get.snackbar(
        'Error',
        'Failed to delete member',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Send SMS invite
  Future<void> sendSMSInvite(FamilyMember member, String phoneNumber) async {
    try {
      final success = await _inviteService.sendSMSInvite(
        phoneNumber: phoneNumber,
        memberName: member.fullName,
        relation: member.relation,
        inviteCode: member.inviteCode,
      );

      if (success) {
        Get.snackbar(
          'Success',
          'SMS app opened with invite message',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Error',
          'Could not open SMS app',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print('Error sending SMS invite: $e');
      Get.snackbar(
        'Error',
        'Failed to send SMS invite',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Share invite
  Future<void> shareInvite(FamilyMember member) async {
    try {
      await _inviteService.shareInvite(
        memberName: member.fullName,
        relation: member.relation,
        inviteCode: member.inviteCode,
      );
    } catch (e) {
      print('Error sharing invite: $e');
      Get.snackbar(
        'Error',
        'Failed to share invite',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Get QR code data for a member
  String getQRCodeData(FamilyMember member) {
    return _inviteService.getQRCodeData(
      inviteCode: member.inviteCode,
      memberName: member.fullName,
      relation: member.relation,
    );
  }

  /// Mark invite as accepted
  Future<void> acceptInvite(String memberId) async {
    try {
      final member = familyMembers.firstWhere((m) => m.id == memberId);
      final updatedData = member.toJson();
      updatedData['isInvitePending'] = false;
      await updateFamilyMember(updatedData);
    } catch (e) {
      print('Error accepting invite: $e');
    }
  }
}
