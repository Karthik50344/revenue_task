import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class TaskModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final int points;
  final String adType; // banner / interstitial / rewarded
  final bool isActive;
  final DateTime createdAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    required this.adType,
    required this.isActive,
    required this.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json, String docId) {
    return TaskModel(
      id: docId,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      points: json['points'] as int? ?? 10,
      adType: json['adType'] as String? ?? 'rewarded',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'points': points,
    'adType': adType,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  bool get isBanner => adType == 'banner';
  bool get isInterstitial => adType == 'interstitial';
  bool get isRewarded => adType == 'rewarded';

  @override
  List<Object?> get props =>
      [id, title, description, points, adType, isActive, createdAt];
}