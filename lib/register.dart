import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'signup.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _signUpGlow = false;
  bool _languageDropdownOpen = false;

  final TextEditingController _languageSearchController = TextEditingController();
  String _selectedLanguage = '';
  String _selectedLanguageId = '';

  List<Map<String, String>> languages = [];
  List<Map<String, String>> _filteredLanguages = [];

  @override
  void initState() {
    super.initState();
    _languageSearchController.addListener(_filterLanguages);
    fetchLanguages();
  }

  String get baseUrl {
    if (kIsWeb) {
      return "http://127.0.0.1:8080"; // Web
    } else {
      return "http://10.0.2.2:8080"; // Android emulator
    }
  }

  Future<void> fetchLanguages() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/languages'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          languages = data.map<Map<String, String>>((item) {
            return {
              'id': item['ID'],
              'name': item['Name'],
              'flag': item['Flag'],
            };
          }).toList();
          _filteredLanguages = List.from(languages);
        });
      } else {
        throw Exception('Failed to load languages');
      }
    } catch (e) {
      print('Error fetching languages: $e');
    }
  }

  void _filterLanguages() {
    final query = _languageSearchController.text.toLowerCase();
    setState(() {
      _filteredLanguages = languages
          .where((lang) => lang['name']!.toLowerCase().startsWith(query))
          .toList();
    });
  }

  void _onLanguageSelected(Map<String, String> lang) {
    setState(() {
      _selectedLanguage = lang['name']!;
      _selectedLanguageId = lang['id']!;
      _languageSearchController.text = lang['name']!;
      _languageDropdownOpen = false;
    });
    print('Selected language: $_selectedLanguage');
  }

  void _flickSignInGlow() {
    setState(() {
      _signUpGlow = true; // glow the Sign Up button
    });
    Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _signUpGlow = false);
    });
  }

  // Sign Up click → Navigate only
  void _goToSignUpPage() {
    Navigator.of(context).push(_createRoute());
  }

  // Custom page route for right-to-left slide
  Route _createRoute() {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => SignUpPage(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); // Slide from right
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        final offsetAnimation = animation.drive(tween);

        return SlideTransition(position: offsetAnimation, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const double dropdownHeight = 550;

    return Scaffold(
      backgroundColor: const Color(0xFF0B1320),
      body: Stack(
        children: [
          Positioned(
            top: 60,
            left: 389,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _languageDropdownOpen = !_languageDropdownOpen; // toggle dropdown
                });
              },
              child: Image.asset(
                'assets/images/Vector.png',
                width: 23,
                height: 23,
                color: Colors.white,
              ),
            ),
          ),
          // Welcome texts
          const Positioned(
            top: 100,
            left: 100,
            child: SizedBox(
              width: 220,
              height: 50,
              child: Text(
                'Welcome to',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 28,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const Positioned(
            top: 144,
            left: 100,
            child: Text(
              'Egety Trust',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w700,
                fontSize: 40,
                color: Colors.white,
              ),
            ),
          ),
          const Positioned(
            top: 225,
            left: 1,
            child: SizedBox(
              width: 425,
              height: 72,
              child: Text(
                'Step into a dynamic realm powered by decentralization, '
                'where true data ownership and assets belong to you.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 20,
                  height: 1.0,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Bottom-right rectangle
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset(
              "assets/images/Rectangle2.png",
              width: 180,
              fit: BoxFit.contain,
            ),
          ),

          // Central image
          Positioned(
            top: 318,
            left: 138,
            child: SizedBox(
              width: 153,
              height: 200,
              child: Image.asset(
                'assets/images/Unlocked animstion.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Buttons Column
          // Buttons Column
          Positioned(
            top: 600,
            left: 138,
            child: SizedBox(
              width: 153,
              child: Column(
                children: [
                  // Sign In Button
                  GestureDetector(
                    onTap: _flickSignInGlow,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      width: 150,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 1,
                          color: const Color(0xFF00F0FF),
                        ),
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.transparent,
                      ),
                      child: const Text(
                        'Sign in',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Sign Up Button
                  GestureDetector(
                    onTap: _goToSignUpPage,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      width: 150,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 1,
                          color: const Color(0xFF00F0FF),
                        ),
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.transparent,
                        boxShadow: _signUpGlow
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF00F0FF,
                                  ).withOpacity(0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ]
                            : [],
                      ),
                      child: const Text(
                        'Sign up',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          AnimatedPositioned(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            bottom: _languageDropdownOpen ? 0 : -dropdownHeight,
            left: 0,
            right: 0,
            height: dropdownHeight,
            child: ClipRect(
              child: Container(
                color: const Color(0xFF0B1320),
                child: Column(
                  children: [
                    const SizedBox(height: 12),

                    // V-line handle
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _languageDropdownOpen = false;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: CustomPaint(
                            size: const Size(120, 20),
                            painter: VLinePainter(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Search TextField
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 50),
                      child: TextField(
                        controller: _languageSearchController,
                        onChanged: (value) => _filterLanguages(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search Language',
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const Divider(color: Colors.white24, thickness: 0.5),

                    // Language list
                    Expanded(
                      child: _filteredLanguages.isEmpty
                          ? const Center(
                              child: Text(
                                "No languages found",
                                style: TextStyle(color: Colors.white),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 50,
                                vertical: 16,
                              ),
                              itemCount: _filteredLanguages.length,
                              itemBuilder: (context, index) {
                                final lang = _filteredLanguages[index];
                                return GestureDetector(
                                  onTap: () => _onLanguageSelected(lang),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: Row(
                                      children: [
                                        Image.network(
                                          '$baseUrl${lang['flag']}',  
                                          width: 30,
                                          height: 30,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Container(
                                                    width: 30,
                                                    height: 30,
                                                    color: Colors.grey,
                                                    child: const Icon(
                                                      Icons.flag,
                                                      size: 20,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          lang['name']!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter to draw the cyan V-line
class VLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00F0FF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();

    path.moveTo(0, size.height / 2);
    path.lineTo(size.width / 2 - 10, size.height / 2);
    path.lineTo(size.width / 2, size.height / 2 + 5);
    path.lineTo(size.width / 2 + 10, size.height / 2);
    path.lineTo(size.width, size.height / 2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
