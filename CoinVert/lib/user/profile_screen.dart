import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'logout_button.dart';
import 'edit_profile_screen.dart';
import '../firebase_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'User Name';
  String _email = 'user@example.com';
  String _iban = 'PK36COIN0000000000000000';
  String _phone = 'N/A';
  String _address = 'N/A';
  String? _base64Image;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  String _generateIBAN() {
    final random = Random();
    String iban = 'PK'; // Country Code
    for (int i = 0; i < 2; i++) {
      iban += random.nextInt(10).toString(); // Check digits
    }
    iban += 'COIN'; // Bank Code
    for (int i = 0; i < 16; i++) {
      iban += random.nextInt(10).toString(); // Account Number
    }
    return iban;
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    
    if (email != null) {
      try {
        final firebaseService = FirebaseService();
        final users = await firebaseService.queryDocuments(
          'users',
          field: 'email',
          isEqualTo: email,
        );

        if (users.isNotEmpty) {
          final user = users.first;
          setState(() {
            _name = user['name'] ?? 'User Name';
            _email = user['email'] ?? email;
            _iban = user['iban'] ?? _generateIBAN();
            _phone = user['phone'] ?? 'N/A';
            _address = user['address'] ?? 'N/A';
            _base64Image = user['profileImage'];
            _isLoading = false;
          });
          
          // Update local cache
          await prefs.setString('user_name', _name);
          await prefs.setString('user_iban', _iban);
          if (_base64Image != null) {
            await prefs.setString('user_image', _base64Image!);
          }
          return;
        }
      } catch (e) {
        print('Error fetching profile: $e');
      }
    }

    // Fallback to local storage if Firebase fails or user not found
    setState(() {
      _name = prefs.getString('user_name') ?? 'User Name';
      _email = prefs.getString('user_email') ?? 'user@example.com';
      
      String? storedIban = prefs.getString('user_iban');
      if (storedIban == null) {
        storedIban = _generateIBAN();
        prefs.setString('user_iban', storedIban);
      }
      _iban = storedIban;
      _phone = 'N/A'; // You might want to cache these too if needed
      _address = 'N/A';
      _base64Image = prefs.getString('user_image');
      
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: const [
          LogoutButton(),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Profile Image
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        backgroundImage: _base64Image != null
                            ? MemoryImage(base64Decode(_base64Image!))
                            : null,
                        child: _base64Image == null
                            ? Text(
                                _name.isNotEmpty ? _name[0].toUpperCase() : 'U',
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                            );
                            if (result == true) {
                              _loadUserData();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _email,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Account Details Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Account Details',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildDetailRow(Icons.account_balance, 'IBAN', _iban),
                          const Divider(height: 30),
                          _buildDetailRow(Icons.phone, 'Phone', _phone),
                          const Divider(height: 30),
                          _buildDetailRow(Icons.location_on, 'Address', _address),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Actions
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                        );
                        if (result == true) {
                          _loadUserData();
                        }
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 24),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
