import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/language_provider.dart';
import '../utils/districts.dart';
import '../database/db_helper.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  List<Map<String, dynamic>> _contacts = [];
  bool _isLoading = true;
  String _selectedDistrict = 'Okara';

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    final db = await DBHelper.database;


    final allContacts = await db.query(
      'emergency_contacts',
      where: 'district = ?',
      whereArgs: ['All'],
    );


    final districtContacts = await db.query(
      'emergency_contacts',
      where: 'district = ?',
      whereArgs: [_selectedDistrict],
    );

    setState(() {
      _contacts = [...allContacts, ...districtContacts];
      _isLoading = false;
    });
  }

  Future<void> _makeCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isUrdu = lang.isUrdu;

    final ambulances =
    _contacts.where((c) => c['type'] == 'ambulance').toList();
    final hospitals =
    _contacts.where((c) => c['type'] == 'hospital').toList();
    final clinics =
    _contacts.where((c) => c['type'] == 'clinic').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFEFF6F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFDC3545),
        foregroundColor: Colors.white,
        title: Text(
          isUrdu ? 'ایمرجنسی رابطے' : 'Emergency Contacts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 24 : 20,
          ),
        ),
      ),
      body: Directionality(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          children: [
            // District selector
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isUrdu ? 'اپنا ضلع منتخب کریں:' : 'Select your district:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isUrdu ? 18 : 15,
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: const Color(0xFFDC3545), width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDistrict,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFFDC3545)),
                        items: Districts.list.map((d) {
                          return DropdownMenuItem(
                            value: d,
                            child: Text(
                              isUrdu
                                  ? '${Districts.urdu[d] ?? d} — $d'
                                  : d,
                              style: TextStyle(
                                fontSize: isUrdu ? 16 : 14,
                                fontFamily: isUrdu ? 'JameelNoori' : null,
                                height: isUrdu ? 1.8 : 1.2,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedDistrict = val);
                            _loadContacts();
                          }
                        },
                      ),
                    ),
                  ),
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
                  color: Colors.orange.withValues(alpha: 0.3),
                ),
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
                          ? 'یہ تمام رابطے فرضی ہیں اور صرف ٹیسٹنگ کے لیے استعمال کیے گئے ہیں، اصل رابطے جلد شامل کیے جائیں گے۔'

                          : 'These contacts are imaginary and are used for testing purposes. Real contacts will be added soon.',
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

            // Contacts list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Ambulance
                  if (ambulances.isNotEmpty) ...[
                    _sectionHeader(
                      isUrdu ? 'ایمبولینس' : 'Ambulance',
                      Icons.airport_shuttle_rounded,
                      Colors.red,
                      isUrdu,
                    ),
                    const SizedBox(height: 10),
                    ...ambulances.map((c) => _contactCard(
                        c, Colors.red,
                        Icons.airport_shuttle_rounded, isUrdu)),
                    const SizedBox(height: 20),
                  ],

                  // Hospitals
                  if (hospitals.isNotEmpty) ...[
                    _sectionHeader(
                      isUrdu ? 'ہسپتال' : 'Hospitals',
                      Icons.local_hospital_rounded,
                      const Color(0xFF0D6EFD),
                      isUrdu,
                    ),
                    const SizedBox(height: 10),
                    ...hospitals.map((c) => _contactCard(
                        c, const Color(0xFF0D6EFD),
                        Icons.local_hospital_rounded, isUrdu)),
                    const SizedBox(height: 20),
                  ],

                  // Clinics
                  if (clinics.isNotEmpty) ...[
                    _sectionHeader(
                      isUrdu ? 'کلینک' : 'Clinics',
                      Icons.medical_services_rounded,
                      const Color(0xFF1B8A5A),
                      isUrdu,
                    ),
                    const SizedBox(height: 10),
                    ...clinics.map((c) => _contactCard(
                        c, const Color(0xFF1B8A5A),
                        Icons.medical_services_rounded, isUrdu)),
                  ],

                  // No local contacts message
                  if (hospitals.isEmpty && clinics.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        isUrdu
                            ? 'اس ضلع کے ہسپتال جلد شامل کیے جائیں گے۔\nایمبولینس نمبر استعمال کریں۔'
                            : 'Local hospitals for this district coming soon.\nPlease use ambulance numbers.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isUrdu ? 16 : 14,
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
    );
  }

  Widget _sectionHeader(
      String title, IconData icon, Color color, bool isUrdu) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: isUrdu ? 20 : 17,
            fontWeight: FontWeight.bold,
            color: color,
            fontFamily: isUrdu ? 'JameelNoori' : null,
            height: isUrdu ? 1.8 : 1.2,
          ),
        ),
      ],
    );
  }

  Widget _contactCard(Map<String, dynamic> contact, Color color,
      IconData icon, bool isUrdu) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact['name'],
                    style: TextStyle(
                      fontSize: isUrdu ? 17 : 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A2E),
                      fontFamily: isUrdu ? 'JameelNoori' : null,
                      height: isUrdu ? 1.8 : 1.2,
                    ),
                  ),
                  if (contact['address'] != null) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            contact['address'],
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone_rounded,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        contact['phone'],
                        style: TextStyle(
                          fontSize: 13,
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _makeCall(contact['phone']),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.call_rounded,
                    color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}