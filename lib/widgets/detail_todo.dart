import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todolist_app/widgets/button_widget.dart';

class DetailTodo extends StatelessWidget {
  final List item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DetailTodo({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  // Helper untuk mengubah data menjadi teks yang bisa dibaca
  String _getPriorityText(int priority) {
    switch (priority) {
      case 1:
        return 'Penting';
      case 2:
        return 'Sangat Penting';
      default:
        return 'Normal';
    }
  }

  Color _getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return Colors.blue[600]!;
      case 2:
        return Colors.red[600]!;
      default:
        return Colors.grey[700]!;
    }
  }

  String _getFormattedDateTime(DateTime date, bool isAllDay) {
    if (isAllDay) {
      return DateFormat('EEE, d MMM yyyy', 'id_ID').format(date);
    } else {
      return DateFormat('EEE, d MMM yyyy • HH:mm', 'id_ID').format(date);
    }
  }

  String _getStatusText(bool isCompleted) {
    return isCompleted ? 'Selesai' : 'Belum Selesai';
  }

  @override
  Widget build(BuildContext context) {
    // Pengecekan keamanan tambahan di awal build method
    if (item == null || item.length < 6) {
      // Jika data tidak valid, tampilkan dialog error sederhana
      return AlertDialog(
        title: const Text('Error'),
        content: const Text('Data tugas tidak valid.'),
        actions: [ TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
      );
    }

    final String taskName = item[0];
    final bool isCompleted = item[1];
    final DateTime taskDate = item[2];
    final bool isAllDay = item[3];
    final int priority = item[4];
    final String? imagePath = item[5];

    return AlertDialog(
      backgroundColor: Colors.orange.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      // title: const Text(
      //   'Details',
      //   style: TextStyle(
      //       fontSize: 14,
      //       fontWeight: FontWeight.bold,
      //       color: Colors.black87),
      //   textAlign: TextAlign.center,
      // ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //gambar
            if (imagePath != null && imagePath.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12.0), // Pindahkan radius ke sini
                child: Image.file(
                  File(imagePath),
                  // Hapus height & width agar ukuran natural
                  // height: 150,
                  // width: double.infinity,
                  fit: BoxFit.contain, // Gunakan contain agar rasio terjaga
                  errorBuilder: (context, error, stackTrace) =>
                      Container(
                          height: 100, // Beri tinggi pada error placeholder
                          decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(12.0)
                          ),
                          child: const Center(child: Icon(Icons.broken_image, color: Colors.grey))
                      ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Judul
            Text(
              taskName,
              style: TextStyle(
                fontSize: 20,
                //fontWeight: FontWeight.bold,
                decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            // Status
            _buildDetailRow(
              Icons.check_circle_outline,
              'Status',
              _getStatusText(isCompleted),
              isCompleted ? Colors.green.shade700 : Colors.black87,
            ),
            const SizedBox(height: 12),

            // Waktu
            _buildDetailRow(
              Icons.calendar_month,
              'Waktu',
              _getFormattedDateTime(taskDate, isAllDay),
              Colors.black87,
            ),
            const SizedBox(height: 12),

            // Prioritas
            _buildDetailRow(
              Icons.flag_outlined,
              'Prioritas',
              _getPriorityText(priority),
              _getPriorityColor(priority),
            ),

            const SizedBox(height: 24),

            // Tombol Aksi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol Hapus
                Expanded(
                  child: myButton(
                    text: "Hapus",
                    onPressed: onDelete,
                  ),
                ),
                //memberi jarak
                const SizedBox(width: 8,),
                // Tombol Edit
                Expanded(
                  child: myButton(
                    text: "Edit",
                    onPressed: onEdit,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Tombol Tutup
            SizedBox(
              width: double.infinity,
              child: TextButton(
                child: const Text("Tutup", style: TextStyle(color: Colors.black54)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk baris detail
  Widget _buildDetailRow(IconData icon, String title, String value, Color valueColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.orange.shade800, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                softWrap: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

