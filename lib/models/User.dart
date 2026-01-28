/*
* Copyright 2021 Amazon.com, Inc. or its affiliates. All Rights Reserved.
*
* Licensed under the Apache License, Version 2.0 (the "License").
* You may not use this file except in compliance with the License.
* A copy of the License is located at
*
*  http://aws.amazon.com/apache2.0
*
* or in the "license" file accompanying this file. This file is distributed
* on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either
* express or implied. See the License for the specific language governing
* permissions and limitations under the License.
*/

// NOTE: This file is generated and may not follow lint rules defined in your app
// Generated files can be excluded from analysis in analysis_options.yaml
// For more info, see: https://dart.dev/guides/language/analysis-options#excluding-code-from-analysis

// ignore_for_file: public_member_api_docs, annotate_overrides, dead_code, dead_codepublic_member_api_docs, depend_on_referenced_packages, file_names, library_private_types_in_public_api, no_leading_underscores_for_library_prefixes, no_leading_underscores_for_local_identifiers, non_constant_identifier_names, null_check_on_nullable_type_parameter, override_on_non_overriding_member, prefer_adjacent_string_concatenation, prefer_const_constructors, prefer_if_null_operators, prefer_interpolation_to_compose_strings, slash_for_doc_comments, sort_child_properties_last, unnecessary_const, unnecessary_constructor_name, unnecessary_late, unnecessary_new, unnecessary_null_aware_assignments, unnecessary_nullable_for_final_variable_declarations, unnecessary_string_interpolations, use_build_context_synchronously

import 'ModelProvider.dart';
import 'package:amplify_core/amplify_core.dart' as amplify_core;


/** This is an auto generated class representing the User type in your schema. */
class User extends amplify_core.Model {
  static const classType = const _UserModelType();
  final String id;
  final String? _username;
  final String? _email;
  final String? _profilePictureUrl;
  final String? _address;
  final amplify_core.TemporalDate? _birthdate;
  final String? _gender;
  final String? _name;
  final String? _phoneNumber;
  final String? _preferredUsername;
  final String? _picture;
  final String? _profile;
  final amplify_core.TemporalDateTime? _updatedAt;
  final amplify_core.TemporalDateTime? _createdAt;

  @override
  getInstanceType() => classType;
  
  @Deprecated('[getId] is being deprecated in favor of custom primary key feature. Use getter [modelIdentifier] to get model identifier.')
  @override
  String getId() => id;
  
  UserModelIdentifier get modelIdentifier {
      return UserModelIdentifier(
        id: id
      );
  }
  
