import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'fleet_register.dart';
import 'fleet_home.dart';

class FleetLoginScreen extends StatefulWidget {
  const FleetLoginScreen({super.key});

  @override
  State<FleetLoginScreen> createState()
    => _FleetLoginScreenState();
}

class _FleetLoginScreenState
  extends State<FleetLoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isPasswordHidden = true;
  bool isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> loginFleet() async {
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
      await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
              FleetHomeScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Login failed. Check your details!'),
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
          'Fleet Manager Login',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(
                Icons.dashboard_outlined,
                size: 80,
                color: Color(0xFF009933),
              ),
              const SizedBox(height: 10),
              const Text(
                'Fleet Dashboard',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Authorized personnel only',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: emailController,
                style: const TextStyle(
                  color: Colors.white),
                keyboardType:
                  TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Admin Email',
                  labelStyle: const TextStyle(
                    color: Colors.white54),
                  prefixIcon: const Icon(
                    Icons.admin_panel_settings_outlined,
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
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: isPasswordHidden,
                style: const TextStyle(
                  color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Admin Password',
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF003333),
                  borderRadius:
                    BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF009933),
                    width: 1,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.security,
                      color: Color(0xFF009933),
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This is a secure area. All access is monitored and logged.',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                    ? null
                    : loginFleet,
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
                        'Access Dashboard',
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
                    "New fleet manager? ",
                    style: TextStyle(
                      color: Colors.white54),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                            FleetRegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Register Here',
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