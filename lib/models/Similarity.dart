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


/** This is an auto generated class representing the Similarity type in your schema. */
class Similarity {
  final String id;
  final double? _similarity;
  final String? _caption;
  final String? _location;
  final String? _owner;
  final String? _action;

  double get similarity {
    try {
      return _similarity!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String get caption {
    try {
      return _caption!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String get location {
    try {
      return _location!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String get owner {
    try {
      return _owner!;
    } catch(e) {
      throw amplify_core.AmplifyCodeGenModelException(
          amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            amplify_core.AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String? get action {
    return _action;
  }
  
  const Similarity._internal({required this.id, required similarity, required caption, required location, required owner, action}): _similarity = similarity, _caption = caption, _location = location, _owner = owner, _action = action;
  
  factory Similarity({String? id, required double similarity, required String caption, required String location, required String owner, String? action}) {
    return Similarity._internal(
      id: id == null ? amplify_core.UUID.getUUID() : id,
      similarity: similarity,
      caption: caption,
      location: location,
      owner: owner,
      action: action);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Similarity &&
      id == other.id &&
      _similarity == other._similarity &&
      _caption == other._caption &&
      _location == other._location &&
      _owner == other._owner &&
      _action == other._action;
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("Similarity {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("similarity=" + (_similarity != null ? _similarity!.toString() : "null") + ", ");
    buffer.write("caption=" + "$_caption" + ", ");
    buffer.write("location=" + "$_location" + ", ");
    buffer.write("owner=" + "$_owner" + ", ");
    buffer.write("action=" + "$_action");
    buffer.write("}");
    
    return buffer.toString();
  }
  
  Similarity copyWith({String? id, double? similarity, String? caption, String? location, String? owner, String? action}) {
    return Similarity._internal(
      id: id ?? this.id,
      similarity: similarity ?? this.similarity,
      caption: caption ?? this.caption,
      location: location ?? this.location,
      owner: owner ?? this.owner,
      action: action ?? this.action);
  }
  
  Similarity copyWithModelFieldValues({
    ModelFieldValue<String>? id,
    ModelFieldValue<double>? similarity,
    ModelFieldValue<String>? caption,
    ModelFieldValue<String>? location,
    ModelFieldValue<String>? owner,
    ModelFieldValue<String?>? action
  }) {
    return Similarity._internal(
      id: id == null ? this.id : id.value,
      similarity: similarity == null ? this.similarity : similarity.value,
      caption: caption == null ? this.caption : caption.value,
      location: location == null ? this.location : location.value,
      owner: owner == null ? this.owner : owner.value,
      action: action == null ? this.action : action.value
    );
  }
  
  Similarity.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _similarity = (json['similarity'] as num?)?.toDouble(),
      _caption = json['caption'],
      _location = json['location'],
      _owner = json['owner'],
      _action = json['action'];
  
  Map<String, dynamic> toJson() => {
    'id': id, 'similarity': _similarity, 'caption': _caption, 'location': _location, 'owner': _owner, 'action': _action
  };
  
  Map<String, Object?> toMap() => {
    'id': id,
    'similarity': _similarity,
    'caption': _caption,
    'location': _location,
    'owner': _owner,
    'action': _action
  };

  static var schema = amplify_core.Model.defineSchema(define: (amplify_core.ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "Similarity";
    modelSchemaDefinition.pluralName = "Similarities";
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.customTypeField(
      fieldName: 'id',
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.customTypeField(
      fieldName: 'similarity',
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.double)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.customTypeField(
      fieldName: 'caption',
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.customTypeField(
      fieldName: 'location',
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.customTypeField(
      fieldName: 'owner',
      isRequired: true,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(amplify_core.ModelFieldDefinition.customTypeField(
      fieldName: 'action',
      isRequired: false,
      ofType: amplify_core.ModelFieldType(amplify_core.ModelFieldTypeEnum.string)
    ));
  });
}