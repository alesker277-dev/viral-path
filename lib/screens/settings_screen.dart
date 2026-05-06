import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart'; 
import 'translations.dart'; 
// Əgər ActivityTracker buradadırsa, import et ki, hədəfi dərhal yeniləyə bilsin
// import '../services/activity_tracker.dart'; 

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  int stepGoal = 10000; // Varsayılan hədəf

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  void _loadCurrentSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      notifications = prefs.getBool('notifications') ?? true;
      stepGoal = prefs.getInt('step_goal') ?? 10000;
    });
  }

  void _toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
    
    themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
    if (mounted) setState(() {});
  }

  void _changeLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', langCode);
    
    localeNotifier.value = Locale(langCode);

    if (!mounted) return; 
    Navigator.pop(context);
    setState(() {});
  }

  // YENİ: Addım Hədəfini Dəyişmək üçün Dialog
  void _showStepGoalDialog() {
    TextEditingController controller = TextEditingController(text: stepGoal.toString());
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(Transitions.tr('add_goal') ?? 'Gündəlik Hədəf'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Məsələn: 10000",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              filled: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(Transitions.tr('cancel') ?? 'Ləğv et', style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0065FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                int newGoal = int.tryParse(controller.text) ?? 10000;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('step_goal', newGoal);
                
                // ActivityTracker.dailyStepGoal = newGoal; // Əgər servisi bağlamısansa aktiv et
                
                setState(() => stepGoal = newGoal);
                if (mounted) Navigator.pop(context);
              },
              child: Text(Transitions.tr('save') ?? 'Yadda Saxla', style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // YENİ: Məlumatları Sıfırlamaq (Reset) üçün Xəbərdarlıq Pəncərəsi
  void _showResetDataDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 10),
              Text('Məlumatları Sıfırla'),
            ],
          ),
          content: const Text('Bütün atdığınız addımlar və yandırılan kalorilər sıfırlanacaq. Əminsiniz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Xeyr'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('total_steps', 0);
                await prefs.setDouble('water_intake', 0.0);
                // ActivityTracker.stepsNotifier.value = 0; // Servisdə də sıfırlamaq üçün
                
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Məlumatlar uğurla sıfırlandı!'), backgroundColor: Colors.green),
                  );
                }
              },
              child: const Text('Bəli, Sıfırla', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // YENİ: Gözəl "Haqqımızda" Pəncərəsi
  void _showAboutDialogCustom() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.health_and_safety, size: 60, color: Color(0xFF0065FF)),
                const SizedBox(height: 15),
                const Text("VitalPath", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text("Versiya 1.0.0", style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 15),
                const Text(
                  "Bu tətbiq sağlamlıq və fəaliyyət izlənməsi üçün xüsusi olaraq inkişaf etdirilmişdir.",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0065FF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Bağla", style: TextStyle(color: Colors.white)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = themeNotifier.value == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(Transitions.tr('settings'), style: const TextStyle(fontWeight: FontWeight.w600)), 
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      // BouncingScrollPhysics səhifəni daha axıcı və modern edir
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          _buildSectionHeader(Transitions.tr('Ümumi')),
          
          Card(
            elevation: 0,
            color: isDark ? Colors.grey[900] : Colors.grey[100],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(Transitions.tr('notifications'), style: const TextStyle(fontWeight: FontWeight.w500)),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.notifications_active, color: Color(0xFF0065FF)),
                  ),
                  value: notifications,
                  activeColor: const Color(0xFF0065FF),
                  onChanged: (val) async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('notifications', val);
                    setState(() => notifications = val);
                  },
                ),
                Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[300], indent: 60, endIndent: 20),
                SwitchListTile(
                  title: Text(Transitions.tr('dark_mode'), style: const TextStyle(fontWeight: FontWeight.w500)),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(isDark ? Icons.nightlight_round : Icons.wb_sunny, color: Colors.purple),
                  ),
                  value: isDark,
                  activeColor: Colors.purple,
                  onChanged: _toggleTheme,
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),
          _buildSectionHeader('Sağlamlıq & Hədəflər'), // Yeni bölmə
          
          Card(
            elevation: 0,
            color: isDark ? Colors.grey[900] : Colors.grey[100],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.directions_walk, color: Colors.orange),
                  ),
                  title: const Text('Gündəlik Addım Hədəfi', style: TextStyle(fontWeight: FontWeight.w500)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("$stepGoal", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(width: 5),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    ],
                  ),
                  onTap: _showStepGoalDialog,
                ),
                Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[300], indent: 60, endIndent: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.delete_sweep, color: Colors.red),
                  ),
                  title: const Text('Məlumatları Sıfırla', style: TextStyle(fontWeight: FontWeight.w500)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: _showResetDataDialog,
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),
          _buildSectionHeader(Transitions.tr('Sistem')),
          
          Card(
            elevation: 0,
            color: isDark ? Colors.grey[900] : Colors.grey[100],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.language, color: Colors.green),
                  ),
                  title: Text(Transitions.tr('language'), style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(localeNotifier.value.languageCode.toUpperCase(), style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 5),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    ],
                  ),
                  onTap: _showLanguagePicker,
                ),
                Divider(height: 1, color: isDark ? Colors.grey[800] : Colors.grey[300], indent: 60, endIndent: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.teal.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.info_outline, color: Colors.teal),
                  ),
                  title: Text(Transitions.tr('about'), style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: _showAboutDialogCustom,
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Arxaplanı şəffaf edirik ki, containerin radiusu görünsün
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 15),
              // Üst hissədəki kiçik tutacaq xətt (iOS stili)
              Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 15),
              const Text("Dil Seçimi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _langOption("Azərbaycan", "az"),
              _langOption("Türkçe", "tr"),
              _langOption("English", "en"),
              _langOption("Русский", "ru"),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _langOption(String name, String code) {
    bool isSelected = localeNotifier.value.languageCode == code;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 30),
      title: Text(name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing: isSelected 
        ? const Icon(Icons.check_circle, color: Color(0xFF0065FF), size: 26) 
        : const Icon(Icons.circle_outlined, color: Colors.grey, size: 26),
      onTap: () => _changeLanguage(code),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 8, top: 10),
      child: Text(
        title.toUpperCase(), 
        style: TextStyle(color: Colors.grey[600], fontSize: 13, letterSpacing: 1.2, fontWeight: FontWeight.bold),
      ),
    );
  }
}