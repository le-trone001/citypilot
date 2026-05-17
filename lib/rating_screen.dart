import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RatingScreen extends StatefulWidget {
  final String rideId;
  final String driverEmail;

  const RatingScreen({
    super.key,
    required this.rideId,
    required this.driverEmail,
  });

  @override
  State<RatingScreen> createState()
    => _RatingScreenState();
}

class _RatingScreenState
  extends State<RatingScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore =
    FirebaseFirestore.instance;
  int selectedRating = 0;
  final commentController = TextEditingController();
  bool isSubmitting = false;

  Future<void> _submitRating() async {
    if (selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a rating!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await _firestore
        .collection('ratings')
        .add({
          'rideId': widget.rideId,
          'driverEmail': widget.driverEmail,
          'customerId':
            _auth.currentUser?.uid,
          'rating': selectedRating,
          'comment': commentController.text,
          'createdAt':
            DateTime.now().toString(),
        });

      await _firestore
        .collection('rides')
        .doc(widget.rideId)
        .update({
          'rating': selectedRating,
          'ratingComment':
            commentController.text,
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
                const Text(
                  '⭐',
                  style: TextStyle(fontSize: 60),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Thank You!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'You rated this ride $selectedRating stars!',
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
                      Navigator.pop(context);
                    },
                    style: ElevatedButton
                      .styleFrom(
                      backgroundColor:
                        const Color(0xFF009933),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                          BorderRadius.circular(
                            12),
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

    setState(() => isSubmitting = false);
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
          'Rate Your Ride',
          style: TextStyle(
            color: Color(0xFF009933)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Driver info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a1a),
                borderRadius:
                  BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor:
                      const Color(0xFF009933),
                    child: Text(
                      widget.driverEmail
                        .isNotEmpty
                        ? widget.driverEmail[0]
                          .toUpperCase()
                        : 'D',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.driverEmail,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Your Driver',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              'How was your ride?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Star rating
            Row(
              mainAxisAlignment:
                MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedRating = index + 1;
                    });
                  },
                  child: Padding(
                    padding:
                      const EdgeInsets.symmetric(
                        horizontal: 8),
                    child: Icon(
                      index < selectedRating
                        ? Icons.star
                        : Icons.star_border,
                      color: index < selectedRating
                        ? Colors.amber
                        : Colors.white38,
                      size: 50,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 15),

            // Rating label
            Text(
              selectedRating == 0
                ? 'Tap to rate'
                : selectedRating == 1
                  ? '😞 Poor'
                  : selectedRating == 2
                    ? '😐 Fair'
                    : selectedRating == 3
                      ? '🙂 Good'
                      : selectedRating == 4
                        ? '😊 Very Good'
                        : '🤩 Excellent!',
              style: TextStyle(
                color: selectedRating == 0
                  ? Colors.white38
                  : selectedRating >= 4
                    ? const Color(0xFF009933)
                    : Colors.amber,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),

            // Quick feedback buttons
            const Text(
              'What went well?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _feedbackChip('Safe driving'),
                _feedbackChip('On time'),
                _feedbackChip('Friendly'),
                _feedbackChip('Clean car'),
                _feedbackChip('Good route'),
                _feedbackChip('Professional'),
              ],
            ),
            const SizedBox(height: 20),

            // Comment field
            TextField(
              controller: commentController,
              style: const TextStyle(
                color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                hintText:
                  'Leave a comment (optional)',
                hintStyle: const TextStyle(
                  color: Colors.white38),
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

            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSubmitting
                  ? null
                  : _submitRating,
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
                child: isSubmitting
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : const Text(
                      'Submit Rating ⭐',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
              ),
            ),

            const SizedBox(height: 15),

            // Skip button
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text(
                'Skip for now',
                style: TextStyle(
                  color: Colors.white38),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feedbackChip(String label) {
    bool isSelected =
      commentController.text.contains(label);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            commentController.text =
              commentController.text
                .replaceAll(label, '')
                .trim();
          } else {
            if (commentController.text.isEmpty) {
              commentController.text = label;
            } else {
              commentController.text +=
                ', $label';
            }
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
            ? const Color(0xFF009933)
              .withOpacity(0.2)
            : const Color(0xFF1a1a1a),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
              ? const Color(0xFF009933)
              : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
              ? const Color(0xFF009933)
              : Colors.white54,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}