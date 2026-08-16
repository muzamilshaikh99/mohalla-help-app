class NeighborhoodModel {
  final int id;
  final String name;
  final String inviteCode;
  final String? city;

  NeighborhoodModel({
    required this.id,
    required this.name,
    required this.inviteCode,
    this.city,
  });

  factory NeighborhoodModel.fromJson(Map<String, dynamic> json) {
    return NeighborhoodModel(
      id: json['id'] as int,
      name: json['name'] as String,
      inviteCode: json['inviteCode'] as String,
      city: json['city'] as String?,
    );
  }
}
