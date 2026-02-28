import 'dart:typed_data';
import 'package:hive_ce/hive.dart';

part 'friend_modal.g.dart';

@HiveType(typeId: 0)
class FriendModal {
  @HiveField(0)
  Uint8List? image;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? father;

  @HiveField(3)
  String? mobile;

  @HiveField(4)
  String? address;

  @HiveField(5)
  String? discription;

  FriendModal(
    this.image,
    this.name,
    this.father,
    this.mobile,
    this.address,
    this.discription,
  );
}
