// ════════════════════════════════════════════════════════════════════════════
// main.dart  —  نقطه‌ی شروع برنامه + قاب اصلی (منوی کناری + بنر + صفحه‌ها)
//
//  ┌────────┬──────────────────────────────┐
//  │Sidebar │  بنر هشدار (فقط وقتی هشداره)  │
//  │        ├──────────────────────────────┤
//  │ منوی   │  صفحه‌ی انتخاب‌شده            │
//  │ کناری  │  (dashboard / cpu / ...)     │
//  └────────┴──────────────────────────────┘
//
// ⭐ برای اضافه کردن یک صفحه‌ی جدید:
//    1) اسمش رو به enum AppTab توی config.dart اضافه کن
//    2) فایل صفحه رو توی lib/pages بساز
//    3) اینجا توی _pages اضافه‌اش کن
//    4) توی _navItems یک آیکون و اسم براش بذار
// ════════════════════════════════════════════════════════════════════════════
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'backend_launcher.dart';
import 'config.dart';
import 'controller.dart';
import 'pages/cpu_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/gpu_page.dart';
import 'pages/log_page.dart';
import 'pages/network_page.dart';
import 'pages/ram_page.dart';
import 'pages/settings_page.dart';
import 'pages/temps_page.dart';
import 'updater.dart';
import 'whats_new.dart';
import 'widgets/animated_background.dart';
import 'widgets/common.dart';
import 'widgets/title_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // نوار پیش‌فرض ویندوز رو مخفی می‌کنیم (نوار هم‌رنگ خودمون: widgets/title_bar.dart)
  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1100, 720), // اندازه‌ی اولیه‌ی پنجره
      minimumSize: Size(900, 600), // کوچک‌تر از این نمی‌شه
      center: true,
      title: 'SysMon',
      titleBarStyle: TitleBarStyle.hidden,
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  await BackendLauncher.start(); // فقط توی نسخه‌ی .exe کار می‌کنه
  monitor.start(); // شروع گرفتن آمار از بک‌اند
  runApp(const SysMonApp());

  // چند ثانیه بعد از باز شدن برنامه، بی‌صدا چک کن نسخه‌ی جدید اومده یا نه
  Future.delayed(const Duration(seconds: 6), _checkUpdateOnStart);

  // بعد از آپدیت (یا اولین اجرا)، یک‌بار پنجره‌ی «What's new» نشون بده
  Future.delayed(const Duration(seconds: 3), showWhatsNewIfNeeded);
}

Future<void> _checkUpdateOnStart() async {
  await updater.check(silent: true);
  if (updater.hasUpdate) {
    monitor.logEvent('Update available: ${updater.info!.version}', LogTag.info);
  }
}

class SysMonApp extends StatelessWidget {
  const SysMonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: rootNavigatorKey, // برای پنجره‌ی What's new
      title: 'System Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          surface: AppColors.card,
        ),
      ),
      home: const HomeShell(),
    );
  }
}

// ── کدوم صفحه برای کدوم تب ───────────────────────────────────────────────────
const Map<AppTab, Widget> _pages = {
  AppTab.dashboard: DashboardPage(),
  AppTab.cpu: CpuPage(),
  AppTab.gpu: GpuPage(),
  AppTab.ram: RamPage(),
  AppTab.network: NetworkPage(),
  AppTab.temps: TempsPage(),
  AppTab.log: LogPage(),
  AppTab.settings: SettingsPage(),
};

// ── آیتم‌های منوی کناری ──────────────────────────────────────────────────────
class _NavItem {
  const _NavItem(this.tab, this.icon, this.label);
  final AppTab tab;
  final IconData icon;
  final String label;
}

const List<_NavItem> _navItems = [
  _NavItem(AppTab.dashboard, Icons.grid_view_rounded, 'Dashboard'),
  _NavItem(AppTab.cpu, Icons.memory, 'CPU'),
  _NavItem(AppTab.gpu, Icons.desktop_windows_outlined, 'GPU'),
  _NavItem(AppTab.ram, Icons.storage_rounded, 'RAM'),
  _NavItem(AppTab.network, Icons.wifi, 'Network'),
  _NavItem(AppTab.temps, Icons.thermostat, 'Temps'),
  _NavItem(AppTab.log, Icons.description_outlined, 'Log'),
  _NavItem(AppTab.settings, Icons.settings_outlined, 'Settings'),
];

