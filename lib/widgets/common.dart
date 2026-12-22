// ════════════════════════════════════════════════════════════════════════════
// widgets/common.dart  —  قطعه‌های آماده‌ی ظاهر (طرح شیشه‌ای)
//
//   AppCard       ⭐ کارت شیشه‌ای (تار + لبه‌ی روشن + سایه)   (همه‌ی کارت‌های برنامه)
//   CardRow       چند کارت کنار هم
//   PageTitle     تیتر بالای هر صفحه
//   InfoRow       یک ردیف «برچسب ........ مقدار»
//   StatCard      کارت کوچیک با عنوان و عدد بزرگ
//   BarMeter      نوار پیشرفت باریک
//   AppButton     ⭐ دکمه — شکل همه‌ی دکمه‌های برنامه همین‌جاست
//   LabeledSlider اسلایدر با برچسب و عدد
//
// ظاهر شیشه‌ای از kGlassBlur و kGlassRadius (توی config.dart) کنترل می‌شه.
// ════════════════════════════════════════════════════════════════════════════
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import '../config.dart';

/// کارت شیشه‌ای: پس‌زمینه‌ی متحرک پشتش تار می‌شه و یک لایه‌ی سفیدِ نیمه‌شفاف روش میاد.
/// blur: false یعنی بدون تاری (برای کارت‌های کوچیک؛ سبک‌تره)
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.blur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(kGlassRadius);

    // خود شیشه: لایه‌ی سفید نیمه‌شفاف (از گوشه‌ی بالا-چپ روشن‌تر) + لبه‌ی روشن
    final surface = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x2BFFFFFF), Color(0x0FFFFFFF)],
        ),
      ),
      child: child,
    );

    // تاری فقط وقتی افکت‌ها فعالن (توی حالت گیمینگ خاموش می‌شه تا GPU آزاد بمونه)
    return ValueListenableBuilder<bool>(
      valueListenable: AppEffects.active,
      builder: (context, effectsOn, _) {
        final glass = (blur && effectsOn && kGlassBlur > 0)
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: kGlassBlur, sigmaY: kGlassBlur),
                child: surface,
              )
            : surface;

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const [
              BoxShadow(color: Color(0x26000000), blurRadius: 24, offset: Offset(0, 10)),
            ],
          ),
          child: ClipRRect(borderRadius: radius, child: glass),
        );
      },
    );
  }
}

/// چند کارت کنار هم با فاصله‌ی مساوی و ارتفاع برابر
class CardRow extends StatelessWidget {
  const CardRow({super.key, required this.children, this.gap = 12});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(SizedBox(width: gap));
      items.add(Expanded(child: children[i]));
    }
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: items),
    );
  }
}

/// تیتر صفحه (و اختیاری: چیزی در سمت راست، مثلاً دکمه)
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Text(text, style: AppText.title),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// یک ردیف:  «Frequency ............ 3200 MHz»
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.labelWidth = 140});

  final String label;
  final String value;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        children: [
          SizedBox(width: labelWidth, child: Text(label, style: AppText.small)),
          Expanded(child: Text(value, style: AppText.mono)),
        ],
      ),
    );
  }
}

/// کارت کوچیک: عنوان ریز + عدد بزرگ
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      blur: false,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Text(label, style: AppText.small),
          const SizedBox(height: 6),
          Text(value, style: AppText.value),
        ],
      ),
    );
  }
}

/// نوار باریک پر شونده. fraction بین 0 و 1
class BarMeter extends StatelessWidget {
  const BarMeter({
    super.key,
    required this.fraction,
    required this.color,
    this.height = 6,
  });

  final double fraction;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final f = fraction.clamp(0.0, 1.0).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: AppColors.border2),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: f,
              child: Container(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// ⭐ دکمه‌ی استاندارد برنامه.
///   • بدون color  ← دکمه‌ی گرادیانی آبی‌بنفش با درخشش (مثل دکمه‌ی Watch)
///   • با color    ← دکمه‌ی تک‌رنگ (سبز، قرمز، یا شیشه‌ای مثل AppColors.border2)
/// مثال:
///   AppButton(label: 'Clear', onPressed: () => monitor.clearEvents())
///   AppButton(label: 'Save', icon: Icons.save, color: AppColors.ok, onPressed: ...)
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.textColor,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed; // null بدی دکمه غیرفعال می‌شه
  final Color? color;
  final Color? textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    final fg = textColor ?? Colors.white;
    final gradient = color == null;

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          color: color,
          gradient: gradient
              ? const LinearGradient(colors: [AppColors.accent2, AppColors.accent])
              : null,
          border: Border.all(color: Colors.white.withAlpha(gradient ? 70 : 28)),
          boxShadow: gradient
              ? [
                  BoxShadow(
                    color: AppColors.accent.withAlpha(90),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Text(label,
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ظاهر کادر ورودی متن
InputDecoration inputDecoration(String hint) => InputDecoration(
      isDense: true,
      filled: true,
      fillColor: const Color(0x14FFFFFF),
      hintText: hint,
      hintStyle: AppText.caption,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
    );

/// اسلایدر با برچسب سمت چپ و عدد سمت راست
class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Row(
        children: [
          SizedBox(width: 170, child: Text(label, style: AppText.small)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: AppColors.accent,
                inactiveTrackColor: AppColors.border2,
                thumbColor: Colors.white,
                overlayColor: AppColors.accent.withAlpha(50),
              ),
              child: Slider(
                value: value.toDouble(),
                min: min.toDouble(),
                max: max.toDouble(),
                divisions: max - min,
                onChanged: (v) => onChanged(v.round()),
              ),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text('$value',
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, color: AppColors.blue)),
          ),
        ],
      ),
    );
  }
}
