import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../utils/language_provider.dart';
import '../utils/app_text.dart';
import 'login_screen.dart';
import 'symptoms_screen.dart';
import 'emergency_screen.dart';
import 'profile_screen.dart';
import 'tips_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  String _getDailyTipEn() {
    final tips = [
      'Drink at least 8 glasses of water daily to stay healthy.',
      'Wash your hands before eating to prevent diseases.',
      'Sleep 7-8 hours daily for good health.',
      'Eat fresh fruits and vegetables every day.',
      'Exercise for at least 30 minutes daily.',
      'Avoid junk food and drink clean water.',
      'Visit doctor regularly for checkup.',
    ];
    final day = DateTime.now().day % tips.length;
    return tips[day];
  }

  String _getDailyTipUrdu() {
    final tips = [
      'صحت مند رہنے کے لیے روزانہ کم از کم 8 گلاس پانی پیئں۔',
      'بیماریوں سے بچنے کے لیے کھانے سے پہلے ہاتھ دھوئیں۔',
      'اچھی صحت کے لیے روزانہ 7-8 گھنٹے سوئیں۔',
      'روزانہ تازہ پھل اور سبزیاں کھائیں۔',
      'روزانہ کم از کم 30 منٹ ورزش کریں۔',
      'جنک فوڈ سے بچیں اور صاف پانی پیئں۔',
      'باقاعدگی سے ڈاکٹر سے چیک اپ کروائیں۔',
    ];
    final day = DateTime.now().day % tips.length;
    return tips[day];
  }

  Future<bool> _onBackPressed() async {
    final lang = context.read<LanguageProvider>();
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          lang.isUrdu ? AppText.exitTitleUrdu : AppText.exitTitle,
          textDirection: lang.isUrdu ? TextDirection.rtl : TextDirection.ltr,
          style: TextStyle(
            fontFamily: lang.isUrdu ? 'JameelNoori' : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          lang.isUrdu ? AppText.exitMsgUrdu : AppText.exitMsg,
          textDirection: lang.isUrdu ? TextDirection.rtl : TextDirection.ltr,
          style: TextStyle(
            fontFamily: lang.isUrdu ? 'JameelNoori' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              lang.isUrdu ? AppText.noUrdu : AppText.no,
              style: TextStyle(
                fontFamily: lang.isUrdu ? 'JameelNoori' : null,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              lang.isUrdu ? AppText.yesUrdu : AppText.yes,
              style: TextStyle(
                color: Colors.red,
                fontFamily: lang.isUrdu ? 'JameelNoori' : null,
              ),
            ),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await _onBackPressed();
        if (shouldExit && mounted) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF6F1),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1B8A5A),
          foregroundColor: Colors.white,
          title: Text(
            lang.isUrdu ? AppText.appNameUrdu : AppText.appName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: lang.isUrdu ? 'JameelNoori' : null,
              fontSize: lang.isUrdu ? 28 : 20,
              height: lang.isUrdu ? 1.8 : 1.2,
            ),
          ),
          automaticallyImplyLeading: false,
          actions: [
            // Language toggle button
            GestureDetector(
              onTap: () {
                context.read<LanguageProvider>().toggleLanguage();
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white54),
                ),
                child: Text(
                  lang.isUrdu ? 'EN' : 'اردو',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    fontFamily: lang.isUrdu ? null : 'JameelNoori',
                  ),
                ),
              ),
            ),
            // Logout button
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                      (route) => false,
                );
              },
            ),
          ],
        ),
        body: Directionality(
          textDirection: lang.isUrdu ? TextDirection.rtl : TextDirection.ltr,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Welcome card ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B8A5A), Color(0xFF0D6B45)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1B8A5A).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.isUrdu
                                  ? 'السلام علیکم 👋'
                                  : 'Assalam o Alaikum 👋',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: lang.isUrdu ? 16 : 14,
                                fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                                height: lang.isUrdu ? 1.8 : 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.userName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: lang.isUrdu ? 24 : 22,
                                fontWeight: FontWeight.bold,
                                fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                                height: lang.isUrdu ? 1.8 : 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                lang.isUrdu
                                    ? 'آج کیا مدد چاہیے؟'
                                    : 'How can I help today?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: lang.isUrdu ? 14 : 12,
                                  fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                                  height: lang.isUrdu ? 1.8 : 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Image.asset(
                        'assets/images/app_icon_transparent.png',
                        width: 80,
                        height: 80,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Features title ──
                Text(
                  lang.isUrdu ? 'خدمات' : 'Features',
                  style: TextStyle(
                    fontSize: lang.isUrdu ? 20 : 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2E),
                    fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                    height: lang.isUrdu ? 1.8 : 1.2,
                  ),
                ),

                const SizedBox(height: 14),

                // ── Feature cards — 2 columns ──
                Row(
                  children: [
                    Expanded(
                      child: _featureCard(
                        icon: Icons.search_rounded,
                        title: lang.isUrdu
                            ? AppText.symptomsTitleUrdu
                            : AppText.symptomsTitle,
                        subtitle: lang.isUrdu
                            ? AppText.symptomsSubtitleUrdu
                            : AppText.symptomsSubtitle,
                        color: const Color(0xFF0D6EFD),
                        isUrdu: lang.isUrdu,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SymptomsScreen()),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _featureCard(
                        icon: Icons.local_hospital_rounded,
                        title: lang.isUrdu
                            ? AppText.emergencyTitleUrdu
                            : AppText.emergencyTitle,
                        subtitle: lang.isUrdu
                            ? AppText.emergencySubtitleUrdu
                            : AppText.emergencySubtitle,
                        color: const Color(0xFFDC3545),
                        isUrdu: lang.isUrdu,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const EmergencyScreen()),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _featureCard(
                        icon: Icons.person_rounded,
                        title: lang.isUrdu
                            ? AppText.profileTitleUrdu
                            : AppText.profileTitle,
                        subtitle: lang.isUrdu
                            ? AppText.profileSubtitleUrdu
                            : AppText.profileSubtitle,
                        color: const Color(0xFF6F42C1),
                        isUrdu: lang.isUrdu,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProfileScreen(userName: widget.userName),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _featureCard(
                        icon: Icons.tips_and_updates_rounded,
                        title: lang.isUrdu
                            ? AppText.tipsTitleUrdu
                            : AppText.tipsTitle,
                        subtitle: lang.isUrdu
                            ? AppText.tipsSubtitleUrdu
                            : AppText.tipsSubtitle,
                        color: const Color(0xFFFFC107),
                        isUrdu: lang.isUrdu,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TipsScreen()),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Quick tips card ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lightbulb_rounded,
                              color: Color(0xFFFFC107), size: 22),
                          const SizedBox(width: 8),
                          Text(
                            lang.isUrdu ? 'آج کی صحت ٹپ' : 'Health Tip of the Day',
                            style: TextStyle(
                              fontSize: lang.isUrdu ? 18 : 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A1A2E),
                              fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                              height: lang.isUrdu ? 1.8 : 1.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        lang.isUrdu
                            ? _getDailyTipUrdu()
                            : _getDailyTipEn(),
                        style: TextStyle(
                          fontSize: lang.isUrdu ? 16 : 14,
                          color: Colors.black87,
                          fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                          height: lang.isUrdu ? 1.8 : 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Emergency quick button ──
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EmergencyScreen()),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.emergency_rounded,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.isUrdu
                                    ? 'ایمرجنسی؟'
                                    : 'Emergency?',
                                style: TextStyle(
                                  fontSize: lang.isUrdu ? 18 : 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                  fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                                  height: lang.isUrdu ? 1.8 : 1.2,
                                ),
                              ),
                              Text(
                                lang.isUrdu
                                    ? 'فوری مدد کے لیے یہاں دبائیں'
                                    : 'Tap here for immediate help',
                                style: TextStyle(
                                  fontSize: lang.isUrdu ? 14 : 12,
                                  color: Colors.red.shade700,
                                  fontFamily: lang.isUrdu ? 'JameelNoori' : null,
                                  height: lang.isUrdu ? 1.8 : 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded,
                            color: Colors.red, size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isUrdu,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon left side
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 12),
            // Text right side
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isUrdu ? 14 : 13,
                      color: const Color(0xFF1A1A2E),
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.6 : 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: isUrdu ? 12 : 11,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.6 : 1.2,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: color.withValues(alpha: 0.5),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}