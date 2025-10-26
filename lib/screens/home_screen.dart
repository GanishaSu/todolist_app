import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:todolist_app/data/todo_data.dart';
import 'package:todolist_app/widgets/dialog_box.dart';
import 'package:todolist_app/widgets/todo_widget.dart';
import 'package:todolist_app/widgets/detail_todo.dart';

enum FilterStatus { semua, selesai, belumSelesai }

class HomeScreen extends StatefulWidget {
  const HomeScreen ({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _todobox = Hive.box('todo');

  TodoDatabase db = TodoDatabase();

  final _controller = TextEditingController();

  final _searchController = TextEditingController();
  List _foundTodo = [];

  bool _isSearching = false;

  FilterStatus _currentFilterStatus = FilterStatus.semua;

  // State untuk melacak mode tampilan
  bool _isListView = true;

  @override
  void initState() {
    if(_todobox.get("TODOLIST") == null){
      db.createInitialData();
    } else  {
      db.loadData();
    }


    // Urutkan berdasarkan tanggal saat pertama kali load
    db.todo.sort((a, b) => a[2].compareTo(b[2])); // a[2] adalah tanggal

    _foundTodo = db.todo;

    // Tambahkan listener untuk search controller
    _searchController.addListener(_filterTasks);
    super.initState();
  }

  // Fungsi search
  @override
  void dispose() {
    // Pastikan untuk dispose semua controller
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  //Bagian Logika

  // Fungsi untuk memfilter tugas berdasarkan input
  void _filterTasks() {
    List statusFilteredList = [];

    // 1. Filter berdasarkan STATUS
    switch (_currentFilterStatus) {
      case FilterStatus.selesai:
        statusFilteredList = db.todo.where((item) => item[1] == true).toList();
        break;
      case FilterStatus.belumSelesai:
        statusFilteredList = db.todo.where((item) => item[1] == false).toList();
        break;
      case FilterStatus.semua:
      default:
        statusFilteredList = db.todo;
        break;
    }

    // 2. Filter berdasarkan PENCARIAN (dari hasil filter status)
    List results = [];
    if (_searchController.text.isEmpty) {
      // Jika search bar kosong, tampilkan hasil filter status
      results = statusFilteredList;
    } else {
      results = statusFilteredList
          .where((item) =>
          item[0] // Ambil judul tugas (item[0])
              .toString()
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    }
    // Update UI
    setState(() {
      _foundTodo = results;
    });
  }


  void _sortTasks() {
    // Fungsi untuk mengurutkan daftar utama dan daftar yang difilter
    db.todo.sort((a, b) => a[2].compareTo(b[2])); // a[2] adalah tanggal
    _filterTasks(); // Panggil filter untuk memperbarui UI (ini sudah benar)
  }

  void checkBoxChanged (bool? value, List item){ // 'item' adalah list data (misal: ["Makan", false])
    setState(() {
      item[1] = !item[1]; // item[1] adalah isCompleted
    });
    db.updateDatabase();
    _filterTasks(); // Panggil filter untuk memperbarui UI (ini sudah benar)
  }

  void saveTask(String taskName, DateTime taskDate, bool isAllDay, int priority, String? imagePath){
    setState(() {
      db.todo.add([taskName, false, taskDate, isAllDay, priority, imagePath]); // Simpan data baru
      _controller.clear();
    });
    Navigator.of(context).pop();
    _sortTasks(); // Urutkan dan update UI
    db.updateDatabase();
    //_filterTasks(); // Panggil filter untuk update UI setelah menambah

    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tugas baru berhasil disimpan."),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }


  void createNewTask(){
    _controller.clear(); // Pastikan controller bersih saat buat baru
    showDialog(
        context: context,
        builder: (context) {
          return DialogBox(
              controller: _controller,
              initialDate: null,
              initialIsAllDay: true,
              initialPriority: 0, // Prioritas default 'Normal'
              initialImagePath: null,
              onSave: saveTask,
              onCancel: () {
                _controller.clear(); // Bersihkan juga saat batal
                Navigator.of(context).pop();
              }
          );
        });
  }

  void saveEditedTask(List item, String newTaskName, DateTime newTaskDate, bool newIsAllDay, int newPriority, String? newImagePath) { // 'item' adalah list data (misal: ["Makan", false])
    setState(() {
      item[0] = newTaskName; // Update judul
      item[2] = newTaskDate; // Update tanggal
      item[3] = newIsAllDay; // Update prioritas
      item[4] = newPriority; // Update seharian
      item[5] = newImagePath; // Update image
    });
    _controller.clear();
    Navigator.of(context).pop();
    _sortTasks(); // Urutkan dan update UI
    db.updateDatabase();
    //filterTasks(); // Panggil filter untuk update UI setelah mengedit

    // Tampilkan Snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Tugas berhasil diperbarui."),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 2),
      ),
    );

  }

  void editTask(List item) { // 'item' adalah list data (misal: ["Makan", false])
    _controller.text = item[0]; // Isi judul lama
    DateTime initialDate = item[2]; // Isi tanggal lama
    bool initialIsAllDay = item[3]; // Isi status seharian
    int initialPriority = item[4]; // Isi prioritas lama
    String? initialImagePath = item[5]; //Isi gambar lama


    showDialog(
        context: context,
        builder: (context) {
          return DialogBox(
            controller: _controller,
            initialDate: initialDate, // Mode edit
            initialIsAllDay: initialIsAllDay,
            initialPriority: initialPriority, // Mode edit
            initialImagePath: initialImagePath,
            onSave: (newTaskName, newTaskDate, isAllDay, priority, imagePath) {
              saveEditedTask(item, newTaskName, newTaskDate, isAllDay, priority, imagePath);
            }, // Panggil saveEditedTask
            onCancel: () {
              _controller.clear(); // Bersihkan controller saat batal
              Navigator.of(context).pop();
            },
          );
        });
  }

  void deleteTask(List item){
    // Tampilkan dialog konfirmasi
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.orange.shade100,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Konfirmasi Hapus"),
            content: Text("Apakah Anda yakin ingin menghapus tugas '${item[0]}'?"),
            actions: [
              // Tombol Batal
              myButton(
                text: "Batal",
                onPressed: () => Navigator.of(context).pop(), // Tutup dialog konfirmasi
              ),
              // Tombol Hapus
              myButton(
                text: "Hapus",
                onPressed: () {
                  Navigator.of(context).pop(); // Tutup dialog konfirmasi

                  // Lakukan penghapusan
                  if (mounted) {
                    setState(() {
                      db.todo.remove(item); // Hapus 'item' dari list utama (db.todo)
                    });
                  }
                  _filterTasks(); // Update list yang tampil
                  db.updateDatabase(); // Simpan ke Hive

                  // Tampilkan notifikasi
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar( content: Text("Tugas berhasil dihapus."), backgroundColor: Colors.red, duration: Duration(seconds: 2), ),
                  );
                },
              ),
            ],
          );
        }

  }

