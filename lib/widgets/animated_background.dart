// ════════════════════════════════════════════════════════════════════════════
// widgets/animated_background.dart  —  پس‌زمینه‌ی متحرک (شفق / aurora)
//
// یک پایه‌ی آبی‌سرمه‌ای + چند لکه‌ی نورانی بنفش/آبی که آروم توی صفحه می‌چرخن
// + چند روبان موجی که مثل ابریشم حرکت می‌کنن. همه با CustomPaint کشیده می‌شه
// (بدون عکس و فایل اضافه).
//
// تنظیم‌ها (توی config.dart):
//   kAnimatedBackground  false = پس‌زمینه ثابت (کمترین مصرف)
//   kBackgroundFps       تعداد فریم در ثانیه (پیش‌فرض 24؛ پایین‌تر = سبک‌تر)
//
// برای عوض کردن رنگ‌ها یا سرعت حرکت، تابع paint پایین رو ویرایش کن.
// وقتی پنجره مینیمایز / مخفی شد انیمیشن خودکار متوقف می‌شه.
// ════════════════════════════════════════════════════════════════════════════
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../config.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final ValueNotifier<double> _time = ValueNotifier<double>(0); // ثانیه
  double _base = 0; // زمان قبل از آخرین توقف (تا بعد از ادامه، پرش نداشته باشیم)
  Duration _lastPaint = Duration.zero;
  bool _hidden = false; // پنجره مینیمایز / مخفیه؟

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppEffects.active.addListener(_sync); // حالت گیمینگ → افکت‌ها متوقف می‌شن
    _ticker = createTicker(_onTick);
    _sync();
  }

  /// انیمیشن فقط وقتی اجرا می‌شه که: روشن باشه، افکت‌ها فعال باشن (حالت گیمینگ نباشه)
  /// و پنجره دیده بشه. وگرنه آخرین فریم ثابت می‌مونه و هیچی تکون نمی‌خوره.
  void _sync() {
    final run = kAnimatedBackground && AppEffects.active.value && !_hidden;
    if (run && !_ticker.isActive) {
      _lastPaint = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
      _base = _time.value;
    }
  }

  void _onTick(Duration elapsed) {
    // فقط به اندازه‌ی kBackgroundFps فریم در ثانیه دوباره بکش (مصرف کمتر)
    final gapUs = (1000000 / kBackgroundFps).round();
    if ((elapsed - _lastPaint).inMicroseconds < gapUs) return;
    _lastPaint = elapsed;
    _time.value = _base + elapsed.inMicroseconds / 1e6;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _hidden = state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppEffects.active.removeListener(_sync);
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: فقط پس‌زمینه دوباره کشیده می‌شه، نه کل برنامه
    return RepaintBoundary(
      child: CustomPaint(
        painter: _BackgroundPainter(_time),
        size: Size.infinite,
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.time) : super(repaint: time);

  final ValueNotifier<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final w = size.width;
    final h = size.height;
    final m = math.max(w, h);
    final rect = Offset.zero & size;

    // ── ۱) پایه: آبی سرمه‌ای تیره که کم‌کم به بنفش می‌رسه ────────────────────────
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF050827), Color(0xFF0B1450), Color(0xFF16093F)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect),
    );

    // ── ۲) لکه‌های نورانی که آروم می‌چرخن ──────────────────────────────────────
    _glow(canvas, Offset(w * (0.12 + 0.10 * math.sin(t * 0.13)), h * (0.88 + 0.08 * math.cos(t * 0.11))),
        m * 0.55, const Color(0xFF8B2CF5), 160); // بنفش پایین-چپ
    _glow(canvas, Offset(w * (0.05 + 0.06 * math.cos(t * 0.17 + 1)), h * (0.55 + 0.12 * math.sin(t * 0.15))),
        m * 0.30, const Color(0xFFD946EF), 90); // سرخابی چپ
    _glow(canvas, Offset(w * (0.62 + 0.14 * math.sin(t * 0.10 + 2)), h * (0.45 + 0.15 * math.cos(t * 0.12 + 1))),
        m * 0.50, const Color(0xFF2563EB), 125); // آبی وسط
    _glow(canvas, Offset(w * (0.90 + 0.06 * math.cos(t * 0.14)), h * (0.10 + 0.10 * math.sin(t * 0.16 + 3))),
        m * 0.40, const Color(0xFF4F46E5), 115); // نیلی بالا-راست
    _glow(canvas, Offset(w * (0.45 + 0.20 * math.sin(t * 0.09 + 4)), h * (0.20 + 0.10 * math.cos(t * 0.10))),
        m * 0.30, const Color(0xFF22D3EE), 40); // فیروزه‌ای خیلی کم‌رنگ

    // ── ۳) روبان‌های موجی (مثل ابریشم) ─────────────────────────────────────────
    _ribbon(canvas, size, t,
        y: 0.78, amp: h * 0.07, wave: 1.1, speed: 0.20, phase: 0.0,
        c1: const Color(0xFFA855F7), c2: const Color(0xFF3B82F6), thickness: 150, alpha: 70);
    _ribbon(canvas, size, t,
        y: 0.40, amp: h * 0.09, wave: 0.8, speed: 0.15, phase: 2.0,
        c1: const Color(0xFF6366F1), c2: const Color(0xFFA855F7), thickness: 120, alpha: 55);
    _ribbon(canvas, size, t,
        y: 0.62, amp: h * 0.06, wave: 1.4, speed: 0.26, phase: 4.1,
        c1: const Color(0xFFEC4899), c2: const Color(0xFF6366F1), thickness: 90, alpha: 40);
    _ribbon(canvas, size, t,
        y: 0.18, amp: h * 0.05, wave: 1.0, speed: 0.18, phase: 1.2,
        c1: const Color(0xFF22D3EE), c2: const Color(0xFF8B5CF6), thickness: 80, alpha: 28);

    // ── ۴) سایه‌ی کناره‌ها (عمق) ───────────────────────────────────────────────
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Color(0x00000000), Color(0x59000000)],
          stops: [0.6, 1.0],
        ).createShader(rect),
    );
  }

  /// یک لکه‌ی نورانی گرد که از وسط به کناره محو می‌شه
  void _glow(Canvas canvas, Offset center, double radius, Color color, int alpha) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withAlpha(alpha), color.withAlpha(0)],
        ).createShader(rect),
    );
  }

  /// یک روبان موجی نرم: چند خط پهن و کم‌رنگ روی هم (بدون blur، سبک)
  void _ribbon(
    Canvas canvas,
    Size size,
    double t, {
    required double y,
    required double amp,
    required double wave,
    required double speed,
    required double phase,
    required Color c1,
    required Color c2,
    required double thickness,
    required int alpha,
  }) {
    final w = size.width;
    final h = size.height;
    const step = 28.0;
    final path = Path();
    var first = true;
    for (double x = -step; x <= w + step; x += step) {
      final u = x / w;
      final yy = h * y +
          amp * math.sin(u * wave * math.pi * 2 + t * speed + phase) +
          amp * 0.45 * math.sin(u * wave * 1.7 * math.pi * 2 - t * speed * 0.8 + phase * 2);
      if (first) {
        path.moveTo(x, yy);
        first = false;
      } else {
        path.lineTo(x, yy);
      }
    }

    const layers = 10;
    for (var i = 0; i < layers; i++) {
      final k = i / (layers - 1); // 0 = پهن‌ترین و کم‌رنگ‌ترین ، 1 = باریک‌ترین و پررنگ‌ترین
      final a = (alpha * (0.10 + 0.90 * k * k)).round().clamp(0, 255).toInt();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = thickness * (1 - k * 0.88)
          ..shader = LinearGradient(
            colors: [c1.withAlpha(a), c2.withAlpha(a)],
          ).createShader(Rect.fromLTWH(0, 0, w, 1)),
      );
    }
  }

  // زمان از طریق repaint (ValueNotifier) خبر می‌ده، نه از اینجا
  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) => false;
}
