import 'package:flutter/material.dart';

class SlimButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  // final bool? outlined;
  final VoidCallback? onTap;

  const SlimButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    // this.outlined,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          border: Border.all(color: Theme.of(context).primaryColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) Icon(icon!, color: Colors.white),
            if (icon == null) SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