// ════════════════════════════════════════════════════════════════════════════
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ⭐ پس‌زمینه‌ی متحرک (پشت همه‌چیز). تنظیمش: config.dart ← kAnimatedBackground
          const Positioned.fill(child: AnimatedBackground()),
          Column(
            children: [
              const AppTitleBar(),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Sidebar(),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: Listenable.merge([monitor, updater]),
                        builder: (context, _) {
                          return Column(
                            children: [
                              // بنر «آپدیت اومده» (بعد از چک خودکار موقع باز شدن)
                              if (updater.noticeVisible && updater.info != null)
                                _UpdateBanner(version: updater.info!.version),
                              if (monitor.bannerText != null)
                                _AlertBanner(
                                    text: monitor.bannerText!,
                                    color: monitor.bannerColor),
                              Expanded(
                                // IndexedStack همه‌ی صفحه‌ها رو نگه می‌داره و فقط یکی رو نشون می‌ده
                                // (برای همین اسلایدرهای Settings با عوض کردن تب پاک نمی‌شن)
                                child: IndexedStack(
                                  index: monitor.tab.index,
                                  children: [
                                    for (final t in AppTab.values) _pages[t]!
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── بنر «نسخه‌ی جدید اومده» ──────────────────────────────────────────────────
class _UpdateBanner extends StatelessWidget {
  const _UpdateBanner({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      padding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(colors: [AppColors.accent2, AppColors.accent]),
      ),
      child: Row(
        children: [
          const Icon(Icons.system_update_alt, size: 16, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(
            child: Text('A new version of SysMon is available ($version).',
                style: const TextStyle(fontSize: 12, color: Colors.white)),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () {
              updater.dismissNotice();
              monitor.setTab(AppTab.settings); // کارت Updates همون‌جاست
            },
            child: const Text('Update'),
          ),
          InkWell(
            onTap: updater.dismissNotice,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ── بنر هشدار ────────────────────────────────────────────────────────────────
class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text('⚠  $text',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.bg)),
          ),
          InkWell(
            onTap: monitor.hideBanner,
            child: const Icon(Icons.close, size: 16, color: AppColors.bg),
          ),
        ],
      ),
    );
  }
}

// ── منوی کناری (شیشه‌ای) ─────────────────────────────────────────────────────
class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 0, 14),
      child: SizedBox(
        width: 200,
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: ListenableBuilder(
            listenable: Listenable.merge([monitor, updater]),
            builder: (context, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // لوگو: نقطه‌ی قرمز + اسم
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8, 4, 8, 18),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 14, color: AppColors.crit),
                        SizedBox(width: 10),
                        Text('SysMon',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text1)),
                      ],
                    ),
                  ),

                  for (final item in _navItems) ...[
                    // خط جداکننده قبل از Log
                    if (item.tab == AppTab.log)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                    _navButton(item),
                  ],

                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(10, 0, 10, 4),
                    child: Text('v$kAppVersion', style: AppText.caption),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// یک آیتم منو. آیتم فعال: گرادیان آبی‌بنفش با درخشش (مثل طرح)
  Widget _navButton(_NavItem item) {
    final active = monitor.tab == item.tab;
    final radius = BorderRadius.circular(14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: active
              ? const LinearGradient(colors: [AppColors.accent2, AppColors.accent])
              : null,
          border: active ? Border.all(color: Colors.white.withAlpha(70)) : null,
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.accent2.withAlpha(110),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            hoverColor: Colors.white.withAlpha(22),
            onTap: () => monitor.setTab(item.tab),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Icon(item.icon,
                      size: 18, color: active ? Colors.white : AppColors.text2),
                  const SizedBox(width: 12),
                  Text(item.label,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                          color: active ? Colors.white : AppColors.text2)),
                  // نقطه‌ی نارنجی کنار Settings وقتی نسخه‌ی جدید هست
                  if (item.tab == AppTab.settings && updater.hasUpdate) ...[
                    const Spacer(),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                          color: AppColors.warn, shape: BoxShape.circle),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