  String get username {
    try {
      return _username!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String get email {
    try {
      return _email!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String? get profilePictureUrl {
    return _profilePictureUrl;
  }
  
  String? get address {
    return _address;
  }
  
  amplify_core.TemporalDate? get birthdate {
    return _birthdate;
  }
  
  String? get gender {
    return _gender;
  }
  
  String? get name {
    return _name;
  }
  
  String? get phoneNumber {
    return _phoneNumber;
  }
  
  String? get preferredUsername {
    return _preferredUsername;
  }
  
  String? get picture {
    return _picture;
  }
  
  String? get profile {
    return _profile;
  }
  
  amplify_core.TemporalDateTime get updatedAt {
    try {
      return _updatedAt!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  amplify_core.TemporalDateTime get createdAt {
    try {
      return _createdAt!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  const User._internal({required this.id, required username, required email, profilePictureUrl, address, birthdate, gender, name, phoneNumber, preferredUsername, picture, profile, required updatedAt, required createdAt}): _username = username, _email = email, _profilePictureUrl = profilePictureUrl, _address = address, _birthdate = birthdate, _gender = gender, _name = name, _phoneNumber = phoneNumber, _preferredUsername = preferredUsername, _picture = picture, _profile = profile, _updatedAt = updatedAt, _createdAt = createdAt;
  
  factory User({String? id, required String username, required String email, String? profilePictureUrl, String? address, amplify_core.TemporalDate? birthdate, String? gender, String? name, String? phoneNumber, String? preferredUsername, String? picture, String? profile, required amplify_core.TemporalDateTime updatedAt, required amplify_core.TemporalDateTime createdAt}) {
    return User._internal(
      id: id == null ? amplify_core.UUID.getUUID() : id,
      username: username,
      email: email,
      profilePictureUrl: profilePictureUrl,
      address: address,
      birthdate: birthdate,
      gender: gender,
      name: name,
      phoneNumber: phoneNumber,
      preferredUsername: preferredUsername,
      picture: picture,
      profile: profile,
      updatedAt: updatedAt,
      createdAt: createdAt);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is User &&
      id == other.id &&
      _username == other._username &&
      _email == other._email &&
      _profilePictureUrl == other._profilePictureUrl &&
      _address == other._address &&
      _birthdate == other._birthdate &&
      _gender == other._gender &&
      _name == other._name &&
      _phoneNumber == other._phoneNumber &&
      _preferredUsername == other._preferredUsername &&
      _picture == other._picture &&
      _profile == other._profile &&
      _updatedAt == other._updatedAt &&
      _createdAt == other._createdAt;
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("User {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("username=" + "$_username" + ", ");
    buffer.write("email=" + "$_email" + ", ");
    buffer.write("profilePictureUrl=" + "$_profilePictureUrl" + ", ");
    buffer.write("address=" + "$_address" + ", ");
    buffer.write("birthdate=" + (_birthdate != null ? _birthdate!.format() : "null") + ", ");
    buffer.write("gender=" + "$_gender" + ", ");
    buffer.write("name=" + "$_name" + ", ");
    buffer.write("phoneNumber=" + "$_phoneNumber" + ", ");
    buffer.write("preferredUsername=" + "$_preferredUsername" + ", ");
    buffer.write("picture=" + "$_picture" + ", ");
    buffer.write("profile=" + "$_profile" + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null") + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null"));
    buffer.write("}");
    
    return buffer.toString();
  }
  
  User copyWith({String? username, String? email, String? profilePictureUrl, String? address, amplify_core.TemporalDate? birthdate, String? gender, String? name, String? phoneNumber, String? preferredUsername, String? picture, String? profile, amplify_core.TemporalDateTime? updatedAt, amplify_core.TemporalDateTime? createdAt}) {
    return User._internal(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      address: address ?? this.address,
      birthdate: birthdate ?? this.birthdate,
      gender: gender ?? this.gender,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      preferredUsername: preferredUsername ?? this.preferredUsername,
      picture: picture ?? this.picture,
      profile: profile ?? this.profile,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt);
  }
  
  User copyWithModelFieldValues({
    ModelFieldValue<String>? username,
    ModelFieldValue<String>? email,
    ModelFieldValue<String?>? profilePictureUrl,
    ModelFieldValue<String?>? address,
    ModelFieldValue<amplify_core.TemporalDate?>? birthdate,
    ModelFieldValue<String?>? gender,
    ModelFieldValue<String?>? name,
    ModelFieldValue<String?>? phoneNumber,
    ModelFieldValue<String?>? preferredUsername,
    ModelFieldValue<String?>? picture,
    ModelFieldValue<String?>? profile,
    ModelFieldValue<amplify_core.TemporalDateTime>? updatedAt,
    ModelFieldValue<amplify_core.TemporalDateTime>? createdAt
  }) {
    return User._internal(
      id: id,
      username: username == null ? this.username : username.value,
      email: email == null ? this.email : email.value,
      profilePictureUrl: profilePictureUrl == null ? this.profilePictureUrl : profilePictureUrl.value,
      address: address == null ? this.address : address.value,
      birthdate: birthdate == null ? this.birthdate : birthdate.value,
      gender: gender == null ? this.gender : gender.value,
      name: name == null ? this.name : name.value,
      phoneNumber: phoneNumber == null ? this.phoneNumber : phoneNumber.value,
      preferredUsername: preferredUsername == null ? this.preferredUsername : preferredUsername.value,
      picture: picture == null ? this.picture : picture.value,
      profile: profile == null ? this.profile : profile.value,
      updatedAt: updatedAt == null ? this.updatedAt : updatedAt.value,
      createdAt: createdAt == null ? this.createdAt : createdAt.value
    );
  }
  
  User.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _username = json['username'],
      _email = json['email'],
      _profilePictureUrl = json['profilePictureUrl'],
      _address = json['address'],
      _birthdate = json['birthdate'] != null ? amplify_core.TemporalDate.fromString(json['birthdate']) : null,
      _gender = json['gender'],
      _name = json['name'],
      _phoneNumber = json['phoneNumber'],
      _preferredUsername = json['preferredUsername'],
      _picture = json['picture'],
      _profile = json['profile'],
      _updatedAt = json['updatedAt'] != null ? amplify_core.TemporalDateTime.fromString(json['updatedAt']) : null,
      _createdAt = json['createdAt'] != null ? amplify_core.TemporalDateTime.fromString(json['createdAt']) : null;
  
  Map<String, dynamic> toJson() => {
    'id': id, 'username': _username, 'email': _email, 'profilePictureUrl': _profilePictureUrl, 'address': _address, 'birthdate': _birthdate?.format(), 'gender': _gender, 'name': _name, 'phoneNumber': _phoneNumber, 'preferredUsername': _preferredUsername, 'picture': _picture, 'profile': _profile, 'updatedAt': _updatedAt?.format(), 'createdAt': _createdAt?.format()
  };
  
  Map<String, Object?> toMap() => {
    'id': id,
    'username': _username,
    'email': _email,
    'profilePictureUrl': _profilePictureUrl,
    'address': _address,
    'birthdate': _birthdate,
    'gender': _gender,
    'name': _name,
    'phoneNumber': _phoneNumber,
    'preferredUsername': _preferredUsername,
    'picture': _picture,
    'profile': _profile,
    'updatedAt': _updatedAt,
    'createdAt': _createdAt
  };

  static final amplify_core.QueryModelIdentifier<UserModelIdentifier> MODEL_IDENTIFIER = amplify_core.QueryModelIdentifier<UserModelIdentifier>();
  static final ID = amplify_core.QueryField(fieldName: "id");
  static final USERNAME = amplify_core.QueryField(fieldName: "username");
  static final EMAIL = amplify_core.QueryField(fieldName: "email");
  static final PROFILEPICTUREURL = amplify_core.QueryField(fieldName: "profilePictureUrl");
  static final ADDRESS = amplify_core.QueryField(fieldName: "address");
  static final BIRTHDATE = amplify_core.QueryField(fieldName: "birthdate");
  static final GENDER = amplify_core.QueryField(fieldName: "gender");
  static final NAME = amplify_core.QueryField(fieldName: "name");
  static final PHONENUMBER = amplify_core.QueryField(fieldName: "phoneNumber");
  static final PREFERREDUSERNAME = amplify_core.QueryField(fieldName: "preferredUsername");
  static final PICTURE = amplify_core.QueryField(fieldName: "picture");
  static final PROFILE = amplify_core.QueryField(fieldName: "profile");
  static final UPDATEDAT = amplify_core.QueryField(fieldName: "updatedAt");
  static final CREATEDAT = amplify_core.QueryField(fieldName: "createdAt");
  static var schema = amplify_core.Model.defineSchema(define: (amplify_core.ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "User";
    modelSchemaDefinition.pluralName = "Users";
    
    modelSchemaDefinition.authRules = [
      amplify_core.AuthRule(
        authStrategy: amplify_core.AuthStrategy.PRIVATE,
        operations: const [
          amplify_core.ModelOperation.READ
        ])
    ];
    
    modelSchemaDefinition.indexes = [
      amplify_core.ModelIndex(fields: const ["id"], name: null)
    ];
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.id());
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.USERNAME,
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.EMAIL,
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.PROFILEPICTUREURL,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.ADDRESS,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.BIRTHDATE,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.date)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.GENDER,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.NAME,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.PHONENUMBER,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.PREFERREDUSERNAME,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.PICTURE,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.PROFILE,
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.UPDATEDAT,
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.dateTime)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.field(
      key: User.CREATEDAT,
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.dateTime)
    ));
  });
}

class _UserModelType extends amplify_core.ModelType<User> {
  const _UserModelType();
  
  @override
  User fromJson(Map<String, dynamic> jsonData) {
    return User.fromJson(jsonData);
  }
  
  @override
  String modelName() {
    return 'User';
  }
}

/**
 * This is an auto generated class representing the model identifier
 * of [User] in your schema.
 */
class UserModelIdentifier implements amplify_core.ModelIdentifier<User> {
  final String id;

  /** Create an instance of UserModelIdentifier using [id] the primary key. */
  const UserModelIdentifier({
    required this.id});
  
  @override
  Map<String, dynamic> serializeAsMap() => (<String, dynamic>{
    'id': id
  });
  
  @override
  List<Map<String, dynamic>> serializeAsList() => serializeAsMap()
    .entries
    .map((entry) => (<String, dynamic>{ entry.key: entry.value }))
    .toList();
  
  @override
  String serializeAsString() => serializeAsMap().values.join('#');
  
  @override
  String toString() => 'UserModelIdentifier(id: $id)';
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    
    return other is UserModelIdentifier &&
      id == other.id;
  }
  
  @override
  int get hashCode =>
    id.hashCode;
}