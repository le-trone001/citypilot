import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerRegisterScreen extends StatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  State<CustomerRegisterScreen> createState()
    => _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState
  extends State<CustomerRegisterScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool isPasswordHidden = true;
  bool isConfirmHidden = true;
  bool isLoading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> registerCustomer() async {
    if (nameController.text.isEmpty ||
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
        .collection('customers')
        .doc(userCredential.user!.uid)
        .set({
          'name': nameController.text.trim(),
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
          'role': 'customer',
          'createdAt': DateTime.now().toString(),
        });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Account created successfully!'),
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
          'Create Account',
          style: TextStyle(color: Color(0xFF009933)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(
                Icons.person_add_outlined,
                size: 70,
                color: Color(0xFF009933),
              ),
              const SizedBox(height: 10),
              const Text(
                'Join CityPilot',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Create your customer account',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 30),

              // Full name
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

              // Phone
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

              // Email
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

              // Password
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

              // Confirm Password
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
              const SizedBox(height: 30),

              // Register button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                    ? null
                    : registerCustomer,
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
                        'Create Account',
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
                    "Already have an account? ",
                    style: TextStyle(
                      color: Colors.white54),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Login',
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