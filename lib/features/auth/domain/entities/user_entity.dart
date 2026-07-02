import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String? id;
  final String email;
  final String fullName;
  final String? accessToken;
  final String? refreshToken;

  const UserEntity({
    this.id,
    required this.email,
    required this.fullName,
    this.accessToken,
    this.refreshToken,
  });

  @override
  List<Object?> get props => [id, email, fullName, accessToken, refreshToken];
}
