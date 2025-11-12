import 'package:hive/hive.dart';

part 'user.g.dart';

/// User model with role-based access
@HiveType(typeId: 3)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String username;

  @HiveField(2)
  String password;

  @HiveField(3)
  String role; // 'superadmin' or 'kasir'

  @HiveField(4)
  String name;

  User({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
    required this.name,
  });

  bool get isSuperAdmin => role == 'superadmin';
  bool get isKasir => role == 'kasir';
}
