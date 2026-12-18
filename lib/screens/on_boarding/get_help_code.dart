import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/widget.dart';
import '../routes/widget.dart';
import 'widget.dart';

class GetHelpSchoolCodeScreen extends StatefulWidget {
  const GetHelpSchoolCodeScreen({super.key});

  @override
  State<GetHelpSchoolCodeScreen> createState() =>
      _GetHelpSchoolCodeScreenState();
}

class _GetHelpSchoolCodeScreenState extends State<GetHelpSchoolCodeScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _validateAndContinue() {
    final text = _codeController.text.trim();

    // Regular expression matching pattern: OPX-XXX-XXX (case-insensitive)
    final RegExp codeRegex = RegExp(
      r'^OPX-[A-Za-z0-9]{3}-[A-Za-z0-9]{3}$',
      caseSensitive: false,
    );

    if (text.isEmpty) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Please enter your school sign-in code.';
      });
    } else if (!codeRegex.hasMatch(text)) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Invalid format. Use format like OPX-482-913';
      });
    } else {
      setState(() {
        _hasError = false;
        _errorMessage = '';
      });

      // Proceed to the next step (e.g., School About You screen)
      context.go(AppRoutes.schoolAboutYou);
    }
  }

  void _onGetHelpCardLostTapped() {
    showLostSignInCardBottomSheet(context: context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button Header
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(Icons.arrow_back, size: 24),
                  onPressed: () => context.go(AppRoutes.schoolCode),
                ),
              ),

              // Main Form Body
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        "Enter your school code",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Your school gives every learner a sign-in code. It’s on the card from your teacher.",
                        style: TextStyle(fontSize: 15, height: 1.4),
                      ),
                      const SizedBox(height: 28),

                      // Field Label
                      Text(
                        "School sign-in code",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Code Input Field
                      TextField(
                        controller: _codeController,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        decoration: InputDecoration(
                          hintText: "OPX-000-000",
                          hintStyle: TextStyle(
                            color: isDark ? Colors.white38 : Colors.black38,
                          ),
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF322418)
                              : Colors.white,
                          errorText: _hasError ? _errorMessage : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _hasError
                                  ? Colors.red
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: _hasError
                                  ? Colors.red
                                  : const Color(0xFF0052FF),
                              width: 1.5,
                            ),
                          ),
                        ),
                        onChanged: (val) {
                          if (_hasError) {
                            setState(() {
                              _hasError = false;
                              _errorMessage = '';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),

                      // Helper Caption
                      Text(
                        "Letters and numbers, like OPX-123-456.",
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).disabledColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Continue CTA & Lost Card Link
              Padding(
                padding: const EdgeInsets.only(top: 12.0, bottom: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _validateAndContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text(
                          "Continue",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Lost your card? ",
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: _onGetHelpCardLostTapped,
                          child: Text(
                            "Get help",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                            ),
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
    );
  }
}
