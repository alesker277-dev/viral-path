import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/activity_tracker.dart'; // Fayl yolunun düzgünlüyündən əmin ol

class HealthDataScreen extends StatefulWidget {
  const HealthDataScreen({super.key});

  @override
  State<HealthDataScreen> createState() => _HealthDataScreenState();
}

class _HealthDataScreenState extends State<HealthDataScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _bloodController = TextEditingController();
  final TextEditingController _waterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadHealthData();
  }

  // Yaddaşdan məlumatları yükləyirik
  Future<void> _loadHealthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _heightController.text = prefs.getString('user_height') ?? "170";
        _weightController.text = prefs.getString('user_weight') ?? "45";
        _bloodController.text = prefs.getString('user_blood') ?? "A Rh+";
        _waterController.text = prefs.getString('user_water') ?? "2.5";
      });
    } catch (e) {
      debugPrint("Məlumat yükləmə xətası: $e");
    }
  }

  Future<void> _saveHealthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      String weightStr = _weightController.text.trim();
      String heightStr = _heightController.text.trim();

      if (weightStr.isEmpty || heightStr.isEmpty) {
        _showSnackBar("Məlumatları tam doldurun!", Colors.orange);
        return;
      }

      // 1. SharedPreferences-ə yazırıq
      await prefs.setString('user_height', heightStr);
      await prefs.setString('user_weight', weightStr);
      await prefs.setString('user_blood', _bloodController.text);
      await prefs.setString('user_water', _waterController.text);

      // 2. Təhlükəsiz Yeniləmə (Chrome-da çökməməsi üçün)
      double? newWeight = double.tryParse(weightStr);
      int? newHeight = int.tryParse(heightStr);

      // Buradakı yoxlama ağ ekranın qarşısını alır
      if (newWeight != null) {
        try {
          // Əgər ActivityTracker hələ init olmayıbsa xəta verməsin deyə yoxlayırıq
          ActivityTracker.weightNotifier.value = newWeight;
        } catch (e) {
           debugPrint("Notifier hələ hazır deyil, amma məlumat yaddaşa yazıldı.");
        }
      }

      if (newHeight != null) {
        ActivityTracker.userHeight = newHeight;
      }

      // 3. Ekranı bağlamaq
      if (mounted) {
        _showSnackBar("Məlumatlar yeniləndi!", Colors.green);
        
        // Chrome-da Navigator bəzən ilişir, 500ms gözləmək yaxşıdır
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      debugPrint("Kritik xəta: $e");
      _showSnackBar("Sistem xətası: $e", Colors.red);
    }
  }

  // SnackBar göstərmək üçün köməkçi metod
  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Profil Məlumatları", 
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInputRow("Boy (sm)", _heightController, Icons.height),
            _buildInputRow("Çəki (kq)", _weightController, Icons.monitor_weight_outlined),
            _buildInputRow("Qan Qrupu", _bloodController, Icons.bloodtype_outlined),
            _buildInputRow("Gündəlik Su Hədəfi (L)", _waterController, Icons.water_drop_outlined),
            
            const SizedBox(height: 30),

            GestureDetector(
              onTap: _saveHealthData,
              child: Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0065FF), Color(0xFF0045FF)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0065FF).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: const Center(
                  child: Text(
                    "MƏLUMATLARI YENİLƏ",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(String label, TextEditingController controller, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF0065FF).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF0065FF), size: 20),
        ),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
        subtitle: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.only(top: 5),
          ),
        ),
      ),
    );
  }
}