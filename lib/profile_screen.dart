import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userRole;
  const ProfileScreen({
    super.key,
    required this.userRole,
  });

  @override
  State<ProfileScreen> createState()
    => _ProfileScreenState();
}

class _ProfileScreenState
  extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;
  Map<String, dynamic> userData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      String collection =
        widget.userRole == 'customer'
          ? 'customers'
          : widget.userRole == 'driver'
            ? 'drivers'
            : 'fleet_managers';

      DocumentSnapshot doc = await _firestore
        .collection(collection)
        .doc(user.uid)
        .get();

      if (doc.exists && mounted) {
        setState(() {
          userData =
            doc.data() as Map<String, dynamic>;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _signOut() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () =>
              Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await _auth.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                      LoginScreen(),
                  ),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius:
                  BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Sign Out',
              style: TextStyle(
                color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    User? user = _auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        iconTheme: const IconThemeData(
          color: Color(0xFF009933)),
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            onPressed: _signOut,
          ),
        ],
      ),
      body: isLoading
        ? const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF009933)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Profile header
                Container(
                  width: double.infinity,
                  padding:
                    const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF003333),
                        Color(0xFF1a1a1a),
                      ],
                    ),
                    borderRadius:
                      BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      CircleAvatar(
                        radius: 50,
                        backgroundColor:
                          const Color(0xFF009933),
                        child: Text(
                          userData['name']
                              ?.isNotEmpty == true
                            ? userData['name'][0]
                              .toUpperCase()
                            : user?.email?[0]
                              .toUpperCase() ?? 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight:
                              FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      Text(
                        userData['name'] ??
                          'User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight:
                            FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),

                      Text(
                        user?.email ?? '',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Role badge
                      Container(
                        padding:
                          const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF009933)
                            .withOpacity(0.2),
                          borderRadius:
                            BorderRadius.circular(
                              20),
                          border: Border.all(
                            color: const Color(
                              0xFF009933)),
                        ),
                        child: Text(
                          widget.userRole
                            .toUpperCase()
                            .replaceAll('_', ' '),
                          style: const TextStyle(
                            color:
                              Color(0xFF009933),
                            fontWeight:
                              FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Profile details
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Personal Information',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                _infoCard(
                  Icons.person_outline,
                  'Full Name',
                  userData['name'] ?? 'Not set',
                ),
                _infoCard(
                  Icons.email_outlined,
                  'Email',
                  userData['email'] ??
                    user?.email ?? 'Not set',
                ),
                _infoCard(
                  Icons.phone_outlined,
                  'Phone',
                  userData['phone'] ?? 'Not set',
                ),

                if (widget.userRole == 'driver')
                  ...[
                    _infoCard(
                      Icons.credit_card_outlined,
                      'License Number',
                      userData['license'] ??
                        'Not set',
                    ),
                    _infoCard(
                      Icons.directions_car_outlined,
                      'Vehicle Plate',
                      userData['vehicle'] ??
                        'Not set',
                    ),
                    _infoCard(
                      Icons.star_outline,
                      'Total Rides',
                      userData['totalRides']
                        ?.toString() ?? '0',
                    ),
                    _infoCard(
                      Icons.account_balance_wallet,
                      'Total Earnings',
                      'GH₵${userData['totalEarnings'] ?? 0}',
                    ),
                  ],

                if (widget.userRole ==
                    'fleet_manager')
                  _infoCard(
                    Icons.business_outlined,
                    'Company',
                    userData['company'] ??
                      'Not set',
                  ),

                const SizedBox(height: 25),

                // Account status
                Container(
                  padding:
                    const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a1a1a),
                    borderRadius:
                      BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user,
                        color: Color(0xFF009933),
                        size: 24,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                            CrossAxisAlignment
                              .start,
                          children: [
                            const Text(
                              'Account Status',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                  FontWeight.bold,
                              ),
                            ),
                            Text(
                              userData['status'] ==
                                    'approved'
                                ? 'Verified ✅'
                                : 'Active ✅',
                              style: const TextStyle(
                                color: Color(
                                  0xFF009933),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                // Security info
                Container(
                  padding:
                    const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a1a1a),
                    borderRadius:
                      BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.security,
                        color: Color(0xFF009933),
                        size: 24,
                      ),
                      const SizedBox(width: 15),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                            CrossAxisAlignment
                              .start,
                          children: [
                            Text(
                              'Security',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight:
                                  FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Your data is encrypted\nand secure 🔒',
                              style: TextStyle(
                                color:
                                  Colors.white54,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Sign out button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _signOut,
                    icon: const Icon(
                      Icons.logout,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Sign Out',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding:
                        const EdgeInsets.symmetric(
                          vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                          BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF009933),
            size: 22,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment:
                CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}