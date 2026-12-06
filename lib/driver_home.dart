import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState()
    => _DriverHomeScreenState();
}

class _DriverHomeScreenState
  extends State<DriverHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;
  bool isAvailable = false;
  String driverName = 'Driver';
  double totalEarnings = 0.0;
  int totalRides = 0;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _getDriverInfo();
  }

  void _getDriverInfo() {
    User? user = _auth.currentUser;
    if (user != null && user.email != null) {
      setState(() {
        driverName = user.email!.split('@')[0];
      });
    }
  }

  Future<void> _acceptRide(String rideId) async {
    User? user = _auth.currentUser;
    if (user == null) return;
    await _firestore
      .collection('rides')
      .doc(rideId)
      .update({
        'status': 'accepted',
        'driverId': user.uid,
        'driverEmail': user.email,
      });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Ride accepted!'),
        backgroundColor: Color(0xFF009933),
      ),
    );
  }

  Future<void> _rejectRide(String rideId) async {
    await _firestore
      .collection('rides')
      .doc(rideId)
      .update({'status': 'rejected'});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ Ride rejected!'),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _completeRide(
    String rideId, double price) async {
    User? user = _auth.currentUser;
    if (user == null) return;
    await _firestore
      .collection('rides')
      .doc(rideId)
      .update({'status': 'completed'});
    await _firestore
      .collection('drivers')
      .doc(user.uid)
      .update({
        'totalRides': FieldValue.increment(1),
        'totalEarnings': FieldValue.increment(price),
      });
    setState(() {
      totalRides++;
      totalEarnings += price;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 Ride completed!'),
        backgroundColor: Color(0xFF009933),
      ),
    );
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
              'CityPilot Driver',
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
              Text(
                'Hello, $driverName! 🚗',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                isAvailable
                  ? 'You are ONLINE ✅'
                  : 'You are OFFLINE ❌',
                style: TextStyle(
                  fontSize: 14,
                  color: isAvailable
                    ? const Color(0xFF009933)
                    : Colors.red,
                ),
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1a1a1a),
                  borderRadius:
                    BorderRadius.circular(15),
                  border: Border.all(
                    color: isAvailable
                      ? const Color(0xFF009933)
                      : Colors.red,
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment:
                        CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Availability',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight:
                              FontWeight.bold,
                          ),
                        ),
                        Text(
                          isAvailable
                            ? 'Ready for rides'
                            : 'Go online to get rides',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Switch(
                      value: isAvailable,
                      onChanged: (value) {
                        setState(() {
                          isAvailable = value;
                        });
                        ScaffoldMessenger.of(
                          context).showSnackBar(
                          SnackBar(
                            content: Text(
                              value
                                ? '✅ You are ONLINE!'
                                : '❌ You are OFFLINE!',
                            ),
                            backgroundColor: value
                              ? const Color(
                                  0xFF009933)
                              : Colors.red,
                          ),
                        );
                      },
                      activeColor:
                        const Color(0xFF009933),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      'Total Rides',
                      totalRides.toString(),
                      Icons.directions_car,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _statCard(
                      'Earnings',
                      'GH₵${totalEarnings.toStringAsFixed(2)}',
                      Icons.account_balance_wallet,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                'Ride Requests',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),

              !isAvailable
                ? Container(
                    padding:
                      const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1a1a),
                      borderRadius:
                        BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'Go online to receive\nride requests!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : StreamBuilder<QuerySnapshot>(
                    stream: _firestore
                      .collection('rides')
                      .where('status',
                        whereIn: [
                          'pending',
                          'accepted'
                        ])
                      .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                          child:
                            CircularProgressIndicator(
                              color: Color(
                                0xFF009933)));
                      }
                      if (snapshot
                          .data!.docs.isEmpty) {
                        return Container(
                          padding:
                            const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF1a1a1a),
                            borderRadius:
                              BorderRadius.circular(
                                12),
                          ),
                          child: const Center(
                            child: Text(
                              '⏳ No ride requests yet.\nStay online!',
                              textAlign:
                                TextAlign.center,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: snapshot.data!.docs
                          .map((doc) {
                            Map<String, dynamic>
                              data = doc.data()
                              as Map<String,
                                dynamic>;
                            return _rideRequestCard(
                              doc.id,
                              data['customerEmail']
                                ?? 'Customer',
                              (data['estimatedPrice']
                                ?? 0.0).toDouble(),
                              data['status'] ?? '',
                              data['driverId'],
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
                    userRole: 'driver'),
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
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Rides',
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
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF009933),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF009933),
            size: 30,
          ),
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
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rideRequestCard(
    String rideId,
    String customerEmail,
    double price,
    String status,
    String? driverId,
  ) {
    User? currentUser = _auth.currentUser;
    bool isMyRide = driverId == currentUser?.uid;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status == 'accepted' && isMyRide
            ? const Color(0xFF009933)
            : Colors.white24,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment:
          CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
            children: [
              Text(
                customerEmail,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: status == 'accepted'
                    ? const Color(0xFF009933)
                      .withOpacity(0.2)
                    : Colors.orange
                      .withOpacity(0.2),
                  borderRadius:
                    BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: status == 'accepted'
                      ? const Color(0xFF009933)
                      : Colors.orange,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Fare: GH₵$price',
            style: const TextStyle(
              color: Color(0xFF009933),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          if (status == 'pending')
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                      _acceptRide(rideId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                        const Color(0xFF009933),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                          BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      '✅ Accept',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                      _rejectRide(rideId),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                          BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      '❌ Reject',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

          if (status == 'accepted' && isMyRide)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                  _completeRide(rideId, price),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                      BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  '🏁 Complete Ride',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}