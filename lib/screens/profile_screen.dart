import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Yaddaş üçün lazımdır
import 'auth_screen.dart';
import 'activity_history_screen.dart';
import 'health_data_screen.dart';
import 'settings_screen.dart';
import 'translations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userEmail = "..."; // Başlanğıc dəyər

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Ekran açılanda məlumatları gətir
  }

  // Məlumatları telefonun yaddaşından (Shared Preferences) oxuyan funksiya
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Əgər yaddaşda email yoxdursa "Qonaq" yazısını göstər
      userEmail = prefs.getString('user_email') ?? "Guest User";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Transitions.tr('profile')),
        centerTitle: true,
        automaticallyImplyLeading: false, 
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Profil şəkli
          const CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFFF0F2F5),
            child: Icon(Icons.person, size: 50, color: Color(0xFF0065FF)),
          ),
          const SizedBox(height: 15),
          
          // ARTIQ DİNAMİKDİR: Hər kəs öz emailini görəcək
          Text(
            userEmail, 
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          
          const SizedBox(height: 30),

          _profileItem(
            context, 
            Icons.history, 
            Transitions.tr('history'), 
            const ActivityHistoryScreen()
          ),
          _profileItem(
            context, 
            Icons.favorite_outline, 
            Transitions.tr('health_data'), 
            const HealthDataScreen()
          ),
          _profileItem(
            context, 
            Icons.settings_outlined, 
            Transitions.tr('settings'), 
            const SettingsScreen()
          ),
          
          const Spacer(),

          // Çıxış Düyməsi
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                onPressed: () async {
                  // Çıxış edəndə yaddaşı təmizlə ki, başqası girəndə köhnə email qalmasın
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear(); 

                  if (!mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                    (route) => false,
                  );
                },
                child: Text(
                  Transitions.tr('logout'),
                  style: const TextStyle(
                    color: Colors.white, 
                    fontSize: 16, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileItem(BuildContext context, IconData icon, String title, Widget targetScreen) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          // withValues əvəzinə daha stabil olan withOpacity istifadə edin (SDK versiyası üçün)
          color: const Color(0xFF0065FF).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF0065FF), size: 24),
      ),
      title: Text(
        title, 
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (context) => targetScreen)
        );
      },
    );
  }
}