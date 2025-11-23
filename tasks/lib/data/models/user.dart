import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int? id;
  final String email;

  const User({this.id, required this.email});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'] as int?, email: json['email'] as String? ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'email': email};
  }

  @override
  List<Object?> get props => [id, email];
}
