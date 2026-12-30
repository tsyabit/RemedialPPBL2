import 'package:flutter/material.dart';

import '../services/api_service.dart';

void message(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: error ? Colors.red.shade800 : Colors.green.shade800,
    ),
  );
}

Future<bool> perform(
  BuildContext context,
  Future<void> Function() action,
  String success,
) async {
  try {
    await action();
    if (context.mounted) message(context, success);
    return true;
  } catch (error) {
    if (context.mounted) {
      message(
        context,
        error is ApiError
            ? error.message
            : 'Terjadi kesalahan saat memproses data.',
        error: true,
      );
    }
    return false;
  }
}

Future<bool> confirmDelete(BuildContext context, String item) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus $item?'),
        content: const Text('Data akan dihapus dari server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    ) ??
    false;

String rupiah(int? amount) {
  if (amount == null) return 'Gaji belum dicantumkan';
  final digits = amount.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}.',
  );
  return '${amount < 0 ? '-' : ''}Rp$grouped';
}
