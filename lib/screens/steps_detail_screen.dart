import 'package:flutter/material.dart';
import '../services/activity_tracker.dart';

class StepsDetailScreen extends StatefulWidget {
  const StepsDetailScreen({super.key});

  @override
  State<StepsDetailScreen> createState() => _StepsDetailScreenState();
}

class _StepsDetailScreenState extends State<StepsDetailScreen> {
  // Gələcəkdə verilənlər bazasından (database) gələcək keçmiş günlərin siyahısı.
  // İndilik boşdur, ona görə də "Məlumat yoxdur" yazısı çıxacaq.
  final List<Map<String, dynamic>> pastHistoryData = []; 

  // Hədəfi dəyişmək üçün açılan pəncərə (Dialog)
  void _showEditGoalDialog() {
    TextEditingController goalController = TextEditingController(
      text: ActivityTracker.dailyStepGoal.toString()
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Hədəfi dəyiş", style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: goalController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Günlük addım hədəfi",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              prefixIcon: const Icon(Icons.flag),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Ləğv et", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF30D158),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (goalController.text.isNotEmpty) {
                  int newGoal = int.tryParse(goalController.text) ?? ActivityTracker.dailyStepGoal;
                  setState(() {
                    ActivityTracker.dailyStepGoal = newGoal; // Hədəfi yeniləyirik
                  });
                }
                Navigator.pop(context);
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
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Addımlar", 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 22)),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: ActivityTracker.stepsNotifier,
        builder: (context, steps, _) {
          double progress = ActivityTracker.dailyStepGoal > 0 
              ? (steps / ActivityTracker.dailyStepGoal).clamp(0.0, 1.0) 
              : 0.0;
          double km = steps * 0.00075; 
          int kcal = (steps * 0.04).toInt(); 
          int activeMinutes = (steps / 100).toInt();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildMainProgress(steps, progress),
                const SizedBox(height: 40),
                _buildStatRow(kcal, km, activeMinutes),
                const SizedBox(height: 40),
                _buildWeeklyChartSection(steps),
                const SizedBox(height: 30),
                _buildHistorySection(steps),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainProgress(int steps, double progress) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 16,
                backgroundColor: Colors.white,
                color: const Color(0xFF30D158),
                strokeCap: StrokeCap.round,
              ),
            ),
            Column(
              children: [
                Text("$steps", 
                  style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w900, letterSpacing: -1)),
                const Text("bugün", 
                  style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Hədəf Dəyişdirmə Düyməsi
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
                const Icon(Icons.flag, size: 18, color: Colors.blueGrey),
                const SizedBox(width: 8),
                Text("Hədəf: ${ActivityTracker.dailyStepGoal}", 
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

  Widget _buildStatRow(int kcal, double km, int mins) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statCard(Icons.local_fire_department_rounded, "$kcal", "kcal", Colors.orange),
          _statCard(Icons.location_on_rounded, km.toStringAsFixed(2), "km", Colors.blue),
          _statCard(Icons.timer_rounded, "$mins", "dəq", Colors.purple),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String val, String unit, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(height: 8),
        Text(val, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
        Text(unit, style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildWeeklyChartSection(int currentSteps) {
    // Həftənin gününü tapırıq (0 = Bazar ertəsi, 6 = Bazar)
    int todayIndex = DateTime.now().weekday - 1; 
    
    // Bütün günləri sıfırlayırıq, yalnız bugünkü günə real datanı veririk
    List<int> dynamicWeeklyData = List.filled(7, 0);
    dynamicWeeklyData[todayIndex] = currentSteps;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Həftəlik fəaliyyət", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 25),
          Container(
            height: 160,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                double hFactor = ActivityTracker.dailyStepGoal > 0 
                    ? (dynamicWeeklyData[index] / ActivityTracker.dailyStepGoal).clamp(0.05, 1.0) 
                    : 0.05; // 0.05 qoyuruq ki, sıfır olanda belə kiçik bir nöqtə görünsün
                
                bool isGoalMet = dynamicWeeklyData[index] >= ActivityTracker.dailyStepGoal && dynamicWeeklyData[index] > 0;
                bool isToday = index == todayIndex;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 14,
                      height: 100 * hFactor,
                      decoration: BoxDecoration(
                        color: isGoalMet ? const Color(0xFF30D158) : (isToday ? Colors.blue.shade300 : const Color(0xFFE5E5EA)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(["B", "B.e", "Ç", "Ç.a", "C", "C.a", "Ş"][index], 
                      style: TextStyle(
                        fontSize: 11, 
                        fontWeight: isToday ? FontWeight.w900 : FontWeight.bold, 
                        color: isToday ? Colors.black : Colors.grey
                      )
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(int currentSteps) {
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
          const Text("Tarixçə", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 20),
          
          // Həmişə bugünkü datanı göstəririk
          _historyItem("Bugün", currentSteps, ActivityTracker.dailyStepGoal),
          
          // Əgər keçmiş data yoxdursa "Məlumat yoxdur" göstəririk
          if (pastHistoryData.isEmpty) ...[
            const SizedBox(height: 30),
            const Center(
              child: Column(
                children: [
                  Icon(Icons.history_toggle_off, color: Colors.grey, size: 40),
                  SizedBox(height: 10),
                  Text("Hələlik keçmiş məlumat yoxdur", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            // Gələcəkdə data olanda bu hissə işləyəcək
            ...pastHistoryData.map((data) {
              return Column(
                children: [
                  _divider(),
                  _historyItem(data['date'], data['steps'], data['goal']),
                ],
              );
            }),
          ]
        ],
      ),
    );
  }

  Widget _historyItem(String day, int steps, int goal) {
    double prg = goal > 0 ? (steps / goal).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(day, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text("${(prg * 100).toInt()}% tamamlanıb", 
                style: TextStyle(color: prg >= 1.0 ? Colors.green : Colors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          Text(steps.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},'), 
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _divider() => Divider(color: Colors.grey.shade100, thickness: 1.5);
}