import 'package:flutter/material.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class UserProvider extends ChangeNotifier {
  // User data fields
  String? _userId;
  String? _username;
  String? _email;
  String? _profilePictureUrl;
  String? _address;
  DateTime? _birthdate;
  String? _gender;
  String? _name;
  String? _phoneNumber;
  String? _preferredUsername;
  String? _ownerId;
  // Getter methods
  String? get userId => _userId;
  String? get username => _username;
  String? get email => _email;
  String? get profilePictureUrl => _profilePictureUrl;
  String? get address => _address;
  DateTime? get birthdate => _birthdate;
  String? get gender => _gender;
  String? get name => _name;
  String? get phoneNumber => _phoneNumber;
  String? get preferredUsername => _preferredUsername;
  String? get ownerId => _ownerId;
  // Method to fetch user data from Cognito
  Future<void> fetchUserData() async {
    try {
      final user = await Amplify.Auth.getCurrentUser();
      _ownerId = "${user.userId}::${user.username}";
      _username = "${user.username}";
      _userId = "${user.userId}";
      // Fetch user attributes from Cognito
      final cognitoAttributes = await Amplify.Auth.fetchUserAttributes();
      // Map Cognito attributes to local fields
      for (var attribute in cognitoAttributes) {
        switch (attribute.userAttributeKey) {
          case CognitoUserAttributeKey.email:
            _email = attribute.value;
            break;
          case CognitoUserAttributeKey.name:
            _name = attribute.value;
            break;
          case CognitoUserAttributeKey.phoneNumber:
            _phoneNumber = attribute.value;
            break;
          case CognitoUserAttributeKey.preferredUsername:
            _preferredUsername = attribute.value;
            break;
          case CognitoUserAttributeKey.birthdate:
            _birthdate = DateTime.tryParse(attribute.value);
            break;
          case CognitoUserAttributeKey.gender:
            _gender = attribute.value;
            break;
          case CognitoUserAttributeKey.address:
            _address = attribute.value;
            break;
          case CognitoUserAttributeKey.picture:
            _profilePictureUrl = attribute.value;
            break;
          //case CognitoUserAttributeKey.sub:
          //  _userId = attribute.value;
          //  break;
          default:
            break;
        }
      }
      print('Fetched User Data from Cognito: $_email, $_name, $_phoneNumber');
      await _saveDataToLocalStorage();
      notifyListeners();
    } catch (e) {
      print('Error fetching user data from Cognito: $e');
    }
  }

  // Method to update user attributes in Cognito
  Future<void> updateUserData(
      Map<CognitoUserAttributeKey, String> updatedAttributes) async {
    try {
      // Prepare a list of user attributes to update
      final attributes = updatedAttributes.entries
          .map((entry) => AuthUserAttribute(
                userAttributeKey: entry.key,
                value: entry.value,
              ))
          .toList();

      // Update user attributes in Cognito
      final result =
          await Amplify.Auth.updateUserAttributes(attributes: attributes);

      // Process the update result
      result.forEach((key, updateResult) {
        if (updateResult.nextStep.updateAttributeStep ==
            'CONFIRM_ATTRIBUTE_WITH_CODE') {
          print(
              'Attribute $key requires confirmation. Delivery details: ${updateResult.nextStep.codeDeliveryDetails}');
        } else if (updateResult.isUpdated) {
          print('Successfully updated attribute: $key');
        } else {
          print(
              'Failed to update attribute: $key. Reason: ${updateResult.nextStep.updateAttributeStep}');
        }
      });

      // Optionally fetch updated user data from Cognito to refresh local state
      await fetchUserData();
    } catch (e) {
      print('Error updating user data: $e');
    }
  }

  // Save user data to SharedPreferences
  Future<void> _saveDataToLocalStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', _userId ?? '');
    await prefs.setString('username', _username ?? '');
    await prefs.setString('email', _email ?? '');
    await prefs.setString('profilePictureUrl', _profilePictureUrl ?? '');
    await prefs.setString('address', _address ?? '');
    await prefs.setString('birthdate', _birthdate?.toIso8601String() ?? '');
    await prefs.setString('gender', _gender ?? '');
    await prefs.setString('name', _name ?? '');
    await prefs.setString('phoneNumber', _phoneNumber ?? '');
    await prefs.setString('preferredUsername', _preferredUsername ?? '');
    await prefs.setString('ownerId', _ownerId ?? '');
  }

  // Load user data from SharedPreferences
  Future<void> loadUserDataFromLocalStorage() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('userId');
    _username = prefs.getString('username');
    _email = prefs.getString('email');
    _profilePictureUrl = prefs.getString('profilePictureUrl');
    _address = prefs.getString('address');
    _birthdate = DateTime.tryParse(prefs.getString('birthdate') ?? '');
    _gender = prefs.getString('gender');
    _name = prefs.getString('name');
    _phoneNumber = prefs.getString('phoneNumber');
    _preferredUsername = prefs.getString('preferredUsername');
    _ownerId = prefs.getString('ownerId');
    notifyListeners();
  }

  Future<String> uploadProfilePicture(XFile image) async {
    try {
      final filePath = image.path;
      final fileName = "profilePictures/${_userId!}.jpg";

      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(filePath),
        path: StoragePath.fromString(fileName),
      );

      final imageUrl = "https://d2ucsrukrp6snt.cloudfront.net/$fileName";
      _profilePictureUrl = imageUrl; // Update locally
      notifyListeners(); // Notify listeners about the change
      return imageUrl;
    } catch (e) {
      print("Error uploading profile picture: $e");
      throw Exception("Failed to upload profile picture.");
    }
  }
}
