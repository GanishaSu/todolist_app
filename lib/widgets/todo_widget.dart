import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

class TodoWidget extends StatelessWidget {
  final String taskName;
  final bool taskCompleted;
  final DateTime taskDate;
  final bool isAllDay;
  final int priority;
  final String? imagePath;
  Function(bool?)? onChanged;
  Function(BuildContext)? onDelete;
  Function(BuildContext)? onEdit;
  final Function()? onTap;
  final bool isGridView;

  TodoWidget({
    super.key,
    required this.taskName,
    required this.taskCompleted,
    required this.taskDate,
    required this.isAllDay,
    required this.priority,
    this.imagePath,
    required this.onChanged,
    required this.onDelete,
    required this.onEdit,
    this.onTap,
    this.isGridView = false,
  });

  // Fungsi untuk mendapatkan ikon berdasarkan prioritas
  Widget _buildPriorityIcon(int priority) {
    switch (priority) {
      case 1: // Penting
        return Icon(Icons.flag, color: Colors.blue[600], size: 20);
      case 2: // Sangat Penting
        return Icon(Icons.flag, color: Colors.red[600], size: 20);
      case 0: // Normal
      default:
      // Anda bisa mengembalikan Icon(Icons.flag_outlined, color: Colors.grey)
      // atau Sizedbox.shrink() jika tidak ingin menampilkan apa-apa
        return const SizedBox.shrink();
    }
  }

  // Helper untuk format tanggal dan overdue (dipakai oleh kedua view)
  String _getFormattedDateTime() {
    if (isAllDay) {
      return DateFormat('EEE, d MMM yyyy', 'id_ID').format(taskDate);
    } else {
      return DateFormat('EEE, d MMM yyyy • HH:mm', 'id_ID').format(taskDate);
    }
  }

  bool _isOverdue() {
    if (isAllDay) {
      return !taskCompleted && taskDate.isBefore(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
    } else {
      return !taskCompleted && taskDate.isBefore(DateTime.now());
    }
  }

  // --- Widget Helper untuk Gambar ---
  Widget _buildImageWidget() {
    if (imagePath != null && imagePath!.isNotEmpty) {
      return ClipRRect( // Potong sudut gambar
        borderRadius: BorderRadius.circular(8.0),
        child: Image.file(
          File(imagePath!),
          height: 80, // Tinggi gambar di list
          width: 80, // Lebar gambar di list
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40),
        ),
      );
    }
    return const SizedBox.shrink(); // Tidak tampilkan apa-apa jika tidak ada gambar
  }

  Widget _buildListView(BuildContext context) {
    String formattedDateTime = _getFormattedDateTime();
    bool isOverdue = _isOverdue();

    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 16, right: 16),
      child: Slidable(
        startActionPane: ActionPane(
            motion: const StretchMotion(),
            children: [
              SlidableAction(
                onPressed: onEdit,
                icon: Icons.edit,
                backgroundColor: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              )
            ]
        ),

        endActionPane: ActionPane(
          motion: const StretchMotion(),
          children: [
            SlidableAction(
              onPressed: onDelete,
              icon: Icons.delete,
              backgroundColor: Colors.red,
              borderRadius: BorderRadius.circular(12),
            )
          ],
        ),
        // GestureDetector ditambahkan di sini untuk onTap
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.only(left: 14,top: 24, right: 24, bottom: 24),

            decoration: BoxDecoration(
              color: Colors.orange.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
                children: [
                  Transform.scale(
                    scale: 1.5,
                    child: Checkbox(
                      value: taskCompleted,
                      onChanged: onChanged,
                      activeColor: Colors.orange.shade600,
                      checkColor: Colors.orange.shade100,
                      shape: const CircleBorder(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          taskName,
                          style: TextStyle(
                            fontSize: 16,
                            decoration: taskCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: Colors.black87,
                          ),
                          maxLines: 1, // Batasi 1 baris di list view
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formattedDateTime,
                          style: TextStyle(
                            fontSize: 12,
                            color: isOverdue ? Colors.red.shade900 : Colors.black54,
                            fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        if (imagePath != null && imagePath!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _buildImageWidget(),
                        ],
                      ],
                    ),
                  ),
                  _buildPriorityIcon(priority),
                ]),
          ),
        ),
      ),
    );
  }


  // --- TAMPILAN GRID VIEW BARU ---
  Widget _buildGridView(BuildContext context) {
    String formattedDateTime = _getFormattedDateTime();
    bool isOverdue = _isOverdue();

    return GestureDetector(
      onTap: onTap, // Panggil detail dialog saat diklik
      child: Container(
        decoration: BoxDecoration(
          color: Colors.orange.shade200,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris atas: Checkbox dan Prioritas
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    // Geser sedikit ke kiri (-4) dan ke atas (-4)
                    // Anda bisa sesuaikan nilai ini
                    offset: const Offset(-4, -4),
                    child: Transform.scale(
                      scale: 1.2,
                      alignment: Alignment.topLeft,
                      child: Checkbox(
                        value: taskCompleted,
                        onChanged: onChanged,
                        activeColor: Colors.orange.shade600,
                        checkColor: Colors.orange.shade100,
                        shape: const CircleBorder(),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                  _buildPriorityIcon(priority),
                ],
              ),
              // --- Tampilkan Gambar (jika ada) ---
              if (imagePath != null && imagePath!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Center(child: _buildImageWidget()), // Gambar di tengah grid
                const SizedBox(height: 8),
              ] else ...[
                const SizedBox(height: 8), // Tetap beri jarak
              ],
              // Judul Tugas (bisa beberapa baris)
              Expanded(
                child: Text(
                  taskName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    decoration: taskCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: Colors.black87,
                  ),
                  maxLines: imagePath != null ? 1 : 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              // Tanggal
              Text(
                formattedDateTime,
                style: TextStyle(
                  fontSize: 10,
                  color: isOverdue ? Colors.red.shade900 : Colors.black54,
                  fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                ),
                maxLines: 2, // Izinkan 2 baris untuk format jam
              ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    // Pilih tampilan mana yang akan dirender
    if (isGridView) {
      return _buildGridView(context);
    } else {
      return _buildListView(context);
    }
  }
}