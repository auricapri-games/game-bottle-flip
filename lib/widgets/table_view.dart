import 'package:flutter/material.dart';

/// Wooden table sprite, sized to the available width.
class TableView extends StatelessWidget {
  const TableView({super.key, this.width = 220});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/sprites/table.png',
      width: width,
      filterQuality: FilterQuality.medium,
    );
  }
}
