import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FamilyStorageService {
  static const String _familyMembersKey = 'family_members';

  Future<List<Map<String, dynamic>>> getFamilyMembers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? familyMembersJson = prefs.getString(_familyMembersKey);

    if (familyMembersJson == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(familyMembersJson);
    return decoded.map((item) => item as Map<String, dynamic>).toList();
  }

  Future<bool> addFamilyMember(Map<String, dynamic> member) async {
    try {
      final members = await getFamilyMembers();
      members.add(member);
      return await _saveFamilyMembers(members);
    } catch (e) {
      print('Error adding family member: $e');
      return false;
    }
  }

  Future<bool> deleteFamilyMember(String memberId) async {
    try {
      final members = await getFamilyMembers();
      members.removeWhere((m) => m['id'] == memberId);
      return await _saveFamilyMembers(members);
    } catch (e) {
      print('Error deleting family member: $e');
      return false;
    }
  }

  Future<bool> updateFamilyMember(Map<String, dynamic> updatedMember) async {
    try {
      final members = await getFamilyMembers();
      final index = members.indexWhere((m) => m['id'] == updatedMember['id']);
      
      if (index != -1) {
        members[index] = updatedMember;
        return await _saveFamilyMembers(members);
      }
      
      return false;
    } catch (e) {
      print('Error updating family member: $e');
      return false;
    }
  }

  Future<bool> _saveFamilyMembers(List<Map<String, dynamic>> members) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String jsonString = jsonEncode(members);
      return await prefs.setString(_familyMembersKey, jsonString);
    } catch (e) {
      print('Error saving family members: $e');
      return false;
    }
  }
}