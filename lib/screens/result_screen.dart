import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/language_provider.dart';
import '../models/disease_model.dart';
import '../services/tts_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';

class ResultScreen extends StatefulWidget {
  final List<DiseaseModel> diseases;
  final String searchQuery;

  const ResultScreen({
    super.key,
    required this.diseases,
    required this.searchQuery,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int? _playingIndex;

  @override
  void dispose() {
    TtsService.stop();
    super.dispose();
  }

  Future<void> _speak(DiseaseModel d, bool isUrdu, int index) async {
    if (_playingIndex == index) {
      await TtsService.stop();
      setState(() => _playingIndex = null);
      return;
    }

    setState(() => _playingIndex = index);

    final text = isUrdu
        ? '''
بیماری: ${d.nameUr}
علامات: ${d.symptomsUr.join('، ')}
علاج: ${d.treatmentUr}
گھریلو علاج: ${d.homeRemedyUr}
'''
        : '''
Disease: ${d.nameEn}
Symptoms: ${d.symptoms.join(', ')}
Treatment: ${d.treatmentEn}
Home Remedy: ${d.homeRemedyEn}
''';

    await TtsService.speak(text, isUrdu: isUrdu);
    if (mounted) setState(() => _playingIndex = null);
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'severe':
        return Colors.red;
      case 'moderate':
        return Colors.orange;
      default:
        return const Color(0xFF1B8A5A);
    }
  }

  String _severityLabel(String severity, bool isUrdu) {
    switch (severity) {
      case 'severe':
        return isUrdu ? 'خطرناک' : 'Severe';
      case 'moderate':
        return isUrdu ? 'درمیانہ' : 'Moderate';
      default:
        return isUrdu ? 'ہلکا' : 'Mild';
    }
  }

  @override
  void initState() {
    super.initState();
    _saveToHistory();
  }

  Future<void> _saveToHistory() async {
    if (widget.diseases.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phone') ?? '';
    if (phone.isEmpty) return;

    final diseaseNames = widget.diseases
        .map((d) => d.nameEn)
        .take(3)
        .join(', ');

    await DBHelper.saveHistory(
      userPhone: phone,
      symptoms: widget.searchQuery,
      diseaseFound: diseaseNames,
    );
  }
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isUrdu = lang.isUrdu;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B8A5A),
        foregroundColor: Colors.white,
        title: Text(
          isUrdu ? 'نتائج' : 'Results',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 24 : 20,
          ),
        ),
        actions: [
          // Stop button
          if (_playingIndex != null)
            IconButton(
              icon: const Icon(Icons.stop_rounded),
              onPressed: () async {
                await TtsService.stop();
                setState(() => _playingIndex = null);
              },
            ),
        ],
      ),
      body: Directionality(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: widget.diseases.isEmpty
            ? _noResults(isUrdu)
            : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Result count
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B8A5A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                isUrdu
                    ? '${widget.diseases.length} ممکنہ بیماریاں ملیں'
                    : '${widget.diseases.length} possible disease(s) found',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isUrdu ? 18 : 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: isUrdu ? 'JameelNoori' : null,
                  height: isUrdu ? 1.8 : 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            ...widget.diseases.asMap().entries.map(
                  (e) => _diseaseCard(
                e.value,
                isUrdu,
                e.key,
                context,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _diseaseCard(
      DiseaseModel d, bool isUrdu, int index, BuildContext context) {
    final color = _severityColor(d.severity);
    final isPlaying = _playingIndex == index;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 12,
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.medical_information_rounded,
                    color: color, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isUrdu ? d.nameUr : d.nameEn,
                    style: TextStyle(
                      fontSize: isUrdu ? 22 : 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.2,
                    ),
                  ),
                ),
                // Severity badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _severityLabel(d.severity, isUrdu),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isUrdu ? 14 : 12,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Symptoms
                _sectionTitle(
                  isUrdu ? 'علامات:' : 'Symptoms:',
                  Icons.sick_rounded,
                  Colors.orange,
                  isUrdu,
                ),
                const SizedBox(height: 8),
                Text(
                  isUrdu
                      ? d.symptomsUr.join(' ، ')
                      : d.symptoms.join(', '),
                  style: TextStyle(
                    fontSize: isUrdu ? 16 : 14,
                    color: Colors.black87,
                    fontFamily: isUrdu ? 'JameelNoori' : null,
                    height: isUrdu ? 1.8 : 1.5,
                  ),
                ),

                const Divider(height: 24),

                // Treatment
                _sectionTitle(
                  isUrdu ? 'علاج:' : 'Treatment:',
                  Icons.local_pharmacy_rounded,
                  const Color(0xFF1B8A5A),
                  isUrdu,
                ),
                const SizedBox(height: 8),
                Text(
                  isUrdu ? d.treatmentUr : d.treatmentEn,
                  style: TextStyle(
                    fontSize: isUrdu ? 16 : 14,
                    color: Colors.black87,
                    fontFamily: isUrdu ? 'JameelNoori' : null,
                    height: isUrdu ? 1.8 : 1.5,
                  ),
                ),

                const Divider(height: 24),

                // Home remedy
                _sectionTitle(
                  isUrdu ? 'گھریلو علاج:' : 'Home Remedy:',
                  Icons.home_rounded,
                  Colors.purple,
                  isUrdu,
                ),
                const SizedBox(height: 8),
                Text(
                  isUrdu ? d.homeRemedyUr : d.homeRemedyEn,
                  style: TextStyle(
                    fontSize: isUrdu ? 16 : 14,
                    color: Colors.black87,
                    fontFamily: isUrdu ? 'JameelNoori' : null,
                    height: isUrdu ? 1.8 : 1.5,
                  ),
                ),

                const SizedBox(height: 16),

                // TTS Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _speak(d, isUrdu, index),
                    icon: Icon(
                      isPlaying
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                    ),
                    label: Text(
                      isPlaying
                          ? (isUrdu ? 'روکیں' : 'Stop')
                          : (isUrdu ? 'سنیں' : 'Listen'),
                      style: TextStyle(
                        fontSize: isUrdu ? 18 : 15,
                        fontFamily: isUrdu ? 'JameelNoori' : null,
                        height: isUrdu ? 1.8 : 1.2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      isPlaying ? Colors.red : const Color(0xFF1B8A5A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),

                // Severe warning
                if (d.severity == 'severe') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_rounded,
                            color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isUrdu
                                ? 'یہ بیماری خطرناک ہے — فوری ڈاکٹر سے ملیں!'
                                : 'This is serious — see a doctor immediately!',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: isUrdu ? 15 : 13,
                              fontWeight: FontWeight.w500,
                              fontFamily: isUrdu ? 'JameelNoori' : null,
                              height: isUrdu ? 1.8 : 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(
      String title, IconData icon, Color color, bool isUrdu) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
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
    );
  }

  Widget _noResults(bool isUrdu) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            isUrdu ? 'کوئی بیماری نہیں ملی' : 'No disease found',
            style: TextStyle(
              fontSize: isUrdu ? 22 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              fontFamily: isUrdu ? 'JameelNoori' : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isUrdu
                ? 'مختلف علامات لکھ کر دوبارہ کوشش کریں'
                : 'Try different symptoms',
            style: TextStyle(
              fontSize: isUrdu ? 16 : 14,
              color: Colors.grey,
              fontFamily: isUrdu ? 'JameelNoori' : null,
            ),
          ),
        ],
      ),
    );
  }
}