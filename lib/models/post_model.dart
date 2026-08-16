import 'user_model.dart';

class PostModel {
  final int id;
  final int neighborhoodId;
  final String neighborhoodName;
  final String category;
  final String title;
  final String description;
  final String status;
  final DateTime createdAt;
  final UserModel author;

  PostModel({
    required this.id,
    required this.neighborhoodId,
    required this.neighborhoodName,
    required this.category,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.author,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as int,
      neighborhoodId: json['neighborhoodId'] as int,
      neighborhoodName: json['neighborhoodName'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      author: UserModel.fromJson(json['author'] as Map<String, dynamic>),
    );
  }

  String get categoryLabel {
    switch (category) {
      case 'PLUMBER':
        return '🔧 Plumber';
      case 'ELECTRICIAN':
        return '⚡ Electrician';
      case 'TOOL_BORROW':
        return '🪛 Tool borrow';
      case 'CAR_HELP':
        return '🚗 Car help';
      case 'MOVING_HELP':
        return '📦 Moving help';
      case 'LOST_FOUND':
        return '🔍 Lost & found';
      case 'FREE_GIVEAWAY':
        return '🛒 Free / giveaway';
      default:
        return '🤝 Other';
    }
  }
}
