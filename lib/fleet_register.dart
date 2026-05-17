import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FleetRegisterScreen extends StatefulWidget {
  const FleetRegisterScreen({super.key});

  @override
  State<FleetRegisterScreen> createState()
    => _FleetRegisterScreenState();
}

class _FleetRegisterScreenState
  extends State<FleetRegisterScreen> {
  final nameController = TextEditingController();
  final companyController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController =
    TextEditingController();
  bool isPasswordHidden = true;
  bool isConfirmHidden = true;
  bool isLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;

  Future<void> registerFleet() async {
    if (nameController.text.isEmpty ||
        companyController.text.isEmpty ||
        phoneController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (passwordController.text !=
        confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      UserCredential userCredential = await _auth
        .createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );

      await _firestore
        .collection('fleet_managers')
        .doc(userCredential.user!.uid)
        .set({
          'name': nameController.text.trim(),
          'company': companyController.text.trim(),
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
          'role': 'fleet_manager',
          'status': 'pending',
          'createdAt': DateTime.now().toString(),
        });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registration successful! You can now login.'),
            backgroundColor: Color(0xFF009933),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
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
          'Fleet Manager Registration',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(
                Icons.dashboard_outlined,
                size: 70,
                color: Color(0xFF009933),
              ),
              const SizedBox(height: 10),
              const Text(
                'Fleet Manager Portal',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Register as a fleet manager',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: nameController,
                style: const TextStyle(
                  color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: const TextStyle(
                    color: Colors.white54),
                  prefixIcon: const Icon(
                    Icons.person_outline,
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
              const SizedBox(height: 15),
              TextField(
                controller: companyController,
                style: const TextStyle(
                  color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Company Name',
                  labelStyle: const TextStyle(
                    color: Colors.white54),
                  prefixIcon: const Icon(
                    Icons.business_outlined,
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
              const SizedBox(height: 15),
              TextField(
                controller: phoneController,
                style: const TextStyle(
                  color: Colors.white),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: const TextStyle(
                    color: Colors.white54),
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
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
              const SizedBox(height: 15),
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
              const SizedBox(height: 15),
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
              const SizedBox(height: 15),
              TextField(
                controller: confirmPasswordController,
                obscureText: isConfirmHidden,
                style: const TextStyle(
                  color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  labelStyle: const TextStyle(
                    color: Colors.white54),
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF009933)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isConfirmHidden
                        ? Icons.visibility_off
                        : Icons.visibility,
                      color: Colors.white54,
                    ),
                    onPressed: () {
                      setState(() {
                        isConfirmHidden =
                          !isConfirmHidden;
                      });
                    },
                  ),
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
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                    ? null
                    : registerFleet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                      const Color(0xFF006633),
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
                        'Submit Registration',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment:
                  MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already registered? ",
                    style: TextStyle(
                      color: Colors.white54),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Login Here',
                      style: TextStyle(
                        color: Color(0xFF009933),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}