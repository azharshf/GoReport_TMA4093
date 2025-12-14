import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Language {
  final int id;
  final String name;
  final String flag;
  final String languageCode;

  Language(this.id, this.name, this.flag, this.languageCode);

  static List<Language> languageList() {
    return <Language>[
      Language(1, "Indonesian", "🇮🇩", "id"),
      Language(2, "English (US)", "🇺🇸", "en"),
      Language(3, "Bahasa Melayu", "🇲🇾", "ms"),
      Language(4, "Italian", "🇮🇹", "it"),
      Language(5, "French", "🇫🇷", "fr"),
      Language(6, "German", "🇩🇪", "de"),
      Language(7, "Japanese", "🇯🇵", "ja"),
      Language(8, "Russian", "🇷🇺", "ru"),
      Language(9, "Swedish", "🇸🇪", "sv"),
    ];
  }
}

class AppLocalizations {
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // General
      'cancel': 'Cancel',
      'done': 'Done',
      
      // Profile
      'profile': 'Profile',
      'upgrade': 'Upgrade to GoReport Pro',
      'rate_app': 'Rate GoReport',
      'privacy': 'Data Privacy & Security',
      'change_lang': 'Change Language',
      'logout': 'Log out',
      'logout_confirm': 'Are you sure, you want to log out?',
      
      // Login
      'welcome_back': 'Welcome Back!',
      'signin_subtitle': 'Sign in to your account',
      'signin_google': 'Sign in with Google',
      'or': 'OR',
      'email_hint': 'Type your email',
      'password_hint': 'Type your password',
      'forgot_password': 'Forgot Password?',
      'signin_btn': 'Sign In',
      'no_account': "Don't have account? ",
      'signup_link': 'Sign Up',

      // Home
      'hi_user': 'Hi, LettuBoost',
      'recent_reports': 'Recent Reports',
      'see_all': 'See All',
      'graphs_analytics': 'Graphs & Analytics',
      'view_analytics': 'View Analytics',
      'reports_insight': 'Reports insights & trends',
      'home_tab': 'Home',
      'list_tab': 'List',
      'docs_tab': 'Docs',
      'profile_tab': 'Profile',
      'edit': 'Edit',
      'download': 'Download',
      
      // Help Center
      'help_center': 'Help Center',
      'search_hint': 'Search the knowledge base...',
      'get_more_questions': 'Get more questions?',
      'contact_support_desc': 'You may also send a message to our customer support for further questions.',
      'get_touch': 'Get in touch with us',
      'ai_support_title': 'AI Support Assistant',
      'ai_support_desc': 'We are here to assist you better via online chat.',
      'ask_ai': 'Ask AI Helper',
      'no_result': 'No result for ',
      'try_another_keyword': 'Try to enter another keyword that related',

