import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import '/screens/home_screen.dart';
import 'package:todolist_app/screens/main_navigation.dart';

void main() async{
  // Memastikan flutter binding siap
  WidgetsFlutterBinding.ensureInitialized();
  // Menginisialisasi format tanggal Indonesia
  await initializeDateFormatting();

  await Hive.initFlutter();
  //menginisialisasi Hive dengan Hive.initFlutter() dan membuka "box" dengan nama 'todos'.
  //Anggap saja "box" ini seperti tabel di database SQL, tempat kita akan menyimpan semua data to-do list kita.
  await Hive.openBox('todo');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ToDoList',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        //colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const MainNavigation(),
      debugShowCheckedModeBanner: false,
    );
  }
}
