import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String? email;
  final String? phone;
  final String firstName;
  final String lastName;
  final String role;
  final int? classLevel;
  final String? school;

  const User({
    required this.id,
    this.email,
    this.phone,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.classLevel,
    this.school,
  });

  String get fullName => '$firstName $lastName';

  @override
  List<Object?> get props => [id, email, phone, firstName, lastName, role, classLevel, school];
}
