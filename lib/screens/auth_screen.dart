import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'email_service.dart';
import 'main_navigation.dart';
import 'translations.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLoginMode = true;
  bool isVerifying = false;
  bool isLoading = false;
  String? generatedOTP;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _passController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _showStatus(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // YADDAŞA YAZMA VƏ NAVİQASİYA (DÜZƏLDİLDİ)
  Future<void> _saveUserAndNavigate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // main.dart ilə eyni açarları istifadə edirik:
      await prefs.setString('user_email', _emailController.text.trim());
      await prefs.setString('user_name', _nameController.text.isEmpty ? "İstifadəçi" : _nameController.text.trim());
      
      // BOŞLUQ SİLDİ: 'is logged in' -> 'is_logged_in'
      await prefs.setBool('is_logged_in', true); 

      if (!mounted) return;
      
      // Bütün keçmiş səhifələri silib MainNavigation-a gedirik
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (c) => const MainNavigation()),
        (route) => false,
      );
    } catch (e) {
      _showStatus("Yaddaş xətası: $e");
    }
  }

  void _handleAction() async {
    final email = _emailController.text.trim();
    final pass = _passController.text.trim();
    final name = _nameController.text.trim();

    if (!isVerifying) {
      if (email.isEmpty || pass.isEmpty || (!isLoginMode && name.isEmpty)) {
        _showStatus(Transitions.tr('error empty fields'));
        return;
      }
      if (!RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
          .hasMatch(email)) {
        _showStatus("Düzgün email daxil edin");
        return;
      }
      if (pass.length < 6) {
        _showStatus(Transitions.tr('error short password'));
        return;
      }
    }

    setState(() => isLoading = true);
    
    try {
      if (isVerifying) {
        if (_otpController.text.trim() == generatedOTP) {
          await _saveUserAndNavigate();
        } else {
          _showStatus(Transitions.tr('error invalid otp'));
        }
      } else {
        // Professional OTP generator
        String otp = (100000 + (DateTime.now().microsecondsSinceEpoch % 900000)).toString();
        
        bool success = await EmailService.sendOTP(
          email, 
          isLoginMode ? "İstifadəçi" : name, 
          otp
        ).timeout(const Duration(seconds: 15), onTimeout: () => false);
        
        if (success) {
          setState(() {
            generatedOTP = otp;
            isVerifying = true;
          });
          _showStatus("Doğrulama kodu göndərildi", isError: false);
        } else {
          _showStatus("${Transitions.tr('error_email_failed')} (Şəbəkə xətası)");
        }
      }
    } catch (e) {
      _showStatus("Gözlənilməz xəta baş verdi");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0065FF);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                if (isVerifying)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => setState(() => isVerifying = false),
                    ),
                  ),
                
                const SizedBox(height: 20),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isVerifying ? Icons.vpn_key_rounded : Icons.person_add_rounded, 
                    size: 60, 
                    color: primaryColor
                  ),
                ),
                const SizedBox(height: 25),
                Text(
                  isVerifying 
                    ? "Kodu Daxil Edin" 
                    : (isLoginMode ? "Xoş Gəldiniz" : "Hesab Yaradın"),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 10),
                Text(
                  isVerifying ? "Emailinizə göndərilən 6 rəqəmli kodu yazın" : "VitalPath-a qoşulmaq üçün məlumatları doldurun",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 14),
                ),
                const SizedBox(height: 40),

                if (isVerifying) ...[
                  _buildInput(_otpController, "Doğrulama Kodu", Icons.lock_clock_rounded, isNumber: true),
                ] else ...[
                  if (!isLoginMode) ...[
                    _buildInput(_nameController, "Ad Soyad", Icons.person_outline_rounded),
                    const SizedBox(height: 15),
                  ],
                  _buildInput(_emailController, "Email Ünvanı", Icons.alternate_email_rounded),
                  const SizedBox(height: 15),
                  _buildInput(_passController, "Şifrə", Icons.fingerprint_rounded, isPass: true),
                ],

                const SizedBox(height: 35),
                
                isLoading 
                  ? const CircularProgressIndicator(color: primaryColor, strokeWidth: 3) 
                  : SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 0,
                        ),
                        onPressed: _handleAction, 
                        child: Text(
                          isVerifying 
                            ? "Təsdiqlə" 
                            : (isLoginMode ? "Giriş Et" : "Kodu Göndər"),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                        )
                      ),
                    ),
                
                const SizedBox(height: 20),
                if (!isVerifying)
                  TextButton(
                    onPressed: () => setState(() => isLoginMode = !isLoginMode),
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.blueGrey, fontSize: 14),
                        children: [
                          TextSpan(text: isLoginMode ? "Hesabınız yoxdur? " : "Artıq hesabınız var? "),
                          TextSpan(
                            text: isLoginMode ? "Qeydiyyat" : "Giriş",
                            style: const TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label, IconData icon, {bool isPass = false, bool isNumber = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPass,
        keyboardType: isNumber ? TextInputType.number : (isPass ? TextInputType.text : TextInputType.emailAddress),
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.blueGrey, fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF0065FF), size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }
}