import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/domain/entities/pairing_code.dart';
 
class PairingCodeFirebaseModel extends PairingCode {
  const PairingCodeFirebaseModel({
    super.turbineId,
    super.codeHash,
    super.createdAt,
    super.expiresAt,
    super.status,
    super.validatedAt,
  });
 
  factory PairingCodeFirebaseModel.fromMap({required Map<String, dynamic> map}) {
    DateTime? parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }
 
    final expires = parseDate(map["expires_at"]);
    final validated = parseDate(map["validated_at"]);
    
    // Calcul dynamique du statut en miroir de la vue SQL pairing_codes_with_status
    PairingStatus calculatedStatus = PairingStatus.invalid;
    if (validated == null && expires != null && expires.isAfter(DateTime.now())) {
      calculatedStatus = PairingStatus.valid;
    } else if (map["status"] == "valid" || map["status"] == "VALID") {
      calculatedStatus = PairingStatus.valid;
    }
 
    return PairingCodeFirebaseModel(
      turbineId: (map["turbine_id"] as num?)?.toInt() ?? 0,
      codeHash: map["code_hash"] ?? "",
      createdAt: parseDate(map["created_at"]),
      expiresAt: expires,
      validatedAt: validated,
      status: calculatedStatus,
    );
  }
}
