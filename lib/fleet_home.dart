import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class FleetHomeScreen extends StatefulWidget {
  const FleetHomeScreen({super.key});

  @override
  State<FleetHomeScreen> createState()
    => _FleetHomeScreenState();
}

class _FleetHomeScreenState
  extends State<FleetHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;
  int totalDrivers = 0;
  int totalCustomers = 0;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _getStats();
  }

  Future<void> _getStats() async {
    try {
      final drivers = await _firestore
        .collection('drivers')
        .get();
      final customers = await _firestore
        .collection('customers')
        .get();
      setState(() {
        totalDrivers = drivers.docs.length;
        totalCustomers = customers.docs.length;
      });
    } catch (e) {
      print('Error getting stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: const Color(0xFF009933),
                borderRadius:
                  BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.navigation,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Fleet Dashboard',
              style: TextStyle(
                color: Color(0xFF009933),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Color(0xFF009933),
            ),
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
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment:
              CrossAxisAlignment.start,
            children: [
              const Text(
                'Fleet Overview 📊',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Monitor and manage your fleet',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 25),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Total Drivers',
                      totalDrivers.toString(),
                      Icons.drive_eta,
                      const Color(0xFF009933),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _statCard(
                      'Total Customers',
                      totalCustomers.toString(),
                      Icons.people,
                      Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Active Rides',
                      '0',
                      Icons.directions_car,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _statCard(
                      'Total Revenue',
                      'GH₵0.00',
                      Icons.account_balance_wallet,
                      Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),

              _actionButton(
                Icons.person_add,
                'Manage Drivers',
                'View and manage all drivers',
                () {},
              ),
              const SizedBox(height: 10),
              _actionButton(
                Icons.people,
                'Manage Customers',
                'View and manage all customers',
                () {},
              ),
              const SizedBox(height: 10),
              _actionButton(
                Icons.attach_money,
                'Pricing Control',
                'Set distance-based pricing',
                () {},
              ),
              const SizedBox(height: 10),
              _actionButton(
                Icons.bar_chart,
                'Reports & Analytics',
                'View ride reports and earnings',
                () {},
              ),
              const SizedBox(height: 25),

              const Text(
                'Recent Drivers',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),

              StreamBuilder<QuerySnapshot>(
                stream: _firestore
                  .collection('drivers')
                  .limit(5)
                  .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator(
                      color: Color(0xFF009933));
                  }
                  if (snapshot.data!.docs.isEmpty) {
                    return Container(
                      padding:
                        const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color:
                          const Color(0xFF1a1a1a),
                        borderRadius:
                          BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'No drivers registered yet',
                          style: TextStyle(
                            color: Colors.white54),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: snapshot.data!.docs
                      .map((doc) {
                        Map<String, dynamic> data =
                          doc.data() as
                          Map<String, dynamic>;
                        return _driverTile(
                          data['name'] ?? 'Unknown',
                          data['email'] ?? '',
                          data['status'] ?? 'pending',
                        );
                      }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                  ProfileScreen(
                    userRole: 'fleet_manager'),
              ),
            );
          } else {
            setState(() {
              selectedIndex = index;
            });
          }
        },
        backgroundColor: const Color(0xFF1a1a1a),
        selectedItemColor: const Color(0xFF009933),
        unselectedItemColor: Colors.white38,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Live Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF1a1a1a),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white12,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: const Color(0xFF009933)
                  .withOpacity(0.2),
                borderRadius:
                  BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF009933),
                size: 24,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment:
                  CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white38,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _driverTile(
    String name,
    String email,
    String status,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
              const Color(0xFF009933),
            child: Text(
              name.isNotEmpty
                ? name[0].toUpperCase()
                : 'D',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment:
                CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: status == 'approved'
                ? const Color(0xFF009933)
                  .withOpacity(0.2)
                : Colors.orange.withOpacity(0.2),
              borderRadius:
                BorderRadius.circular(20),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                color: status == 'approved'
                  ? const Color(0xFF009933)
                  : Colors.orange,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}