import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent first-launch onboarding state.
///
/// Two SharedPreferences keys:
///   * `onboarding_completed_v1` — bool. Set true on reaching the final page
///     OR when the user explicitly taps "Skip onboarding". Bump the suffix
///     (`_v2`, …) the next time the onboarding flow itself changes
///     materially so existing users re-onboard.
///   * `user_profile_v1` — JSON-encoded [UserProfile]. Always optional; the
///     name field may be null / empty when the student preferred not to
///     share or skipped that page entirely.
class OnboardingState {
  OnboardingState._();

  static const String _key = 'onboarding_completed_v1';
  static const String _userKey = 'user_profile_v1';

  static Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> markCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  static Future<UserProfile?> readProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(json);
    } catch (e) {
      debugPrint('[onboarding] corrupt profile: $e');
      return null;
    }
  }

  static Future<void> writeProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(profile.toJson()));
  }
}

/// Lightweight, optional self-identification captured during onboarding.
///
/// Both [firstName] and [gradeLabel] may be null; the onboarding flow
/// accepts blank entries so device-sharing students can stay anonymous.
@immutable
class UserProfile {
  const UserProfile({
    this.firstName,
    this.gradeLabel,
    required this.createdAt,
  });

  final String? firstName;
  final String? gradeLabel;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'firstName': firstName,
        'gradeLabel': gradeLabel,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(Object? v) {
      if (v is String && v.isNotEmpty) {
        return DateTime.tryParse(v) ?? DateTime.now();
      }
      return DateTime.now();
    }

    String? cleanString(Object? v) {
      if (v is! String) return null;
      final t = v.trim();
      return t.isEmpty ? null : t;
    }

    return UserProfile(
      firstName: cleanString(json['firstName']),
      gradeLabel: cleanString(json['gradeLabel']),
      createdAt: parseDate(json['createdAt']),
    );
  }
}
