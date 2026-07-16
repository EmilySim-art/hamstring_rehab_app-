import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'screens/home/home_screen.dart';

/// 알림 탭 등 위젯 트리 바깥에서도 화면 전환을 할 수 있도록 하는 전역 네비게이터 키
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// 앱 루트 위젯. 시작 시 저장된 알림 설정을 불러온다.
class RehabApp extends StatefulWidget {
  const RehabApp({super.key});

  @override
  State<RehabApp> createState() => _RehabAppState();
}

class _RehabAppState extends State<RehabApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '햄스트링 재활',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
