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
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) Icon(icon!, color: Colors.white),
            Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
