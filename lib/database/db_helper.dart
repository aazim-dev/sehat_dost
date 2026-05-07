import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }


  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'sehat_dost.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        password TEXT NOT NULL,
        village TEXT,
        age INTEGER
      )
    ''');

    await db.execute('''
  CREATE TABLE diseases (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name_en TEXT NOT NULL,
    name_ur TEXT NOT NULL,
    symptoms TEXT NOT NULL,
    symptoms_ur TEXT NOT NULL,
    treatment_en TEXT NOT NULL,
    treatment_ur TEXT NOT NULL,
    home_remedy_en TEXT NOT NULL,
    home_remedy_ur TEXT NOT NULL,
    severity TEXT DEFAULT 'mild'
  )
''');

    await db.execute('''
      CREATE TABLE emergency_contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT,
        district TEXT
      )
    ''');

    await db.execute('''
  CREATE TABLE search_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_phone TEXT NOT NULL,
    symptoms TEXT NOT NULL,
    disease_found TEXT NOT NULL,
    search_date TEXT NOT NULL
  )
''');

    await _seedDiseases(db);
    await _seedContacts(db);
  }

  static Future<void> _seedDiseases(Database db) async {
    final batch = db.batch();
    final diseases = [
      {
        'name_en': 'Common Cold', 'name_ur': 'نزلہ زکام',
        'symptoms': 'runny nose,sneezing,sore throat,cough,mild fever,congestion',
        'symptoms_ur': 'ناک بہنا،چھینکیں،گلے کی خراش،کھانسی،ہلکا بخار،بند ناک',
        'treatment_en': 'Rest, drink warm water, take paracetamol for fever.',
        'treatment_ur': 'آرام کریں، گرم پانی پیئں، بخار کے لیے پیراسیٹامول لیں۔',
        'home_remedy_en': 'Ginger tea with honey, steam inhalation, warm milk with turmeric.',
        'home_remedy_ur': 'ادرک کی چائے شہد کے ساتھ، بھاپ لیں، ہلدی والا گرم دودھ۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Malaria', 'name_ur': 'ملیریا',
        'symptoms': 'high fever,chills,sweating,headache,vomiting,body ache,shivering',
        'symptoms_ur': 'تیز بخار،کپکپی،پسینہ،سردرد،الٹی،جسم درد،لرزنا',
        'treatment_en': 'Visit doctor immediately. Take antimalarial medicine.',
        'treatment_ur': 'فوری ڈاکٹر کے پاس جائیں۔ ملیریا کی دوا لیں۔',
        'home_remedy_en': 'Neem leaves juice, papaya leaf extract, stay hydrated.',
        'home_remedy_ur': 'نیم کے پتوں کا رس، پپیتے کے پتوں کا عرق، پانی زیادہ پیئں۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Diarrhea', 'name_ur': 'اسہال',
        'symptoms': 'loose stools,stomach pain,vomiting,weakness,dehydration,nausea',
        'symptoms_ur': 'پتلا پاخانہ،پیٹ درد،الٹی،کمزوری،پانی کی کمی،متلی',
        'treatment_en': 'Drink ORS solution, avoid oily food, rest well.',
        'treatment_ur': 'او آر ایس پیئں، تیل والا کھانا نہ کھائیں، آرام کریں۔',
        'home_remedy_en': 'Banana, rice water, yogurt, pomegranate juice.',
        'home_remedy_ur': 'کیلا، چاول کا پانی، دہی، انار کا رس۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Typhoid', 'name_ur': 'ٹائیفائیڈ',
        'symptoms': 'prolonged fever,headache,weakness,stomach pain,loss of appetite,rash',
        'symptoms_ur': 'لمبا بخار،سردرد،کمزوری،پیٹ درد،بھوک نہ لگنا،دانے',
        'treatment_en': 'See doctor urgently. Complete full antibiotic course.',
        'treatment_ur': 'فوری ڈاکٹر سے ملیں۔ پوری اینٹی بائیوٹک کورس مکمل کریں۔',
        'home_remedy_en': 'Boiled water only, banana, soft rice, apple juice.',
        'home_remedy_ur': 'صرف ابلا پانی، کیلا، نرم چاول، سیب کا رس۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Asthma', 'name_ur': 'دمہ',
        'symptoms': 'difficulty breathing,wheezing,chest tightness,cough,shortness of breath',
        'symptoms_ur': 'سانس لینے میں دشواری،سانس کی سیٹی،سینہ جکڑن،کھانسی،سانس پھولنا',
        'treatment_en': 'Use inhaler, avoid dust and smoke.',
        'treatment_ur': 'انہیلر استعمال کریں، دھول اور دھویں سے دور رہیں۔',
        'home_remedy_en': 'Ginger honey tea, steam inhalation, mustard oil massage.',
        'home_remedy_ur': 'ادرک شہد چائے، بھاپ لیں، سرسوں تیل مالش۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Dengue Fever', 'name_ur': 'ڈینگی بخار',
        'symptoms': 'high fever,severe headache,eye pain,joint pain,rash,bleeding,fatigue',
        'symptoms_ur': 'تیز بخار،شدید سردرد،آنکھ درد،جوڑوں کا درد،دانے،خون،تھکاوٹ',
        'treatment_en': 'Go to hospital immediately. Drink plenty of fluids.',
        'treatment_ur': 'فوری ہسپتال جائیں۔ پانی زیادہ پیئں۔',
        'home_remedy_en': 'Papaya leaf juice, pomegranate juice, coconut water.',
        'home_remedy_ur': 'پپیتے کے پتوں کا رس، انار کا رس، ناریل پانی۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Hypertension', 'name_ur': 'ہائی بلڈ پریشر',
        'symptoms': 'headache,dizziness,blurred vision,chest pain,nosebleed,fatigue',
        'symptoms_ur': 'سردرد،چکر،دھندلی نظر،سینہ درد،ناک سے خون،تھکاوٹ',
        'treatment_en': 'Take BP medicine daily. Reduce salt, avoid stress.',
        'treatment_ur': 'روزانہ بی پی دوا لیں۔ نمک کم کریں، ٹینشن سے بچیں۔',
        'home_remedy_en': 'Garlic, lemon water, banana, reduce salt.',
        'home_remedy_ur': 'لہسن، لیموں پانی، کیلا، نمک کم کریں۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Tuberculosis', 'name_ur': 'تپ دق',
        'symptoms': 'persistent cough,blood in cough,weight loss,night sweats,fever,chest pain',
        'symptoms_ur': 'مسلسل کھانسی،کھانسی میں خون،وزن کم،رات کو پسینہ،بخار،سینہ درد',
        'treatment_en': 'Free treatment at govt hospitals. Complete 6 month course.',
        'treatment_ur': 'سرکاری ہسپتال میں مفت علاج۔ 6 ماہ کورس مکمل کریں۔',
        'home_remedy_en': 'Garlic milk, banana stem juice, drumstick soup.',
        'home_remedy_ur': 'لہسن دودھ، کیلے تنے کا رس، سہانجنا شوربہ۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Chickenpox', 'name_ur': 'چھوٹی ماتا',
        'symptoms': 'itchy rash,blisters,fever,tiredness,headache,loss of appetite',
        'symptoms_ur': 'خارش دانے،چھالے،بخار،تھکاوٹ،سردرد،بھوک نہ لگنا',
        'treatment_en': 'Apply calamine lotion, avoid scratching.',
        'treatment_ur': 'کیلامین لوشن لگائیں، کھجانے سے بچیں۔',
        'home_remedy_en': 'Neem leaves bath, baking soda paste, honey on blisters.',
        'home_remedy_ur': 'نیم پتوں سے غسل، بیکنگ سوڈا لیپ، چھالوں پر شہد۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Measles', 'name_ur': 'خسرہ',
        'symptoms': 'high fever,rash,runny nose,cough,red eyes,white spots in mouth',
        'symptoms_ur': 'تیز بخار،دانے،ناک بہنا،کھانسی،لال آنکھیں،منہ میں سفید دھبے',
        'treatment_en': 'See doctor. Vitamin A, rest, fluids.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ وٹامن اے، آرام، پانی۔',
        'home_remedy_en': 'Neem paste, turmeric milk, barley water.',
        'home_remedy_ur': 'نیم لیپ، ہلدی دودھ، جو کا پانی۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Hepatitis', 'name_ur': 'ہیپاٹائٹس',
        'symptoms': 'yellow eyes,yellow skin,dark urine,fatigue,nausea,stomach pain,fever',
        'symptoms_ur': 'پیلی آنکھیں،پیلی جلد،گہرا پیشاب،تھکاوٹ،متلی،پیٹ درد،بخار',
        'treatment_en': 'See doctor urgently. Avoid fatty food, complete rest.',
        'treatment_ur': 'فوری ڈاکٹر سے ملیں۔ چکنائی سے پرہیز، مکمل آرام۔',
        'home_remedy_en': 'Sugarcane juice, radish leaves juice, tomato juice.',
        'home_remedy_ur': 'گنے کا رس، مولی پتوں کا رس، ٹماٹر کا رس۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Diabetes', 'name_ur': 'ذیابیطس',
        'symptoms': 'frequent urination,excessive thirst,weight loss,blurred vision,fatigue',
        'symptoms_ur': 'بار بار پیشاب،زیادہ پیاس،وزن کم،دھندلی نظر،تھکاوٹ',
        'treatment_en': 'Take medicine regularly, control diet, exercise daily.',
        'treatment_ur': 'باقاعدہ دوا لیں، خوراک کنٹرول، روزانہ ورزش۔',
        'home_remedy_en': 'Bitter gourd juice, fenugreek water, cinnamon tea, jamun powder.',
        'home_remedy_ur': 'کریلے کا رس، میتھی پانی، دارچینی چائے، جامن سفوف۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Pneumonia', 'name_ur': 'نمونیا',
        'symptoms': 'chest pain,cough with phlegm,fever,difficulty breathing,chills,fatigue',
        'symptoms_ur': 'سینہ درد،بلغم کھانسی،بخار،سانس دشواری،کپکپی،تھکاوٹ',
        'treatment_en': 'Hospital treatment needed. Antibiotics.',
        'treatment_ur': 'ہسپتال علاج ضروری۔ اینٹی بائیوٹک۔',
        'home_remedy_en': 'Ginger tea, turmeric milk, steam, warm compress.',
        'home_remedy_ur': 'ادرک چائے، ہلدی دودھ، بھاپ، گرم سینک۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Urinary Tract Infection', 'name_ur': 'پیشاب نالی انفیکشن',
        'symptoms': 'burning urination,frequent urination,cloudy urine,pelvic pain,fever',
        'symptoms_ur': 'پیشاب جلن،بار بار پیشاب،گدلا پیشاب،پیڑو درد،بخار',
        'treatment_en': 'See doctor. Take antibiotics, drink lots of water.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ اینٹی بائیوٹک لیں، زیادہ پانی پیئں۔',
        'home_remedy_en': 'Lots of water, cranberry juice, lemon water.',
        'home_remedy_ur': 'زیادہ پانی، کرین بیری رس، لیموں پانی۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Anemia', 'name_ur': 'خون کی کمی',
        'symptoms': 'fatigue,pale skin,shortness of breath,dizziness,cold hands,weakness',
        'symptoms_ur': 'تھکاوٹ،پیلی جلد،سانس پھولنا،چکر،ٹھنڈے ہاتھ،کمزوری',
        'treatment_en': 'Iron supplements, iron rich food, see doctor.',
        'treatment_ur': 'آئرن دوا، آئرن والی خوراک، ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Spinach, dates, pomegranate, beetroot, jaggery.',
        'home_remedy_ur': 'پالک، کھجور، انار، چقندر، گڑ۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Scabies', 'name_ur': 'خارش',
        'symptoms': 'intense itching,rash,pimple like sores,itching at night,blisters',
        'symptoms_ur': 'شدید خارش،دانے،پھنسیاں،رات کو خارش،چھالے',
        'treatment_en': 'Apply permethrin cream, wash all clothes.',
        'treatment_ur': 'پرمیتھرن کریم لگائیں، تمام کپڑے دھوئیں۔',
        'home_remedy_en': 'Neem oil, tea tree oil, turmeric paste, aloe vera.',
        'home_remedy_ur': 'نیم تیل، ٹی ٹری آئل، ہلدی لیپ، ایلو ویرا۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Eye Infection', 'name_ur': 'آنکھ انفیکشن',
        'symptoms': 'red eyes,eye discharge,itching eyes,swollen eyelids,blurred vision',
        'symptoms_ur': 'لال آنکھیں،آنکھ سے مواد،آنکھ خارش،سوجی پلکیں،دھندلی نظر',
        'treatment_en': 'See eye doctor. Use prescribed eye drops.',
        'treatment_ur': 'آنکھوں کے ڈاکٹر سے ملیں۔ آئی ڈراپس استعمال کریں۔',
        'home_remedy_en': 'Rose water, cold compress, clean with boiled water.',
        'home_remedy_ur': 'گلاب پانی، ٹھنڈی سینک، ابلے پانی سے صاف کریں۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Toothache', 'name_ur': 'دانت درد',
        'symptoms': 'tooth pain,swollen gum,sensitivity to hot cold,jaw pain,fever',
        'symptoms_ur': 'دانت درد،مسوڑہ سوجن،گرم ٹھنڈے سے تکلیف،جبڑا درد،بخار',
        'treatment_en': 'See dentist. Take painkiller.',
        'treatment_ur': 'دانتوں کے ڈاکٹر سے ملیں۔ درد کی دوا لیں۔',
        'home_remedy_en': 'Clove oil, saltwater gargle, garlic paste, ice pack.',
        'home_remedy_ur': 'لونگ کا تیل، نمک پانی غرغرہ، لہسن لیپ، برف سینک۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Back Pain', 'name_ur': 'کمر درد',
        'symptoms': 'lower back pain,stiffness,muscle spasm,pain when bending,leg pain',
        'symptoms_ur': 'نچلی کمر درد،اکڑن،پٹھوں کا کھنچاؤ،جھکنے میں درد،ٹانگ درد',
        'treatment_en': 'Rest, pain medicine, physiotherapy.',
        'treatment_ur': 'آرام، درد کی دوا، فزیوتھراپی۔',
        'home_remedy_en': 'Hot compress, mustard oil massage, ginger tea.',
        'home_remedy_ur': 'گرم سینک، سرسوں تیل مالش، ادرک چائے۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Arthritis', 'name_ur': 'جوڑوں کا درد',
        'symptoms': 'joint pain,swelling,stiffness,reduced movement,warmth in joints',
        'symptoms_ur': 'جوڑوں میں درد،سوجن،اکڑن،حرکت کم،جوڑوں میں گرمی',
        'treatment_en': 'See doctor. Anti-inflammatory medicine, physiotherapy.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ سوزش کم دوا، فزیوتھراپی۔',
        'home_remedy_en': 'Turmeric milk, ginger compress, warm water soak.',
        'home_remedy_ur': 'ہلدی دودھ، ادرک سینک، گرم پانی بھگونا۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Migraine', 'name_ur': 'آدھے سر کا درد',
        'symptoms': 'severe headache,nausea,vomiting,sensitivity to light,sensitivity to sound',
        'symptoms_ur': 'شدید سردرد،متلی،الٹی،روشنی سے تکلیف،آواز سے تکلیف',
        'treatment_en': 'Rest in dark room, take migraine medicine.',
        'treatment_ur': 'اندھیرے کمرے میں آرام، درد شقیقہ کی دوا۔',
        'home_remedy_en': 'Peppermint oil on forehead, ginger tea, cold compress.',
        'home_remedy_ur': 'پودینہ تیل ماتھے پر، ادرک چائے، ٹھنڈی سینک۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Gastritis', 'name_ur': 'معدے کی سوزش',
        'symptoms': 'stomach pain,bloating,nausea,vomiting,indigestion,burning stomach',
        'symptoms_ur': 'معدہ درد،پھولنا،متلی،الٹی،بدہضمی،معدہ جلن',
        'treatment_en': 'Antacid, avoid spicy food, small meals.',
        'treatment_ur': 'اینٹاسڈ، مسالے دار سے پرہیز، تھوڑا کھائیں۔',
        'home_remedy_en': 'Ginger tea, aloe vera juice, coconut water.',
        'home_remedy_ur': 'ادرک چائے، ایلو ویرا رس، ناریل پانی۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Constipation', 'name_ur': 'قبض',
        'symptoms': 'difficulty passing stool,hard stool,bloating,stomach pain',
        'symptoms_ur': 'پاخانہ مشکل،سخت پاخانہ،پھولنا،پیٹ درد',
        'treatment_en': 'Drink more water, eat fiber, mild laxative.',
        'treatment_ur': 'زیادہ پانی، ریشے دار خوراک، ہلکا جلاب۔',
        'home_remedy_en': 'Lemon warm water, isabgol, papaya, prunes.',
        'home_remedy_ur': 'لیموں گرم پانی، اسپغول، پپیتا، آلو بخارا۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Skin Allergy', 'name_ur': 'جلد الرجی',
        'symptoms': 'itching,rash,redness,hives,swelling,dry skin',
        'symptoms_ur': 'خارش،دانے،سرخی،چھپاکی،سوجن،خشک جلد',
        'treatment_en': 'Antihistamine, avoid allergen, calamine lotion.',
        'treatment_ur': 'اینٹی ہسٹامین، الرجی سے بچیں، کیلامین لوشن۔',
        'home_remedy_en': 'Aloe vera, coconut oil, oatmeal bath, neem paste.',
        'home_remedy_ur': 'ایلو ویرا، ناریل تیل، دلیہ غسل، نیم لیپ۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Fever', 'name_ur': 'بخار',
        'symptoms': 'high temperature,sweating,chills,headache,weakness,body ache',
        'symptoms_ur': 'تیز درجہ حرارت،پسینہ،کپکپی،سردرد،کمزوری،جسم درد',
        'treatment_en': 'Paracetamol, rest, fluids. See doctor if fever persists.',
        'treatment_ur': 'پیراسیٹامول، آرام، پانی۔ بخار رہے تو ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Wet cloth on forehead, ginger tea, tulsi tea.',
        'home_remedy_ur': 'ماتھے پر گیلا کپڑا، ادرک چائے، تلسی چائے۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Flu', 'name_ur': 'فلو',
        'symptoms': 'fever,body ache,fatigue,cough,sore throat,runny nose,chills',
        'symptoms_ur': 'بخار،جسم درد،تھکاوٹ،کھانسی،گلے کی خراش،ناک بہنا،کپکپی',
        'treatment_en': 'Rest, fluids, paracetamol.',
        'treatment_ur': 'آرام، پانی، پیراسیٹامول۔',
        'home_remedy_en': 'Chicken soup, ginger garlic tea, honey lemon, steam.',
        'home_remedy_ur': 'مرغی شوربہ، ادرک لہسن چائے، شہد لیموں، بھاپ۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Kidney Stone', 'name_ur': 'گردے کی پتھری',
        'symptoms': 'severe back pain,painful urination,blood in urine,nausea,vomiting',
        'symptoms_ur': 'شدید کمر درد،پیشاب میں درد،پیشاب میں خون،متلی،الٹی',
        'treatment_en': 'See doctor immediately. Drink lots of water.',
        'treatment_ur': 'فوری ڈاکٹر سے ملیں۔ زیادہ پانی پیئں۔',
        'home_remedy_en': 'Lots of water, lemon juice, basil juice, pomegranate.',
        'home_remedy_ur': 'زیادہ پانی، لیموں رس، تلسی رس، انار۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Cholera', 'name_ur': 'ہیضہ',
        'symptoms': 'severe diarrhea,vomiting,dehydration,muscle cramps,weakness',
        'symptoms_ur': 'شدید اسہال،الٹی،پانی کی کمی،پٹھوں کا کھنچاؤ،کمزوری',
        'treatment_en': 'Emergency hospital. ORS immediately.',
        'treatment_ur': 'فوری ہسپتال۔ او آر ایس فوری دیں۔',
        'home_remedy_en': 'ORS, coconut water, rice water, banana.',
        'home_remedy_ur': 'او آر ایس، ناریل پانی، چاول پانی، کیلا۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Ringworm', 'name_ur': 'داد',
        'symptoms': 'circular rash,itching,scaly skin,hair loss,red ring on skin',
        'symptoms_ur': 'گول دانے،خارش،کھجلی جلد،بال جھڑنا،جلد پر سرخ حلقہ',
        'treatment_en': 'Antifungal cream, keep area dry.',
        'treatment_ur': 'اینٹی فنگل کریم، جگہ خشک رکھیں۔',
        'home_remedy_en': 'Garlic paste, tea tree oil, aloe vera, turmeric.',
        'home_remedy_ur': 'لہسن لیپ، ٹی ٹری آئل، ایلو ویرا، ہلدی۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Food Poisoning', 'name_ur': 'غذائی زہر',
        'symptoms': 'nausea,vomiting,diarrhea,stomach cramps,fever,weakness',
        'symptoms_ur': 'متلی،الٹی،اسہال،معدہ مروڑ،بخار،کمزوری',
        'treatment_en': 'Rest, ORS, avoid solid food. See doctor if severe.',
        'treatment_ur': 'آرام، او آر ایس، کھانا بند کریں۔ شدید ہو تو ڈاکٹر۔',
        'home_remedy_en': 'Ginger tea, lemon water, banana, rice.',
        'home_remedy_ur': 'ادرک چائے، لیموں پانی، کیلا، چاول۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Sinusitis', 'name_ur': 'سائنوسائٹس',
        'symptoms': 'facial pain,blocked nose,headache,thick nasal discharge,reduced smell',
        'symptoms_ur': 'چہرہ درد،بند ناک،سردرد،گاڑھا بہاؤ،سونگھنے میں کمی',
        'treatment_en': 'Steam, nasal spray, antibiotics if needed.',
        'treatment_ur': 'بھاپ، ناک اسپرے، ضرورت ہو تو اینٹی بائیوٹک۔',
        'home_remedy_en': 'Steam with eucalyptus, ginger tea, nasal rinse.',
        'home_remedy_ur': 'یوکلپٹس بھاپ، ادرک چائے، ناک غسل۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Tonsillitis', 'name_ur': 'ٹانسلز',
        'symptoms': 'sore throat,difficulty swallowing,swollen tonsils,fever,bad breath',
        'symptoms_ur': 'گلہ خراش،نگلنے میں دشواری،ٹانسل سوجن،بخار،منہ سے بو',
        'treatment_en': 'Saltwater gargle, antibiotics. See doctor.',
        'treatment_ur': 'نمک پانی غرغرہ، اینٹی بائیوٹک۔ ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Saltwater gargle, honey ginger tea, turmeric milk.',
        'home_remedy_ur': 'نمک پانی غرغرہ، شہد ادرک چائے، ہلدی دودھ۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Heat Stroke', 'name_ur': 'لو لگنا',
        'symptoms': 'high body temperature,hot dry skin,confusion,rapid pulse,headache,fainting',
        'symptoms_ur': 'تیز درجہ حرارت،گرم خشک جلد،بے ہوشی،تیز نبض،سردرد،غشی',
        'treatment_en': 'Move to cool place. Cool body with water. Emergency hospital.',
        'treatment_ur': 'ٹھنڈی جگہ لے جائیں۔ پانی سے ٹھنڈا کریں۔ فوری ہسپتال۔',
        'home_remedy_en': 'Cold water, onion juice on feet, raw mango drink.',
        'home_remedy_ur': 'ٹھنڈا پانی، پیروں پر پیاز رس، کچے آم کا پانی۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Worms', 'name_ur': 'پیٹ کے کیڑے',
        'symptoms': 'stomach pain,itching around anus,weight loss,worms in stool,fatigue',
        'symptoms_ur': 'پیٹ درد،مقعد خارش،وزن کم،پاخانے میں کیڑے،تھکاوٹ',
        'treatment_en': 'Deworming medicine. Wash hands regularly.',
        'treatment_ur': 'کیڑے مار دوا لیں۔ باقاعدہ ہاتھ دھوئیں۔',
        'home_remedy_en': 'Pumpkin seeds, garlic, papaya seeds, coconut.',
        'home_remedy_ur': 'کدو بیج، لہسن، پپیتے بیج، ناریل۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Jaundice', 'name_ur': 'یرقان',
        'symptoms': 'yellow skin,yellow eyes,dark urine,pale stool,itching,fatigue',
        'symptoms_ur': 'پیلی جلد،پیلی آنکھیں،گہرا پیشاب،پھیکا پاخانہ،خارش،تھکاوٹ',
        'treatment_en': 'See doctor. Rest, avoid fatty food.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ آرام، چکنائی سے پرہیز۔',
        'home_remedy_en': 'Sugarcane juice, radish juice, tomatoes, gooseberry.',
        'home_remedy_ur': 'گنے کا رس، مولی رس، ٹماٹر، آملہ۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Piles', 'name_ur': 'بواسیر',
        'symptoms': 'bleeding during stool,pain around anus,itching,swelling',
        'symptoms_ur': 'پاخانے میں خون،مقعد درد،خارش،سوجن',
        'treatment_en': 'High fiber diet, see doctor if severe.',
        'treatment_ur': 'ریشے دار خوراک، شدید ہو تو ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Sitz bath, aloe vera, high fiber, lots of water.',
        'home_remedy_ur': 'سٹز باتھ، ایلو ویرا، ریشے دار خوراک، زیادہ پانی۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Earache', 'name_ur': 'کان درد',
        'symptoms': 'ear pain,reduced hearing,ear discharge,fever,itching in ear',
        'symptoms_ur': 'کان درد،کم سننا،کان سے مواد،بخار،کان خارش',
        'treatment_en': 'See doctor. Ear drops if prescribed.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ کان کے قطرے ڈالیں۔',
        'home_remedy_en': 'Warm compress, garlic oil, olive oil drops.',
        'home_remedy_ur': 'گرم سینک، لہسن تیل، زیتون تیل قطرے۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Appendicitis', 'name_ur': 'اپینڈکس',
        'symptoms': 'severe right lower stomach pain,fever,nausea,vomiting,loss of appetite',
        'symptoms_ur': 'شدید دائیں نچلا پیٹ درد،بخار،متلی،الٹی،بھوک نہ لگنا',
        'treatment_en': 'Emergency hospital immediately.',
        'treatment_ur': 'فوری ہسپتال جائیں۔',
        'home_remedy_en': 'No home remedy — go to hospital immediately.',
        'home_remedy_ur': 'کوئی گھریلو علاج نہیں — فوری ہسپتال جائیں۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Acidity', 'name_ur': 'تیزابیت',
        'symptoms': 'burning chest,sour taste,burping,bloating,nausea',
        'symptoms_ur': 'سینہ جلن،کھٹا ذائقہ،ڈکار،پھولنا،متلی',
        'treatment_en': 'Antacid, avoid spicy oily food.',
        'treatment_ur': 'اینٹاسڈ، مسالے دار تیل سے پرہیز۔',
        'home_remedy_en': 'Cold milk, banana, coconut water, fennel seeds.',
        'home_remedy_ur': 'ٹھنڈا دودھ، کیلا، ناریل پانی، سونف۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Obesity', 'name_ur': 'موٹاپا',
        'symptoms': 'excess weight,fatigue,joint pain,breathlessness,sweating',
        'symptoms_ur': 'زیادہ وزن،تھکاوٹ،جوڑوں میں درد،سانس پھولنا،پسینہ',
        'treatment_en': 'Exercise daily, healthy diet, see doctor.',
        'treatment_ur': 'روزانہ ورزش، صحت مند خوراک، ڈاکٹر سے مشورہ۔',
        'home_remedy_en': 'Lemon honey water, green tea, walk daily, avoid sugar.',
        'home_remedy_ur': 'لیموں شہد پانی، سبز چائے، روزانہ چلیں، چینی کم۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Thyroid', 'name_ur': 'تھائیرائیڈ',
        'symptoms': 'weight change,fatigue,cold intolerance,dry skin,hair loss,mood changes',
        'symptoms_ur': 'وزن تبدیلی،تھکاوٹ،ٹھنڈ برداشت نہ ہونا،خشک جلد،بال جھڑنا',
        'treatment_en': 'See doctor. Regular thyroid medicine.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ باقاعدہ تھائیرائیڈ دوا۔',
        'home_remedy_en': 'Coconut oil, ginger tea, iodized salt, flaxseeds.',
        'home_remedy_ur': 'ناریل تیل، ادرک چائے، آیوڈین نمک، السی بیج۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Depression', 'name_ur': 'ذہنی دباؤ',
        'symptoms': 'sadness,hopelessness,fatigue,sleep problems,appetite change',
        'symptoms_ur': 'اداسی،مایوسی،تھکاوٹ،نیند مسئلہ،بھوک تبدیلی',
        'treatment_en': 'See doctor or psychiatrist.',
        'treatment_ur': 'ڈاکٹر یا ماہر نفسیات سے ملیں۔',
        'home_remedy_en': 'Exercise, sunlight, social interaction, prayer.',
        'home_remedy_ur': 'ورزش، دھوپ، ملنا جلنا، نماز۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Anxiety', 'name_ur': 'گھبراہٹ',
        'symptoms': 'nervousness,rapid heartbeat,sweating,trembling,shortness of breath',
        'symptoms_ur': 'گھبراہٹ،تیز دھڑکن،پسینہ،کانپنا،سانس پھولنا',
        'treatment_en': 'Deep breathing, see doctor if severe.',
        'treatment_ur': 'گہری سانس، شدید ہو تو ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Deep breathing, chamomile tea, exercise, prayer.',
        'home_remedy_ur': 'گہری سانس، کیمومائل چائے، ورزش، نماز۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Low Blood Pressure', 'name_ur': 'کم بلڈ پریشر',
        'symptoms': 'dizziness,fainting,blurred vision,weakness,nausea,fatigue',
        'symptoms_ur': 'چکر،غشی،دھندلی نظر،کمزوری،متلی،تھکاوٹ',
        'treatment_en': 'Increase salt and water. See doctor.',
        'treatment_ur': 'نمک اور پانی زیادہ لیں۔ ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Salt water, coffee, beetroot juice, raisins.',
        'home_remedy_ur': 'نمک پانی، کافی، چقندر رس، کشمش۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Night Blindness', 'name_ur': 'رتوندھی',
        'symptoms': 'poor night vision,difficulty seeing in dark,eye strain',
        'symptoms_ur': 'رات کو کم نظر،اندھیرے میں دشواری،آنکھ تھکاوٹ',
        'treatment_en': 'Vitamin A supplements, eat carrots, see eye doctor.',
        'treatment_ur': 'وٹامن اے، گاجر کھائیں، آنکھوں کے ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Carrot juice, spinach, sweet potato, eggs, dairy.',
        'home_remedy_ur': 'گاجر رس، پالک، شکرقندی، انڈے، دودھ۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Dehydration', 'name_ur': 'پانی کی کمی',
        'symptoms': 'dry mouth,dark urine,dizziness,fatigue,headache',
        'symptoms_ur': 'خشک منہ،گہرا پیشاب،چکر،تھکاوٹ،سردرد',
        'treatment_en': 'Drink ORS, water, fluids immediately.',
        'treatment_ur': 'فوری او آر ایس، پانی پیئں۔',
        'home_remedy_en': 'ORS, coconut water, lemon water, buttermilk.',
        'home_remedy_ur': 'او آر ایس، ناریل پانی، لیموں پانی، لسی۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Insomnia', 'name_ur': 'نیند نہ آنا',
        'symptoms': 'difficulty sleeping,waking at night,early waking,daytime fatigue',
        'symptoms_ur': 'نیند نہ آنا،رات کو جاگنا،جلدی جاگنا،دن میں تھکاوٹ',
        'treatment_en': 'See doctor if chronic. Sleep hygiene, avoid screens.',
        'treatment_ur': 'دائمی ہو تو ڈاکٹر سے ملیں۔ اسکرین سے بچیں۔',
        'home_remedy_en': 'Warm milk, chamomile tea, honey, regular sleep time.',
        'home_remedy_ur': 'گرم دودھ، کیمومائل چائے، شہد، سونے کا وقت مقرر کریں۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Nosebleed', 'name_ur': 'ناک سے خون',
        'symptoms': 'blood from nose,dizziness,weakness',
        'symptoms_ur': 'ناک سے خون،چکر،کمزوری',
        'treatment_en': 'Pinch nose, lean forward, cold compress.',
        'treatment_ur': 'ناک دبائیں، آگے جھکیں، ٹھنڈی سینک۔',
        'home_remedy_en': 'Cold compress, saline spray, ice pack.',
        'home_remedy_ur': 'ٹھنڈی سینک، نمکین اسپرے، برف۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Gallstones', 'name_ur': 'پتے کی پتھری',
        'symptoms': 'upper right stomach pain,nausea,vomiting,fever,jaundice',
        'symptoms_ur': 'اوپر دائیں پیٹ درد،متلی،الٹی،بخار،یرقان',
        'treatment_en': 'See doctor immediately. Surgery may be needed.',
        'treatment_ur': 'فوری ڈاکٹر سے ملیں۔ آپریشن کی ضرورت ہو سکتی ہے۔',
        'home_remedy_en': 'Apple cider vinegar, lemon juice, olive oil, peppermint tea.',
        'home_remedy_ur': 'سیب کا سرکہ، لیموں رس، زیتون تیل، پودینہ چائے۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Mouth Ulcer', 'name_ur': 'منہ کا چھالہ',
        'symptoms': 'painful sores in mouth,difficulty eating,swelling,redness',
        'symptoms_ur': 'منہ میں درد دانے،کھانے میں دشواری،سوجن،سرخی',
        'treatment_en': 'Antiseptic mouthwash, avoid spicy food.',
        'treatment_ur': 'اینٹی سیپٹک ماؤتھ واش، مسالے دار سے پرہیز۔',
        'home_remedy_en': 'Honey on ulcer, saltwater rinse, aloe vera juice.',
        'home_remedy_ur': 'چھالے پر شہد، نمک پانی کلی، ایلو ویرا رس۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Burns', 'name_ur': 'جلنا',
        'symptoms': 'red skin,pain,blisters,swelling,peeling',
        'symptoms_ur': 'سرخ جلد،درد،چھالے،سوجن،جلد اترنا',
        'treatment_en': 'Cool water immediately, no ice. See doctor for severe burns.',
        'treatment_ur': 'فوری ٹھنڈا پانی، برف نہیں۔ شدید ہو تو ڈاکٹر۔',
        'home_remedy_en': 'Cool water, aloe vera gel, honey.',
        'home_remedy_ur': 'ٹھنڈا پانی، ایلو ویرا جیل، شہد۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Wound Infection', 'name_ur': 'زخم انفیکشن',
        'symptoms': 'redness around wound,pus,swelling,pain,fever',
        'symptoms_ur': 'زخم کے آس پاس سرخی،پیپ،سوجن،درد،بخار',
        'treatment_en': 'Clean wound, antibiotic ointment, see doctor.',
        'treatment_ur': 'زخم صاف کریں، اینٹی بائیوٹک مرہم، ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Turmeric paste, honey, neem paste, saltwater clean.',
        'home_remedy_ur': 'ہلدی لیپ، شہد، نیم لیپ، نمک پانی صاف کریں۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Snake Bite', 'name_ur': 'سانپ کا کاٹنا',
        'symptoms': 'pain at bite,swelling,nausea,difficulty breathing,blurred vision',
        'symptoms_ur': 'کاٹنے کی جگہ درد،سوجن،متلی،سانس دشواری،دھندلی نظر',
        'treatment_en': 'Emergency hospital immediately.',
        'treatment_ur': 'فوری ہسپتال جائیں۔',
        'home_remedy_en': 'No home remedy — rush to hospital immediately.',
        'home_remedy_ur': 'کوئی گھریلو علاج نہیں — فوری ہسپتال جائیں۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Dog Bite', 'name_ur': 'کتے کا کاٹنا',
        'symptoms': 'wound,bleeding,pain,swelling,redness',
        'symptoms_ur': 'زخم،خون،درد،سوجن،سرخی',
        'treatment_en': 'Wash with soap immediately. Get rabies vaccine.',
        'treatment_ur': 'فوری صابن سے دھوئیں۔ ریبیز ویکسین لگوائیں۔',
        'home_remedy_en': 'Wash with soap water, apply turmeric, go for vaccine.',
        'home_remedy_ur': 'صابن پانی سے دھوئیں، ہلدی لگائیں، ویکسین کے لیے جائیں۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Malnutrition', 'name_ur': 'غذائی کمی',
        'symptoms': 'weight loss,fatigue,weakness,swollen belly,hair loss,pale skin',
        'symptoms_ur': 'وزن کم،تھکاوٹ،کمزوری،پیٹ سوجن،بال جھڑنا،پیلی جلد',
        'treatment_en': 'Balanced diet, vitamins, see doctor.',
        'treatment_ur': 'متوازن خوراک، وٹامن، ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Eggs, milk, bananas, lentils, green vegetables, dates.',
        'home_remedy_ur': 'انڈے، دودھ، کیلا، دال، سبزیاں، کھجور۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Prickly Heat', 'name_ur': 'گھموریاں',
        'symptoms': 'small red bumps,itching,prickling sensation,rash in heat',
        'symptoms_ur': 'چھوٹے سرخ دانے،خارش،چبھن،گرمی میں دانے',
        'treatment_en': 'Cool environment, loose clothing, calamine lotion.',
        'treatment_ur': 'ٹھنڈی جگہ، ڈھیلے کپڑے، کیلامین لوشن۔',
        'home_remedy_en': 'Cool water bath, aloe vera, sandalwood paste, neem water.',
        'home_remedy_ur': 'ٹھنڈے پانی غسل، ایلو ویرا، صندل لیپ، نیم پانی۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Vitamin D Deficiency', 'name_ur': 'وٹامن ڈی کی کمی',
        'symptoms': 'bone pain,fatigue,muscle weakness,depression,hair loss',
        'symptoms_ur': 'ہڈی درد،تھکاوٹ،پٹھوں کی کمزوری،اداسی،بال جھڑنا',
        'treatment_en': 'Vitamin D supplements, sunlight, see doctor.',
        'treatment_ur': 'وٹامن ڈی، دھوپ، ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Morning sunlight, eggs, milk, fish, mushrooms.',
        'home_remedy_ur': 'صبح کی دھوپ، انڈے، دودھ، مچھلی، مشروم۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Iron Deficiency', 'name_ur': 'آئرن کی کمی',
        'symptoms': 'fatigue,pale skin,cold hands,brittle nails,shortness of breath',
        'symptoms_ur': 'تھکاوٹ،پیلی جلد،ٹھنڈے ہاتھ،ٹوٹتے ناخن،سانس پھولنا',
        'treatment_en': 'Iron supplements, iron rich food, see doctor.',
        'treatment_ur': 'آئرن دوا، آئرن والی خوراک، ڈاکٹر سے ملیں۔',
        'home_remedy_en': 'Spinach, dates, pomegranate, jaggery, lentils.',
        'home_remedy_ur': 'پالک، کھجور، انار، گڑ، دال۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Gout', 'name_ur': 'گٹھیا',
        'symptoms': 'sudden joint pain,swelling,redness,warmth,big toe pain',
        'symptoms_ur': 'اچانک جوڑ درد،سوجن،سرخی،گرمی،انگوٹھے کا درد',
        'treatment_en': 'See doctor. Anti-inflammatory medicine.',
        'treatment_ur': 'ڈاکٹر سے ملیں۔ سوزش کم دوا۔',
        'home_remedy_en': 'Cherry juice, ginger tea, turmeric, lots of water.',
        'home_remedy_ur': 'چیری رس، ادرک چائے، ہلدی، زیادہ پانی۔',
        'severity': 'moderate'
      },
      {
        'name_en': 'Menstrual Pain', 'name_ur': 'ایام کا درد',
        'symptoms': 'lower stomach cramps,back pain,nausea,headache,fatigue',
        'symptoms_ur': 'نچلا پیٹ مروڑ،کمر درد،متلی،سردرد،تھکاوٹ',
        'treatment_en': 'Pain reliever, hot compress, rest.',
        'treatment_ur': 'درد کی دوا، گرم سینک، آرام۔',
        'home_remedy_en': 'Hot water bottle, ginger tea, cinnamon tea.',
        'home_remedy_ur': 'گرم پانی بوتل، ادرک چائے، دارچینی چائے۔',
        'severity': 'mild'
      },
      {
        'name_en': 'Epilepsy', 'name_ur': 'مرگی',
        'symptoms': 'seizures,loss of consciousness,muscle spasms,confusion',
        'symptoms_ur': 'دورے،بے ہوشی،پٹھوں کا کھنچاؤ،الجھن',
        'treatment_en': 'See neurologist. Take medicine regularly.',
        'treatment_ur': 'ماہر اعصاب سے ملیں۔ باقاعدہ دوا لیں۔',
        'home_remedy_en': 'Regular medicine, avoid stress, enough sleep.',
        'home_remedy_ur': 'باقاعدہ دوا، ٹینشن سے بچیں، کافی نیند۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Stroke', 'name_ur': 'فالج',
        'symptoms': 'sudden numbness,confusion,trouble speaking,vision problems,severe headache',
        'symptoms_ur': 'اچانک سن ہونا،الجھن،بولنے میں دشواری،نظر مسئلہ،شدید سردرد',
        'treatment_en': 'Emergency hospital immediately.',
        'treatment_ur': 'فوری ہسپتال جائیں۔',
        'home_remedy_en': 'No home remedy — call ambulance immediately.',
        'home_remedy_ur': 'کوئی گھریلو علاج نہیں — فوری ایمبولینس بلائیں۔',
        'severity': 'severe'
      },
      {
        'name_en': 'Heart Attack', 'name_ur': 'دل کا دورہ',
        'symptoms': 'chest pain,left arm pain,sweating,shortness of breath,nausea,dizziness',
        'symptoms_ur': 'سینہ درد،بائیں بازو درد،پسینہ،سانس پھولنا،متلی،چکر',
        'treatment_en': 'Emergency hospital immediately. Call 1122.',
        'treatment_ur': 'فوری ہسپتال جائیں۔ 1122 کال کریں۔',
        'home_remedy_en': 'No home remedy — call 1122 immediately.',
        'home_remedy_ur': 'کوئی گھریلو علاج نہیں — فوری 1122 کال کریں۔',
        'severity': 'severe'
      },
    ];

    for (var d in diseases) {
      batch.insert('diseases', d);
    }
    await batch.commit(noResult: true);
  }

  static Future<void> _seedContacts(Database db) async {
    final batch = db.batch();
    final contacts = [

      // ════════════════════════════════
      // AMBULANCE — SARI PUNJAB
      // ════════════════════════════════
      {
        'name': 'Rescue 1122',
        'type': 'ambulance',
        'phone': '1122',
        'address': 'Emergency Service — Tamam Punjab',
        'district': 'All'
      },
      {
        'name': 'Edhi Ambulance',
        'type': 'ambulance',
        'phone': '115',
        'address': 'Edhi Foundation',
        'district': 'All'
      },
      {
        'name': 'Chhipa Ambulance',
        'type': 'ambulance',
        'phone': '0300-0230230',
        'address': 'Chhipa Welfare',
        'district': 'All'
      },
      {
        'name': 'Aman Foundation',
        'type': 'ambulance',
        'phone': '0311-1120400',
        'address': 'Aman Health Service',
        'district': 'All'
      },
      {
        'name': 'Ummat Welfare',
        'type': 'ambulance',
        'phone': '0300-8220220',
        'address': 'Ummat Welfare Trust',
        'district': 'All'
      },

      // ════════════════════════════════
      // ATTOCK
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Attock',
        'type': 'hospital',
        'phone': '057-9316031',
        'address': 'Attock City',
        'district': 'Attock'
      },
      {
        'name': 'THQ Hospital Hazro',
        'type': 'hospital',
        'phone': '057-9316100',
        'address': 'Hazro, Attock',
        'district': 'Attock'
      },
      {
        'name': 'THQ Hospital Fateh Jang',
        'type': 'hospital',
        'phone': '057-9316200',
        'address': 'Fateh Jang',
        'district': 'Attock'
      },
      {
        'name': 'RHC Pindi Gheb',
        'type': 'clinic',
        'phone': '057-9316300',
        'address': 'Pindi Gheb, Attock',
        'district': 'Attock'
      },

      // ════════════════════════════════
      // BAHAWALNAGAR
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Bahawalnagar',
        'type': 'hospital',
        'phone': '063-9240051',
        'address': 'Bahawalnagar',
        'district': 'Bahawalnagar'
      },
      {
        'name': 'THQ Hospital Haroonabad',
        'type': 'hospital',
        'phone': '063-9240200',
        'address': 'Haroonabad',
        'district': 'Bahawalnagar'
      },
      {
        'name': 'THQ Hospital Chishtian',
        'type': 'hospital',
        'phone': '063-9240300',
        'address': 'Chishtian',
        'district': 'Bahawalnagar'
      },
      {
        'name': 'THQ Hospital Fortabbas',
        'type': 'hospital',
        'phone': '063-9240400',
        'address': 'Fort Abbas',
        'district': 'Bahawalnagar'
      },
      {
        'name': 'RHC Minchinabad',
        'type': 'clinic',
        'phone': '063-9240500',
        'address': 'Minchinabad',
        'district': 'Bahawalnagar'
      },

      // ════════════════════════════════
      // BAHAWALPUR
      // ════════════════════════════════
      {
        'name': 'Victoria Hospital Bahawalpur',
        'type': 'hospital',
        'phone': '062-9255101',
        'address': 'Bahawalpur',
        'district': 'Bahawalpur'
      },
      {
        'name': 'DHQ Hospital Bahawalpur',
        'type': 'hospital',
        'phone': '062-9255200',
        'address': 'Bahawalpur',
        'district': 'Bahawalpur'
      },
      {
        'name': 'Children Hospital Bahawalpur',
        'type': 'hospital',
        'phone': '062-9255300',
        'address': 'Bahawalpur',
        'district': 'Bahawalpur'
      },
      {
        'name': 'THQ Hospital Ahmadpur East',
        'type': 'hospital',
        'phone': '062-9255400',
        'address': 'Ahmadpur East',
        'district': 'Bahawalpur'
      },
      {
        'name': 'THQ Hospital Khairpur Tamewali',
        'type': 'hospital',
        'phone': '062-9255500',
        'address': 'Khairpur Tamewali',
        'district': 'Bahawalpur'
      },

      // ════════════════════════════════
      // BHAKKAR
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Bhakkar',
        'type': 'hospital',
        'phone': '045-9200051',
        'address': 'Bhakkar',
        'district': 'Bhakkar'
      },
      {
        'name': 'THQ Hospital Mankera',
        'type': 'hospital',
        'phone': '045-9200200',
        'address': 'Mankera, Bhakkar',
        'district': 'Bhakkar'
      },
      {
        'name': 'THQ Hospital Darya Khan',
        'type': 'hospital',
        'phone': '045-9200300',
        'address': 'Darya Khan',
        'district': 'Bhakkar'
      },
      {
        'name': 'RHC Kallur Kot',
        'type': 'clinic',
        'phone': '045-9200400',
        'address': 'Kallur Kot, Bhakkar',
        'district': 'Bhakkar'
      },

      // ════════════════════════════════
      // CHAKWAL
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Chakwal',
        'type': 'hospital',
        'phone': '0543-9230051',
        'address': 'Chakwal',
        'district': 'Chakwal'
      },
      {
        'name': 'THQ Hospital Talagang',
        'type': 'hospital',
        'phone': '0543-9230200',
        'address': 'Talagang, Chakwal',
        'district': 'Chakwal'
      },
      {
        'name': 'THQ Hospital Choa Saidan Shah',
        'type': 'hospital',
        'phone': '0543-9230300',
        'address': 'Choa Saidan Shah',
        'district': 'Chakwal'
      },
      {
        'name': 'RHC Lawa',
        'type': 'clinic',
        'phone': '0543-9230400',
        'address': 'Lawa, Chakwal',
        'district': 'Chakwal'
      },

      // ════════════════════════════════
      // CHINIOT
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Chiniot',
        'type': 'hospital',
        'phone': '047-9230051',
        'address': 'Chiniot',
        'district': 'Chiniot'
      },
      {
        'name': 'THQ Hospital Bhawana',
        'type': 'hospital',
        'phone': '047-9230200',
        'address': 'Bhawana, Chiniot',
        'district': 'Chiniot'
      },
      {
        'name': 'THQ Hospital Lalian',
        'type': 'hospital',
        'phone': '047-9230300',
        'address': 'Lalian, Chiniot',
        'district': 'Chiniot'
      },

      // ════════════════════════════════
      // DERA GHAZI KHAN
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital DG Khan',
        'type': 'hospital',
        'phone': '064-9260051',
        'address': 'Dera Ghazi Khan',
        'district': 'Dera Ghazi Khan'
      },
      {
        'name': 'THQ Hospital Taunsa',
        'type': 'hospital',
        'phone': '064-9260200',
        'address': 'Taunsa Sharif',
        'district': 'Dera Ghazi Khan'
      },
      {
        'name': 'THQ Hospital Kot Chutta',
        'type': 'hospital',
        'phone': '064-9260300',
        'address': 'Kot Chutta',
        'district': 'Dera Ghazi Khan'
      },
      {
        'name': 'RHC Tribal Area DGK',
        'type': 'clinic',
        'phone': '064-9260400',
        'address': 'DG Khan',
        'district': 'Dera Ghazi Khan'
      },

      // ════════════════════════════════
      // FAISALABAD
      // ════════════════════════════════
      {
        'name': 'Allied Hospital Faisalabad',
        'type': 'hospital',
        'phone': '041-9220425',
        'address': 'Jaranwala Road, Faisalabad',
        'district': 'Faisalabad'
      },
      {
        'name': 'DHQ Hospital Faisalabad',
        'type': 'hospital',
        'phone': '041-9220088',
        'address': 'Faisalabad',
        'district': 'Faisalabad'
      },
      {
        'name': 'Children Hospital Faisalabad',
        'type': 'hospital',
        'phone': '041-9220500',
        'address': 'Faisalabad',
        'district': 'Faisalabad'
      },
      {
        'name': 'THQ Hospital Jaranwala',
        'type': 'hospital',
        'phone': '041-4310023',
        'address': 'Jaranwala',
        'district': 'Faisalabad'
      },
      {
        'name': 'THQ Hospital Sammundri',
        'type': 'hospital',
        'phone': '041-4390023',
        'address': 'Sammundri',
        'district': 'Faisalabad'
      },
      {
        'name': 'THQ Hospital Tandlianwala',
        'type': 'hospital',
        'phone': '041-4350023',
        'address': 'Tandlianwala',
        'district': 'Faisalabad'
      },
      {
        'name': 'THQ Hospital Chak Jhumra',
        'type': 'hospital',
        'phone': '041-4370023',
        'address': 'Chak Jhumra',
        'district': 'Faisalabad'
      },

      // ════════════════════════════════
      // GUJRANWALA
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Gujranwala',
        'type': 'hospital',
        'phone': '055-9200261',
        'address': 'Gujranwala',
        'district': 'Gujranwala'
      },
      {
        'name': 'THQ Hospital Wazirabad',
        'type': 'hospital',
        'phone': '055-9200100',
        'address': 'Wazirabad',
        'district': 'Gujranwala'
      },
      {
        'name': 'THQ Hospital Kamoke',
        'type': 'hospital',
        'phone': '055-9200200',
        'address': 'Kamoke',
        'district': 'Gujranwala'
      },
      {
        'name': 'THQ Hospital Nowshera Virkan',
        'type': 'hospital',
        'phone': '055-9200300',
        'address': 'Nowshera Virkan',
        'district': 'Gujranwala'
      },
      {
        'name': 'RHC Qila Didar Singh',
        'type': 'clinic',
        'phone': '055-9200400',
        'address': 'Qila Didar Singh',
        'district': 'Gujranwala'
      },

      // ════════════════════════════════
      // GUJRAT
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Gujrat',
        'type': 'hospital',
        'phone': '053-9260051',
        'address': 'Gujrat',
        'district': 'Gujrat'
      },
      {
        'name': 'THQ Hospital Kharian',
        'type': 'hospital',
        'phone': '053-9260200',
        'address': 'Kharian',
        'district': 'Gujrat'
      },
      {
        'name': 'THQ Hospital Sarai Alamgir',
        'type': 'hospital',
        'phone': '053-9260300',
        'address': 'Sarai Alamgir',
        'district': 'Gujrat'
      },
      {
        'name': 'RHC Kunjah',
        'type': 'clinic',
        'phone': '053-9260400',
        'address': 'Kunjah, Gujrat',
        'district': 'Gujrat'
      },

      // ════════════════════════════════
      // HAFIZABAD
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Hafizabad',
        'type': 'hospital',
        'phone': '0547-9230051',
        'address': 'Hafizabad',
        'district': 'Hafizabad'
      },
      {
        'name': 'THQ Hospital Pindi Bhattian',
        'type': 'hospital',
        'phone': '0547-9230200',
        'address': 'Pindi Bhattian',
        'district': 'Hafizabad'
      },
      {
        'name': 'RHC Sukheke',
        'type': 'clinic',
        'phone': '0547-9230300',
        'address': 'Sukheke, Hafizabad',
        'district': 'Hafizabad'
      },

      // ════════════════════════════════
      // JHANG
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Jhang',
        'type': 'hospital',
        'phone': '047-9200051',
        'address': 'Jhang',
        'district': 'Jhang'
      },
      {
        'name': 'THQ Hospital Chiniot Road Jhang',
        'type': 'hospital',
        'phone': '047-9200200',
        'address': 'Jhang',
        'district': 'Jhang'
      },
      {
        'name': 'THQ Hospital Shorkot',
        'type': 'hospital',
        'phone': '047-9200300',
        'address': 'Shorkot',
        'district': 'Jhang'
      },
      {
        'name': 'THQ Hospital Ahmad Nagar',
        'type': 'hospital',
        'phone': '047-9200400',
        'address': 'Ahmad Nagar',
        'district': 'Jhang'
      },

      // ════════════════════════════════
      // JHELUM
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Jhelum',
        'type': 'hospital',
        'phone': '0544-9270051',
        'address': 'Jhelum',
        'district': 'Jhelum'
      },
      {
        'name': 'THQ Hospital Pind Dadan Khan',
        'type': 'hospital',
        'phone': '0544-9270200',
        'address': 'Pind Dadan Khan',
        'district': 'Jhelum'
      },
      {
        'name': 'THQ Hospital Sohawa',
        'type': 'hospital',
        'phone': '0544-9270300',
        'address': 'Sohawa, Jhelum',
        'district': 'Jhelum'
      },

      // ════════════════════════════════
      // KASUR
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Kasur',
        'type': 'hospital',
        'phone': '049-2762023',
        'address': 'Kasur',
        'district': 'Kasur'
      },
      {
        'name': 'THQ Hospital Chunian',
        'type': 'hospital',
        'phone': '049-4370023',
        'address': 'Chunian, Kasur',
        'district': 'Kasur'
      },
      {
        'name': 'THQ Hospital Pattoki',
        'type': 'hospital',
        'phone': '049-4430023',
        'address': 'Pattoki',
        'district': 'Kasur'
      },
      {
        'name': 'RHC Phool Nagar',
        'type': 'clinic',
        'phone': '049-4460023',
        'address': 'Phool Nagar, Kasur',
        'district': 'Kasur'
      },

      // ════════════════════════════════
      // KHANEWAL
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Khanewal',
        'type': 'hospital',
        'phone': '065-9200051',
        'address': 'Khanewal',
        'district': 'Khanewal'
      },
      {
        'name': 'THQ Hospital Mian Channu',
        'type': 'hospital',
        'phone': '065-9200200',
        'address': 'Mian Channu',
        'district': 'Khanewal'
      },
      {
        'name': 'THQ Hospital Kabirwala',
        'type': 'hospital',
        'phone': '065-9200300',
        'address': 'Kabirwala',
        'district': 'Khanewal'
      },
      {
        'name': 'RHC Tulamba',
        'type': 'clinic',
        'phone': '065-9200400',
        'address': 'Tulamba, Khanewal',
        'district': 'Khanewal'
      },

      // ════════════════════════════════
      // KHUSHAB
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Khushab',
        'type': 'hospital',
        'phone': '0454-9230051',
        'address': 'Khushab',
        'district': 'Khushab'
      },
      {
        'name': 'THQ Hospital Joharabad',
        'type': 'hospital',
        'phone': '0454-9230200',
        'address': 'Joharabad',
        'district': 'Khushab'
      },
      {
        'name': 'THQ Hospital Nowshera',
        'type': 'hospital',
        'phone': '0454-9230300',
        'address': 'Nowshera, Khushab',
        'district': 'Khushab'
      },

      // ════════════════════════════════
      // LAHORE
      // ════════════════════════════════
      {
        'name': 'Services Hospital Lahore',
        'type': 'hospital',
        'phone': '042-99203330',
        'address': 'Shadman, Lahore',
        'district': 'Lahore'
      },
      {
        'name': 'Mayo Hospital Lahore',
        'type': 'hospital',
        'phone': '042-99211114',
        'address': 'Nila Gumbad, Lahore',
        'district': 'Lahore'
      },
      {
        'name': 'Jinnah Hospital Lahore',
        'type': 'hospital',
        'phone': '042-99231380',
        'address': 'Jail Road, Lahore',
        'district': 'Lahore'
      },
      {
        'name': 'General Hospital Lahore',
        'type': 'hospital',
        'phone': '042-99211111',
        'address': 'Mall Road, Lahore',
        'district': 'Lahore'
      },
      {
        'name': 'Children Hospital Lahore',
        'type': 'hospital',
        'phone': '042-99231400',
        'address': 'Ferozepur Road, Lahore',
        'district': 'Lahore'
      },
      {
        'name': 'Sir Ganga Ram Hospital',
        'type': 'hospital',
        'phone': '042-99211600',
        'address': 'Queens Road, Lahore',
        'district': 'Lahore'
      },

      // ════════════════════════════════
      // LAYYAH
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Layyah',
        'type': 'hospital',
        'phone': '0606-9200051',
        'address': 'Layyah',
        'district': 'Layyah'
      },
      {
        'name': 'THQ Hospital Chowk Azam',
        'type': 'hospital',
        'phone': '0606-9200200',
        'address': 'Chowk Azam',
        'district': 'Layyah'
      },
      {
        'name': 'THQ Hospital Karor Lal Eisan',
        'type': 'hospital',
        'phone': '0606-9200300',
        'address': 'Karor Lal Eisan',
        'district': 'Layyah'
      },

      // ════════════════════════════════
      // LODHRAN
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Lodhran',
        'type': 'hospital',
        'phone': '0608-9200051',
        'address': 'Lodhran',
        'district': 'Lodhran'
      },
      {
        'name': 'THQ Hospital Kahror Pakka',
        'type': 'hospital',
        'phone': '0608-9200200',
        'address': 'Kahror Pakka',
        'district': 'Lodhran'
      },
      {
        'name': 'THQ Hospital Dunyapur',
        'type': 'hospital',
        'phone': '0608-9200300',
        'address': 'Dunyapur',
        'district': 'Lodhran'
      },

      // ════════════════════════════════
      // MANDI BAHAUDDIN
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Mandi Bahauddin',
        'type': 'hospital',
        'phone': '0546-9230051',
        'address': 'Mandi Bahauddin',
        'district': 'Mandi Bahauddin'
      },
      {
        'name': 'THQ Hospital Phalia',
        'type': 'hospital',
        'phone': '0546-9230200',
        'address': 'Phalia',
        'district': 'Mandi Bahauddin'
      },
      {
        'name': 'THQ Hospital Malikwal',
        'type': 'hospital',
        'phone': '0546-9230300',
        'address': 'Malikwal',
        'district': 'Mandi Bahauddin'
      },

      // ════════════════════════════════
      // MIANWALI
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Mianwali',
        'type': 'hospital',
        'phone': '0459-9230051',
        'address': 'Mianwali',
        'district': 'Mianwali'
      },
      {
        'name': 'THQ Hospital Isa Khel',
        'type': 'hospital',
        'phone': '0459-9230200',
        'address': 'Isa Khel',
        'district': 'Mianwali'
      },
      {
        'name': 'THQ Hospital Piplan',
        'type': 'hospital',
        'phone': '0459-9230300',
        'address': 'Piplan',
        'district': 'Mianwali'
      },

      // ════════════════════════════════
      // MULTAN
      // ════════════════════════════════
      {
        'name': 'Nishtar Hospital Multan',
        'type': 'hospital',
        'phone': '061-9200300',
        'address': 'Nishtar Road, Multan',
        'district': 'Multan'
      },
      {
        'name': 'DHQ Hospital Multan',
        'type': 'hospital',
        'phone': '061-9200051',
        'address': 'Multan',
        'district': 'Multan'
      },
      {
        'name': 'Children Hospital Multan',
        'type': 'hospital',
        'phone': '061-9200400',
        'address': 'Multan',
        'district': 'Multan'
      },
      {
        'name': 'THQ Hospital Shujabad',
        'type': 'hospital',
        'phone': '061-9200500',
        'address': 'Shujabad',
        'district': 'Multan'
      },
      {
        'name': 'THQ Hospital Jalalpur Pirwala',
        'type': 'hospital',
        'phone': '061-9200600',
        'address': 'Jalalpur Pirwala',
        'district': 'Multan'
      },

      // ════════════════════════════════
      // MUZAFFARGARH
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Muzaffargarh',
        'type': 'hospital',
        'phone': '066-9200051',
        'address': 'Muzaffargarh',
        'district': 'Muzaffargarh'
      },
      {
        'name': 'THQ Hospital Kot Addu',
        'type': 'hospital',
        'phone': '066-9200200',
        'address': 'Kot Addu',
        'district': 'Muzaffargarh'
      },
      {
        'name': 'THQ Hospital Alipur',
        'type': 'hospital',
        'phone': '066-9200300',
        'address': 'Alipur',
        'district': 'Muzaffargarh'
      },
      {
        'name': 'THQ Hospital Jatoi',
        'type': 'hospital',
        'phone': '066-9200400',
        'address': 'Jatoi',
        'district': 'Muzaffargarh'
      },

      // ════════════════════════════════
      // NAROWAL
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Narowal',
        'type': 'hospital',
        'phone': '0542-9230051',
        'address': 'Narowal',
        'district': 'Narowal'
      },
      {
        'name': 'THQ Hospital Shakargarh',
        'type': 'hospital',
        'phone': '0542-9230200',
        'address': 'Shakargarh',
        'district': 'Narowal'
      },
      {
        'name': 'RHC Zafarwal',
        'type': 'clinic',
        'phone': '0542-9230300',
        'address': 'Zafarwal, Narowal',
        'district': 'Narowal'
      },

      // ════════════════════════════════
      // NANKANA SAHIB
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Nankana Sahib',
        'type': 'hospital',
        'phone': '056-9200051',
        'address': 'Nankana Sahib',
        'district': 'Nankana Sahib'
      },
      {
        'name': 'THQ Hospital Shahkot',
        'type': 'hospital',
        'phone': '056-9200200',
        'address': 'Shahkot',
        'district': 'Nankana Sahib'
      },
      {
        'name': 'RHC Sangla Hill',
        'type': 'clinic',
        'phone': '056-9200300',
        'address': 'Sangla Hill',
        'district': 'Nankana Sahib'
      },

      // ════════════════════════════════
      // OKARA
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Okara',
        'type': 'hospital',
        'phone': '044-2520601',
        'address': 'Hospital Road, Okara',
        'district': 'Okara'
      },
      {
        'name': 'THQ Hospital Depalpur',
        'type': 'hospital',
        'phone': '044-4540032',
        'address': 'Main Bazar, Depalpur',
        'district': 'Okara'
      },
      {
        'name': 'THQ Hospital Renala Khurd',
        'type': 'hospital',
        'phone': '044-4460023',
        'address': 'Renala Khurd',
        'district': 'Okara'
      },
      {
        'name': 'RHC Haveli Lakha',
        'type': 'clinic',
        'phone': '044-4550021',
        'address': 'Haveli Lakha',
        'district': 'Okara'
      },
      {
        'name': 'RHC Basirpur',
        'type': 'clinic',
        'phone': '044-2661042',
        'address': 'Basirpur, Okara',
        'district': 'Okara'
      },

      // ════════════════════════════════
      // PAKPATTAN
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Pakpattan',
        'type': 'hospital',
        'phone': '0457-9230051',
        'address': 'Pakpattan',
        'district': 'Pakpattan'
      },
      {
        'name': 'THQ Hospital Arifwala',
        'type': 'hospital',
        'phone': '0457-9230200',
        'address': 'Arifwala',
        'district': 'Pakpattan'
      },
      {
        'name': 'RHC Chak 26',
        'type': 'clinic',
        'phone': '0457-9230300',
        'address': 'Pakpattan',
        'district': 'Pakpattan'
      },

      // ════════════════════════════════
      // RAHIM YAR KHAN
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Rahim Yar Khan',
        'type': 'hospital',
        'phone': '068-9240051',
        'address': 'Rahim Yar Khan',
        'district': 'Rahim Yar Khan'
      },
      {
        'name': 'THQ Hospital Sadiqabad',
        'type': 'hospital',
        'phone': '068-9240200',
        'address': 'Sadiqabad',
        'district': 'Rahim Yar Khan'
      },
      {
        'name': 'THQ Hospital Liaquatpur',
        'type': 'hospital',
        'phone': '068-9240300',
        'address': 'Liaquatpur',
        'district': 'Rahim Yar Khan'
      },
      {
        'name': 'THQ Hospital Khanpur',
        'type': 'hospital',
        'phone': '068-9240400',
        'address': 'Khanpur',
        'district': 'Rahim Yar Khan'
      },

      // ════════════════════════════════
      // RAJANPUR
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Rajanpur',
        'type': 'hospital',
        'phone': '0604-9200051',
        'address': 'Rajanpur',
        'district': 'Rajanpur'
      },
      {
        'name': 'THQ Hospital Jampur',
        'type': 'hospital',
        'phone': '0604-9200200',
        'address': 'Jampur',
        'district': 'Rajanpur'
      },
      {
        'name': 'THQ Hospital Rojhan',
        'type': 'hospital',
        'phone': '0604-9200300',
        'address': 'Rojhan',
        'district': 'Rajanpur'
      },

      // ════════════════════════════════
      // RAWALPINDI
      // ════════════════════════════════
      {
        'name': 'Holy Family Hospital',
        'type': 'hospital',
        'phone': '051-9290301',
        'address': 'Satellite Town, Rawalpindi',
        'district': 'Rawalpindi'
      },
      {
        'name': 'DHQ Hospital Rawalpindi',
        'type': 'hospital',
        'phone': '051-9290100',
        'address': 'Rawalpindi',
        'district': 'Rawalpindi'
      },
      {
        'name': 'Benazir Bhutto Hospital',
        'type': 'hospital',
        'phone': '051-9281030',
        'address': 'Rawalpindi',
        'district': 'Rawalpindi'
      },
      {
        'name': 'THQ Hospital Taxila',
        'type': 'hospital',
        'phone': '051-9314200',
        'address': 'Taxila',
        'district': 'Rawalpindi'
      },
      {
        'name': 'THQ Hospital Gujar Khan',
        'type': 'hospital',
        'phone': '051-9314300',
        'address': 'Gujar Khan',
        'district': 'Rawalpindi'
      },
      {
        'name': 'THQ Hospital Kahuta',
        'type': 'hospital',
        'phone': '051-9314400',
        'address': 'Kahuta',
        'district': 'Rawalpindi'
      },

      // ════════════════════════════════
      // SAHIWAL
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Sahiwal',
        'type': 'hospital',
        'phone': '040-9200301',
        'address': 'Sahiwal',
        'district': 'Sahiwal'
      },
      {
        'name': 'THQ Hospital Chichawatni',
        'type': 'hospital',
        'phone': '040-5482023',
        'address': 'Chichawatni',
        'district': 'Sahiwal'
      },
      {
        'name': 'THQ Hospital Okara Road Sahiwal',
        'type': 'hospital',
        'phone': '040-9200400',
        'address': 'Sahiwal',
        'district': 'Sahiwal'
      },

      // ════════════════════════════════
      // SARGODHA
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Sargodha',
        'type': 'hospital',
        'phone': '048-9230351',
        'address': 'Sargodha',
        'district': 'Sargodha'
      },
      {
        'name': 'THQ Hospital Bhalwal',
        'type': 'hospital',
        'phone': '048-6620023',
        'address': 'Bhalwal',
        'district': 'Sargodha'
      },
      {
        'name': 'THQ Hospital Shahpur',
        'type': 'hospital',
        'phone': '048-6650023',
        'address': 'Shahpur',
        'district': 'Sargodha'
      },
      {
        'name': 'THQ Hospital Kot Momin',
        'type': 'hospital',
        'phone': '048-6640023',
        'address': 'Kot Momin',
        'district': 'Sargodha'
      },
      {
        'name': 'RHC Sillanwali',
        'type': 'clinic',
        'phone': '048-9230400',
        'address': 'Sillanwali',
        'district': 'Sargodha'
      },

      // ════════════════════════════════
      // SHEIKHUPURA
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Sheikhupura',
        'type': 'hospital',
        'phone': '056-9200201',
        'address': 'Sheikhupura',
        'district': 'Sheikhupura'
      },
      {
        'name': 'THQ Hospital Safdarabad',
        'type': 'hospital',
        'phone': '056-9200300',
        'address': 'Safdarabad',
        'district': 'Sheikhupura'
      },
      {
        'name': 'THQ Hospital Ferozewala',
        'type': 'hospital',
        'phone': '056-9200400',
        'address': 'Ferozewala',
        'district': 'Sheikhupura'
      },
      {
        'name': 'RHC Muridke',
        'type': 'clinic',
        'phone': '056-9200500',
        'address': 'Muridke',
        'district': 'Sheikhupura'
      },

      // ════════════════════════════════
      // SIALKOT
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Sialkot',
        'type': 'hospital',
        'phone': '052-9250051',
        'address': 'Sialkot',
        'district': 'Sialkot'
      },
      {
        'name': 'THQ Hospital Daska',
        'type': 'hospital',
        'phone': '052-9250200',
        'address': 'Daska',
        'district': 'Sialkot'
      },
      {
        'name': 'THQ Hospital Sambrial',
        'type': 'hospital',
        'phone': '052-9250300',
        'address': 'Sambrial',
        'district': 'Sialkot'
      },
      {
        'name': 'THQ Hospital Pasrur',
        'type': 'hospital',
        'phone': '052-9250400',
        'address': 'Pasrur',
        'district': 'Sialkot'
      },

      // ════════════════════════════════
      // TOBA TEK SINGH
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Toba Tek Singh',
        'type': 'hospital',
        'phone': '046-9230051',
        'address': 'Toba Tek Singh',
        'district': 'Toba Tek Singh'
      },
      {
        'name': 'THQ Hospital Gojra',
        'type': 'hospital',
        'phone': '046-9230200',
        'address': 'Gojra',
        'district': 'Toba Tek Singh'
      },
      {
        'name': 'THQ Hospital Kamalia',
        'type': 'hospital',
        'phone': '046-9230300',
        'address': 'Kamalia',
        'district': 'Toba Tek Singh'
      },
      {
        'name': 'RHC Pir Mahal',
        'type': 'clinic',
        'phone': '046-9230400',
        'address': 'Pir Mahal',
        'district': 'Toba Tek Singh'
      },

      // ════════════════════════════════
      // VEHARI
      // ════════════════════════════════
      {
        'name': 'DHQ Hospital Vehari',
        'type': 'hospital',
        'phone': '067-9200051',
        'address': 'Vehari',
        'district': 'Vehari'
      },
      {
        'name': 'THQ Hospital Burewala',
        'type': 'hospital',
        'phone': '067-9200200',
        'address': 'Burewala',
        'district': 'Vehari'
      },
      {
        'name': 'THQ Hospital Mailsi',
        'type': 'hospital',
        'phone': '067-9200300',
        'address': 'Mailsi',
        'district': 'Vehari'
      },
      {
        'name': 'RHC Kehroha',
        'type': 'clinic',
        'phone': '067-9200400',
        'address': 'Kehroha, Vehari',
        'district': 'Vehari'
      },
    ];

    for (var c in contacts) {
      batch.insert('emergency_contacts', c);
    }
    await batch.commit(noResult: true);
  }

  // ── User queries ──────────────────────────────────────
  static Future<int> registerUser(Map<String, dynamic> user) async {
    try {
      final db = await database;
      return await db.insert(
        'users',
        user,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      return -1;
    }
  }

  static Future<Map<String, dynamic>?> loginUser(String phone,
      String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'phone = ? AND password = ?',
      whereArgs: [phone, password],
    );
    return result.isNotEmpty ? result.first : null;
  }

  // ── Disease queries ───────────────────────────────────
  static Future<List<Map<String, dynamic>>> searchDiseases(String input) async {
    final db = await database;


    final words = input
        .toLowerCase()
        .replaceAll('،', ',')
        .replaceAll('،', ',')
        .split(RegExp(r'[,\s]+'))
        .where((w) => w.length > 2)
        .toList();

    if (words.isEmpty) return [];

    // Saari diseases lao
    final allDiseases = await db.query('diseases');

    // Har disease ko score do
    final scored = <Map<String, dynamic>>[];

    for (final disease in allDiseases) {
      final symptomsEn = disease['symptoms'].toString().toLowerCase();
      final symptomsUr = disease['symptoms_ur'].toString();
      final nameEn = disease['name_en'].toString().toLowerCase();
      final nameUr = disease['name_ur'].toString();

      int matchCount = 0;

      for (final word in words) {
        if (symptomsEn.contains(word) ||
            symptomsUr.contains(word) ||
            nameEn.contains(word) ||
            nameUr.contains(word)) {
          matchCount++;
        }
      }

      final matchPercent = matchCount / words.length;
      if (matchPercent >= 0.5) {
        scored.add({
          ...disease,
          '_score': matchCount,
          '_percent': matchPercent,
        });
      }
    }

    scored.sort((a, b) =>
        (b['_score'] as int).compareTo(a['_score'] as int));

    return scored.take(2).toList();
  }

  // ── Emergency contacts queries ────────────────────────
  static Future<List<Map<String, dynamic>>> getContacts({
    String district = 'All',
  }) async {
    final db = await database;

    if (district == 'All') {
      return await db.query(
        'emergency_contacts',
        where: 'district = ?',
        whereArgs: ['All'],
      );
    }

    final allContacts = await db.query(
      'emergency_contacts',
      where: 'district = ?',
      whereArgs: ['All'],
    );

    final districtContacts = await db.query(
      'emergency_contacts',
      where: 'district = ?',
      whereArgs: [district],
    );

    return [...allContacts, ...districtContacts];
  }
  // History save karo
  static Future<void> saveHistory({
    required String userPhone,
    required String symptoms,
    required String diseaseFound,
  }) async {
    final db = await database;
    await db.insert('search_history', {
      'user_phone': userPhone,
      'symptoms': symptoms,
      'disease_found': diseaseFound,
      'search_date': DateTime.now().toString().substring(0, 16),
    });
  }

// History load karo
  static Future<List<Map<String, dynamic>>> getHistory(
      String userPhone) async {
    final db = await database;
    return await db.query(
      'search_history',
      where: 'user_phone = ?',
      whereArgs: [userPhone],
      orderBy: 'id DESC',
      limit: 20,
    );
  }

// History delete karo
  static Future<void> clearHistory(String userPhone) async {
    final db = await database;
    await db.delete(
      'search_history',
      where: 'user_phone = ?',
      whereArgs: [userPhone],
    );
  }
}
