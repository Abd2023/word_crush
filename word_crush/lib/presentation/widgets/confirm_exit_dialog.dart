import 'package:flutter/material.dart';

class ConfirmExitDialog extends StatelessWidget {
  const ConfirmExitDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Çıkmak İstiyor musun?'),
      content: const Text('İlerlemen kaydedilecek. Daha sonra skor tablosundan detaylarını görebilirsin.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Evet, Çık'),
        ),
      ],
    );
  }
}
