import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:windenergy/features/data/services/firebase/model/position_service.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
 
class TurbineFirebaseModel extends Turbine {
  const TurbineFirebaseModel({
    super.id,
    super.customName,
    super.position,
    super.serialNumber,
    super.createdAt,
    super.status,
  });
 
  factory TurbineFirebaseModel.fromMap({required Map<String, dynamic> map, dynamic id}) {
    DateTime? parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }
 
    // Gestion de l'id : dans Firestore l'id peut être un int ou l'ID document String
    int parsedId = 0;
    if (id is int) {
      parsedId = id;
    } else if (id is String) {
      parsedId = int.tryParse(id) ?? (map["id"] as num?)?.toInt() ?? 0;
    } else if (map["id"] != null) {
      parsedId = (map["id"] as num).toInt();
    }
 
    // Calcul du statut actif/inactif basé sur last_seen_at (analogue à la vue SQL turbines_with_status)
    TurbineStatus computedStatus = TurbineStatus.inactive;
    final lastSeen = parseDate(map["last_seen_at"]);
    if (lastSeen != null) {
      final differenceInSeconds = DateTime.now().difference(lastSeen).inSeconds;
      if (differenceInSeconds < 30) {
        computedStatus = TurbineStatus.active;
      }
    } else if (map["status"] == "active" || map["status"] == "ACTIVE") {
      computedStatus = TurbineStatus.active;
    }
 
    return TurbineFirebaseModel(
      id: parsedId,
      customName: map["custom_name"] ?? "",
      serialNumber: map["serial_number"] ?? "",
      position: PositionFirebaseModel.fromMap(map: map),
      createdAt: parseDate(map["created_at"]),
      status: computedStatus,
    );
  }
}