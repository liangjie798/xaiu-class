// ignore: deprecated_member_use — Flutter 3.47+ 提示改用 material_ui 包；本项目保留 flutter/material 以兼容 3.24+
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/context_ext.dart';
import '../../providers/app_providers.dart';
import '../settings/settings_page.dart';
import '../update/update_prompt.dart';
import '../today/today_page.dart';
import '../timetable/timetable_page.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeCheckUpdate());
  }

  Future<void> _maybeCheckUpdate() async {
    final preferences = ref.read(sharedPreferencesProvider);
    final lastCheck = preferences.getInt('update.last_check') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - lastCheck < 24 * 60 * 60 * 1000) {
      return;
    }
    await preferences.setInt('update.last_check', now);
    if (!mounted) {
      return;
    }
    await checkForUpdate(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(homeTabProvider);
    return Scaffold(
      backgroundColor: context.pageBottomColor,
      body: _AnimatedTabStack(index: tab),
      bottomNavigationBar: _FloatingNav(
        index: tab,
        onChanged: (value) => ref.read(homeTabProvider.notifier).state = value,
      ),
    );
  }
}

/// 三个 Tab 常驻，切换时交叉淡入 + 轻微缩放，保留滚动位置。
class _AnimatedTabStack extends StatelessWidget {
  const _AnimatedTabStack({required this.index});

  final int index;

  static const List<Widget> _pages = <Widget>[
    TodayPage(),
    TimetablePage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        for (var i = 0; i < _pages.length; i++)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: i != index,
              child: ExcludeSemantics(
                excluding: i != index,
                child: AnimatedOpacity(
                  opacity: i == index ? 1 : 0,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: AnimatedScale(
                    scale: i == index ? 1 : 0.985,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: TickerMode(
                      enabled: i == index,
                      child: _pages[i],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FloatingNav extends StatelessWidget {
  const _FloatingNav({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const List<({IconData icon, IconData active, String label})> _items =
      <({IconData icon, IconData active, String label})>[
    (icon: Icons.calendar_today_outlined, active: Icons.calendar_today, label: '今日'),
    (icon: Icons.grid_view_outlined, active: Icons.grid_view_rounded, label: '课表'),
    (icon: Icons.person_outline, active: Icons.person, label: '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.borderColor, width: 0.8),
            boxShadow: context.softShadow,
          ),
          child: Row(
            children: <Widget>[
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    item: _items[i],
                    selected: index == i,
                    onTap: () => onChanged(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ({IconData icon, IconData active, String label}) item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: selected ? 16 : 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? (context.isDarkMode
                    ? Colors.white
                    : const Color(0xFFEFF5FF))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                selected ? item.active : item.icon,
                size: 20,
                color: selected
                    ? (context.isDarkMode
                        ? AppPalette.primaryDeep
                        : AppPalette.primary)
                    : context.faintTextColor,
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: selected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.isDarkMode
                                ? AppPalette.primaryDeep
                                : AppPalette.primary,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
