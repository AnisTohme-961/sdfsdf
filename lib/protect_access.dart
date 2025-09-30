import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_project/password.dart';
import 'package:flutter_project/signup.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'dart:math';

class ProtectAccess extends StatefulWidget {
  const ProtectAccess({super.key});

  @override
  State<ProtectAccess> createState() => _ProtectAccessState();
}

class _ProtectAccessState extends State<ProtectAccess> {
  bool _signUpGlow = false;
  bool _countryDropdownOpen = false;
  double _dropdownHeight = 400;
  bool _isBtnHovered = false;
  bool _isHovered = false; // Track hover state for Next button
  String verificationCode = ""; // Stores user input
  String correctCode = "471395"; // Example: code from email
  bool isCodeCorrect = false;
  int secondsRemaining = 120; // 2 minutes countdown
  double _dropdownAge = 286;

  String _selectedCountry = '';
  String _selectedCountryId = '';

  List<Map<String, String>> countries = [];
  List<Map<String, String>> _filteredCountries = [];
  final TextEditingController _countryFieldController = TextEditingController();
  final TextEditingController _countrySearchController =
      TextEditingController();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _selectController = TextEditingController();

  bool _dobDropdownOpen = false;

  int _selectedMonth = 0;
  int _selectedDay = 0;
  int _selectedYear = 0;

  final TextEditingController _dobController = TextEditingController();
  List<TextEditingController> _codecontrollers = List.generate(6, (_) => TextEditingController());
  bool _datePicked = false; // track if user has picked a date

  final List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  List<String> generate6DigitCode() {
    final rnd = Random.secure();
    return List.generate(6, (_) => rnd.nextInt(10).toString());
  }

  List<String> code = ["", "", "", "", "", ""];

  Future<void> fetchCodeFromGo() async {
    final response = await http.get(Uri.parse("http://10.0.2.2:8080/get-code"));
    if (response.statusCode == 200) {
      print("Code generated on server (check Go terminal)");
    } else {
      print("Error: ${response.body}");
    }
  }

  Future<void> verifyCode(String enteredCode) async {
    final response = await http.post(
      Uri.parse("http://10.0.0.2:8080/verify-code"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"code": enteredCode}),
    );

