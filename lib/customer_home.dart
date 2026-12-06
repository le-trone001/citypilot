import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'payment_screen.dart';
import 'ride_history.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState()
    => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState
  extends State<CustomerHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;
  String userName = 'Customer';
  final MapController mapController = MapController();
  final LatLng tarkwaLocation =
    const LatLng(5.3000, -1.9833);
  LatLng? currentLocation;
  LatLng? pickupLocation;
  LatLng? dropoffLocation;
  double estimatedPrice = 0.0;
  bool isBooking = false;
  bool isLoadingLocation = false;
  String rideStatus = '';
  String? currentRideId;
  int selectedIndex = 0;
  final TextEditingController pickupController =
    TextEditingController();
  final TextEditingController dropoffController =
    TextEditingController();

  @override
  void initState() {
    super.initState();
    _getUserName();
    _getCurrentLocation();
  }

  void _getUserName() {
    User? user = _auth.currentUser;
    if (user != null && user.email != null) {
      setState(() {
        userName = user.email!.split('@')[0];
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => isLoadingLocation = true);
    try {
      LocationPermission permission =
        await Geolocator.requestPermission();
      if (permission ==
          LocationPermission.denied) {
        setState(() {
          currentLocation = tarkwaLocation;
          pickupLocation = tarkwaLocation;
          pickupController.text =
            'Tarkwa, Ghana 📍';
          isLoadingLocation = false;
        });
        return;
      }
      Position position =
        await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
      setState(() {
        currentLocation = LatLng(
          position.latitude,
          position.longitude,
        );
        pickupLocation = currentLocation;
        pickupController.text =
          'My Current Location 📍';
        isLoadingLocation = false;
      });
      mapController.move(currentLocation!, 15.0);
    } catch (e) {
      setState(() {
        currentLocation = tarkwaLocation;
        pickupLocation = tarkwaLocation;
        pickupController.text =
          'Tarkwa, Ghana 📍';
        isLoadingLocation = false;
      });
    }
  }

  double _calculatePrice(
    LatLng pickup, LatLng dropoff) {
    const Distance distance = Distance();
    double meters = distance(pickup, dropoff);
    double km = meters / 1000;
    double price = 5.0 + (km * 2.5);
    return double.parse(price.toStringAsFixed(2));
  }

  Future<void> _bookRide() async {
    if (pickupLocation == null ||
        dropoffLocation == null) return;
    setState(() => isBooking = true);
    try {
      User? user = _auth.currentUser;
      if (user == null) return;
      DocumentReference rideRef =
        await _firestore
          .collection('rides')
          .add({
            'customerId': user.uid,
            'customerEmail': user.email,
            'pickupLat': pickupLocation!.latitude,
            'pickupLng': pickupLocation!.longitude,
            'dropoffLat': dropoffLocation!.latitude,
            'dropoffLng': dropoffLocation!.longitude,
            'pickupAddress': pickupController.text,
            'dropoffAddress': dropoffController.text,
            'estimatedPrice': estimatedPrice,
            'status': 'pending',
            'driverId': null,
            'createdAt': DateTime.now().toString(),
          });

      setState(() {
        currentRideId = rideRef.id;
        rideStatus = 'pending';
      });

      _firestore
        .collection('rides')
        .doc(rideRef.id)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists && mounted) {
            setState(() {
              rideStatus =
                snapshot.data()?['status'] ?? '';
            });
          }
        });

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              rideId: rideRef.id,
              amount: estimatedPrice,
            ),
          ),
        );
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
    setState(() => isBooking = false);
  }

  Future<void> _cancelRide() async {
    if (currentRideId == null) return;
    await _firestore
      .collection('rides')
      .doc(currentRideId)
      .update({'status': 'cancelled'});
    setState(() {
      currentRideId = null;
      rideStatus = '';
      dropoffLocation = null;
      dropoffController.clear();
      estimatedPrice = 0.0;
    });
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
              'CityPilot',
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
      body: Column(
        children: [
          Container(
            color: const Color(0xFF1a1a1a),
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                TextField(
                  controller: pickupController,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Pickup location',
                    hintStyle: const TextStyle(
                      color: Colors.white38),
                    prefixIcon: const Icon(
                      Icons.my_location,
                      color: Color(0xFF009933),
                      size: 20),
                    suffixIcon: isLoadingLocation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                            CircularProgressIndicator(
                              strokeWidth: 2,
                              color:
                                Color(0xFF009933),
                            ),
                        )
                      : IconButton(
                          icon: const Icon(
                            Icons.gps_fixed,
                            color:
                              Color(0xFF009933),
                            size: 20),
                          onPressed:
                            _getCurrentLocation,
                        ),
                    filled: true,
                    fillColor:
                      const Color(0xFF0A0A0A),
                    border: OutlineInputBorder(
                      borderRadius:
                        BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                      const EdgeInsets.symmetric(
                        vertical: 10),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: dropoffController,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13),
                  onChanged: (value) {
                    if (value.isNotEmpty &&
                        pickupLocation != null) {
                      setState(() {
                        dropoffLocation = LatLng(
                          pickupLocation!.latitude +
                            0.01,
                          pickupLocation!.longitude +
                            0.01,
                        );
                        estimatedPrice =
                          _calculatePrice(
                            pickupLocation!,
                            dropoffLocation!,
                          );
                      });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Where to?',
                    hintStyle: const TextStyle(
                      color: Colors.white38),
                    prefixIcon: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 20),
                    filled: true,
                    fillColor:
                      const Color(0xFF0A0A0A),
                    border: OutlineInputBorder(
                      borderRadius:
                        BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                      const EdgeInsets.symmetric(
                        vertical: 10),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 3,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter:
                      currentLocation ??
                        tarkwaLocation,
                    initialZoom: 15.0,
                    onTap: currentRideId != null
                      ? null
                      : (tapPosition, point) {
                          setState(() {
                            dropoffLocation = point;
                            dropoffController.text =
                              'Selected on map 📍';
                            estimatedPrice =
                              _calculatePrice(
                                pickupLocation ??
                                  tarkwaLocation,
                                point,
                              );
                          });
                        },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                        'com.example.citypilot',
                    ),
                    MarkerLayer(
                      markers: [
                        if (currentLocation != null)
                          Marker(
                            point: currentLocation!,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.my_location,
                              color:
                                Color(0xFF009933),
                              size: 40,
                            ),
                          ),
                        if (dropoffLocation != null)
                          Marker(
                            point: dropoffLocation!,
                            width: 50,
                            height: 50,
                            child: const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                if (currentRideId != null)
                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,
                    child: Container(
                      padding:
                        const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black
                          .withOpacity(0.8),
                        borderRadius:
                          BorderRadius.circular(10),
                        border: Border.all(
                          color: rideStatus ==
                                'accepted'
                            ? const Color(
                                0xFF009933)
                            : Colors.orange,
                        ),
                      ),
                      child: Text(
                        rideStatus == 'pending'
                          ? '⏳ Waiting for driver...'
                          : rideStatus == 'accepted'
                            ? '🚗 Driver is coming!'
                            : '✅ Ride completed!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight:
                            FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                Positioned(
                  bottom: 10,
                  right: 10,
                  child: FloatingActionButton(
                    mini: true,
                    backgroundColor:
                      const Color(0xFF009933),
                    onPressed: _getCurrentLocation,
                    child: const Icon(
                      Icons.gps_fixed,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(15),
            color: const Color(0xFF0A0A0A),
            child: Column(
              children: [
                if (estimatedPrice > 0 &&
                    currentRideId == null)
                  Container(
                    padding:
                      const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(
                      bottom: 10),
                    decoration: BoxDecoration(
                      color:
                        const Color(0xFF1a1a1a),
                      borderRadius:
                        BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(
                          0xFF009933)),
                    ),
                    child: Row(
                      mainAxisAlignment:
                        MainAxisAlignment
                          .spaceBetween,
                      children: [
                        const Text(
                          'Estimated Price:',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'GH₵$estimatedPrice',
                          style: const TextStyle(
                            color:
                              Color(0xFF009933),
                            fontSize: 22,
                            fontWeight:
                              FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                if (currentRideId != null)
                  Container(
                    padding:
                      const EdgeInsets.all(15),
                    margin: const EdgeInsets.only(
                      bottom: 10),
                    decoration: BoxDecoration(
                      color:
                        const Color(0xFF1a1a1a),
                      borderRadius:
                        BorderRadius.circular(12),
                      border: Border.all(
                        color: rideStatus ==
                              'accepted'
                          ? const Color(0xFF009933)
                          : Colors.orange,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment:
                        MainAxisAlignment
                          .spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment:
                            CrossAxisAlignment
                              .start,
                          children: [
                            Text(
                              rideStatus ==
                                    'pending'
                                ? '⏳ Finding driver...'
                                : '🚗 Driver coming!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight:
                                  FontWeight.bold,
                              ),
                            ),
                            Text(
                              'GH₵$estimatedPrice',
                              style: const TextStyle(
                                color: Color(
                                  0xFF009933),
                                fontSize: 18,
                                fontWeight:
                                  FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: _cancelRide,
                          child: const Text(
                            'Cancel Ride',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight:
                                FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (currentRideId == null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: pickupLocation !=
                              null &&
                          dropoffLocation != null &&
                          !isBooking
                        ? _bookRide
                        : null,
                      style: ElevatedButton
                        .styleFrom(
                        backgroundColor:
                          const Color(0xFF009933),
                        disabledBackgroundColor:
                          Colors.grey,
                        padding:
                          const EdgeInsets.symmetric(
                            vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                            BorderRadius.circular(
                              12),
                        ),
                      ),
                      child: isBooking
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : Text(
                            estimatedPrice > 0
                              ? 'Book Ride — GH₵$estimatedPrice'
                              : 'Set Destination To Book',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight:
                                FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                  RideHistoryScreen(),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                  ProfileScreen(
                    userRole: 'customer'),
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
}