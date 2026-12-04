// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/context_ext.dart';
import '../../../core/utils/date_text.dart';

/// 课表页顶部的周次卡片。
class WeekCard extends StatelessWidget {
  const WeekCard({
    super.key,
    required this.week,
    required this.totalWeeks,
    required this.isCurrentWeek,
    required this.startDate,
    required this.endDate,
    required this.onChanged,
  });

  final int week;
  final int totalWeeks;
  final bool isCurrentWeek;
  final DateTime? startDate;
  final DateTime? endDate;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final range = startDate == null || endDate == null
        ? '学期起始日期未设置'
        : shortDate(startDate!) + ' — ' + shortDate(endDate!);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.borderColor, width: 0.8),
        boxShadow: context.softShadow,
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _RoundButton(
                icon: Icons.chevron_left,
                enabled: week > 1,
                onTap: () => onChanged(week - 1),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '第 ' + week.toString() + ' 周',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: context.primaryTextColor,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (isCurrentWeek) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F8F0),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                _Dot(),
                                SizedBox(width: 4),
                                Text(
                                  '本周',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF047857),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      range + ' · ' + totalWeeks.toString() + ' 周',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: context.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: <Widget>[
                  Text(
                    week.toString() + ' / ' + totalWeeks.toString(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'WEEK',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 1,
                      color: context.faintTextColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
              _RoundButton(
                icon: Icons.chevron_right,
                enabled: week < totalWeeks,
                onTap: () => onChanged(week + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? context.primaryTintColor : Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icon,
            size: 20,
            color: enabled ? AppPalette.primary : context.faintTextColor,
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: AppPalette.success,
        shape: BoxShape.circle,
      ),
    );
  }
}
