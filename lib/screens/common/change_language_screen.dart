import 'package:flutter/material.dart';
import '../../services/language_service.dart';

class ChangeLanguageScreen extends StatefulWidget {
  const ChangeLanguageScreen({super.key});

  @override
  State<ChangeLanguageScreen> createState() => _ChangeLanguageScreenState();
}

class _ChangeLanguageScreenState extends State<ChangeLanguageScreen> {
  // To track selection before clicking "Done"
  late Language _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = languageNotifier.value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Change Language",
          style: TextStyle(
            color: Color(0xFF1E1E2C),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              // Apply the language change globally
              languageNotifier.changeLanguage(_selectedLanguage);
              Navigator.pop(context);
            },
            child: const Text(
              "Done",
              style: TextStyle(
                color: Color(0xFFC0E945), // kLimeGreen from your app
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          )
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: Language.languageList().length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final language = Language.languageList()[index];
          final isSelected = language.id == _selectedLanguage.id;

          return InkWell(
            onTap: () {
              setState(() {
                _selectedLanguage = language;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8),
              child: Row(
                children: [
                  // Flag
                  Container(
                    width: 30,
                    alignment: Alignment.center,
                    child: Text(
                      language.flag,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 15),
                  // Language Name
                  Expanded(
                    child: Text(
                      language.name,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  // Checkmark
                  if (isSelected)
                    const Icon(
                      Icons.check,
                      color: Color(0xFFC0E945), // kLimeGreen
                      size: 24,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}