    final result = jsonDecode(response.body);
    if (result['valid'] == true) {
      print("✅ Code is correct!");
    } else {
      print("❌ Wrong code");
    }
  }

  final List<int> _days = List.generate(31, (index) => index + 1);
  final List<int> _years = List.generate(
    DateTime.now().year - 1969,
    (index) => 1970 + index,
  );

  String get _dobText =>
      "${_days[_selectedDay].toString().padLeft(2, '0')} ${_months[_selectedMonth]} ${_years[_selectedYear]}";

  @override
  void initState() {
    super.initState();
    _countrySearchController.addListener(
      () => _filterCountries(_countrySearchController.text),
    );
    fetchCountries();
  }

  String get baseUrl {
    if (kIsWeb) {
      return "http://127.0.0.1:8080"; // Web
    } else {
      return "http://10.0.2.2:8080"; // Android emulator
    }
  }

  String get _dobDisplayText {
    if (!_datePicked) return "";

    String monthName = _months[_selectedMonth];

    String day = _days[_selectedDay].toString();

    // Get year
    String year = _years[_selectedYear].toString();

    return "$monthName $day $year";
  }

  Future<void> fetchCountries() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/countries'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          countries = data.map<Map<String, String>>((item) {
            return {
              'id': item['ID'],
              'name': item['Name'],
              'flag': item['Flag'],
            };
          }).toList();
          _filteredCountries = List.from(countries);
        });
      } else {
        throw Exception('Failed to load countries');
      }
    } catch (e) {
      print("Error fetching countries: $e");
    }
  }

  void _filterCountries(String value) {
    setState(() {
      _filteredCountries = countries
          .where(
            (c) => c['name']!.toLowerCase().startsWith(value.toLowerCase()),
          )
          .toList();
    });
  }

  void _selectCountry(Map<String, String> country) {
    setState(() {
      _selectedCountry = country['name']!;
      _selectedCountryId = country['id']!;
      _countryFieldController.text = country['name']!;
      _countryDropdownOpen = false;
    });
    print("Selected country: $_selectedCountry ($_selectedCountryId)");
  }

  void _flickSignUpGlow() {
    setState(() => _signUpGlow = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _signUpGlow = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    const double dropdownHeight = 650;
    return Scaffold(
      backgroundColor: const Color(0xFF0B1320),
      body: Stack(
        children: [
          // Main content
          Positioned(
            width: 430,
            height: 932,
            child: Stack(
              children: [
                // Sign Up / Sign In buttons
                Positioned(
                  top: 100,
                  left: 99,
                  width: 230,
                  height: 40,
                  child: Stack(
                    children: [
                      // Sign Up
                      Positioned(
                        left: 126,
                        child: GestureDetector(
                          onTap: _flickSignUpGlow,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 104,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                width: 1,
                                color: const Color(0xFF00F0FF),
                              ),
                              gradient: _signUpGlow
                                  ? LinearGradient(
                                      colors: [
                                        const Color(
                                          0xFF00F0FF,
                                        ).withOpacity(0.7),
                                        const Color(
                                          0xFF0177B3,
                                        ).withOpacity(0.7),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    )
                                  : const LinearGradient(
                                      colors: [
                                        Color(0xFF00F0FF),
                                        Color(0xFF0177B3),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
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
                            child: const Center(
                              child: Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Sign In
                      Positioned(
                        left: 0,
                        child: GestureDetector(
                          onTap: _flickSignUpGlow,
                          child: Container(
                            width: 106,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                width: 1,
                                color: const Color(0xFF00F0FF),
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Sign In',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Title
                Positioned(
                  top: 152,
                  left: 14,
                  width: 402,
                  height: 36,
                  child: const Center(
                    child: Text(
                      "Your Digital Pass Into Egety",
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 29,
                        height: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Progress Steps
                Positioned(
                  top: 200,
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Progress Line
                        Positioned(
                          top: 9.5,
                          left: 32,
                          right: 32,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              const totalSteps = 5;
                              const completedSteps = 2;
                              final segmentCount = totalSteps - 1;
                              final filledSegments = completedSteps - 1;

                              final totalWidth = constraints.maxWidth;
                              final filledWidth =
                                  totalWidth * (filledSegments / segmentCount);
                              final remainingWidth = totalWidth - filledWidth;

                              return Row(
                                children: [
                                  Container(
                                    width: filledWidth,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(100),
                                        bottomLeft: Radius.circular(100),
                                      ),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF00F0FF),
                                          Color(0xFF0EA0BB),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: remainingWidth,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: const BorderRadius.only(
                                        topRight: Radius.circular(100),
                                        bottomRight: Radius.circular(100),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        // Progress Steps
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStep("Profile\nStart", filled: true),
                            _buildStep(
                              "Contact\nand Verify",
                              filled: true,
                              filledColor: const Color(0xFF0EA0BB),
                            ),
                            _buildStep("Security\nBase"),
                            _buildStep("Register\nLive"),
                            _buildStep("Register\nPattern"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                Positioned(
                  top: 285,
                  left: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        "What Is Your Country Of Residence?",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontSize: 19,
                          height: 1.0,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _countryDropdownOpen = !_countryDropdownOpen;
                          });
                        },
                        child: Stack(
                          children: [
                            Container(
                              width: 394,
                              height: 50,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B1320),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF00F0FF),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: SvgPicture.asset(
                                      'assets/images/iconFlag.svg',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: TextField(
                                      controller: _countryFieldController,
                                      readOnly: true,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: 'Inter',
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: "Country",
                                        hintStyle: TextStyle(
                                          color: Color(0xFFA5A6A8),
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: 'Inter',
                                          height: 1.0,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Chevron
                            Positioned(
                              top: 16,
                              left: 361,
                              child: SizedBox(
                                width: 18,
                                height: 18,
                                child: Image.asset(
                                  'assets/images/Blacksun-icon-chevron-down.png',
                                  width: 18,
                                  height: 18,
                                  fit: BoxFit.contain,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Date of Birth Input
                Positioned(
                  top: 388,
                  left: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 212,
                        height: 24,
                        child: Text(
                          "When Were You Born?",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 19,
                            height: 1.0,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _dobDropdownOpen = !_dobDropdownOpen;
                          });
                        },
                        child: Container(
                          width: 394,
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B1320),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF00F0FF),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/images/DOB.png',
                                width: 16,
                                height: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  _datePicked
                                      ? _dobDisplayText
                                      : "Date Of Birth",
                                  style: TextStyle(
                                    color: _datePicked
                                        ? Colors.white
                                        : const Color(0xFFA5A6A8),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Container under the DOB picker
                Positioned(
                  top: 490, // adjust relative to the previous section
                  left: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Label
                      SizedBox(
                        width: 258,
                        height: 24,
                        child: Text(
                          "Where Can We Reach You?",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 19, // same as DOB label
                            height: 1.0,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Input container
                      Container(
                        width: 394,
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B1320),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF00F0FF),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Icon
                            Image.asset(
                              'assets/images/SVGRepo_iconCarrier.png',
                              width: 16,
                              height: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 16),

                            // Editable Email text
                            Expanded(
                              child: TextField(
                                controller: _emailController,
                                decoration: const InputDecoration(
                                  hintText: "Email",
                                  hintStyle: TextStyle(
                                    color: Color(
                                      0xFFA5A6A8,
                                    ), // This sets the hint color
                                    fontSize: 20,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Inter',
                                    height: 1.0,
                                  ),
                                  border: InputBorder.none,
                                  isCollapsed: true, // remove extra padding
                                ),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Inter',
                                  color: Color(
                                    0xFF00F0FF,
                                  ), // actual input text color
                                ),
                              ),
                            ),

                            // Paste button
                            Positioned(
                              top: 10,
                              right: 10,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                onEnter: (_) =>
                                    setState(() => _isBtnHovered = true),
                                onExit: (_) =>
                                    setState(() => _isBtnHovered = false),
                                child: GestureDetector(
                                  onTap: () async {
                                    if (_emailController.text.isEmpty) {
                                      // Paste from clipboard
                                      ClipboardData? clipboardData =
                                          await Clipboard.getData(
                                            Clipboard.kTextPlain,
                                          );
                                      if (clipboardData != null &&
                                          clipboardData.text != null) {
                                        setState(() {
                                          _emailController.text =
                                              clipboardData.text!;
                                        });
                                      }
                                    } else {
                                      // Clear
                                      setState(() {
                                        _emailController.clear();
                                      });
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                      milliseconds: 200,
                                    ), // smooth hover effect
                                    width: 68,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(
                                        width: 1,
                                        color: const Color(0xFF00F0FF),
                                      ),
                                      gradient: _isBtnHovered
                                          ? const LinearGradient(
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                              colors: [
                                                Color(0xFF0177B3),
                                                Color(0xFF00F0FF),
                                              ],
                                            )
                                          : null,
                                      color: _isBtnHovered
                                          ? null
                                          : Colors.transparent,
                                    ),
                                    child: Center(
                                      child: Text(
                                        _emailController.text.isEmpty
                                            ? "Paste"
                                            : "Clear",
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 20,
                                          color: _isBtnHovered
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 604,
                  left: 19,
                  child: Container(
                    width: 393,
                    height: 44,
                    color: Colors.transparent,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Text
                        Positioned(
                          top: -4,
                          left: -1,
                          child: Text(
                            "Email Verification",
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 20,
                              height: 1.0, // line-height 100%
                              color: Colors.white,
                              letterSpacing: -0.08, // -8% (approx)
                            ),
                          ),
                        ),

                        // Lines
                        Positioned(
                          top: 44,
                          child: Row(
                            children: List.generate(6, (index) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  left: index == 0 ? 0 : 10,
                                ),
                                child: Container(
                                  width: 30,
                                  height: 2,
                                  color: Colors.white,
                                ),
                              );
                            }),
                          ),
                        ),

                        // Button
                        Positioned(
                          top: 21,
                          left: 290,
                          child: GestureDetector(
                            onTap: () {
                              fetchCodeFromGo(); // generate new 6-digit code
                            },
                            child: Container(
                              width: 100,
                              height: 23,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00F0FF),
                                    Color(0xFF0177B3),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF00F0FF,
                                    ).withOpacity(0.8),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 0),
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Center(
                                child: Text(
                                  "Get Code",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    height: 1.0,
                                    letterSpacing: -0.08,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 703,
                  left: 15.5,
                  child: SizedBox(
                    width: 399,
                    height: 40,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 64,
                          height: 4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            gradient: const LinearGradient(
                              begin: Alignment.centerRight, // 270deg
                              end: Alignment.centerLeft,
                              colors: [Color(0xFF00F0FF), Color(0xFF0B1320)],
                            ),
                          ),
                        ),

                        // Back Button
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 300,
                                  ),
                                  pageBuilder: (_, __, ___) =>
                                      SignUpPage(), // Replace with your page
                                  transitionsBuilder:
                                      (_, animation, __, child) {
                                        final tween =
                                            Tween(
                                              begin: const Offset(
                                                -1.0,
                                                0.0,
                                              ), // move in from left
                                              end: Offset.zero,
                                            ).chain(
                                              CurveTween(curve: Curves.easeOut),
                                            );
                                        return SlideTransition(
                                          position: animation.drive(tween),
                                          child: child,
                                        );
                                      },
                                ),
                              );
                            },
                            child: Container(
                              width: 106,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF00F0FF),
                                  width: 1,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 8,
                                    left: 30,
                                    child: Text(
                                      "Back",
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20,
                                        height: 1.0,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Next Button
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 300,
                                  ),
                                  pageBuilder: (_, __, ___) => PasswordPage(),
                                  transitionsBuilder:
                                      (_, animation, __, child) {
                                        final tween =
                                            Tween(
                                              begin: const Offset(1.0, 0.0),
                                              end: Offset.zero,
                                            ).chain(
                                              CurveTween(curve: Curves.easeOut),
                                            );
                                        return SlideTransition(
                                          position: animation.drive(tween),
                                          child: child,
                                        );
                                      },
                                ),
                              );
                            },
                            child: Container(
                              width: 105,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF00F0FF),
                                  width: 1,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 8,
                                    left: 31,
                                    child: Text(
                                      "Next",
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20,
                                        height: 1.0,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Right Gradient Line Frame
                        Container(
                          width: 64,
                          height: 4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            gradient: const LinearGradient(
                              begin: Alignment.centerRight, // 270deg
                              end: Alignment.centerLeft,
                              colors: [Color(0xFF0B1320), Color(0xFF00F0FF)],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Positioned(
                  top: 811,
                  left: 22,
                  child: SizedBox(
                    width: 387,
                    height: 48,
                    child: const Center(
                      child: Text(
                        "Your ID is now verified\nYour vault is a step closer to being yours",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: 19,
                          height: 1.0, // line-height 100%
                          letterSpacing: 0,
                          color: Colors.white, // adjust color as needed
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: 884,
                  left: 47,
                  child: SizedBox(
                    height: 18,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // "Powered by"
                        const SizedBox(
                          width: 85,
                          height: 18,
                          child: Text(
                            "Powered by",
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              height: 1.0,
                              letterSpacing: 0,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4), // gap
                        // "EgetyTM" as superscript
                        Transform.translate(
                          offset: const Offset(
                            0,
                            -4,
                          ), // shift up for superscript effect
                          child: const Text(
                            "EgetyTM",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize:
                                  12, // smaller size for superscript effect
                              height: 1.0,
                              letterSpacing: 0,
                              color: Color(0xFF00F0FF),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4), // gap
                        // "©2025 All Right Reserved"
                        const SizedBox(
                          width: 186,
                          height: 18,
                          child: Text(
                            "©2025 All Right Reserved",
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              height: 1.0,
                              letterSpacing: 0,
                              color: Colors.white,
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
                  bottom: _countryDropdownOpen ? 0 : -_dropdownHeight,
                  left: 0,
                  right: 0,
                  height: _dropdownHeight,
                  child: ClipRect(
                    child: Container(
                      color: const Color(0xFF0B1320),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () {
                              setState(() => _countryDropdownOpen = false);
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(left: 20),
                              child: CustomPaint(
                                size: const Size(120, 20),
                                painter: VLinePainter(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Search
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 50),
                            child: TextField(
                              controller: _countrySearchController,
                              onChanged: _filterCountries,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search Country',
                                hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const Divider(color: Colors.white24, thickness: 0.5),

                          // Country list
                          Expanded(
                            child: _filteredCountries.isEmpty
                                ? const Center(
                                    child: Text(
                                      "No countries found",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 50,
                                      vertical: 16,
                                    ),
                                    itemCount: _filteredCountries.length,
                                    itemBuilder: (context, index) {
                                      final country = _filteredCountries[index];
                                      return GestureDetector(
                                        onTap: () => _selectCountry(country),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8.0,
                                          ),
                                          child: Row(
                                            children: [
                                              Image.network(
                                                '$baseUrl${country['flag']}',
                                                width: 30,
                                                height: 30,
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) => Container(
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
                                                country['name']!,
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

                // ---- DOB Dropdown ----
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  bottom: _dobDropdownOpen ? 0 : -_dropdownAge,
                  left: 0,
                  right: 0,
                  height: _dropdownAge,
                  child: Container(
                    width: 394,
                    height: 286,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B1320),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        // Top line to close dropdown
                        GestureDetector(
                          onTap: () => setState(() => _dobDropdownOpen = false),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: CustomPaint(
                              size: const Size(120, 20),
                              painter: VLinePainter(),
                            ),
                          ),
                        ),

                        // Pickers area
                        SizedBox(
                          height: 160,
                          child: Stack(
                            children: [
                              // Highlight background behind all three lists
                              Positioned.fill(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 430, // wider background
                                    height: 49, // as requested
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00BEBF),
                                      border: Border.all(
                                        color: const Color(0xFF007BFF),
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),

                              // Three columns: Month / Day / Year
                              Row(
                                children: [
                                  // Month List
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: _months.length,
                                      padding: EdgeInsets.zero,
                                      itemExtent: 40,
                                      physics: const BouncingScrollPhysics(),
                                      controller: ScrollController(
                                        initialScrollOffset:
                                            _selectedMonth * 40.0,
                                      ),
                                      itemBuilder: (context, index) {
                                        final isSelected =
                                            index == _selectedMonth;
                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _selectedMonth = index;
                                              _datePicked = true;
                                            });
                                          },
                                          child: Container(
                                            alignment: Alignment.center,
                                            child: Text(
                                              _months[index],
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                                color: isSelected
                                                    ? Colors.black
                                                    : Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  // Day List
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: _days.length,
                                      padding: EdgeInsets.zero,
                                      itemExtent: 40,
                                      physics: const BouncingScrollPhysics(),
                                      controller: ScrollController(
                                        initialScrollOffset:
                                            _selectedDay * 40.0,
                                      ),
                                      itemBuilder: (context, index) {
                                        final isSelected =
                                            index == _selectedDay;
                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _selectedDay = index;
                                              _datePicked = true;
                                            });
                                          },
                                          child: Container(
                                            alignment: Alignment.center,
                                            child: Text(
                                              _days[index].toString(),
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                                color: isSelected
                                                    ? Colors.black
                                                    : Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  // Year List
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: _years.length,
                                      padding: EdgeInsets.zero,
                                      itemExtent: 40,
                                      physics: const BouncingScrollPhysics(),
                                      controller: ScrollController(
                                        initialScrollOffset:
                                            _selectedYear * 40.0,
                                      ),
                                      itemBuilder: (context, index) {
                                        final isSelected =
                                            index == _selectedYear;
                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _selectedYear = index;
                                              _datePicked = true;
                                            });
                                          },
                                          child: Container(
                                            alignment: Alignment.center,
                                            child: Text(
                                              _years[index].toString(),
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.w500,
                                                color: isSelected
                                                    ? Colors.black
                                                    : Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Column _buildStep(String label, {bool filled = false, Color? filledColor}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: filled
              ? (filledColor ?? const Color(0xFF00F0FF))
              : Colors.white,
          child: filled
              ? const Icon(Icons.check, color: Colors.white, size: 16)
              : null,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            height: 1.0,
            letterSpacing: 0,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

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