      // Data Security
      'data_security_title': 'Data Security Policy',
      'data_security_body': 'GoReport is committed to protecting the confidentiality, integrity, and availability of all information collected. This Data Security Policy explains how we safeguard data in accordance with standards like GDPR, CCPA, and others.\n\nTo ensure strong security, GoReport uses encryption for data in transit and at rest, maintains secure access controls, monitors system activity, and applies authentication measures to verify authorized users.',
    },
    'ms': {
      // General
      'cancel': 'Batal',
      'done': 'Selesai',
      
      // Profile
      'profile': 'Profil',
      'upgrade': 'Naik Taraf ke GoReport Pro',
      'rate_app': 'Nilaikan GoReport',
      'privacy': 'Privasi & Keselamatan Data',
      'change_lang': 'Tukar Bahasa',
      'logout': 'Log Keluar',
      'logout_confirm': 'Adakah anda pasti mahu log keluar?',

      // Login
      'welcome_back': 'Selamat Kembali!',
      'signin_subtitle': 'Log masuk ke akaun anda',
      'signin_google': 'Log masuk dengan Google',
      'or': 'ATAU',
      'email_hint': 'Masukkan e-mel anda',
      'password_hint': 'Masukkan kata laluan',
      'forgot_password': 'Lupa Kata Laluan?',
      'signin_btn': 'Log Masuk',
      'no_account': "Tiada akaun? ",
      'signup_link': 'Daftar',

      // Home
      'hi_user': 'Hai, LettuBoost',
      'recent_reports': 'Laporan Terkini',
      'see_all': 'Lihat Semua',
      'graphs_analytics': 'Graf & Analitik',
      'view_analytics': 'Lihat Analitik',
      'reports_insight': 'Wawasan & trend laporan',
      'home_tab': 'Utama',
      'list_tab': 'Senarai',
      'docs_tab': 'Dokumen',
      'profile_tab': 'Profil',
      'edit': 'Sunting',
      'download': 'Muat Turun',

      // Help Center
      'help_center': 'Pusat Bantuan',
      'search_hint': 'Cari pangkalan pengetahuan...',
      'get_more_questions': 'Ada soalan lagi?',
      'contact_support_desc': 'Anda juga boleh menghantar mesej kepada sokongan pelanggan kami untuk soalan lanjut.',
      'get_touch': 'Hubungi kami',
      'ai_support_title': 'Pembantu Sokongan AI',
      'ai_support_desc': 'Kami di sini untuk membantu anda dengan lebih baik melalui sembang dalam talian.',
      'ask_ai': 'Tanya Pembantu AI',
      'no_result': 'Tiada hasil untuk ',
      'try_another_keyword': 'Cuba masukkan kata kunci lain yang berkaitan',

      // Data Security
      'data_security_title': 'Dasar Keselamatan Data',
      'data_security_body': 'GoReport komited untuk melindungi kerahsiaan, integriti, dan ketersediaan semua maklumat yang dikumpul. Dasar Keselamatan Data ini menjelaskan bagaimana kami melindungi data mengikut piawaian seperti GDPR, CCPA, dan lain-lain.\n\nUntuk memastikan keselamatan yang kukuh, GoReport menggunakan penyulitan untuk data semasa transit dan rehat, mengekalkan kawalan akses selamat, memantau aktiviti sistem, dan menggunakan langkah pengesahan untuk mengesahkan pengguna yang diberi kuasa.',
    },
    'id': {
      // General
      'cancel': 'Batal',
      'done': 'Selesai',
      
      // Profile
      'profile': 'Profil',
      'upgrade': 'Tingkatkan ke GoReport Pro',
      'rate_app': 'Beri Nilai GoReport',
      'privacy': 'Privasi & Keamanan Data',
      'change_lang': 'Ganti Bahasa',
      'logout': 'Keluar',
      'logout_confirm': 'Apakah Anda yakin ingin keluar?',

      // Login
      'welcome_back': 'Selamat Datang!',
      'signin_subtitle': 'Masuk ke akun Anda',
      'signin_google': 'Masuk dengan Google',
      'or': 'ATAU',
      'email_hint': 'Masukkan email Anda',
      'password_hint': 'Masukkan kata sandi',
      'forgot_password': 'Lupa Kata Sandi?',
      'signin_btn': 'Masuk',
      'no_account': "Tidak punya akun? ",
      'signup_link': 'Daftar',

      // Home
      'hi_user': 'Hai, LettuBoost',
      'recent_reports': 'Laporan Terkini',
      'see_all': 'Lihat Semua',
      'graphs_analytics': 'Grafik & Analitik',
      'view_analytics': 'Lihat Analitik',
      'reports_insight': 'Wawasan & tren laporan',
      'home_tab': 'Beranda',
      'list_tab': 'Daftar',
      'docs_tab': 'Dokumen',
      'profile_tab': 'Profil',
      'edit': 'Ubah',
      'download': 'Unduh',

      // Help Center
      'help_center': 'Pusat Bantuan',
      'search_hint': 'Cari basis pengetahuan...',
      'get_more_questions': 'Punya pertanyaan lain?',
      'contact_support_desc': 'Anda juga dapat mengirim pesan ke dukungan pelanggan kami untuk pertanyaan lebih lanjut.',
      'get_touch': 'Hubungi kami',
      'ai_support_title': 'Asisten Dukungan AI',
      'ai_support_desc': 'Kami di sini untuk membantu Anda lebih baik melalui obrolan online.',
      'ask_ai': 'Tanya Asisten AI',
      'no_result': 'Tidak ada hasil untuk ',
      'try_another_keyword': 'Coba masukkan kata kunci lain yang terkait',

      // Data Security
      'data_security_title': 'Kebijakan Keamanan Data',
      'data_security_body': 'GoReport berkomitmen untuk melindungi kerahasiaan, integritas, dan ketersediaan semua informasi yang dikumpulkan. Kebijakan Keamanan Data ini menjelaskan bagaimana kami melindungi data sesuai dengan standar seperti GDPR, CCPA, dan lainnya.\n\nUntuk memastikan keamanan yang kuat, GoReport menggunakan enkripsi untuk data saat transit dan istirahat, menjaga kontrol akses yang aman, memantau aktivitas sistem, dan menerapkan langkah-langkah otentikasi untuk memverifikasi pengguna yang berwenang.',
    },
  };

  static String t(String key, String languageCode) {
    // Falls back to English if translation is missing
    return _localizedValues[languageCode]?[key] ?? _localizedValues['en']![key] ?? key;
  }
}

class LanguageNotifier extends ValueNotifier<Language> {
  LanguageNotifier() : super(Language.languageList()[1]); 

  static const String _kLanguageCode = 'selected_language_code';

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedCode = prefs.getString(_kLanguageCode);
    if (savedCode != null) {
      final savedLanguage = Language.languageList().firstWhere(
        (element) => element.languageCode == savedCode,
        orElse: () => Language.languageList()[1],
      );
      value = savedLanguage;
      notifyListeners();
    }
  }

  Future<void> changeLanguage(Language language) async {
    value = language;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguageCode, language.languageCode);
  }
}

final languageNotifier = LanguageNotifier();