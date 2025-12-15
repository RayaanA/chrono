import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:intl/intl.dart'; // For formatting dates
import '../app.dart';
import 'dart:convert'; // For base64 encoding
import 'dart:io'; // For file reading
import 'package:flutter/services.dart';
import '../providers/user_provider.dart';
import 'package:provider/provider.dart';

class AuthPage extends StatefulWidget {
  @override
  _AuthPageState createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isSignUp = false; // Toggles between sign-in and sign-up modes
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _confirmationCodeController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _genderController = TextEditingController();
  DateTime? _selectedBirthdate;

  String? message;

  void _toggleMode() {
    setState(() {
      isSignUp = !isSignUp;
    });
  }

  Future<String> imageToBase64(String filePath) async {
    try {
      final ByteData data = await rootBundle.load(filePath);
      final bytes = data.buffer.asUint8List();
      return base64Encode(bytes);
    } catch (e) {
      throw Exception('Failed to encode image to Base64: $e');
    }
  }

  Future<void> _selectBirthdate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedBirthdate) {
      setState(() {
        _selectedBirthdate = picked;
      });
    }
  }

  String _selectedGender = "Male"; // To store the selected gender

  final String defaultProfileImage = 'lib/assets/images/default_profile.jpg';
  final String link =
      "https://d2ucsrukrp6snt.cloudfront.net/assets/default_profile.jpg";
  Future<void> _signUp() async {
    try {
      //final base64Image = await imageToBase64(defaultProfileImage);
      // Combine first name and last name into a single "name" attribute
      final name = "${_firstNameController.text} ${_lastNameController.text}";

      final userAttributes = {
        AuthUserAttributeKey.email: _emailController.text,
        if (_phoneController.text.isNotEmpty)
          AuthUserAttributeKey.phoneNumber: _phoneController.text,
        AuthUserAttributeKey.name: name,
        AuthUserAttributeKey.gender: _selectedGender,
        AuthUserAttributeKey.birthdate: DateFormat('yyyy-MM-dd')
            .format(_selectedBirthdate!), // Format birthdate
        AuthUserAttributeKey.picture: link,
        AuthUserAttributeKey.preferredUsername: _usernameController.text,
      };

      await Amplify.Auth.signUp(
        username: _usernameController.text,
        password: _passwordController.text,
        options: SignUpOptions(userAttributes: userAttributes),
      );

      setState(() {
        message =
            'Sign-up successful! Please check your email for a confirmation code.';
      });
    } on AuthException catch (e) {
      setState(() {
        message = 'Sign-up failed: ${e.message}';
      });
    }
  }

  Future<void> _confirmSignUp() async {
    try {
      await Amplify.Auth.confirmSignUp(
        username: _usernameController.text,
        confirmationCode: _confirmationCodeController.text,
      );
      setState(() {
        message = 'Confirmation successful! You can now sign in.';
        isSignUp = false; // Switch to sign-in mod
      });
    } on AuthException catch (e) {
      setState(() {
        message = 'Confirmation failed: ${e.message}';
      });
    }
  }

  Future<void> _signIn() async {
    try {
      final result = await Amplify.Auth.signIn(
        username: _usernameController.text,
        password: _passwordController.text,
      );

      if (result.isSignedIn) {
        setState(() {
          message = 'Sign-in successful!';
        });
        await Provider.of<UserProvider>(context, listen: false)
            .fetchUserData(); ////*MOUNTED?? POSSIBLE CRASHES///
        // Ensure that ownerId is fetched
        final ownerId =
            Provider.of<UserProvider>(context, listen: false).ownerId;
        if (ownerId == null) {
          print('Owner ID is still null');
        } else {
          print('Owner ID fetched successfully: $ownerId');
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const App()),
        );
      } else {
        setState(() {
          message = 'Sign-in requires additional steps.';
        });
      }
    } on AuthException catch (e) {
      setState(() {
        message = 'Sign-in failed: ${e.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(
          isSignUp ? 'Sign Up' : 'Sign In',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 30),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 30),
            if (isSignUp) ...[
              TextField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _phoneController,
                decoration:
                    const InputDecoration(labelText: 'Phone (Optional)'),
              ),
              const SizedBox(height: 30),
              DropdownButtonFormField<String>(
                value: _selectedGender, // Default value
                decoration: InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                ),
                items: ['Male', 'Female', 'Other']
                    .map((gender) => DropdownMenuItem(
                          value: gender,
                          child: Text(gender),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Text(
                    _selectedBirthdate != null
                        ? 'Birthdate: ${DateFormat('yyyy-MM-dd').format(_selectedBirthdate!)}'
                        : 'Select Birthdate',
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectBirthdate(context),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _confirmationCodeController,
                decoration: InputDecoration(
                    labelText: 'Confirmation Code (Check Email)'),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _signUp,
                child: Text('Sign Up'),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _confirmSignUp,
                child: Text('Confirm Sign Up'),
              ),
              const SizedBox(height: 30),
            ] else ...[
              ElevatedButton(
                onPressed: _signIn,
                child: Text('Sign In'),
              ),
              const SizedBox(height: 30),
            ],
            TextButton(
              onPressed: _toggleMode,
              child: Text(
                isSignUp
                    ? 'Already have an account? Sign in'
                    : 'Don’t have an account? Sign up',
                style: TextStyle(color: Colors.white),
              ),
            ),
            if (message != null) ...[
              Text(
                message!,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
