// SPDX-License-Identifier: AGPL-3.0-only
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/models.dart';
import '../core/remote.dart';
import '../l10n/l10n.dart';
import '../main.dart';

/// Enter the 8-digit PIN from the console; pops with the [RegisteredConsole].
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.host, required this.accountId});
  final DiscoveredHost host;
  final String accountId;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _pin = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final pin = _pin.text.trim();
    if (pin.length != 8) {
      setState(() => _error = context.l10n.registPinRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final c = await registerConsole(
        host: widget.host,
        psnAccountId: accountIdBytes(widget.accountId),
        pin: int.parse(pin),
      );
      if (mounted) Navigator.of(context).pop(c);
    } on RegistFailed catch (e) {
      if (mounted) setState(() => _error = e.noResponse ? context.l10n.registNoResponse : context.l10n.registCheckPin);
    } catch (e) {
      if (mounted) setState(() => _error = context.l10n.registFailed(errorText(context.l10n, e)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ps5 = widget.host.isPs5;
    final path = ps5
        ? context.l10n.registPathPs5
        : context.l10n.registPathPs4;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.registTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.host.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(context.l10n.registPrompt(path),
                  style: const TextStyle(fontSize: 15, color: KzColors.sub, height: 1.5)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: KzColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _error != null ? KzColors.accent : KzColors.line),
                ),
                child: TextField(
                  controller: _pin,
                  autofocus: true,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                  style: const TextStyle(fontSize: 26, letterSpacing: 6, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(hintText: '00000000'),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(fontSize: 14, color: KzColors.accent)),
              ],
              const Spacer(),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(context.l10n.register),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
