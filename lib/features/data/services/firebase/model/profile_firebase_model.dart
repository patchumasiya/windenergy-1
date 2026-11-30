import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/domain/entities/profile.dart';
 
class ProfileFirebaseModel extends Profile {
  const ProfileFirebaseModel({
    super.id,
    super.email,
    super.fullName,
    super.createdAt,
  });
 
  factory ProfileFirebaseModel.fromMap({required Map<String, dynamic> map, String id = ""}) {
    DateTime? parsedCreatedAt;
    
    // Gestion du type Timestamp spécifique à Firestore
    if (map["created_at"] is Timestamp) {
      parsedCreatedAt = (map["created_at"] as Timestamp).toDate();
    } else if (map["created_at"] is String) {
      parsedCreatedAt = DateTime.tryParse(map["created_at"]);
    }
 
    return ProfileFirebaseModel(
      id: id.isNotEmpty ? id : (map["id"] ?? ""),
      email: map["email"] ?? "",
      fullName: map["full_name"] ?? "",
      createdAt: parsedCreatedAt,
    );
  }
 
  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "email": email,
      "full_name": fullName,
      "created_at": createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}