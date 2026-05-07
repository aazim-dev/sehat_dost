import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/language_provider.dart';
import '../utils/app_text.dart';
import '../database/db_helper.dart';
import '../models/user_model.dart';
import 'home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscure = true;

  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _villageController = TextEditingController();
  final _ageController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _villageController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      _showSnack(true, 'Phone aur password zaroor bharein',
          'فون اور پاس ورڈ ضرور بھریں');
      return;
    }

    final phoneRegex = RegExp(r'^03[0-9]{9}$');
    if (!phoneRegex.hasMatch(phone)) {
      _showSnack(
        true,
        'Sahi Pakistani number likhein — 03XXXXXXXXX',
        'صحیح پاکستانی نمبر لکھیں — 03XXXXXXXXX',
      );
      return;
    }

    setState(() => _isLoading = true);
    final user = await DBHelper.loginUser(phone, password);
    setState(() => _isLoading = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_phone', phone);
    if (!mounted) return;
    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(userName: user['name']),
        ),
      );
    } else {
      _showSnack(true, AppText.errorMsg, AppText.errorMsgUrdu);
    }
  }

  Future<void> _handleRegister() async {
    if (_nameController.text.isEmpty) {
      _showSnack(true, 'Naam zaroor likhein', 'نام ضرور لکھیں');
      return;
    }

    final phone = _phoneController.text.trim();
    final phoneRegex = RegExp(r'^03[0-9]{9}$');
    if (!phoneRegex.hasMatch(phone)) {
      _showSnack(
        true,
        'Pakistani number likhein — format: 03XXXXXXXXX (11 digits)',
        'پاکستانی نمبر لکھیں — مثال: 03XXXXXXXXX (11 ہندسے)',
      );
      return;
    }

    final password = _passwordController.text.trim();
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    if (password.length < 6) {
      _showSnack(
        true,
        'Password kam se kam 6 characters ka hona chahiye',
        'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے',
      );
      return;
    }
    if (!hasNumber) {
      _showSnack(
        true,
        'Password mein kam se kam 1 number hona chahiye — e.g. sehat1',
        'پاس ورڈ میں کم از کم 1 نمبر ہونا چاہیے — مثال: sehat1',
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final id = await DBHelper.registerUser(
        UserModel(
          name: _nameController.text.trim(),
          phone: phone,
          password: password,
          village: _villageController.text.trim(),
          age: int.tryParse(_ageController.text.trim()),
        ).toMap(),
      );
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (id > 0) {
        _showSnack(false, AppText.successMsg, AppText.successMsgUrdu);
        setState(() {
          _isLogin = true;
          _nameController.clear();
          _phoneController.clear();
          _passwordController.clear();
          _villageController.clear();
          _ageController.clear();
        });
      } else {
        _showSnack(true,
            'Yeh phone number pehle se registered hai',
            'یہ فون نمبر پہلے سے رجسٹرڈ ہے');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack(true, 'Error: $e', 'خرابی: $e');
    }
  }

  void _showSnack(bool isError, String en, String ur) {
    final lang = context.read<LanguageProvider>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          lang.isUrdu ? ur : en,
          style: TextStyle(
            fontFamily: lang.isUrdu ? 'JameelNoori' : null,
            fontSize: 15,
          ),
        ),
        backgroundColor:
        isError ? Colors.red.shade700 : const Color(0xFF1B8A5A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isUrdu = lang.isUrdu;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6F1),
      body: SafeArea(
        child: Directionality(
          textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              children: [
                // Language toggle
                Align(
                  alignment:
                  isUrdu ? Alignment.centerLeft : Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => lang.toggleLanguage(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B8A5A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isUrdu ? 'EN' : 'اردو',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: isUrdu ? null : 'JameelNoori',
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Logo
                Container(
                  child: Image.asset(
                    'assets/images/app_icon_transparent.png',
                    width: 90,
                    height: 90,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  isUrdu ? AppText.appNameUrdu : AppText.appName,
                  style: TextStyle(
                    fontSize: isUrdu ? 42 : 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1B8A5A),
                    fontFamily: isUrdu ? 'JameelNoori' : null,
                  ),
                ),

                const SizedBox(height: 6),

                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B8A5A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isUrdu ? AppText.taglineUrdu : AppText.tagline,
                    style: TextStyle(
                      fontSize: 13,
                      color: const Color(0xFF1B8A5A),
                      fontWeight: FontWeight.w500,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                    ),
                  ),
                ),

                const SizedBox(height: 36),

                // Main card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Toggle tabs
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6F1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            _tabBtn(
                              isUrdu ? AppText.loginTabUrdu : AppText.loginTab,
                              _isLogin,
                                  () => setState(() => _isLogin = true),
                              isUrdu,
                            ),
                            _tabBtn(
                              isUrdu
                                  ? AppText.registerTabUrdu
                                  : AppText.registerTab,
                              !_isLogin,
                                  () => setState(() => _isLogin = false),
                              isUrdu,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Name field
                      if (!_isLogin) ...[
                        _buildField(
                          controller: _nameController,
                          label: isUrdu
                              ? AppText.namefieldUrdu
                              : AppText.namefield,
                          icon: Icons.person_rounded,
                          isUrdu: isUrdu,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Phone
                      _buildField(
                        controller: _phoneController,
                        label: isUrdu
                            ? AppText.phoneFieldUrdu
                            : AppText.phoneField,
                        icon: Icons.phone_rounded,
                        keyboardType: TextInputType.phone,
                        isUrdu: isUrdu,
                        hint: '03XXXXXXXXX',
                      ),
                      // Village field
                      if (!_isLogin) ...[
                        const SizedBox(height: 16),
                        _buildField(
                          controller: _villageController,
                          label: isUrdu ? 'گاؤں / محلہ' : 'Village / Area',
                          icon: Icons.location_on_rounded,
                          isUrdu: isUrdu,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          controller: _ageController,
                          label: isUrdu ? 'عمر (سال)' : 'Age (years)',
                          icon: Icons.cake_rounded,
                          keyboardType: TextInputType.number,
                          isUrdu: isUrdu,
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Password
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontSize: 15),
                        decoration: InputDecoration(
                          labelText: isUrdu
                              ? AppText.passwordFieldUrdu
                              : AppText.passwordField,
                          labelStyle: TextStyle(
                            fontFamily: isUrdu ? 'JameelNoori' : null,
                          ),
                          prefixIcon: const Icon(
                            Icons.lock_rounded,
                            color: Color(0xFF1B8A5A),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: Colors.grey,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FBF9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF1B8A5A),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : (_isLogin ? _handleLogin : _handleRegister),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B8A5A),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : Text(
                            _isLogin
                                ? (isUrdu
                                ? AppText.loginBtnUrdu
                                : AppText.loginBtn)
                                : (isUrdu
                                ? AppText.registerBtnUrdu
                                : AppText.registerBtn),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              fontFamily: isUrdu ? 'JameelNoori' : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: () => setState(() => _isLogin = !_isLogin),
                  child: Text(
                    _isLogin
                        ? (isUrdu
                        ? 'نیا اکاؤنٹ؟ رجسٹر کریں ←'
                        : 'Naya account? Register karein →')
                        : (isUrdu
                        ? 'پہلے سے اکاؤنٹ ہے؟ لاگ ان کریں ←'
                        : 'Pehle se account hai? Login karein →'),
                    style: TextStyle(
                      color: const Color(0xFF1B8A5A),
                      fontWeight: FontWeight.w600,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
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

  Widget _tabBtn(
      String label, bool active, VoidCallback onTap, bool isUrdu) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1B8A5A) : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : const Color(0xFF1B8A5A),
              fontWeight: FontWeight.w700,
              fontSize: 15,
              fontFamily: isUrdu ? 'JameelNoori' : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isUrdu,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.ltr,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          fontFamily: isUrdu ? 'JameelNoori' : null,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF1B8A5A)),
        filled: true,
        fillColor: const Color(0xFFF8FBF9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFF1B8A5A),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}