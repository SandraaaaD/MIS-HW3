import 'package:material_ui/material_ui.dart';

class ErrorMessage extends StatelessWidget {
  final VoidCallback onRetry;

  const ErrorMessage({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
          const SizedBox(height: 10),
          const Text('Податоците не може да се вчитаат'),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: onRetry, child: const Text('Обиди се повторно')),
        ],
      ),
    );
  }
}
