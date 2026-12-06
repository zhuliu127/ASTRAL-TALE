import 'package:flutter/material.dart';

import '../repo/store.dart';
import 'battle_page.dart';
import 'data_page.dart';
import 'log_page.dart';
import 'roster_page.dart';
import 'settings_page.dart';
import 'theme.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _index = 0;

  static const _navs = [
    NavSpec(NavGlyph.panel, '面板'),
    NavSpec(NavGlyph.data, '资料'),
    NavSpec(NavGlyph.log, '记录'),
    NavSpec(NavGlyph.roster, '角色'),
    NavSpec(NavGlyph.settings, '设置'),
  ];

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onAppChanged);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onAppChanged);
    super.dispose();
  }

  /// 在监听回调里消费一次性提示并弹 SnackBar（不再在 build 中修改全局状态）
  void _onAppChanged() {
    final tip = AppState.instance.takeToast();
    if (tip == null || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tip), duration: const Duration(seconds: 3)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        if (!app.loaded) {
          return Scaffold(
            backgroundColor: kBg,
            body: Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: AstralBackdrop(
            child: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _index,
                children: [
                  BattlePage(onOpenRoster: () => setState(() => _index = 3)),
                  DataPage(),
                  LogPage(),
                  RosterPage(onOpen: () => setState(() => _index = 0)),
                  SettingsPage(),
                ],
              ),
            ),
          ),
          bottomNavigationBar: FantasyNavBar(
            index: _index,
            onTap: (i) => setState(() => _index = i),
            items: _navs,
          ),
        );
      },
    );
  }
}
