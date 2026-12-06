import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'customer_home.dart';
import 'driver_home.dart';
import 'fleet_home.dart';
import 'customer_register.dart';
import 'driver_register.dart';
import 'fleet_register.dart';
import 'forgot_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState()
    => _LoginScreenState();
}

class _LoginScreenState
  extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isPasswordHidden = true;
  bool isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;

  Future<void> login() async {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      UserCredential userCredential =
        await _auth.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

      String uid = userCredential.user!.uid;
      String role = await _getUserRole(uid);

      if (mounted) {
        if (role == 'customer') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                CustomerHomeScreen(),
            ),
          );
        } else if (role == 'driver') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                DriverHomeScreen(),
            ),
          );
        } else if (role == 'fleet_manager') {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                FleetHomeScreen(),
            ),
          );
        } else {
          ScaffoldMessenger.of(context)
            .showSnackBar(
            const SnackBar(
              content: Text(
                'Account not found. Please register!'),
              backgroundColor: Colors.orange,
            ),
          );
          await _auth.signOut();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Login failed! Check your email and password.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => isLoading = false);
  }

  Future<String> _getUserRole(String uid) async {
    DocumentSnapshot customerDoc =
      await _firestore
        .collection('customers')
        .doc(uid)
        .get();
    if (customerDoc.exists) return 'customer';

    DocumentSnapshot driverDoc =
      await _firestore
        .collection('drivers')
        .doc(uid)
        .get();
    if (driverDoc.exists) return 'driver';

    DocumentSnapshot fleetDoc =
      await _firestore
        .collection('fleet_managers')
        .doc(uid)
        .get();
    if (fleetDoc.exists) return 'fleet_manager';

    return 'unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF003333),
              Color(0xFF0A0A0A),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Logo
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius:
                      BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(
                          0xFF009933)
                          .withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius:
                      BorderRadius.circular(25),
                    child: Image.asset(
                      'assets/logo.jpg',
                      fit: BoxFit.contain,
                      errorBuilder: (context,
                        error, stackTrace) {
                        return const Icon(
                          Icons.navigation,
                          color: Color(0xFF009933),
                          size: 60,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'CITYPILOT',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF009933),
                    letterSpacing: 4,
                  ),
                ),
                const Text(
                  'Your city. Your ride.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 50),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Sign in to continue',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white54,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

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
                    enabledBorder:
                      OutlineInputBorder(
                      borderRadius:
                        BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.white24),
                    ),
                    focusedBorder:
                      OutlineInputBorder(
                      borderRadius:
                        BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF009933)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Password field
                TextField(
                  controller: passwordController,
                  obscureText: isPasswordHidden,
                  style: const TextStyle(
                    color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: const TextStyle(
                      color: Colors.white54),
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Color(0xFF009933)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordHidden =
                            !isPasswordHidden;
                        });
                      },
                    ),
                    enabledBorder:
                      OutlineInputBorder(
                      borderRadius:
                        BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.white24),
                    ),
                    focusedBorder:
                      OutlineInputBorder(
                      borderRadius:
                        BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Color(0xFF009933)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                            ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(
                        color: Color(0xFF009933)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Login button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading
                      ? null
                      : login,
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
                          'Sign In',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight:
                              FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                  ),
                ),
                const SizedBox(height: 30),

                // Register section
                const Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: Colors.white24),
                    ),
                    Padding(
                      padding:
                        EdgeInsets.symmetric(
                          horizontal: 10),
                      child: Text(
                        'New to CityPilot?',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: Colors.white24),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _registerButton(
                  context,
                  Icons.person,
                  'Register as Customer',
                  const Color(0xFF009933),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                        CustomerRegisterScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                _registerButton(
                  context,
                  Icons.drive_eta,
                  'Register as Driver',
                  Colors.blue,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                        DriverRegisterScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                _registerButton(
                  context,
                  Icons.dashboard,
                  'Register as Fleet Manager',
                  Colors.purple,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                        FleetRegisterScreen(),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                const Text(
                  'v1.0.0 — Tarkwa & Takoradi, Ghana 🇬🇭',
                  style: TextStyle(
                    color: Colors.white24,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _registerButton(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF1a1a1a),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 15),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withOpacity(0.5),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}