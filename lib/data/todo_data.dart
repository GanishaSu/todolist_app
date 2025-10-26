import 'package:hive/hive.dart';

class TodoDatabase {

  List todo = []; // List ini menyimpan data To-Do yang sedang aktif digunakan di aplikasi (di memori).


  final _todobox = Hive.box('todo'); // Mendapatkan akses ke 'box' Hive yang bernama 'todo'.

  // Method untuk membuat data awal (contoh tugas)
  void createInitialData(){
    todo = [
      // [Judul, Selesai, Tanggal, Seharian, Prioritas, ImagePath?]
      ["Ini contoh todo", false, DateTime.now(), true, 1, null],
      ["Apakah sudah", true, DateTime.now().add(const Duration(days: 1)), true, 0, null],
      ["Tugas Sangat Penting", false, DateTime.now().add(const Duration(hours: 2)), false, 2, null],
    ];
  }

  void loadData(){

    todo = _todobox.get("TODOLIST"); // Mengambil data dari _todobox menggunakan kunci "TODOLIST".
  }

  void updateDatabase(){
    _todobox.put("TODOLIST", todo); // Menyimpan list 'todo' saat ini ke _todobox dengan kunci "TODOLIST".
  }
}