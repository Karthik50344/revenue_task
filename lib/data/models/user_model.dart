import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  final bool hasAcceptedTerms;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    required this.createdAt,
    required this.lastLoginAt,
    required this.hasAcceptedTerms,
    this.isActive = true,
  });

  // From JSON (Firestore)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['userId'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      photoUrl: json['photoUrl'] as String?,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      lastLoginAt: (json['lastLoginAt'] as Timestamp).toDate(),
      hasAcceptedTerms: json['hasAcceptedTerms'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  // To JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'userId': id,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'hasAcceptedTerms': hasAcceptedTerms,
      'isActive': isActive,
    };
  }

  // Copy with method
  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? hasAcceptedTerms,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      hasAcceptedTerms: hasAcceptedTerms ?? this.hasAcceptedTerms,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    photoUrl,
    createdAt,
    lastLoginAt,
    hasAcceptedTerms,
    isActive,
  ];

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, name: $name, hasAcceptedTerms: $hasAcceptedTerms)';
  }
}