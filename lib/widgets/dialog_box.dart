import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:todolist_app/widgets/button_widget.dart';

class DialogBox extends StatefulWidget {
  final TextEditingController controller;
  final DateTime? initialDate; // Tanggal awal (untuk edit)
  final bool initialIsAllDay; // Untuk mode edit
  final int initialPriority; // Untuk mode edit
  final String? initialImagePath;
  final Function(String, DateTime, bool, int, String?) onSave; // Mengirim tanggal saat save
  final VoidCallback onCancel;

  const DialogBox({
    super.key,
    required this.controller,
    this.initialDate,
    required this.initialIsAllDay,
    required this.initialPriority,
    this.initialImagePath,
    required this.onSave,
    required this.onCancel,

  });

  @override
  State<DialogBox> createState() => _DialogBoxState();
}

class _DialogBoxState extends State<DialogBox> {
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late bool _isAllDay;
  late int _selectedPriority; // State untuk menyimpan prioritas
  XFile? _selectedImage; // <-- State untuk gambar yg dipilih
  String? _currentImagePath; // <-- Untuk menyimpan path awal saat edit

  final ImagePicker _picker = ImagePicker(); // <-- Instance image picker

  // Data untuk Dropdown
  final List<Map<String, dynamic>> _priorityItems = [
    {'label': 'Normal', 'value': 0, 'icon': Icons.flag_outlined, 'color': Colors.grey},
    {'label': 'Penting', 'value': 1, 'icon': Icons.flag, 'color': Colors.blue},
    {'label': 'Sangat Penting', 'value': 2, 'icon': Icons.flag, 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _selectedTime = TimeOfDay.fromDateTime(widget.initialDate ?? DateTime.now());
    _isAllDay = widget.initialIsAllDay;
    _selectedPriority = widget.initialPriority;
    _currentImagePath = widget.initialImagePath;
    // Penting: Jangan set _selectedImage di initState dari initialImagePath
    // _selectedImage HANYA untuk gambar yg BARU dipilih
  }

  // Fungsi untuk memilih gambar (Galeri/Kamera)
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImage = image;
          _currentImagePath = null; // Hapus path lama jika gambar baru dipilih
        });
      }
    } catch (e) {
      // Tangani error (misal: izin ditolak)
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  // Fungsi untuk menampilkan date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.orange.shade300, // Header background
              onPrimary: Colors.black87, // Header text
              onSurface: Colors.black87, // Body text
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.orange.shade800, // Button text
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Fungsi untuk menampilkan time picker
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
        context: context,
        initialTime: _selectedTime,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Colors.orange.shade300,
                onPrimary: Colors.black87,
                onSurface: Colors.black87,
              ),
            ),
            child: child!,
          );
        }
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('EEE, d MMM yyyy', 'id_ID').format(_selectedDate);
    String formattedTime = _selectedTime.format(context);

    // Tentukan path gambar yang akan ditampilkan (prioritaskan yg baru)
    final String? imagePathToShow = _selectedImage?.path ?? _currentImagePath;

    return AlertDialog(
      backgroundColor: Colors.orange.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      // Gunakan AlertDialog.insetPadding untuk kontrol padding luar
      insetPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      // Hapus SingleChildScrollView dari content, biarkan AlertDialog yg handle scroll jika perlu
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- Preview Gambar dengan ClipRRect di luar ---
          ClipRRect(
            borderRadius: BorderRadius.circular(12.0),
            child: Container(
              height: 100, // Beri tinggi tetap
              width: double.infinity,
              color: Colors.grey[200], // Warna background placeholder
              child: imagePathToShow != null && imagePathToShow.isNotEmpty
                  ? Image.file(
                File(imagePathToShow),
                fit: BoxFit.cover,
                // Error builder penting jika file path invalid
                errorBuilder: (context, error, stackTrace) =>
                const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
              )
                  : Center(child: Text("Tidak ada gambar", style: TextStyle(color: Colors.grey[600]))),
            ),
          ),
          // --- Akhir Preview Gambar ---

          const SizedBox(height: 8),

          // Tombol Pilih Gambar (Popup Menu)
          PopupMenuButton<ImageSource>(
            onSelected: (ImageSource source) {
              _pickImage(source);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<ImageSource>>[
              const PopupMenuItem<ImageSource>(
                value: ImageSource.gallery,
                child: ListTile(
                  leading: Icon(Icons.photo_library),
                  title: Text('Pilih dari Galeri'),
                ),
              ),
              const PopupMenuItem<ImageSource>(
                value: ImageSource.camera,
                child: ListTile(
                  leading: Icon(Icons.camera_alt),
                  title: Text('Ambil dari Kamera'),
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image, color: Colors.orange.shade800),
                  const SizedBox(width: 8),
                  Text(
                      imagePathToShow != null && imagePathToShow.isNotEmpty
                          ? "Ganti Gambar"
                          : "Pilih Gambar",
                      style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // TextField Judul
          TextField(
            controller: widget.controller,
            decoration: InputDecoration(
              border:  OutlineInputBorder(
                borderSide: BorderSide(color: Colors.orange.shade300, width: 2.0),
                borderRadius: BorderRadius.circular(12),
              ),
              hintText:  "Add a new task",
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.orange.shade200, width: 1.0),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder( // Warna saat di-klik
                borderSide: BorderSide(color: Colors.orange.shade300, width: 2.0),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Date Picker
          Text("Pilih Tanggal:", style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => _selectDate(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200, width: 1.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  Icon(Icons.calendar_today, color: Colors.orange.shade800, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Switch "Seharian"
          SwitchListTile(
            title: const Text("Seharian"),
            value: _isAllDay,
            onChanged: (value) {
              setState(() {
                _isAllDay = value;
              });
            },
            activeColor: Colors.orange.shade600,
            contentPadding: EdgeInsets.zero,
          ),

          // Time Picker (jika tidak seharian)
          if (!_isAllDay)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text("Pilih Jam:", style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _selectTime(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200, width: 1.0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formattedTime,
                          style: const TextStyle(fontSize: 16, color: Colors.black87),
                        ),
                        Icon(Icons.access_time, color: Colors.orange.shade800, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),

          // Dropdown Prioritas
          DropdownButtonFormField<int>(
            value: _selectedPriority,
            dropdownColor: Colors.orange.shade100,
            decoration: InputDecoration(
              labelText: 'Prioritas',
              labelStyle: TextStyle(color: Colors.grey[700]),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.orange.shade200, width: 1.0),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.orange.shade200, width: 1.0),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.orange.shade300, width: 2.0),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _priorityItems.map((item) {
              return DropdownMenuItem<int>(
                value: item['value'],
                child: Row(
                  children: [
                    Icon(item['icon'], color: item['color'], size: 20),
                    const SizedBox(width: 8),
                    Text(item['label']),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedPriority = value;
              });
            },
          ),

          const SizedBox(height: 24),
          // Tombol Save Cancel
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              myButton(text: "Save", onPressed: (){
                DateTime finalDateTime;
                if (_isAllDay) {
                  finalDateTime = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
                } else {
                  finalDateTime = DateTime(
                    _selectedDate.year,
                    _selectedDate.month,
                    _selectedDate.day,
                    _selectedTime.hour,
                    _selectedTime.minute,
                  );
                }

                String? finalImagePath = _selectedImage?.path ?? _currentImagePath;

                widget.onSave(
                  widget.controller.text,
                  finalDateTime,
                  _isAllDay,
                  _selectedPriority,
                  finalImagePath,
                );

              }),

              const SizedBox(width: 8,),

              myButton(
                  text: "Cancel",
                  onPressed: widget.onCancel)
            ],
          )
        ],
      ),
    );

  }
}

