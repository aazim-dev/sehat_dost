import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/language_provider.dart';
import '../database/db_helper.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  const ProfileScreen({super.key, required this.userName});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;
  bool _showHistory = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final db = await DBHelper.database;
      final result = await db.query(
        'users',
        where: 'name = ?',
        whereArgs: [widget.userName],
        limit: 1,
      );

      final prefs = await SharedPreferences.getInstance();
      final phone = result.isNotEmpty
          ? result.first['phone'].toString()
          : prefs.getString('user_phone') ?? '';

      List<Map<String, dynamic>> history = [];
      if (phone.isNotEmpty) {
        history = await DBHelper.getHistory(phone);
      }

      if (mounted) {
        setState(() {
          _user = result.isNotEmpty ? result.first : null;
          _history = history;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _clearHistory() async {
    final phone = _user?['phone'] ?? '';
    await DBHelper.clearHistory(phone);
    setState(() => _history = []);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isUrdu = lang.isUrdu;

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6F42C1),
        foregroundColor: Colors.white,
        title: Text(
          isUrdu ? 'میرا پروفائل' : 'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 24 : 20,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Directionality(
        textDirection:
        isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Profile avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF6F42C1),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6F42C1)
                          .withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.userName.isNotEmpty
                        ? widget.userName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                widget.userName,
                style: TextStyle(
                  fontSize: isUrdu ? 24 : 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A2E),
                  fontFamily: isUrdu ? 'JameelNoori' : null,
                  height: isUrdu ? 1.8 : 1.2,
                ),
              ),

              const SizedBox(height: 28),

              // Info cards
              _infoCard(
                icon: Icons.phone_rounded,
                label: isUrdu ? 'فون نمبر' : 'Phone Number',
                value: _user?['phone'] ?? '---',
                color: const Color(0xFF0D6EFD),
                isUrdu: isUrdu,
              ),
              const SizedBox(height: 12),
              _infoCard(
                icon: Icons.location_on_rounded,
                label: isUrdu ? 'گاؤں / محلہ' : 'Village / Area',
                value: (_user?['village'] != null &&
                    _user!['village'].toString().isNotEmpty)
                    ? _user!['village'].toString()
                    : '---',
                color: const Color(0xFF1B8A5A),
                isUrdu: isUrdu,
              ),
              const SizedBox(height: 12),
              _infoCard(
                icon: Icons.cake_rounded,
                label: isUrdu ? 'عمر' : 'Age',
                value: _user?['age'] != null
                    ? '${_user!['age']} ${isUrdu ? 'سال' : 'years'}'
                    : '---',
                color: Colors.orange,
                isUrdu: isUrdu,
              ),

              const SizedBox(height: 28),

              // ── Patient History ──────────────────
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // History header
                    GestureDetector(
                      onTap: () => setState(
                              () => _showHistory = !_showHistory),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6F42C1)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: Radius.circular(
                                _showHistory ? 0 : 20),
                            bottomRight: Radius.circular(
                                _showHistory ? 0 : 20),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.history_rounded,
                              color: Color(0xFF6F42C1),
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isUrdu
                                    ? 'علامات کی تاریخ'
                                    : 'Symptoms History',
                                style: TextStyle(
                                  fontSize: isUrdu ? 18 : 15,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF6F42C1),
                                  fontFamily:
                                  isUrdu ? 'JameelNoori' : null,
                                  height: isUrdu ? 1.8 : 1.2,
                                ),
                              ),
                            ),
                            // Count badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6F42C1),
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_history.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              _showHistory
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: const Color(0xFF6F42C1),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // History list
                    if (_showHistory)
                      _history.isEmpty
                          ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          isUrdu
                              ? 'ابھی تک کوئی تاریخ نہیں'
                              : 'No history yet',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: isUrdu ? 16 : 14,
                            fontFamily:
                            isUrdu ? 'JameelNoori' : null,
                            height: isUrdu ? 1.8 : 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                          : Column(
                        children: [
                          // Clear button
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                                16, 12, 16, 0),
                            child: Align(
                              alignment: isUrdu
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () async {
                                  final confirm =
                                  await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(
                                        isUrdu
                                            ? 'تاریخ صاف کریں؟'
                                            : 'Clear History?',
                                        style: TextStyle(
                                          fontFamily: isUrdu
                                              ? 'JameelNoori'
                                              : null,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  ctx, false),
                                          child: Text(isUrdu
                                              ? 'نہیں'
                                              : 'No'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(
                                                  ctx, true),
                                          child: Text(
                                            isUrdu
                                                ? 'ہاں'
                                                : 'Yes',
                                            style:
                                            const TextStyle(
                                                color: Colors
                                                    .red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    _clearHistory();
                                  }
                                },
                                icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red,
                                    size: 18),
                                label: Text(
                                  isUrdu
                                      ? 'سب صاف کریں'
                                      : 'Clear All',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontFamily: isUrdu
                                        ? 'JameelNoori'
                                        : null,
                                    fontSize: isUrdu ? 15 : 13,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // History items
                          ..._history.map((h) => Container(
                            margin: const EdgeInsets.fromLTRB(
                                16, 8, 16, 0),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6F1),
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                // Date
                                Row(
                                  children: [
                                    const Icon(
                                      Icons
                                          .calendar_today_rounded,
                                      size: 13,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      h['search_date'],
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                // Symptoms
                                Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.sick_rounded,
                                      size: 15,
                                      color: Colors.orange
                                          .shade700,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        h['symptoms'],
                                        style: TextStyle(
                                          fontSize:
                                          isUrdu ? 15 : 13,
                                          color: Colors.black87,
                                          fontFamily: isUrdu
                                              ? 'JameelNoori'
                                              : null,
                                          height: isUrdu
                                              ? 1.8
                                              : 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                // Disease found
                                Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons
                                          .medical_information_rounded,
                                      size: 15,
                                      color:
                                      Color(0xFF1B8A5A),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        h['disease_found'],
                                        style: TextStyle(
                                          fontSize:
                                          isUrdu ? 15 : 13,
                                          color: const Color(
                                              0xFF1B8A5A),
                                          fontWeight:
                                          FontWeight.w500,
                                          fontFamily: isUrdu
                                              ? 'JameelNoori'
                                              : null,
                                          height: isUrdu
                                              ? 1.8
                                              : 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          )),
                          const SizedBox(height: 12),
                        ],
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // App info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
                        const Icon(Icons.info_rounded,
                            color: Color(0xFF1B8A5A), size: 22),
                        const SizedBox(width: 8),
                        Text(
                          isUrdu ? 'ایپ کے بارے میں' : 'About App',
                          style: TextStyle(
                            fontSize: isUrdu ? 20 : 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1B8A5A),
                            fontFamily: isUrdu ? 'JameelNoori' : null,
                            height: isUrdu ? 1.8 : 1.2,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _aboutRow('App Name', 'Sehat Dost — صحت دوست', isUrdu),
                    _aboutRow(isUrdu ? 'ورژن' : 'Version', '1.0.0', isUrdu),
                    _aboutRow(isUrdu ? 'بنانے والا' : 'Developer',
                        'Muhammad Aazim', isUrdu),
                    _aboutRow(isUrdu ? 'یونیورسٹی' : 'University',
                        'UAF — Depalpur, Okara', isUrdu),
                    _aboutRow(
                        isUrdu ? 'مقصد' : 'Purpose',
                        isUrdu
                            ? 'دیہی علاقوں میں صحت آگاہی'
                            : 'Rural Health Awareness',
                        isUrdu),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Disclaimer
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.orange, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isUrdu
                            ? 'یہ ایپ صرف معلوماتی مقاصد کے لیے ہے۔ ڈاکٹر سے ضرور ملیں۔'
                            : 'This app is for informational purposes only. Always consult a doctor.',
                        style: TextStyle(
                          fontSize: isUrdu ? 15 : 13,
                          color: Colors.orange.shade800,
                          fontFamily: isUrdu ? 'JameelNoori' : null,
                          height: isUrdu ? 1.8 : 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isUrdu,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isUrdu ? 14 : 12,
                  color: Colors.grey,
                  fontFamily: isUrdu ? 'JameelNoori' : null,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: isUrdu ? 18 : 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A2E),
                  fontFamily: isUrdu ? 'JameelNoori' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(String label, String value, bool isUrdu) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isUrdu ? 15 : 13,
                color: Colors.grey,
                fontFamily: isUrdu ? 'JameelNoori' : null,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isUrdu ? 15 : 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1A1A2E),
                fontFamily: isUrdu ? 'JameelNoori' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}