import 'package:flutter/material.dart';
import 'services/language_service.dart'; 

const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kLimeGreen = Color(0xFFC0E945);

class DataSecurityScreen extends StatelessWidget {
  const DataSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Language>(
      valueListenable: languageNotifier,
      builder: (context, language, child) {
        String t(String key) => AppLocalizations.t(key, language.languageCode);

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: const BackButton(color: Colors.black),
            actions: [
              IconButton(icon: const Icon(Icons.share_outlined, color: Colors.black), onPressed: () {})
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('data_security_title'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kDarkBlue)),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: kLimeGreen, borderRadius: BorderRadius.circular(5)),
                  child: const Text("15 NOV 2025", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 20),
                Text(
                  t('data_security_body'), 
                  style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
                ),
              ],
            ),
          ),
        );
      }
    );
  }
}