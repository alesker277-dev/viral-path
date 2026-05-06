import 'package:flutter/material.dart';
import '../services/activity_tracker.dart';

class SleepDetailScreen extends StatefulWidget {
  const SleepDetailScreen({super.key});

  @override
  State<SleepDetailScreen> createState() => _SleepDetailScreenState();
}

class _SleepDetailScreenState extends State<SleepDetailScreen> {
  final List<Map<String, dynamic>> pastSleepData = [];

  String _formatTime(int totalMinutes) {
    int hours = totalMinutes ~/ 60;
    int minutes = totalMinutes % 60;
    return "${hours}s ${minutes}d";
  }

  void _showEditGoalDialog() {
    // Saat daxil etmək üçün controller
    TextEditingController goalController = TextEditingController(
      text: (ActivityTracker.sleepGoalMinutes / 60).toStringAsFixed(1)
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Yuxu hədəfini dəyiş", style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: goalController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: "Hədəf (saatla, məs: 8.5)",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              prefixIcon: const Icon(Icons.bedtime),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Ləğv et", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5E5CE6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (goalController.text.isNotEmpty) {
                  double hours = double.tryParse(goalController.text) ?? 8.0;
                  // ActivityTracker-dəki yeni metodu çağırırıq (Yaddaşa yazır)
                  await ActivityTracker.updateSleepGoal((hours * 60).toInt());
                  setState(() {}); // UI-nı yenilə
                }
                if (mounted) Navigator.pop(context);
              },
              child: const Text("Yadda saxla", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Yuxu Analizi", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 22)),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: ActivityTracker.isSleepingNotifier,
        builder: (context, isSleeping, _) {
          return ValueListenableBuilder<int>(
            valueListenable: ActivityTracker.sleepMinutesNotifier,
            builder: (context, sleepMins, _) {
              double progress = ActivityTracker.sleepGoalMinutes > 0 
                  ? (sleepMins / ActivityTracker.sleepGoalMinutes).clamp(0.0, 1.0) 
                  : 0.0;
              
              int deepSleep = (sleepMins * 0.25).toInt();
              int lightSleep = (sleepMins * 0.60).toInt();
              int awakeTime = (sleepMins * 0.15).toInt();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildMainProgress(sleepMins, progress, isSleeping),
                    const SizedBox(height: 30),
                    
                    // BAŞLAT / BİTİR DÜYMƏSİ
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: () => ActivityTracker.toggleSleep(),
                          icon: Icon(isSleeping ? Icons.stop_circle : Icons.play_circle_fill, color: Colors.white),
                          label: Text(isSleeping ? "Yuxunu Bitir" : "Yuxunu Başlat", 
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSleeping ? Colors.redAccent : const Color(0xFF5E5CE6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    _buildSleepStages(deepSleep, lightSleep, awakeTime),
                    const SizedBox(height: 30),
                    _buildHistorySection(sleepMins),
                  ],
                ),
              );
            },
          );
        }
      ),
    );
  }

  Widget _buildMainProgress(int sleepMins, double progress, bool isSleeping) {
    int hours = sleepMins ~/ 60;
    int minutes = sleepMins % 60;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: CircularProgressIndicator(
                value: isSleeping ? null : progress, // Yatarkən sonsuz fırlansın (təqib effekti)
                strokeWidth: 16,
                backgroundColor: Colors.white,
                color: isSleeping ? Colors.orange : const Color(0xFF5E5CE6),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              children: [
                Icon(
                  isSleeping ? Icons.bedtime : Icons.nights_stay, 
                  color: const Color(0xFF5E5CE6), 
                  size: 30
                ),
                const SizedBox(height: 5),
                isSleeping 
                  ? const Text("Yatır...", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text("$hours", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
                        const Text("s ", style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("$minutes", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
                        const Text("d", style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        GestureDetector(
          onTap: _showEditGoalDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
              ]
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.track_changes, size: 18, color: Colors.blueGrey),
                const SizedBox(width: 8),
                Text("Hədəf: ${_formatTime(ActivityTracker.sleepGoalMinutes)}", 
                  style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 16, color: Colors.blueGrey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSleepStages(int deep, int light, int awake) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Yuxu fazaları (Təxmini)", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 20),
            _stageRow("Dərin yuxu", _formatTime(deep), const Color(0xFF3B3A82), 1.0),
            const SizedBox(height: 15),
            _stageRow("Yüngül yuxu", _formatTime(light), const Color(0xFF7A79D8), 0.7),
            const SizedBox(height: 15),
            _stageRow("Oyaq", _formatTime(awake), const Color(0xFFFF9F0A), 0.3),
          ],
        ),
      ),
    );
  }

  Widget _stageRow(String label, String time, Color color, double widthFactor) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        Expanded(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: widthFactor,
            child: Container(
              height: 12,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 60,
          child: Text(time, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildHistorySection(int currentSleepMins) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(35), topRight: Radius.circular(35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Statistika", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 20),
          _historyItem("Bu gecə", currentSleepMins, ActivityTracker.sleepGoalMinutes),
        ],
      ),
    );
  }

  Widget _historyItem(String day, int mins, int goal) {
    double prg = goal > 0 ? (mins / goal).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(day, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(prg >= 1.0 ? "Mükəmməl yuxu!" : "Hədəfə çatılmayıb", 
                style: TextStyle(color: prg >= 1.0 ? Colors.green : Colors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          Text(_formatTime(mins), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        ],
      ),
    );
  }
}