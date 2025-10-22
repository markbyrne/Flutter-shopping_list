import 'package:flutter/material.dart';

class FailedToInitView extends StatelessWidget {
  final void Function({bool reset}) onRestart;
  const FailedToInitView({super.key, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groceries'),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Failed to initialize connection to backend.\nPlease check connection and try again', softWrap: true, textAlign: TextAlign.center,),
            SizedBox(height: 16,),
            TextButton(onPressed: (){onRestart(reset: true);}, child: const Text('Restart')),
          ],
        ),
      ),
    );
  }
}