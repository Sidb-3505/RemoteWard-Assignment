import 'package:equatable/equatable.dart';

/// The authenticated device owner.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;

  Map<String, Object?> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'photo_url': photoUrl,
      };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        uid: map['uid'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        photoUrl: map['photo_url'] as String?,
      );

  @override
  List<Object?> get props => [uid, name, email, photoUrl];
}
