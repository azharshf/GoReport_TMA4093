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
      "desc": "Leverage AI to instantly turn meeting notes and photos into structured, professional documents.",
      "image": "", // Leave empty for the grey placeholder style
    },
    {
      "title": "Automate Your Reporting", // Text from your image (usually this changes)
      "desc": "Leverage AI to instantly turn meeting notes and photos into structured, professional documents.",
      "image": "",
    },
    {
      "title": "Organize Events & Collaborate",
      "desc": "", // The last slide has no description in your image
      "image": "assets/onboarding_bg.png", // The phone mockup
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
            flex: 6, // Takes up 60% of screen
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
                      ? Image.asset(contents[index]['image']!, fit: BoxFit.cover)
                      : Center(child: Icon(Icons.image, size: 50, color: Colors.grey[400])),
                );
              },
            ),
          ),

          // 2. BOTTOM SECTION (Text & Controls)
          Expanded(
            flex: 4, // Takes up 40% of screen
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Progress Bar (The Green Line)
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
                      height: 1.2
                    ),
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
                      // "Get Started" Button (Last Page)
                      ? Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: () {
                                  // Navigate to Login/Home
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
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            SizedBox(height: 15),
                            GestureDetector(
                               onTap: () {},
                               child: RichText(
                                 text: TextSpan(
                                   text: "Have an account? ",
                                   style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                   children: [
                                     TextSpan(
                                       text: "Login",
                                       style: TextStyle(color: kLimeGreen, fontWeight: FontWeight.bold),
                                     )
                                   ]
                                 ),
                               ),
                            )
                          ],
                        )
                      // Circular Arrow Button (Pages 1 & 2)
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
                            child: Icon(Icons.arrow_forward, color: Colors.black, size: 30),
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

  // Helper widget to build the progress lines
  Container buildDot(int index, BuildContext context) {
    return Container(
      height: 4,
      width: _currentIndex == index ? 40 : 40, // Keeps them same width based on your design
      margin: EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _currentIndex == index ? kLimeGreen : Colors.grey[300],
      ),
    );
  }
}