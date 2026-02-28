import 'package:flutter/material.dart';
import 'package:flutter_first_project/constants.dart';
import 'package:flutter_first_project/modal/friend_modal.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:flutter_first_project/splash_screen.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final directory = await getApplicationCacheDirectory();
  await Hive.initFlutter(directory.path);
  Hive.registerAdapter(FriendModalAdapter());

  await Hive.openBox<FriendModal>(Constants().friendbox);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My People',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const SplashScreen(),
    );
  }
}
