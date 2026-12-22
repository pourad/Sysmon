// ════════════════════════════════════════════════════════════════════════════
// whats_new.dart  —  پنجره‌ی «What's new» بعد از آپدیت
//
// روش کار:
//   • موقع باز شدن برنامه، نسخه‌ی فعلی (kAppVersion) با آخرین نسخه‌ای که کاربر
//     «دیده» مقایسه می‌شه. این نسخه توی فایل  %LOCALAPPDATA%\SysMon\last_seen_version.txt
//     ذخیره می‌شه.
//   • اگه فرق داشت (آپدیت شده، یا اولین اجرا)، متن Release همین نسخه رو از GitHub
//     می‌خونه (tag باید v + kAppVersion باشه، مثلاً v2.0.0) و یک پنجره نشون می‌ده.
//   • بعدش نسخه رو ذخیره می‌کنه تا فقط یک‌بار نشون داده بشه.
//
// حالت‌های خاص:
//   • اینترنت نبود یا GitHub جواب نداد  ← چیزی نشون نمی‌ده و دفعه‌ی بعد دوباره امتحان می‌کنه
//   • برای این نسخه Release وجود نداشت (مثلاً نسخه‌ی توسعه) ← بی‌صدا رد می‌شه
//
// برای تست دوباره‌ی پنجره: فایل last_seen_version.txt رو پاک کن و برنامه رو دوباره باز کن.
// ════════════════════════════════════════════════════════════════════════════
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'widgets/common.dart';

/// کلید Navigator برنامه؛ توی main.dart به MaterialApp داده می‌شه تا بدون BuildContext
/// بتونیم پنجره نشون بدیم.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

File _markerFile() {
  final base = Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path;
  final sep = Platform.pathSeparator;
  return File('$base${sep}SysMon${sep}last_seen_version.txt');
}

Future<String?> _lastSeenVersion() async {
  try {
    final f = _markerFile();
    if (await f.exists()) return (await f.readAsString()).trim();
  } catch (_) {}
  return null;
}

Future<void> _markSeen() async {
  try {
    final f = _markerFile();
    await f.parent.create(recursive: true);
    await f.writeAsString(kAppVersion);
  } catch (_) {}
}

/// اگه این نسخه تازه نصب/آپدیت شده، پنجره‌ی What's new رو یک‌بار نشون می‌ده.
Future<void> showWhatsNewIfNeeded() async {
  if (kGithubRepo.contains('YOUR_')) return;
  if (await _lastSeenVersion() == kAppVersion) return; // قبلاً دیده

  String notes;
  try {
    final r = await http.get(
      Uri.parse('https://api.github.com/repos/$kGithubRepo/releases/tags/v$kAppVersion'),
      headers: {
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'SysMon-WhatsNew',
      },
    ).timeout(const Duration(seconds: 8));

    if (r.statusCode == 404) {
      await _markSeen(); // این نسخه Release ندارد (مثلاً نسخه‌ی توسعه)
      return;
    }
    if (r.statusCode != 200) return; // خطای موقت؛ دفعه‌ی بعد
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    notes = ((j['body'] as String?) ?? '').replaceAll('\r\n', '\n').trim();
  } catch (_) {
    return; // اینترنت نیست؛ دفعه‌ی بعد
  }

  if (notes.isEmpty) {
    await _markSeen();
    return;
  }

  final ctx = rootNavigatorKey.currentContext;
  if (ctx == null) return;
  await _markSeen(); // قبل از نمایش ذخیره می‌کنیم تا حتی با کرش، تکرار نشه
  if (!ctx.mounted) return;
  await showDialog<void>(
    context: ctx,
    barrierColor: Colors.black54,
    builder: (_) => _WhatsNewDialog(notes: notes),
  );
}

class _WhatsNewDialog extends StatelessWidget {
  const _WhatsNewDialog({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 540),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.card, // سطح مات تا متن راحت خونده بشه
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withAlpha(70),
                blurRadius: 40,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 22, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text("What's new in v$kAppVersion",
                        style: AppText.title.copyWith(fontSize: 21)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: SelectableText(
                    notes,
                    style: AppText.body.copyWith(height: 1.55, fontSize: 13.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  label: 'Got it',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
