import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  String businessName;

  @HiveField(1)
  String email;

  @HiveField(2)
  String phone;

  @HiveField(3)
  String address;

  @HiveField(4)
  String? logoPath;

  @HiveField(5)
  String? defaultCurrency;

  UserProfile({
    required this.businessName,
    required this.email,
    required this.phone,
    required this.address,
    this.logoPath,
    this.defaultCurrency,
  });
}
