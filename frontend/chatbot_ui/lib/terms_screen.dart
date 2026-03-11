import 'dart:ui';
import 'package:flutter/material.dart';
import 'chat_screen.dart';

class TermsScreen extends StatefulWidget {
  final String name;
  final String phone;
  final String token;

  const TermsScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.token,
  });

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen>
    with SingleTickerProviderStateMixin {
  bool accepted = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void openChat() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          token: widget.token, // ✅ PASS TOKEN HERE
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// BACKGROUND GRADIENT
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE3F2FD),
                  Color(0xFFBBDEFB),
                  Color(0xFFE1F5FE),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          /// FLOATING CIRCLES
          Positioned(
            top: -70,
            left: -40,
            child: Container(
              height: 220,
              width: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.25),
              ),
            ),
          ),

          Positioned(
            bottom: -90,
            right: -50,
            child: Container(
              height: 260,
              width: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
              ),
            ),
          ),

          /// MAIN CONTENT
          SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 25),
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.white),
                        boxShadow: const [
                          BoxShadow(
                            blurRadius: 25,
                            color: Colors.black12,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          /// TITLE
                          const Text(
                            "Terms & Conditions",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D47A1),
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            "Please read carefully before continuing",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// TERMS TEXT
                          const Expanded(
                            child: SingleChildScrollView(
                              child: Text(
                                """
Medical Disclaimer

Vazhi AI provides orthopedic movement guidance for educational purposes only.

This AI assistant is not a licensed medical professional and should not replace professional medical consultation.

Always consult a qualified orthopedic doctor before making health decisions.

Terms of Use

1. Users must provide accurate personal information.
2. Vazhi AI provides guidance based on AI interpretation.
3. The system should not be used in emergency situations.
4. Images uploaded are processed for analysis only and are not stored permanently unless required for service improvement.
5. The AI may occasionally make errors; medical professionals should be consulted for confirmation.

By continuing, you acknowledge that you understand and accept these terms and the medical disclaimer.
""",
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.6,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          /// CHECKBOX
                          Row(
                            children: [
                              Checkbox(
                                value: accepted,
                                activeColor: const Color(0xFF1565C0),
                                onChanged: (v) {
                                  setState(() {
                                    accepted = v!;
                                  });
                                },
                              ),
                              const Expanded(
                                child: Text(
                                  "I agree to the Terms & Medical Disclaimer",
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          /// BUTTON
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: accepted ? openChat : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1565C0),
                                disabledBackgroundColor: Colors.grey.shade400,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 8,
                              ),
                              child: const Text(
                                "Start AI Consultation",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            "Secure • Private • AI Assisted",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}