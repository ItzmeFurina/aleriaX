import 'package:flutter/material.dart';

class Header extends StatelessWidget {
  final String title;
  final String? subtitle; // optional
  final Widget? logo; // optional logo widget

  const Header({
    super.key,
    required this.title,
    this.subtitle,
    this.logo,
  });

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      color: const Color(0xFF2d7a4f),
      padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (logo != null) ...[
            logo!,
            const SizedBox(width: 12), // spacing between logo and title
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 24),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
