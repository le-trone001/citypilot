import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentScreen extends StatefulWidget {
  final String rideId;
  final double amount;

  const PaymentScreen({
    super.key,
    required this.rideId,
    required this.amount,
  });

  @override
  State<PaymentScreen> createState()
    => _PaymentScreenState();
}

class _PaymentScreenState
  extends State<PaymentScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;
  String selectedPayment = '';
  final phoneController = TextEditingController();
  bool isProcessing = false;

  final List<Map<String, dynamic>> paymentMethods =
    [
      {
        'name': 'MTN MoMo',
        'icon': Icons.phone_android,
        'color': Color(0xFFFFCC00),
        'description': 'Pay with MTN Mobile Money',
      },
      {
        'name': 'Telecel Cash',
        'icon': Icons.phone_android,
        'color': Color(0xFFFF0000),
        'description': 'Pay with Telecel Cash',
      },
      {
        'name': 'AirtelTigo Money',
        'icon': Icons.phone_android,
        'color': Color(0xFF0000FF),
        'description': 'Pay with AirtelTigo Money',
      },
      {
        'name': 'Cash',
        'icon': Icons.money,
        'color': Color(0xFF009933),
        'description': 'Pay driver with cash',
      },
    ];

  Future<void> _processPayment() async {
    if (selectedPayment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a payment method!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedPayment != 'Cash' &&
        phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your phone number!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isProcessing = true);

    try {
      // Simulate payment processing
      await Future.delayed(
        const Duration(seconds: 2));

      // Save payment to Firebase
      await _firestore
        .collection('payments')
        .add({
          'rideId': widget.rideId,
          'amount': widget.amount,
          'method': selectedPayment,
          'phone': phoneController.text,
          'status': selectedPayment == 'Cash'
            ? 'cash'
            : 'pending',
          'customerId':
            _auth.currentUser?.uid,
          'createdAt':
            DateTime.now().toString(),
        });

      // Update ride payment status
      await _firestore
        .collection('rides')
        .doc(widget.rideId)
        .update({
          'paymentMethod': selectedPayment,
          'paymentStatus': 'processing',
        });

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
                  Icons.check_circle,
                  color: Color(0xFF009933),
                  size: 70,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Payment Initiated!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  selectedPayment == 'Cash'
                    ? 'Please pay GH₵${widget.amount} cash to your driver!'
                    : 'Check your phone for the ${selectedPayment} payment prompt!\nAmount: GH₵${widget.amount}',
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
                      'Done',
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

    setState(() => isProcessing = false);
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
          'Payment',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
            CrossAxisAlignment.start,
          children: [
            // Amount card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF009933),
                    Color(0xFF006633),
                  ],
                ),
                borderRadius:
                  BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const Text(
                    'Total Amount',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'GH₵${widget.amount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'CityPilot Ride',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Payment methods
            const Text(
              'Select Payment Method',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            ...paymentMethods.map((method) {
              bool isSelected =
                selectedPayment == method['name'];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedPayment =
                      method['name'];
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(
                    bottom: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isSelected
                      ? const Color(0xFF009933)
                        .withOpacity(0.2)
                      : const Color(0xFF1a1a1a),
                    borderRadius:
                      BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                        ? const Color(0xFF009933)
                        : Colors.white12,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: (method['color']
                              as Color)
                            .withOpacity(0.2),
                          borderRadius:
                            BorderRadius.circular(
                              10),
                        ),
                        child: Icon(
                          method['icon'] as IconData,
                          color: method['color']
                            as Color,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                            CrossAxisAlignment.start,
                          children: [
                            Text(
                              method['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight:
                                  FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              method['description'],
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF009933),
                        ),
                    ],
                  ),
                ),
              );
            }),

            // Phone number field
            if (selectedPayment.isNotEmpty &&
                selectedPayment != 'Cash') ...[
              const SizedBox(height: 10),
              const Text(
                'Mobile Money Number',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                style: const TextStyle(
                  color: Colors.white),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: '024XXXXXXX',
                  hintStyle: const TextStyle(
                    color: Colors.white38),
                  prefixIcon: const Icon(
                    Icons.phone,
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
            ],

            const SizedBox(height: 30),

            // Pay button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isProcessing
                  ? null
                  : _processPayment,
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
                child: isProcessing
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : Text(
                      selectedPayment == 'Cash'
                        ? 'Confirm Cash Payment'
                        : 'Pay GH₵${widget.amount}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}