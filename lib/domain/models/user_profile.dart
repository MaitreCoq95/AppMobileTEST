import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final UserRole role;

  UserProfile({
    required this.id,
    required this.name,
    this.role = UserRole.user,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    UserRole? role,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }
}

@HiveType(typeId: 1)
enum UserRole {
  @HiveField(0)
  user,

  @HiveField(1)
  buddy,
}
