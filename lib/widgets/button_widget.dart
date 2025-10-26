import 'package:flutter/material.dart';

class myButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const myButton ({
    super.key,
    required this.text,
    required this.onPressed
  });


  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed,
      //color: Theme.of(context).primaryColor,
      color: Colors.orange.shade300,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textColor: Colors.black87,
      child: Text(text),

    );
  }
}