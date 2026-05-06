import 'package:flutter/material.dart';
import '../services/activity_tracker.dart';
import 'steps_detail_screen.dart'; 
import 'sleep_detail_screen.dart'; // Yuxu ekranını əlavə etdik
import 'translations.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  // Naviqasiya məntiqi
  void _navigateToDetail(BuildContext context, String routeName) {
    if (routeName == "StepsDetail") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const StepsDetailScreen()),
      );
    } else if (routeName == "SleepDetail") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SleepDetailScreen()),
      );
    } else {
      debugPrint("Naviqasiya hədəfi: $routeName (Hazırlanır)");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),
      appBar: AppBar(
        title: Text(
          Transitions.tr('summary_title'),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.black),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // ADDIM KARTI
            ValueListenableBuilder<int>(
              valueListenable: ActivityTracker.stepsNotifier,
              builder: (context, steps, _) {
                return _buildMainHeartCard(
                  context: context,
                  steps: steps,
                  goal: ActivityTracker.dailyStepGoal,
                );
              },
            ),
            const SizedBox(height: 12),

            // YUXU KARTI
            ValueListenableBuilder<bool>(
  valueListenable: ActivityTracker.isSleepingNotifier,
  builder: (context, isSleeping, _) {
    return _buildMetricTile(
      context: context,
      title: "Yuxu Statusu",
      value: isSleeping ? "Yatır..." : "${ActivityTracker.sleepHoursNotifier.value} saat",
      status: isSleeping ? "Aktiv" : "Bitib",
      icon: Icons.nightlight_round,
      iconColor: isSleeping ? Colors.orange : Colors.indigo,
      route: "SleepDetail",
                );
              },
            ),
            const SizedBox(height: 12),

            // SU KARTI
            ValueListenableBuilder<double>(
              valueListenable: ActivityTracker.waterIntakeNotifier,
              builder: (context, water, _) {
                return _buildMetricTile(
                  context: context,
                  title: Transitions.tr('water_intake'),
                  value: water.toStringAsFixed(1),
                  unit: " / 2.0 L",
                  icon: Icons.local_drink_rounded,
                  iconColor: const Color(0xFF007AFF),
                  showAdd: true,
                  onAdd: () => ActivityTracker.addWater(0.25),
                  route: "WaterDetail",
                );
              },
            ),
            const SizedBox(height: 12),

            // ÇƏKİ KARTI (ARTIQ DİNAMİKDİR)
            ValueListenableBuilder<double>(
              valueListenable: ActivityTracker.weightNotifier,
              builder: (context, weight, _) {
                return _buildMetricTile(
                  context: context,
                  title: "Çəki",
                  value: weight.toString(), // Artıq weightNotifier-dən gələn dəyəri oxuyur
                  unit: " kg",
                  icon: Icons.monitor_weight_rounded,
                  iconColor: const Color(0xFF30D158),
                  route: "WeightDetail",
                );
              },
            ),
            const SizedBox(height: 12),

            // AI COACH MESAJI
            ValueListenableBuilder<String>(
              valueListenable: ActivityTracker.aiHealthCoachNotifier,
              builder: (context, advice, _) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.blueAccent, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          advice,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.blueGrey),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- Köməkçi Widgetlər (Metodlar) ---

  Widget _buildMainHeartCard({required BuildContext context, required int steps, required int goal}) {
    double progress = (steps / goal).clamp(0.0, 1.0);
    // Addım başına kalori hesabı (ActivityTracker-dəki formula ilə uyğun)
    String calories = (steps * (ActivityTracker.weightNotifier.value * 0.0008)).toStringAsFixed(0);
    String minutes = (steps / 100).toInt().toString();

    return GestureDetector(
      onTap: () => _navigateToDetail(context, "StepsDetail"),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildClassicStat(Icons.directions_run_rounded, "$steps", "steps", Colors.greenAccent.shade700),
                    const SizedBox(height: 14),
                    _buildClassicStat(Icons.access_time_filled_rounded, minutes, "min", Colors.lightBlueAccent),
                    const SizedBox(height: 14),
                    _buildClassicStat(Icons.local_fire_department_rounded, calories, "kcal", Colors.pinkAccent),
                  ],
                ),
                _buildSamsungHeartRing(progress),
              ],
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("$steps / $goal steps",
                    style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600, fontSize: 13)),
                Text("${(progress * 100).toInt()}%",
                    style: TextStyle(color: Colors.greenAccent.shade700, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: const Color(0xFFF1F3F6),
                color: const Color(0xFF30D158),
                minHeight: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassicStat(IconData icon, String value, String unit, Color color) {
    return Row(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(width: 10),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
        const SizedBox(width: 4),
        Text(unit, style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSamsungHeartRing(double progress) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 110,
          height: 110,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 12,
            backgroundColor: const Color(0xFFF1F3F6),
            color: const Color(0xFF30D158),
            strokeCap: StrokeCap.round,
          ),
        ),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Colors.greenAccent, Colors.blueAccent, Colors.pinkAccent],
          ).createShader(bounds),
          child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 35),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required BuildContext context,
    required String title,
    required String value,
    String unit = "",
    String? status,
    required IconData icon,
    required Color iconColor,
    bool showAdd = false,
    VoidCallback? onAdd,
    required String route,
  }) {
    return InkWell(
      onTap: () => _navigateToDetail(context, route),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(unit, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                      if (status != null) ...[
                        const SizedBox(width: 8),
                        Text(status, style: TextStyle(fontSize: 12, color: iconColor, fontWeight: FontWeight.bold)),
                      ]
                    ],
                  ),
                ],
              ),
            ),
            if (showAdd)
              IconButton(icon: const Icon(Icons.add_circle, color: Color(0xFF007AFF), size: 28), onPressed: onAdd)
            else
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}