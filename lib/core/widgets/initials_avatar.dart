import 'package:flutter/material.dart';

/// A circular avatar showing a name's initials on a color deterministically
/// derived from the name, so the same customer always gets the same color.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, this.radius = 20, this.muted = false});

  final String name;
  final double radius;
  final bool muted;

  static const List<MaterialColor> _palette = [
    Colors.teal,
    Colors.indigo,
    Colors.blue,
    Colors.deepPurple,
    Colors.orange,
    Colors.brown,
    Colors.cyan,
    Colors.pink,
    Colors.blueGrey,
    Colors.green,
  ];

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  MaterialColor get _color => _palette[name.hashCode.abs() % _palette.length];

  @override
  Widget build(BuildContext context) {
    final color = muted ? Colors.grey : _color;
    return CircleAvatar(
      radius: radius,
      backgroundColor: muted ? Colors.grey.shade200 : color.shade50,
      child: Text(
        _initials,
        style: TextStyle(
          color: muted ? Colors.grey.shade600 : color.shade700,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.65,
        ),
      ),
    );
  }
}
