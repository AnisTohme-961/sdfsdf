import 'package:flutter/material.dart';
import 'protect_access.dart';
import 'package:flutter/services.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  bool _signUpGlow = false;

  // States for first and last name toggles
  bool _firstActive = false;
  bool _lastActive = false;
  bool _sponsorActive = false;
  String _sponsorText = "";
  bool _isButtonHovered = false;
  String _selectedGender = '';
  bool _isMaleHovered = false;
  bool _isFemaleHovered = false;
  bool _isNextHovered = false;

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _sponsorController = TextEditingController();

  final FocusNode _firstFocusNode = FocusNode();
  final FocusNode _lastFocusNode = FocusNode();
  final FocusNode _sponsorFocusNode = FocusNode();

  void _flickSignUpGlow() {
    setState(() {
      _signUpGlow = true;
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _signUpGlow = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1320),
      body: Stack(
        children: [
          // Outer component
          Positioned(
            width: 430,
            height: 932,
            child: Stack(
              children: [
                // Sign Up / Sign In buttons (existing code)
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
                  left: 67,
                  width: 296,
                  height: 36,
                  child: Center(
                    child: Text(
                      "Let’s Start With You",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        fontSize: 30,
                        height: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Progress Steps (existing code)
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
                          top: 12 - 2.5,
                          left: 32,
                          right: 32,
                          child: Container(
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStep("Profile\nStart", filled: true),
                            _buildStep("Contact\nand Verify"),
                            _buildStep("Security\nBase"),
                            _buildStep("Register\nLive"),
                            _buildStep("Register\nPattern"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // "Your Real Name?" section with inline toggles
                Positioned(
                  top: 299,
                  left: 18,
                  child: SizedBox(
                    width: 394,
                    height: 86,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 0),
                        const SizedBox(
                          width: double.infinity,
                          height: 23,
                          child: Text(
                            "Your Real Name?",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // First Name TextField
                            SizedBox(
                              width: 190,
                              child: TextField(
                                controller: _firstNameController,
                                focusNode: _firstFocusNode,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20,
                                  color: Color(0xFF00F0FF),
                                ),
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 10,
                                  ),
                                  labelText: "First Name",
                                  labelStyle: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    color: Colors.white54,
                                  ),
                                  floatingLabelStyle: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 24,
                                    color: Colors.white,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF00F0FF),
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF00F0FF),
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Last Name TextField
                            SizedBox(
                              width: 190,
                              child: TextField(
                                controller: _lastNameController,
                                focusNode: _lastFocusNode,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20,
                                  color: Color(0xFF00F0FF),
                                ),
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 10,
                                  ),
                                  labelText: "Last Name",
                                  labelStyle: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    color: Colors.white54,
                                  ),
                                  floatingLabelStyle: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 24,
                                    color: Colors.white,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF00F0FF),
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF00F0FF),
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            top: 405,
            left: 18,
            child: SizedBox(
              width: 394,
              child: Column(
                children: [
                  // Label
                  const SizedBox(
                    width: double.infinity,
                    height: 24,
                    child: Text(
                      "Who Invited You?",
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
                  const SizedBox(height: 10),

                  // Sponsor code input
                  Stack(
                    children: [
                      // TextField container
                      SizedBox(
                        width: 394,
                        child: TextField(
                          controller: _sponsorController,
                          focusNode: _sponsorFocusNode,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 20,
                            color: Color(0xFF00F0FF),
                          ),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 12,
                            ),

                            // 👇 Placeholder text
                            hintText: "Sponsor Code or link (Optional)",
                            hintStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                              color: Colors.white54,
                            ),

                            // Floating label
                            labelText: "Sponsor",
                            labelStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 20,
                              color: Colors.white54,
                            ),
                            floatingLabelStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 24,
                              color: Colors.white,
                            ),
                            floatingLabelBehavior: FloatingLabelBehavior.auto,

                            // Borders
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFF00F0FF),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFF00F0FF),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Paste / Clear button
                      Positioned(
                        top: 10,
                        right: 10,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          onEnter: (_) =>
                              setState(() => _isButtonHovered = true),
                          onExit: (_) =>
                              setState(() => _isButtonHovered = false),
                          child: GestureDetector(
                            onTap: () async {
                              if (_sponsorController.text.isEmpty) {
                                // Paste from clipboard
                                ClipboardData? clipboardData =
                                    await Clipboard.getData(
                                      Clipboard.kTextPlain,
                                    );
                                if (clipboardData != null &&
                                    clipboardData.text != null) {
                                  setState(() {
                                    _sponsorController.text =
                                        clipboardData.text!;
                                  });
                                }
                              } else {
                                // Clear
                                setState(() {
                                  _sponsorController.clear();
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
                                gradient: _isButtonHovered
                                    ? const LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Color(0xFF0177B3),
                                          Color(0xFF00F0FF),
                                        ],
                                      )
                                    : null,
                                color: _isButtonHovered
                                    ? null
                                    : Colors.transparent,
                              ),
                              child: Center(
                                child: Text(
                                  _sponsorController.text.isEmpty
                                      ? "Paste"
                                      : "Clear",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    color: _isButtonHovered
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
                ],
              ),
            ),
          ),

          // "Your Official Gender?" section
          Positioned(
            top: 511,
            left: 18,
            child: SizedBox(
              width: 394,
              height: 84,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 0),
                  // Text
                  const SizedBox(
                    width: 237.27,
                    height: 24,
                    child: Text(
                      "Your Official Gender?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        fontSize: 20,
                        height: 1.0,
                        letterSpacing: 0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Gender buttons container
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Male button
                      MouseRegion(
                        onEnter: (_) => setState(() => _isMaleHovered = true),
                        onExit: (_) => setState(() => _isMaleHovered = false),
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedGender = 'Male'),
                          child: Container(
                            width: 188,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(180),
                              border: Border.all(
                                width: 1,
                                color: const Color(0xFF00F0FF),
                              ),
                              gradient: _selectedGender == 'Male'
                                  ? const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFF00F0FF),
                                        Color(0xFF0177B3),
                                      ],
                                    )
                                  : _isMaleHovered
                                  ? const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0x2600F0FF), // 15% opacity
                                        Color(0x260177B3),
                                      ],
                                    )
                                  : null,
                              color:
                                  (_selectedGender == 'Male' || _isMaleHovered)
                                  ? null
                                  : Colors.transparent,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/gender/Male.png',
                                  width: 23,
                                  height: 23,
                                  color: _selectedGender == 'Male'
                                      ? Colors.black
                                      : Colors.white,
                                ),
                                const SizedBox(width: 11),
                                Text(
                                  "Male",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    color: _selectedGender == 'Male'
                                        ? Colors.black
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 18),

                      // Female button
                      MouseRegion(
                        onEnter: (_) => setState(() => _isFemaleHovered = true),
                        onExit: (_) => setState(() => _isFemaleHovered = false),
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedGender = 'Female'),
                          child: Container(
                            width: 188,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(180),
                              border: Border.all(
                                width: 1,
                                color: const Color(0xFF00F0FF),
                              ),
                              gradient: _selectedGender == 'Female'
                                  ? const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFF00F0FF),
                                        Color(0xFF0177B3),
                                      ],
                                    )
                                  : _isFemaleHovered
                                  ? const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0x2600F0FF), // 15% opacity
                                        Color(0x260177B3),
                                      ],
                                    )
                                  : null,
                              color:
                                  (_selectedGender == 'Female' ||
                                      _isFemaleHovered)
                                  ? null
                                  : Colors.transparent,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/gender/Female.png',
                                  width: 18,
                                  height: 29,
                                  color: _selectedGender == 'Female'
                                      ? Colors.black
                                      : Colors.white,
                                ),
                                const SizedBox(width: 11),
                                Text(
                                  "Female",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    color: _selectedGender == 'Female'
                                        ? Colors.black
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 650,
            left: 28,
            child: SizedBox(
              width: 374,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Left gradient line
                  Positioned(
                    top: 14, // vertically centered
                    left: 0,
                    child: Container(
                      width: 125,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        gradient: const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [Color(0xFF0B1320), Color(0xFF00F0FF)],
                        ),
                      ),
                    ),
                  ),

                  // Center Next button
                  Positioned(
                    top: 0,
                    left: 134, // center alignment
                    child: MouseRegion(
                      onEnter: (_) {
                        setState(() {
                          _isNextHovered = true;
                        });
                      },
                      onExit: (_) {
                        setState(() {
                          _isNextHovered = false;
                        });
                      },
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          // Navigate to next page with right-to-left transition
                          Navigator.of(context).push(
                            PageRouteBuilder(
                              transitionDuration: const Duration(
                                milliseconds: 400,
                              ),
                              pageBuilder: (_, __, ___) =>
                                  ProtectAccess(), // replace with your page
                              transitionsBuilder: (_, animation, __, child) {
                                const begin = Offset(
                                  1.0,
                                  0.0,
                                ); // start from right
                                const end = Offset.zero;
                                final tween = Tween(
                                  begin: begin,
                                  end: end,
                                ).chain(CurveTween(curve: Curves.easeInOut));
                                return SlideTransition(
                                  position: animation.drive(tween),
                                  child: child,
                                );
                              },
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 106,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              width: 1,
                              color: const Color(0xFF00F0FF),
                            ),
                            color: const Color(0xFF0B1320),
                          ),
                          child: Stack(
                            children: [
                              // Hover overlay
                              AnimatedOpacity(
                                opacity: _isNextHovered ? 0.15 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: const Color(0xFF00F0FF),
                                  ),
                                ),
                              ),
                              const Center(
                                child: Text(
                                  "Next",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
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
                    ),
                  ),

                  // Right gradient line
                  Positioned(
                    top: 14,
                    right: 0,
                    child: Container(
                      width: 125,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(11),
                        gradient: const LinearGradient(
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                          colors: [Color(0xFF0B1320), Color(0xFF00F0FF)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 812,
            left: 31,
            child: SizedBox(
              width: 368,
              height: 47,
              child: const Text(
                "Every system starts with its architect\nYou're laying the first stone of yours",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500, // Medium
                  fontSize: 20,
                  height: 1.0, // line-height 100%
                  letterSpacing: 0,
                  color: Colors.white,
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
                        fontSize: 12, // smaller size for superscript effect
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
        ],
      ),
    );
  }

  Column _buildStep(String label, {bool filled = false}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: filled ? const Color(0xFF00F0FF) : Colors.white,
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
