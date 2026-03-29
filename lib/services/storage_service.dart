import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout_models.dart';

class StorageService {
  static const String keyWeeklyWorkouts = 'weekly_workouts';
  static const String keyHistoryLogs = 'history_logs';
  static const String keyUserProfile = 'user_profile';

  // Save the weekly templates (Mon-Sun)
  static Future<void> saveWeeklyWorkouts(Map<int, List<CustomExercise>> workouts) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Convert to JSON
    Map<String, dynamic> jsonMap = {};
    workouts.forEach((dayIndex, exercises) {
      jsonMap[dayIndex.toString()] = exercises.map((e) => e.toJson()).toList();
    });

    await prefs.setString(keyWeeklyWorkouts, jsonEncode(jsonMap));
  }

  // Load the weekly templates
  static Future<Map<int, List<CustomExercise>>> loadWeeklyWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(keyWeeklyWorkouts);
    
    // Default empty blueprint
    Map<int, List<CustomExercise>> defaultMap = {
      for (var i = 0; i < 7; i++) i: [],
    };

    if (data == null) return defaultMap;

    try {
      final Map<String, dynamic> jsonMap = jsonDecode(data);
      jsonMap.forEach((key, value) {
        int dayIndex = int.parse(key);
        List<dynamic> jsonList = value as List<dynamic>;
        defaultMap[dayIndex] = jsonList.map((e) => CustomExercise.fromJson(e)).toList();
      });
    } catch(e) {
      debugPrint("Error loading weekly workouts: $e");
    }

    return defaultMap;
  }

  // Save a completed session into history
  static Future<void> logCompletedWorkout(WorkoutHistoryLog log) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(keyHistoryLogs);
    
    List<WorkoutHistoryLog> logs = [];
    if (data != null) {
      try {
        List<dynamic> jsonList = jsonDecode(data);
        logs = jsonList.map((e) => WorkoutHistoryLog.fromJson(e)).toList();
      } catch (e) {
        debugPrint("Error reading history logs: $e");
      }
    }

    // Insert new log at the top
    logs.insert(0, log);
    
    List<dynamic> jsonListOut = logs.map((e) => e.toJson()).toList();
    await prefs.setString(keyHistoryLogs, jsonEncode(jsonListOut));
  }

  // Load history logs array
  static Future<List<WorkoutHistoryLog>> loadHistoryLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(keyHistoryLogs);
    
    if (data == null) return [];

    try {
      List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((e) => WorkoutHistoryLog.fromJson(e)).toList();
    } catch (e) {
      debugPrint("Error reading history logs: $e");
      return [];
    }
  }

  // Save user profile
  static Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUserProfile, jsonEncode(profile.toJson()));
  }

  // Load user profile
  static Future<UserProfile> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(keyUserProfile);
    
    if (data == null) return UserProfile();

    try {
      return UserProfile.fromJson(jsonDecode(data));
    } catch (e) {
      debugPrint("Error loading user profile: $e");
      return UserProfile();
    }
  }
}
