import 'package:flutter/material.dart';

const blue400 = Color(0xFF60A5FA);
const blue600 = Color(0xFF2563EB);
const blue950 = Color(0xFF172554);
const slate50 = Color(0xFFF8FAFC);

ThemeData tema() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue600,
      primary: blue950,
      secondary: blue600,
    ),
  );
}
