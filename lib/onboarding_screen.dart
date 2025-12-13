import 'package:flutter/material.dart';

// Define Colors here so they are available to this screen
const Color kLimeGreen = Color(0xFFC0E945);
const Color kDarkBlue = Color(0xFF1E1E2C);
const Color kGreyBg = Color(0xFFF3F4F6);

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  // Data for the 3 slides
  List<Map<String, String>> contents = [
    {
      "title": "Automate Your Reporting",
      "desc":
          "Leverage AI to instantly turn meeting notes and photos into structured, professional documents.",
      "image": "",
    },
    {
      "title": "Automate Your Reporting",
      "desc":
          "Leverage AI to instantly turn meeting notes and photos into structured, professional documents.",
      "image": "",
    },
    {
      "title": "Organize Events & Collaborate",
      "desc": "",
      "image": "assets/onboarding_bg.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 1. TOP SECTION (Image/Placeholder)
          Expanded(
            flex: 6,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemCount: contents.length,
              itemBuilder: (context, index) {
                return Container(
                  color: kGreyBg,
                  width: double.infinity,
                  child: contents[index]['image']!.isNotEmpty
                      ? Image.asset(
                          contents[index]['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Icon(Icons.broken_image,
                              size: 50, color: Colors.grey),
                        )
                      : Center(
                          child: Icon(Icons.image,
                              size: 50, color: Colors.grey[400])),
                );
              },
            ),
          ),

          // 2. BOTTOM SECTION (Text & Controls)
          Expanded(
            flex: 4,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Progress Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      contents.length,
                      (index) => buildDot(index, context),
                    ),
                  ),

                  SizedBox(height: 20),

                  // Title
                  Text(
                    contents[_currentIndex]['title']!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: kDarkBlue,
                        height: 1.2),
                  ),

                  // Description
                  if (contents[_currentIndex]['desc']!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Text(
                        contents[_currentIndex]['desc']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.5,
                        ),
                      ),
                    ),

                  Spacer(),

                  // BOTTOM BUTTON LOGIC
                  _currentIndex == contents.length - 1
                      // "Get Started" Button
                      ? Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Add navigation to login page here later
                                  print("Go to Login");
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kLimeGreen,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  "Get Started",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            SizedBox(height: 15),
                            GestureDetector(
                              onTap: () {
                                print("Go to Login");
                              },
                              child: RichText(
                                text: TextSpan(
                                    text: "Have an account? ",
                                    style: TextStyle(
                                        color: Colors.grey[600], fontSize: 12),
                                    children: [
                                      TextSpan(
                                        text: "Login",
                                        style: TextStyle(
                                            color: kLimeGreen,
                                            fontWeight: FontWeight.bold),
                                      )
                                    ]),
                              ),
                            )
                          ],
                        )
                      // Arrow Button
                      : GestureDetector(
                          onTap: () {
                            _controller.nextPage(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeIn,
                            );
                          },
                          child: Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: kLimeGreen,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.arrow_forward,
                                color: Colors.black, size: 30),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Container buildDot(int index, BuildContext context) {
    return Container(
      height: 4,
      width: _currentIndex == index ? 40 : 40,
      margin: EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _currentIndex == index ? kLimeGreen : Colors.grey[300],
      ),
    );
  }
}
