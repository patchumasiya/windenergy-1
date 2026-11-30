import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; 
void main() async {
  // Obligatoire en Flutter avant d'exécuter du code asynchrone dans le main()
  WidgetsFlutterBinding.ensureInitialized();
 
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
 
  runApp(const MaterialApp(
    title: "WindEnergy",
    home: Scaffold(
      body: Center(
        child: Text("WindEnergy connecté à Firebase avec succès !"),
      ),
    ),
  ));
}