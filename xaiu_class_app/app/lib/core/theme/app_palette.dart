// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';

/// 设计令牌：颜色全部集中在这里，页面里不再写死色值。
abstract final class AppPalette {
  // 品牌色
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDeep = Color(0xFF1D4ED8);
  static const Color primarySoft = Color(0xFFDBEAFE);
  static const Color primaryTint = Color(0xFFEFF5FF);

  // 浅色模式
  static const Color bgTop = Color(0xFFEDF3FE);
  static const Color bgBottom = Color(0xFFF7F9FD);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE6ECF7);
  static const Color text = Color(0xFF0F172A);
  static const Color subText = Color(0xFF64748B);
  static const Color faint = Color(0xFF94A3B8);

  // 深色模式
  static const Color darkTop = Color(0xFF0B1220);
  static const Color darkBottom = Color(0xFF0E1524);
  static const Color darkCard = Color(0xFF151D2E);
  static const Color darkBorder = Color(0xFF243044);
  static const Color darkText = Color(0xFFE8EEF9);
  static const Color darkSubText = Color(0xFF93A2BA);
  static const Color darkFaint = Color(0xFF64748B);

  // 语义色
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color violet = Color(0xFF7C3AED);

  /// 课程色板：底色 / 文字 / 左侧强调条。
  static const List<Color> courseBg = <Color>[
    Color(0xFFE8F0FE),
    Color(0xFFE6F8F0),
    Color(0xFFFDEBEF),
    Color(0xFFF0EBFE),
    Color(0xFFFEF4E2),
    Color(0xFFE6F6F8),
    Color(0xFFE9ECFB),
    Color(0xFFF1F7E6),
  ];

  static const List<Color> courseFg = <Color>[
    Color(0xFF1D4ED8),
    Color(0xFF047857),
    Color(0xFFBE123C),
    Color(0xFF6D28D9),
    Color(0xFFB45309),
    Color(0xFF0F766E),
    Color(0xFF3730A3),
    Color(0xFF4D7C0F),
  ];

  static const List<Color> courseAccent = <Color>[
    Color(0xFF2563EB),
    Color(0xFF10B981),
    Color(0xFFF43F5E),
    Color(0xFF7C3AED),
    Color(0xFFF59E0B),
    Color(0xFF14B8A6),
    Color(0xFF6366F1),
    Color(0xFF84CC16),
  ];

  static const List<Color> darkCourseBg = <Color>[
    Color(0xFF1B2A44),
    Color(0xFF16342A),
    Color(0xFF3A1B24),
    Color(0xFF2A2244),
    Color(0xFF3A2A12),
    Color(0xFF12333A),
    Color(0xFF1E2450),
    Color(0xFF232E1B),
  ];

  static const List<Color> darkCourseFg = <Color>[
    Color(0xFFA8C4F5),
    Color(0xFF9FDCC1),
    Color(0xFFF2A9B8),
    Color(0xFFC4B4F0),
    Color(0xFFF0C48A),
    Color(0xFFA3DCE4),
    Color(0xFFB9C1F5),
    Color(0xFFB7D4A4),
  ];

  static const List<BoxShadow> softShadow = <BoxShadow>[
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> heroShadow = <BoxShadow>[
    BoxShadow(color: Color(0x332563EB), blurRadius: 32, offset: Offset(0, 16)),
  ];
}