  // Fungsi detail
  void showTaskDetails(List item) {
    showDialog(
      context: context,
      builder: (context) {
        return DetailTodo(
          item: item,
          onEdit: () {
            Navigator.of(context).pop(); // Tutup dialog detail
            editTask(item); // Buka dialog edit
          },
          onDelete: () {
            Navigator.of(context).pop(); // Tutup dialog detail
            deleteTask(item); // Hapus tugas
          },
        );
      },
    );
  }

  AppBar _buildAppBar() {
    if (_isSearching) {
      // Tampilan AppBar saat sedang mencari
      return AppBar(
        elevation: 1,
        backgroundColor: Colors.orange.shade300,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () {
            setState(() {
              _isSearching = false;
            });
            _searchController.clear(); // Ini akan memicu listener & _filterTasks
          },
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Cari Tugas...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.black54),
          ),
          style: const TextStyle(color: Colors.black87, fontSize: 18),
        ),
      );
    } else {
      // Tampilan AppBar normal
      return AppBar(
        title: const Text("To Do List"),
        elevation: 1,
        backgroundColor: Colors.orange.shade300,
        actions: [
          //Tombol Filter
          PopupMenuButton<FilterStatus>(
            color: Colors.orange.shade100,
            icon: const Icon(Icons.filter_list),
            initialValue: _currentFilterStatus,
            onSelected: (FilterStatus status) {
              setState(() {
                _currentFilterStatus = status;
                _filterTasks(); // Panggil filter setelah status berubah
              });
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<FilterStatus>>[
              const PopupMenuItem<FilterStatus>(
                value: FilterStatus.semua,
                child: Text('Semua Tugas'),
              ),
              const PopupMenuItem<FilterStatus>(
                value: FilterStatus.selesai,
                child: Text('Selesai'),
              ),
              const PopupMenuItem<FilterStatus>(
                value: FilterStatus.belumSelesai,
                child: Text('Belum Selesai'),
              ),
            ],
          ),

          IconButton(
            icon: Icon(_isListView ? Icons.grid_view : Icons.view_list),
            onPressed: () {
              setState(() {
                _isListView = !_isListView;
              });
            },
          ),

          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = true;
              });
            },
          ),

          const SizedBox(width: 10,),
        ],
      );
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor : Colors.orange.shade50,
      appBar : _buildAppBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewTask,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
        backgroundColor: Colors.orange.shade300,
      ),
      body: _foundTodo.isEmpty
      // Jika tidak ada tugas, tampilkan pesan
          ? const Center(
        child: Text(
          "Tidak ada tugas ditemukan.",
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      )
      // Jika ada tugas, tampilkan list atau grid
          : _isListView
          ? ListView.builder( // Kode ListView.builder Anda yang lama
          itemCount: _foundTodo.length,
          itemBuilder: (context, index) {
            final currentItem = _foundTodo[index];

            if (currentItem == null || currentItem.length < 5) {
              return Container();
            }

            return TodoWidget(
              taskName: currentItem[0],
              taskCompleted: currentItem[1],
              taskDate: currentItem[2],
              isAllDay: currentItem[3],
              priority: currentItem[4],
              imagePath: currentItem[5],
              onTap: () => showTaskDetails(currentItem),
              onChanged: (value) => checkBoxChanged(value, currentItem),
              onEdit: (context) => editTask(currentItem),
              onDelete: (context) => deleteTask(currentItem),
              isGridView: false, // <-- Beri tahu widget ini BUKAN grid
            );
          }
      )
          : GridView.builder( // Kode GridView baru
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 kolom
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.90, // Sesuaikan rasio ini
        ),
        itemCount: _foundTodo.length,
        itemBuilder: (context, index) {
          final currentItem = _foundTodo[index];

          if (currentItem == null || currentItem.length < 5) {
            return Container();
          }

          return TodoWidget(
            taskName: currentItem[0],
            taskCompleted: currentItem[1],
            taskDate: currentItem[2],
            isAllDay: currentItem[3],
            priority: currentItem[4],
            imagePath: currentItem[5],
            onTap: () => showTaskDetails(currentItem),
            onChanged: (value) => checkBoxChanged(value, currentItem),
            onEdit: (context) => editTask(currentItem), // (tidak dipakai di grid)
            onDelete: (context) => deleteTask(currentItem), // (tidak dipakai di grid)
            isGridView: true, // <-- Beri tahu widget ini ADALAH grid
          );
        },
      ),
    );
  }
}

