import 'dart:math';

import 'package:flutter/material.dart';

class Shaders {
  Icon getRandomCustomIcon({int size = 60, Color color = Colors.white}) {
    int random = Random().nextInt(icons.length);
    return Icon(icons[random], color: color, size: size.toDouble());
  }

  static List icons = [
    Icons.circle,
    Icons.square_rounded,
    Icons.hexagon_outlined,
    Icons.star,
    Icons.favorite,
    Icons.check_circle_outline,
    Icons.radio_button_unchecked,
    Icons.blur_on,
    Icons.cloud,
    Icons.eco,
    Icons.ac_unit,
    Icons.waves,
    Icons.crop_square,
    Icons.adjust,
    Icons.diamond,
    Icons.train,
    Icons.work,
    Icons.bubble_chart,
    Icons.scatter_plot,
    Icons.bar_chart_rounded,
    Icons.add_location_alt_rounded,
    Icons.airline_seat_flat_rounded,
    Icons.accessible_forward_rounded,
    Icons.account_balance_rounded,
    Icons.account_tree_rounded,
    Icons.coffee,
    Icons.coffee_maker_rounded,
  ];
  static List pallete = [
    Color(0xFF3F73C8), // Vivid sapphire blue
    Color(0xFF2FA6A0), // Bright teal with good depth
    Color(0xFF8E4EC4), // Vibrant plum-purple
    Color(0xFFD06480), // Bright dusty rose
    Color(0xFF78A63F), // Vibrant olive-lime
    Color(0xFF3FAF72), // Emerald-mint hybrid
    Color(0xFFCC7D34), // Vibrant warm amber
    Color(0xFFCA6D42), // Cinnamon-orange, lively but soft
    Color(0xFF587BC8), // Bright steel-cornflower blue
    Color(0xFFB259B4), // Magenta-lavender hybrid
  ];

  static List blacks = [
    Color(0xFF121212), // Google Keep / Material Dark Mode standard
    Color(0xFF0D0D0D), // Slightly deeper, softer than pure black
    Color(0xFF1A1A1A), // A touch lighter for better elevation contrast
  ];
}

class TxtField extends StatelessWidget {
  TxtField({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.obscureText,
  });
  final TextEditingController controller;
  String? hintText = '', labelText = '';
  bool? obscureText = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      // obscureText: obscureText,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.deepPurple, width: 2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.deepPurple, width: 10),
        ),
        hintText: hintText,
        labelText: labelText,
        labelStyle: TextStyle(color: Shaders.pallete[2]),
        hintStyle: TextStyle(color: Shaders.pallete[2]),
      ),
    );
  }
}

class Txt extends StatelessWidget {
  Txt(
    this.text, {
    super.key,
    this.size,
    this.spacing,
    this.wordSpacing,
    this.color,
    this.weight,
  });
  final String text;
  double? size = 18, spacing = 0, wordSpacing = 0;
  Color? color = Colors.black;
  FontWeight? weight = FontWeight.normal;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size,
        letterSpacing: spacing,
        wordSpacing: wordSpacing,
        color: color,
        fontWeight: weight,
      ),
    );
  }
}
