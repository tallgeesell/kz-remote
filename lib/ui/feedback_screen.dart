import 'package:flutter/material.dart';

import '../core/app_locale.dart';
import '../core/feedback.dart';
import '../l10n/l10n.dart';
import '../main.dart' show KzColors;

/// 건의·문의 보내기.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _body = TextEditingController();
  final _contact = TextEditingController();
  FeedbackCategory _category = FeedbackCategory.suggestion;
  bool _sending = false;
  String? _error;

  static final _mail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _body.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return; // 연타 방지
    final l = context.l10n;
    final body = _body.text.trim();
    final contact = _contact.text.trim();
    if (body.isEmpty) return setState(() => _error = l.fbBodyRequired);
    if (contact.isNotEmpty && !_mail.hasMatch(contact)) return setState(() => _error = l.fbContactInvalid);
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    final ok = await FeedbackService.submit(
      category: _category,
      body: body,
      contact: contact.isEmpty ? null : contact,
      locale: AppLocale.code(Localizations.localeOf(context)),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.fbSent, style: const TextStyle(fontSize: 14))));
      Navigator.of(context).pop();
    } else {
      setState(() {
        _sending = false;
        _error = l.fbFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const label = TextStyle(fontSize: 14, color: KzColors.sub, fontWeight: FontWeight.w600);
    InputDecoration box(String? hint) => InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: KzColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: KzColors.accent.withValues(alpha: 0.7)),
      ),
      hintStyle: const TextStyle(fontSize: 15, color: Color(0xFF6B717B)),
      contentPadding: const EdgeInsets.all(16),
      counterStyle: const TextStyle(fontSize: 14, color: KzColors.sub),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.feedback)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(l.fbCategory, style: label),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final c in [
                (FeedbackCategory.suggestion, Icons.lightbulb_outline_rounded, l.fbSuggestion),
                (FeedbackCategory.question, Icons.help_outline_rounded, l.fbQuestion),
                (FeedbackCategory.bug, Icons.bug_report_outlined, l.fbBug),
              ]) ...[
                if (c.$1 != FeedbackCategory.suggestion) const SizedBox(width: 8),
                Expanded(
                  child: _CategoryCard(
                    icon: c.$2,
                    label: c.$3,
                    selected: _category == c.$1,
                    onTap: _sending ? null : () => setState(() => _category = c.$1),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Text(l.fbBody, style: label),
          const SizedBox(height: 8),
          TextField(
            controller: _body,
            enabled: !_sending,
            minLines: 6,
            maxLines: 12,
            maxLength: FeedbackService.maxBody,
            style: const TextStyle(fontSize: 15),
            decoration: box(l.fbBodyHint),
          ),
          const SizedBox(height: 12),
          Text(l.fbContact, style: label),
          const SizedBox(height: 8),
          TextField(
            controller: _contact,
            enabled: !_sending,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            maxLength: FeedbackService.maxContact,
            style: const TextStyle(fontSize: 15),
            decoration: box('name@example.com'),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2, right: 6),
                child: Icon(Icons.info_outline_rounded, size: 16, color: KzColors.sub),
              ),
              Expanded(child: Text(l.fbDeviceNote, style: const TextStyle(fontSize: 14, height: 1.4, color: KzColors.sub))),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(fontSize: 14, color: Color(0xFFFF6B6B))),
          ],
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            onPressed: _sending ? null : _send,
            child: _sending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: 10),
                      Text(l.fbSending),
                    ],
                  )
                : Text(l.fbSend),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.icon, required this.label, required this.selected, this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KzColors.accent.withValues(alpha: 0.10) : KzColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? KzColors.accent : Colors.transparent, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, size: 24, color: selected ? KzColors.accent : KzColors.sub),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? KzColors.text : KzColors.sub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
