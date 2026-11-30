import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:windenergy/features/data/services/db_service.dart';
import 'package:windenergy/features/data/services/firebase/model/pairing_code_firebase_model.dart';
import 'package:windenergy/features/data/services/firebase/model/profile_firebase_model.dart';
import 'package:windenergy/features/data/services/firebase/model/turbine_firebase_model.dart';
import 'package:windenergy/features/domain/entities/pairing_code.dart';
import 'package:windenergy/features/domain/entities/position.dart';
import 'package:windenergy/features/domain/entities/profile.dart';
import 'package:windenergy/features/domain/entities/turbine.dart';
import 'package:windenergy/utils/exceptions.dart';
import 'package:windenergy/utils/result.dart';
 
class FirebaseService extends DbService {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
 
  FirebaseService({
    required this.auth,
    required this.firestore,
  });
 
 
  @override
  FutureResult<String> signIn({String email = "", String password = ""}) async {
    try {
      // Comparatif Supabase : supabaseClient.auth.signInWithPassword(...)
      final userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Success<String>(value: userCredential.user!.uid);
    } on FirebaseAuthException catch (e) {
      String reason = "";
      switch (e.code) {
        case "user-not-found":
        case "wrong-password":
        case "invalid-credential":
          reason = "invalid credentials";
          break;
        case "user-disabled":
          reason = "user disabled";
          break;
      }
      throw ServerException(reason: reason);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<String> signUp({
    String fullName = "",
    String email = "",
    String password = "",
  }) async {
    try {
     
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final userId = userCredential.user!.uid;
 
      await firestore.collection("profiles").doc(userId).set({
        "id": userId,
        "email": email,
        "full_name": fullName,
        "created_at": FieldValue.serverTimestamp(),
      });
 
      return Success<String>(value: userId);
    } on FirebaseAuthException catch (e) {
      String reason = "";
      switch (e.code) {
        case "email-already-in-use":
          reason = "email address already exists in the system";
          break;
      }
      throw ServerException(reason: reason);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<dynamic> signOut() async {
    try {
      await auth.signOut();
      return Success();
    } catch (e) {
      throw ServerException(reason: "");
    }
  }
 
  @override
  FutureResult<Profile> readProfile({String userId = ""}) async {
    try {
      // Comparatif Supabase : supabaseClient.from("profiles").select().eq("id", userId).single()
      final docSnapshot = await firestore.collection("profiles").doc(userId).get();
      if (!docSnapshot.exists || docSnapshot.data() == null) {
        throw ServerException(reason: "profile not found");
      }
      final profile = ProfileFirebaseModel.fromMap(
        map: docSnapshot.data()!,
        id: docSnapshot.id,
      );
      return Success(value: profile);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<int> readCount({String userId = ""}) async {
    try {
      // Comparatif Supabase : supabaseClient.from("turbines").select().eq("profile_id", userId).count()
      // Firestore utilise la méthode performante .count() pour ne pas charger les documents
      final aggregateQuery = await firestore
          .collection("turbines")
          .where("profile_id", isEqualTo: userId)
          .count()
          .get();
      return Success<int>(value: aggregateQuery.count ?? 0);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<double> readTotalPowerW({String userId = ""}) async {
    try {
      final snapshot = await firestore
          .collection("turbines")
          .where("profile_id", isEqualTo: userId)
          .get();
 
      double total = 0.0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        total += (data["current_power_w"] as num?)?.toDouble() ?? 0.0;
      }
      return Success(value: total);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<List<Turbine>> readTurbines({String userId = ""}) async {
    try {
      final querySnapshot = await firestore
          .collection("turbines")
          .where("profile_id", isEqualTo: userId)
          .get();
 
      final list = <Turbine>[];
      for (final doc in querySnapshot.docs) {
        list.add(TurbineFirebaseModel.fromMap(map: doc.data(), id: doc.id));
      }
      return Success(value: list);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<int> createTurbine({
    String userId = "",
    String serialNumber = "",
    String customName = "",
    Position position = const Position(),
  }) async {
    try {
      // Comparatif Supabase : insert into turbines ... select id
      final docRef = await firestore.collection("turbines").add({
        "serial_number": serialNumber,
        "profile_id": userId,
        "custom_name": customName,
        "latitude": position.latitude,
        "longitude": position.longitude,
        "activated": false,
        "created_at": FieldValue.serverTimestamp(),
        "last_seen_at": FieldValue.serverTimestamp(),
      });

      final newTurbineId = docRef.id.hashCode.abs();
      return Success<int>(value: newTurbineId);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<PairingCode> readPairingCode({int turbineId = 0}) async {
    try {
      // Comparatif Supabase : from("pairing_codes_with_status").select().eq("turbineId", turbineId)
      final querySnapshot = await firestore
          .collection("pairing_codes")
          .where("turbine_id", isEqualTo: turbineId)
          .limit(1)
          .get();
 
      if (querySnapshot.docs.isEmpty) {
        throw ServerException(reason: "no pairing code found");
      }
 
      final pairingCode = PairingCodeFirebaseModel.fromMap(
        map: querySnapshot.docs.first.data(),
      );
      return Success(value: pairingCode);
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<dynamic> readTurbineActivation() async {
    try {
      return Success();
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<dynamic> updateTurbine({
    int turbineId = 0,
    String customName = "",
    Position position = const Position(),
  }) async {
    try {
      final query = await firestore
          .collection("turbines")
          .where("id", isEqualTo: turbineId)
          .get();
 
      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.update({
          "custom_name": customName,
          "latitude": position.latitude,
          "longitude": position.longitude,
        });
      }
      return Success();
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
 
  @override
  FutureResult<dynamic> deleteTurbine({int turbineId = 0}) async {
    try {
      final query = await firestore
          .collection("turbines")
          .where("id", isEqualTo: turbineId)
          .get();
 
      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.delete();
      }
      return Success();
    } catch (e) {
      throw ServerException(reason: "an error occurred on the server");
    }
  }
}

