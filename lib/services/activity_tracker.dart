import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class ActivityTracker {
  // --- NOTIFIERS ---
  static ValueNotifier<int> stepsNotifier = ValueNotifier(0);
  static ValueNotifier<double> activeCaloriesNotifier = ValueNotifier(0.0);
  static ValueNotifier<double> totalBurnedCaloriesNotifier = ValueNotifier(0.0);
  static ValueNotifier<double> distanceNotifier = ValueNotifier(0.0);
  static ValueNotifier<double> waterIntakeNotifier = ValueNotifier(0.0);
  
  // YUXU (Xətaların həlli buradadır)
  static ValueNotifier<bool> isSleepingNotifier = ValueNotifier(false);
  static ValueNotifier<double> sleepHoursNotifier = ValueNotifier(0.0);
  static ValueNotifier<int> sleepMinutesNotifier = ValueNotifier(0); // Əlavə edildi
  static ValueNotifier<String> sleepStatusNotifier = ValueNotifier("Oyaq");
  static ValueNotifier<int> sleepQualityNotifier = ValueNotifier(0);
  static int sleepGoalMinutes = 480; // Default 8 saat (Əlavə edildi)

  static DateTime? _sleepStartTime;
  static StreamSubscription<StepCount>? _stepSubscription;
  static int _lastKnownRawSteps = -1;

  // İSTİFADƏÇİ PROFİLİ
  static ValueNotifier<double> weightNotifier = ValueNotifier(45.0); 
  static int userHeight = 170;    
  static int userAge = 17;        
  static int dailyStepGoal = 10000;
  static ValueNotifier<String> aiHealthCoachNotifier = ValueNotifier("Analiz edilir...");

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 1. İcazə Yoxlaması
      if (await Permission.activityRecognition.request().isGranted) {
        startSensorTracking();
      }

      // 2. Gündəlik Sıfırlanma
      String todayDate = DateTime.now().toIso8601String().split('T')[0];
      String? lastDate = prefs.getString('last_opened_date');

      if (lastDate != todayDate) {
        stepsNotifier.value = 0;
        waterIntakeNotifier.value = 0.0;
        await prefs.setString('last_opened_date', todayDate);
        await prefs.setInt('total_steps', 0);
      } else {
        stepsNotifier.value = prefs.getInt('total_steps') ?? 0;
        waterIntakeNotifier.value = prefs.getDouble('water_intake') ?? 0.0;
      }

      // Yuxu məqsədini yüklə
      sleepGoalMinutes = prefs.getInt('sleep_goal_minutes') ?? 480;

      // Yuxu statusunu bərpa et
      String? startTimeStr = prefs.getString('sleep_start_time');
      if (startTimeStr != null) {
        _sleepStartTime = DateTime.parse(startTimeStr);
        isSleepingNotifier.value = true;
        sleepStatusNotifier.value = "Yuxu təqib edilir...";
      }

      sleepHoursNotifier.value = prefs.getDouble('sleep_hours') ?? 0.0;
      sleepMinutesNotifier.value = (sleepHoursNotifier.value * 60).toInt();
      weightNotifier.value = double.tryParse(prefs.getString('user_weight') ?? "45.0") ?? 45.0;

      _recalculateProfessionalMetrics();
    } catch (e) {
      debugPrint("Health Tracker Error: $e");
    }
  }

  // --- YUXU METODLARI ---
  static Future<void> toggleSleep() async {
    final prefs = await SharedPreferences.getInstance();
    if (!isSleepingNotifier.value) {
      _sleepStartTime = DateTime.now();
      isSleepingNotifier.value = true;
      sleepStatusNotifier.value = "Yuxu təqib edilir...";
      await prefs.setString('sleep_start_time', _sleepStartTime!.toIso8601String());
    } else {
      if (_sleepStartTime != null) {
        analyzeSleep(_sleepStartTime!, DateTime.now());
      }
      isSleepingNotifier.value = false;
      sleepStatusNotifier.value = "Oyaq";
      _sleepStartTime = null;
      await prefs.remove('sleep_start_time');
    }
  }

  static void analyzeSleep(DateTime fellAsleep, DateTime wokeUp) {
    Duration duration = wokeUp.difference(fellAsleep);
    double hours = duration.inMinutes / 60.0;
    
    sleepHoursNotifier.value = double.parse(hours.toStringAsFixed(1));
    sleepMinutesNotifier.value = duration.inMinutes; // Dəqiqəni yeniləyirik

    int quality = (hours >= 7 && hours <= 9) ? 95 : (hours >= 6 ? 75 : 40);
    sleepQualityNotifier.value = quality;
    _saveSleepData();
  }

  static Future<void> updateSleepGoal(int minutes) async {
    sleepGoalMinutes = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sleep_goal_minutes', minutes);
  }

  // --- DİGƏR METODLAR ---
  static void startSensorTracking() {
    if (kIsWeb) return;
    _stepSubscription?.cancel();
    _stepSubscription = Pedometer.stepCountStream.listen((StepCount event) {
      if (_lastKnownRawSteps == -1 || event.steps < _lastKnownRawSteps) {
        _lastKnownRawSteps = event.steps;
        return;
      }
      int diff = event.steps - _lastKnownRawSteps;
      if (diff > 0) {
        addSteps(diff);
        _lastKnownRawSteps = event.steps;
      }
    });
  }

  static Future<void> addSteps(int count) async {
    stepsNotifier.value += count;
    _recalculateProfessionalMetrics();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_steps', stepsNotifier.value);
  }

  static void _recalculateProfessionalMetrics() {
    activeCaloriesNotifier.value = stepsNotifier.value * (weightNotifier.value * 0.0008);
    distanceNotifier.value = (stepsNotifier.value * 0.74) / 1000;
    _generateAIHealthInsights();
  }

  static void _generateAIHealthInsights() {
    String advice = "Analiz: ";
    if (stepsNotifier.value < 5000) advice += "Hərəkət azdır. ";
    if (sleepHoursNotifier.value < 7) advice += "Yuxunu artır.";
    aiHealthCoachNotifier.value = advice;
  }

  static Future<void> _saveSleepData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('sleep_hours', sleepHoursNotifier.value);
    await prefs.setInt('sleep_quality', sleepQualityNotifier.value);
  }

  static Future<void> addWater(double liters) async {
    waterIntakeNotifier.value += liters;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('water_intake', waterIntakeNotifier.value);
  }
}