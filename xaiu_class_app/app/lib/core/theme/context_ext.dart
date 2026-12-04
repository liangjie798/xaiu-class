// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';

import 'app_palette.dart';

/// 主题取色的统一入口。
extension AppContextColors on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get cardColor => isDarkMode ? AppPalette.darkCard : AppPalette.card;

  Color get borderColor => isDarkMode ? AppPalette.darkBorder : AppPalette.border;

  Color get primaryTextColor => isDarkMode ? AppPalette.darkText : AppPalette.text;

  Color get secondaryTextColor =>
      isDarkMode ? AppPalette.darkSubText : AppPalette.subText;

  Color get faintTextColor => isDarkMode ? AppPalette.darkFaint : AppPalette.faint;

  Color get pageTopColor => isDarkMode ? AppPalette.darkTop : AppPalette.bgTop;

  Color get pageBottomColor => isDarkMode ? AppPalette.darkBottom : AppPalette.bgBottom;

  Color get primaryTintColor =>
      isDarkMode ? const Color(0xFF1B2A44) : AppPalette.primaryTint;

  Color courseBackground(int index) =>
      (isDarkMode ? AppPalette.darkCourseBg : AppPalette.courseBg)[index % 8];

  Color courseForeground(int index) =>
      (isDarkMode ? AppPalette.darkCourseFg : AppPalette.courseFg)[index % 8];

  Color courseAccentColor(int index) => AppPalette.courseAccent[index % 8];

  List<BoxShadow> get softShadow =>
      isDarkMode ? const <BoxShadow>[] : AppPalette.softShadow;
}
