import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState()
    => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
  extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  bool isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> resetPassword() async {
    if (emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your email address!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await _auth.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor:
              const Color(0xFF1a1a1a),
            shape: RoundedRectangleBorder(
              borderRadius:
                BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.mark_email_read,
                  color: Color(0xFF009933),
                  size: 70,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Email Sent!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'We sent a password reset link to:\n${emailController.text.trim()}\n\nCheck your inbox and follow the instructions!',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton
                      .styleFrom(
                      backgroundColor:
                        const Color(0xFF009933),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                          BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Back to Login',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        iconTheme: const IconThemeData(
          color: Color(0xFF009933)),
        title: const Text(
          'Forgot Password',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment:
              MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF009933)
                    .withOpacity(0.1),
                  borderRadius:
                    BorderRadius.circular(50),
                  border: Border.all(
                    color: const Color(0xFF009933),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.lock_reset,
                  color: Color(0xFF009933),
                  size: 50,
                ),
              ),
              const SizedBox(height: 30),

              const Text(
                'Reset Password',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Enter your email address and we will send you a link to reset your password.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Email field
              TextField(
                controller: emailController,
                style: const TextStyle(
                  color: Colors.white),
                keyboardType:
                  TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  labelStyle: const TextStyle(
                    color: Colors.white54),
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                    color: Color(0xFF009933)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                      BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                      BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF009933)),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Reset button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                    ? null
                    : resetPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                      const Color(0xFF009933),
                    padding:
                      const EdgeInsets.symmetric(
                        vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                        BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white)
                    : const Text(
                        'Send Reset Link',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                            FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Back to Login',
                  style: TextStyle(
                    color: Colors.white54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}