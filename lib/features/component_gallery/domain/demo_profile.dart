import 'package:equatable/equatable.dart';

import '../../../core/media/app_media_file.dart';

final class DemoProfile extends Equatable {
  const DemoProfile({
    required this.name,
    required this.email,
    required this.about,
    required this.country,
    required this.interests,
    required this.avatar,
  });

  final String name;
  final String email;
  final String about;
  final String? country;
  final List<String> interests;
  final List<AppMediaFile> avatar;

  @override
  List<Object?> get props => [
    name,
    email,
    about,
    country,
    [...interests]..sort(),
    avatar.map((file) => file.path).toList(),
  ];
}
