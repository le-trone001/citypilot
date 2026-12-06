import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState()
    => _RideHistoryScreenState();
}

class _RideHistoryScreenState
  extends State<RideHistoryScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;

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
          'Ride History',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
      ),
      body: user == null
        ? const Center(
            child: Text(
              'Please login first!',
              style: TextStyle(
                color: Colors.white54),
            ),
          )
        : StreamBuilder<QuerySnapshot>(
            stream: _firestore
              .collection('rides')
              .where('customerId',
                isEqualTo: user.uid)
              .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child:
                    CircularProgressIndicator(
                      color: Color(0xFF009933)),
                );
              }

              if (!snapshot.hasData ||
                  snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment:
                      MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.history,
                        color: Colors.white24,
                        size: 80,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'No rides yet!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight:
                            FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Book your first ride to\nsee it here!',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              List<DocumentSnapshot> rides =
                snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: rides.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> ride =
                    rides[index].data()
                    as Map<String, dynamic>;

                  return _rideCard(ride);
                },
              );
            },
          ),
    );
  }

  Widget _rideCard(Map<String, dynamic> ride) {
    String status = ride['status'] ?? 'unknown';
    double price =
      (ride['estimatedPrice'] ?? 0.0)
        .toDouble();
    String payment =
      ride['paymentMethod'] ?? 'Not selected';
    int rating = ride['rating'] ?? 0;
    String createdAt =
      ride['createdAt'] ?? '';
    String pickupAddress =
      ride['pickupAddress'] ?? 'Unknown pickup';
    String dropoffAddress =
      ride['dropoffAddress'] ??
        'Unknown dropoff';

    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'completed':
        statusColor = const Color(0xFF009933);
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
      case 'accepted':
        statusColor = Colors.blue;
        statusIcon = Icons.directions_car;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.access_time;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment:
          CrossAxisAlignment.start,
        children: [
          // Status and price row
          Row(
            mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    statusIcon,
                    color: statusColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Text(
                'GH₵$price',
                style: const TextStyle(
                  color: Color(0xFF009933),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12),

          // Pickup location
          Row(
            children: [
              const Icon(
                Icons.my_location,
                color: Color(0xFF009933),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pickupAddress,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),

          // Dotted line
          Padding(
            padding: const EdgeInsets.only(
              left: 7),
            child: Column(
              children: List.generate(3, (i) =>
                Container(
                  width: 2,
                  height: 4,
                  margin: const EdgeInsets.only(
                    bottom: 2),
                  color: Colors.white24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),

          // Dropoff location
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Colors.red,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  dropoffAddress,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12),

          // Payment and rating row
          Row(
            mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.payment,
                    color: Colors.white54,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    payment,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (rating > 0)
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < rating
                        ? Icons.star
                        : Icons.star_border,
                      color: Colors.amber,
                      size: 14,
                    ),
                  ),
                ),
            ],
          ),

          // Date
          const SizedBox(height: 5),
          Text(
            createdAt.isNotEmpty
              ? createdAt.substring(0, 16)
              : '',
            style: const TextStyle(
              color: Colors.white24,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}