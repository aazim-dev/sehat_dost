import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/language_provider.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isUrdu = lang.isUrdu;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFC107),
        foregroundColor: Colors.white,
        title: Text(
          isUrdu ? 'صحت کے مشورے' : 'Sehat Tips',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 24 : 20,
          ),
        ),
      ),
      body: Directionality(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _categorySection(
              title: isUrdu ? '💧 پانی اور خوراک' : '💧 Water & Diet',
              tips: isUrdu ? [
                'روزانہ کم از کم 8 گلاس پانی پیئں',
                'صبح خالی پیٹ گرم پانی پیئں — ہاضمہ بہتر ہوگا',
                'کھانا ہمیشہ آہستہ آہستہ چبا کر کھائیں',
                'رات کا کھانا سونے سے 2 گھنٹے پہلے کھائیں',
                'تازہ پھل اور سبزیاں روزانہ کھائیں',
                'زیادہ نمک اور چینی سے پرہیز کریں',
                'تلا ہوا کھانا کم کھائیں',
              ] : [
                'Drink at least 8 glasses of water daily',
                'Drink warm water on empty stomach in morning',
                'Always chew food slowly and properly',
                'Eat dinner at least 2 hours before sleeping',
                'Eat fresh fruits and vegetables daily',
                'Avoid excess salt and sugar',
                'Reduce fried and oily food',
              ],
              color: const Color(0xFF0D6EFD),
              icon: Icons.water_drop_rounded,
              isUrdu: isUrdu,
            ),

            const SizedBox(height: 16),

            _categorySection(
              title: isUrdu ? '🏃 ورزش اور آرام' : '🏃 Exercise & Rest',
              tips: isUrdu ? [
                'روزانہ کم از کم 30 منٹ چلیں',
                'صبح فجر کے بعد کھلی ہوا میں سانس لیں',
                'رات کو 7-8 گھنٹے سوئیں',
                'دوپہر میں 20-30 منٹ آرام کریں',
                'موبائل اسکرین سے دور رہیں خاص طور پر سونے سے پہلے',
                'ہفتے میں کم از کم 3 بار ورزش کریں',
              ] : [
                'Walk at least 30 minutes daily',
                'Breathe fresh air after Fajr prayer',
                'Sleep 7-8 hours at night',
                'Take 20-30 minute rest in afternoon',
                'Stay away from screens before sleeping',
                'Exercise at least 3 times a week',
              ],
              color: const Color(0xFF1B8A5A),
              icon: Icons.directions_run_rounded,
              isUrdu: isUrdu,
            ),

            const SizedBox(height: 16),

            _categorySection(
              title: isUrdu ? '🧼 صفائی اور حفاظت' : '🧼 Hygiene & Safety',
              tips: isUrdu ? [
                'کھانے سے پہلے اور بعد ہاتھ صابن سے دھوئیں',
                'ناخن ہمیشہ چھوٹے رکھیں',
                'دانت صبح اور رات برش کریں',
                'پینے کا پانی ہمیشہ صاف ہونا چاہیے',
                'کچا کھانا اور بازاری کھانے سے پرہیز کریں',
                'مچھر سے بچاؤ کے لیے جالی لگائیں',
                'بیت الخلاء استعمال کریں — کھلے میں نہیں',
              ] : [
                'Wash hands with soap before and after meals',
                'Always keep nails trimmed short',
                'Brush teeth morning and night',
                'Always use clean drinking water',
                'Avoid raw and street food',
                'Use mosquito nets to prevent mosquito bites',
                'Use toilet — avoid open defecation',
              ],
              color: Colors.teal,
              icon: Icons.clean_hands_rounded,
              isUrdu: isUrdu,
            ),

            const SizedBox(height: 16),

            _categorySection(
              title: isUrdu ? '🌿 گھریلو نسخے' : '🌿 Home Remedies',
              tips: isUrdu ? [
                'بخار میں ماتھے پر گیلا کپڑا رکھیں',
                'کھانسی میں شہد اور ادرک کا رس پیئں',
                'پیٹ درد میں ہینگ پانی پیئں',
                'جلنے پر فوری ٹھنڈا پانی ڈالیں',
                'سردرد میں پودینے کا تیل ماتھے پر لگائیں',
                'گلے کی خراش میں نمک پانی سے غرغرہ کریں',
                'ہلدی والا دودھ رات کو پیئں — قوت مدافعت بڑھے گی',
              ] : [
                'Put wet cloth on forehead during fever',
                'Drink honey and ginger juice for cough',
                'Drink asafoetida water for stomach pain',
                'Put cold water immediately on burns',
                'Apply peppermint oil on forehead for headache',
                'Gargle with saltwater for sore throat',
                'Drink turmeric milk at night — boosts immunity',
              ],
              color: Colors.green,
              icon: Icons.eco_rounded,
              isUrdu: isUrdu,
            ),

            const SizedBox(height: 16),

            _categorySection(
              title: isUrdu ? '👶 بچوں کی صحت' : '👶 Children\'s Health',
              tips: isUrdu ? [
                'بچے کو پیدائش سے 6 ماہ تک صرف ماں کا دودھ پلائیں',
                'بچوں کی ویکسین وقت پر لگوائیں',
                'بچوں کو صاف پانی پلائیں',
                'بچوں کو کھلی جگہ کھیلنے دیں',
                'بچوں کے ہاتھ بار بار دھوئیں',
                'بچوں کو موسمی پھل کھلائیں',
              ] : [
                'Breastfeed baby exclusively for first 6 months',
                'Vaccinate children on time',
                'Give children clean drinking water',
                'Let children play in open spaces',
                'Wash children\'s hands frequently',
                'Give children seasonal fruits',
              ],
              color: Colors.pink,
              icon: Icons.child_care_rounded,
              isUrdu: isUrdu,
            ),

            const SizedBox(height: 16),

            _categorySection(
              title: isUrdu ? '🧠 ذہنی صحت' : '🧠 Mental Health',
              tips: isUrdu ? [
                'روزانہ نماز پڑھیں — دل کو سکون ملتا ہے',
                'گھر والوں سے بات کریں — اکیلے نہ رہیں',
                'مثبت سوچیں — منفی خیالات سے بچیں',
                'قدرت میں وقت گزاریں — کھیت، باغ',
                'ٹینشن ہو تو گہری سانسیں لیں',
                'اللہ پر بھروسہ رکھیں',
              ] : [
                'Pray daily — it brings peace of mind',
                'Talk to family — don\'t stay alone',
                'Think positive — avoid negative thoughts',
                'Spend time in nature — fields, gardens',
                'Take deep breaths when stressed',
                'Trust in Allah — have faith',
              ],
              color: Colors.purple,
              icon: Icons.psychology_rounded,
              isUrdu: isUrdu,
            ),

            const SizedBox(height: 16),

            _categorySection(
              title: isUrdu ? '🤰 ماں کی صحت' : '🤰 Mother\'s Health',
              tips: isUrdu ? [
                'حمل میں آئرن اور فولک ایسڈ لیں',
                'ماہانہ ڈاکٹر سے چیک اپ کروائیں',
                'دودھ پلانے والی ماں زیادہ پانی پیئے',
                'زچگی کے بعد آرام ضروری ہے',
                'خون کی کمی سے بچنے کے لیے پالک، کھجور کھائیں',
                'تربیت یافتہ دائی یا ڈاکٹر سے ڈیلیوری کروائیں',
              ] : [
                'Take iron and folic acid during pregnancy',
                'Monthly checkup with doctor',
                'Breastfeeding mother should drink more water',
                'Rest is essential after delivery',
                'Eat spinach, dates to prevent anemia',
                'Deliver with trained midwife or doctor',
              ],
              color: Colors.pink.shade700,
              icon: Icons.favorite_rounded,
              isUrdu: isUrdu,
            ),
          ],
        ),
      ),
    );
  }

  Widget _categorySection({
    required String title,
    required List<String> tips,
    required Color color,
    required IconData icon,
    required bool isUrdu,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isUrdu ? 18 : 15,
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontFamily: isUrdu ? 'JameelNoori' : null,
                    height: isUrdu ? 1.8 : 1.2,
                  ),
                ),
              ],
            ),
          ),

          // Tips list
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: tips.asMap().entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${e.key + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          e.value,
                          style: TextStyle(
                            fontSize: isUrdu ? 15 : 13,
                            color: Colors.black87,
                            fontFamily: isUrdu ? 'JameelNoori' : null,
                            height: isUrdu ? 1.8 : 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}