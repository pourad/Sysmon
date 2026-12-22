// ════════════════════════════════════════════════════════════════════════════
// config.dart  —  همه‌ی تنظیمات ثابت، رنگ‌ها و استایل متن‌ها اینجاست.
// اگه می‌خوای رنگ یا فونت کل برنامه رو عوض کنی، فقط همین فایل رو تغییر بده.
// ════════════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

/// آدرس بک‌اند پایتون.
///  • ویندوز/مک/لینوکس (دسکتاپ):  http://127.0.0.1:8765
///  • امولاتور اندروید:           http://10.0.2.2:8765
///  • گوشی واقعی: آی‌پی کامپیوتر (مثلاً http://192.168.1.5:8765)
///    و توی بک‌اند HOST رو "0.0.0.0" کن.
const String kBaseUrl = 'http://127.0.0.1:8765';

/// شماره‌ی نسخه‌ی همین build. هر بار آپدیت منتشر می‌کنی بالاترش ببر
/// (و همین عدد رو توی pubspec.yaml و installer.iss هم عوض کن).
const String kAppVersion = '2.1.0';

/// ریپازیتوری گیت‌هاب که آپدیت‌ها ازش دانلود می‌شه:  'نام‌کاربری/نام‌ریپو'
/// مثال:  'raven/sysmon'   (ریپازیتوری باید public باشه)
const String kGithubRepo = 'pourad/Sysmon';

/// چند نمونه توی نمودارها نگه داشته بشه (هر نمونه = یک tick)
const int kHistoryLen = 60;

/// اگه دمای GPU از این بیشتر شد توی فایل لاگ ثبت می‌شه
const int kLogGpuTemp = 80;

/// حد هشدار و بحرانی دما (°C) برای هر قطعه: [warn, crit]
/// رنگ دما (سبز / زرد / قرمز) از روی همین عددها تعیین می‌شه.
const Map<String, List<int>> kTempLimits = {
  'cpu': [75, 90],
  'gpu': [75, 85],
  'ssd': [55, 70],
};

/// صفحه‌های برنامه. ترتیب این‌ها = ترتیب منوی کناری.
enum AppTab { dashboard, cpu, gpu, ram, network, temps, log, settings }

// ── ظاهر: شیشه‌ای + پس‌زمینه‌ی متحرک ─────────────────────────────────────────────
// (حالت تیره/روشن حذف شد؛ برنامه یک طرح ثابتِ شیشه‌ای داره.)

/// false = پس‌زمینه ثابت می‌شه (مصرف کمتر CPU/GPU)
const bool kAnimatedBackground = true;

/// تعداد فریم در ثانیه‌ی انیمیشن پس‌زمینه (پایین‌تر = سبک‌تر)
const int kBackgroundFps = 24;

/// شدت تاری پشت کارت‌های شیشه‌ای. 0 = بدون تاری (سبک‌ترین)
const double kGlassBlur = 14;

/// گردی گوشه‌ی کارت‌ها
const double kGlassRadius = 20;

/// کنترل افکت‌های سنگین (تاری پشت کارت‌ها + حرکت پس‌زمینه).
/// وقتی «حالت گیمینگ» روشن باشه و گزینه‌ی Freeze فعال باشه، false می‌شه و همه‌چیز ثابت می‌ایسته.
class AppEffects {
  static final ValueNotifier<bool> active = ValueNotifier<bool>(true);
}

/// فقط برای سازگاری با کدهای قدیمی نگه داشته شده و دیگه کاری نمی‌کنه.
class AppTheme {
  static final ValueNotifier<bool> dark = ValueNotifier<bool>(true);
  static bool get isDark => true;
}

// ── رنگ‌ها ───────────────────────────────────────────────────────────────────
// رنگ‌های با شفافیت (0x1A... = ۱۰٪ سفید) همون «شیشه» هستن.
class AppColors {
  static const bg = Color(0xFF070B2A); // پایه‌ی پس‌زمینه
  static const card = Color(0xFF141A45); // سطح کاملاً مات (پنجره‌ی تأیید و ...)
  static const border = Color(0x33FFFFFF); // لبه‌ی شیشه (۲۰٪ سفید)
  static const border2 = Color(0x1AFFFFFF); // پرکننده‌ی ملایم (۱۰٪ سفید): کادر ورودی، ترک نوارها
  static const text1 = Color(0xFFF1F5FF); // متن اصلی
  static const text2 = Color(0xFFB9C3E6); // متن کم‌رنگ‌تر
  static const text3 = Color(0xFF8590BA); // متن خیلی کم‌رنگ
  static const ok = Color(0xFF3DDC84); // سبز
  static const warn = Color(0xFFFFB020); // زرد / نارنجی
  static const crit = Color(0xFFFF4D6D); // قرمز
  static const blue = Color(0xFF5B8CFF);
  static const accent = Color(0xFF8B5CF6); // بنفش اصلی (دکمه‌ها، منوی فعال)
  static const accent2 = Color(0xFF4F7BFF); // آبی کنار بنفش (گرادیان)
  static const navActive = Color(0x2EFFFFFF); // انتخاب‌شده‌ها (۱۸٪ سفید)
}

/// بر اساس مقدار، رنگ سبز / زرد / قرمز برمی‌گردونه
Color colorForValue(double v, int warn, int crit) {
  if (v >= crit) return AppColors.crit;
  if (v >= warn) return AppColors.warn;
  return AppColors.ok;
}

// ── استایل متن‌ها ────────────────────────────────────────────────────────────
class AppText {
  static const title = TextStyle(
      fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.text1);
  static const body = TextStyle(fontSize: 13, color: AppColors.text1);
  static const small = TextStyle(fontSize: 12, color: AppColors.text2);
  static const caption = TextStyle(fontSize: 11, color: AppColors.text3);
  static const value = TextStyle(
      fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text1);
  static const mono =
      TextStyle(fontSize: 13, color: AppColors.text1, fontFamily: 'monospace');
}

// ── تنظیمات قابل‌تغییر توسط کاربر (صفحه‌ی Settings) ──────────────────────────
class Settings {
  int cpuWarn, cpuCrit;
  int ramWarn, ramCrit;
  int gpuWarn, gpuCrit;
  int logCpu, logRam, logGpu; // بالاتر از این عدد توی فایل لاگ ثبت می‌شه
  int cooldown; // حداقل فاصله‌ی دو هشدار (ثانیه)
  int intervalSec; // هر چند ثانیه آمار گرفته بشه

  Settings({
    this.cpuWarn = 70,
    this.cpuCrit = 85,
    this.ramWarn = 70,
    this.ramCrit = 85,
    this.gpuWarn = 70,
    this.gpuCrit = 85,
    this.logCpu = 80,
    this.logRam = 80, // توی برنامه‌ی قبلی اسلایدر نداشت
    this.logGpu = 80,
    this.cooldown = 30,
    this.intervalSec = 1,
  });

  Settings copy() => Settings(
        cpuWarn: cpuWarn,
        cpuCrit: cpuCrit,
        ramWarn: ramWarn,
        ramCrit: ramCrit,
        gpuWarn: gpuWarn,
        gpuCrit: gpuCrit,
        logCpu: logCpu,
        logRam: logRam,
        logGpu: logGpu,
        cooldown: cooldown,
        intervalSec: intervalSec,
      );
}
