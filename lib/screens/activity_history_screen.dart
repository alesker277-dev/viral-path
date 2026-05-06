import 'package:flutter/material.dart';
import 'translations.dart'; // Eyni qovluqda olduqları üçün '../' silindi
import '../services/activity_tracker.dart';

class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          Transitions.tr('history'), 
          style: const TextStyle(fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: ActivityTracker.stepsNotifier,
        builder: (context, totalSteps, _) {
          return ListView(
            padding: const EdgeInsets.all(15),
            children: [
              _buildLiveStatsCard(),
              const SizedBox(height: 20),
              _buildSectionHeader(Transitions.tr('past_activities')),
              
              _buildActivityCard(
                title: Transitions.tr('daily_goal'),
                distance: "${ActivityTracker.distanceNotifier.value.toStringAsFixed(2)} km",
                duration: "Canlı",
                time: "İndi",
                date: "Bu gün",
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLiveStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0065FF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            // withOpacity əvəzinə withValues istifadə edildi
            color: Colors.blue.withValues(alpha: 0.3), 
            blurRadius: 10, 
            offset: const Offset(0, 5)
          )
        ],
      ),
      child: Column(
        children: [
          const Text("Ümumi Addım", style: TextStyle(color: Colors.white70, fontSize: 16)),
          Text(
            "${ActivityTracker.stepsNotifier.value}",
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const Divider(color: Colors.white24, height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniStat("${ActivityTracker.activeCaloriesNotifier.value.toStringAsFixed(0)} kcal", Icons.local_fire_department),
              _miniStat("${ActivityTracker.distanceNotifier.value.toStringAsFixed(1)} km", Icons.location_on),
            ],
          )
        ],
      ),
    );
  }

  Widget _miniStat(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildActivityCard({required String title, required String distance, required String duration, required String time, required String date}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        // withOpacity əvəzinə withValues istifadə edildi
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE6F0FF),
          child: Icon(Icons.directions_run, color: Color(0xFF0065FF)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("$date • $distance • $duration"),
        trailing: Text(time, style: const TextStyle(color: Colors.grey)),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}