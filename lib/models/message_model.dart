import 'user_model.dart';

class MessageModel {
  final int id;
  final int postId;
  final String text;
  final DateTime createdAt;
  final UserModel sender;

  MessageModel({
    required this.id,
    required this.postId,
    required this.text,
    required this.createdAt,
    required this.sender,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as int,
      postId: json['postId'] as int,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      sender: UserModel.fromJson(json['sender'] as Map<String, dynamic>),
    );
  }
}
