import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/language_provider.dart';
import '../database/db_helper.dart';
import '../models/disease_model.dart';
import '../services/stt_service.dart';
import 'result_screen.dart';

class SymptomsScreen extends StatefulWidget {
  const SymptomsScreen({super.key});

  @override
  State<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends State<SymptomsScreen> {
  final _controller = TextEditingController();
  bool _isSearching = false;
  bool _isListening = false;
  bool _sttAvailable = false;
  String _listenText = '';

  @override
  void initState() {
    super.initState();
    _initStt();
  }

  Future<void> _initStt() async {
    final available = await SttService.init();
    if (mounted) {
      setState(() => _sttAvailable = available);
    }
  }

  @override
  void dispose() {
    SttService.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_controller.text.trim().isEmpty) {
      final lang = context.read<LanguageProvider>();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lang.isUrdu ? 'براہ کرم علامات لکھیں' : 'Please enter symptoms',
            style: TextStyle(
              fontFamily: lang.isUrdu ? 'JameelNoori' : null,
            ),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _isSearching = true);
    final results = await DBHelper.searchDiseases(_controller.text.trim());
    setState(() => _isSearching = false);

    if (!mounted) return;

    final diseases = results.map((r) => DiseaseModel.fromMap(r)).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          diseases: diseases,
          searchQuery: _controller.text.trim(),
        ),
      ),
    );
  }

  Future<void> _toggleListening() async {
    final lang = context.read<LanguageProvider>();

    if (_isListening) {
      await SttService.stop();
      setState(() {
        _isListening = false;
        _listenText = '';
      });
      return;
    }

    if (!_sttAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lang.isUrdu
                ? 'آواز کی سہولت دستیاب نہیں'
                : 'Voice not available on this device',
            style: TextStyle(
              fontFamily: lang.isUrdu ? 'JameelNoori' : null,
            ),
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _listenText = lang.isUrdu ? 'سن رہا ہوں...' : 'Listening...';
    });

    await SttService.listen(
      isUrdu: lang.isUrdu,
      onResult: (text) {
        if (mounted) {
          setState(() {
            _listenText = text;
            if (_controller.text.isEmpty) {
              _controller.text = text;
            } else {
              _controller.text = '${_controller.text}, $text';
            }
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
            _isListening = false;
            _listenText = '';
          });
        }
      },
    );

    // Auto stop after listen duration
    Future.delayed(const Duration(seconds: 11), () {
      if (mounted && _isListening) {
        setState(() {
          _isListening = false;
          _listenText = '';
        });
      }
    });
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
          isUrdu ? 'علامات چیک کریں' : 'Check Symptoms',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 24 : 20,
          ),
        ),
      ),
      body: Directionality(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B8A5A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.search_rounded,
                        color: Colors.white, size: 36),
                    const SizedBox(height: 10),
                    Text(
                      isUrdu
                          ? 'اپنی علامات لکھیں یا بولیں'
                          : 'Type or speak your symptoms',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isUrdu ? 22 : 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: isUrdu ? 'JameelNoori' : null,
                        height: isUrdu ? 1.8 : 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isUrdu
                          ? 'مثال: بخار، سردرد، کھانسی'
                          : 'Example: fever, headache, cough',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: isUrdu ? 16 : 13,
                        fontFamily: isUrdu ? 'JameelNoori' : null,
                        height: isUrdu ? 1.8 : 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Listening indicator
              if (_isListening)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.red.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.mic_rounded,
                          color: Colors.red, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _listenText.isEmpty
                              ? (isUrdu ? 'سن رہا ہوں...' : 'Listening...')
                              : _listenText,
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: isUrdu ? 16 : 14,
                            fontFamily: isUrdu ? 'JameelNoori' : null,
                            height: isUrdu ? 1.8 : 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Input label
              Text(
                isUrdu ? 'علامات درج کریں:' : 'Enter Symptoms:',
                style: TextStyle(
                  fontSize: isUrdu ? 20 : 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A2E),
                  fontFamily: isUrdu ? 'JameelNoori' : null,
                  height: isUrdu ? 1.8 : 1.2,
                ),
              ),

              const SizedBox(height: 10),

              // Input field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 4,
                  textDirection:
                  isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: TextStyle(
                    fontSize: isUrdu ? 18 : 15,
                    fontFamily: isUrdu ? 'JameelNoori' : null,
                    height: isUrdu ? 1.8 : 1.4,
                  ),
                  decoration: InputDecoration(
                    hintText: isUrdu
                        ? 'یہاں علامات لکھیں...\nمثال: بخار، سردرد، کھانسی'
                        : 'Type symptoms here...\nExample: fever, headache, cough',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: isUrdu ? 16 : 14,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.4,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Common symptoms chips
              Text(
                isUrdu ? 'عام علامات:' : 'Common Symptoms:',
                style: TextStyle(
                  fontSize: isUrdu ? 18 : 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A2E),
                  fontFamily: isUrdu ? 'JameelNoori' : null,
                  height: isUrdu ? 1.8 : 1.2,
                ),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(isUrdu ? 'بخار' : 'fever', isUrdu),
                  _chip(isUrdu ? 'سردرد' : 'headache', isUrdu),
                  _chip(isUrdu ? 'کھانسی' : 'cough', isUrdu),
                  _chip(isUrdu ? 'الٹی' : 'vomiting', isUrdu),
                  _chip(isUrdu ? 'پیٹ درد' : 'stomach pain', isUrdu),
                  _chip(isUrdu ? 'کمزوری' : 'weakness', isUrdu),
                  _chip(isUrdu ? 'چکر' : 'dizziness', isUrdu),
                  _chip(isUrdu ? 'جسم درد' : 'body ache', isUrdu),
                  _chip(isUrdu ? 'سانس پھولنا' : 'breathlessness', isUrdu),
                  _chip(isUrdu ? 'خارش' : 'itching', isUrdu),
                  _chip(isUrdu ? 'متلی' : 'nausea', isUrdu),
                  _chip(isUrdu ? 'گلہ خراش' : 'sore throat', isUrdu),
                ],
              ),

              const SizedBox(height: 28),

              // Search button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSearching ? null : _search,
                  icon: _isSearching
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.search_rounded),
                  label: Text(
                    isUrdu ? 'بیماری تلاش کریں' : 'Search Disease',
                    style: TextStyle(
                      fontSize: isUrdu ? 20 : 17,
                      fontWeight: FontWeight.bold,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.2,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B8A5A),
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Mic button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: _toggleListening,
                  icon: Icon(
                    _isListening
                        ? Icons.stop_rounded
                        : Icons.mic_rounded,
                    color: _isListening
                        ? Colors.red
                        : const Color(0xFF1B8A5A),
                  ),
                  label: Text(
                    _isListening
                        ? (isUrdu ? 'روکیں' : 'Stop')
                        : (isUrdu ? 'آواز سے بولیں' : 'Speak Symptoms'),
                    style: TextStyle(
                      fontSize: isUrdu ? 18 : 16,
                      color: _isListening
                          ? Colors.red
                          : const Color(0xFF1B8A5A),
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.2,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: _isListening
                          ? Colors.red
                          : const Color(0xFF1B8A5A),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Clear button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _controller.clear();
                    setState(() {});
                  },
                  icon: const Icon(
                    Icons.clear_rounded,
                    color: Colors.grey,
                  ),
                  label: Text(
                    isUrdu ? 'صاف کریں' : 'Clear',
                    style: TextStyle(
                      fontSize: isUrdu ? 18 : 16,
                      color: Colors.grey,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.2,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.grey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool isUrdu) {
    return GestureDetector(
      onTap: () {
        final current = _controller.text;
        if (current.isEmpty) {
          _controller.text = label;
        } else {
          _controller.text = '$current, $label';
        }
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
        setState(() {});
      },
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1B8A5A).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF1B8A5A).withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: const Color(0xFF1B8A5A),
            fontSize: isUrdu ? 16 : 13,
            fontWeight: FontWeight.w500,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            height: isUrdu ? 1.8 : 1.2,
          ),
        ),
      ),
    );
  }
}