// SPDX-License-Identifier: AGPL-3.0-only
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/psn.dart';
import '../core/store.dart';
import '../native/kz_native.dart';
import '../l10n/l10n.dart';
import '../main.dart';

/// Shows Sony's login page. Pops with [PsnAuth] (tokens already saved) on success.
class PsnLoginScreen extends StatefulWidget {
  const PsnLoginScreen({super.key});

  @override
  State<PsnLoginScreen> createState() => _PsnLoginScreenState();
}

class _PsnLoginScreenState extends State<PsnLoginScreen> with WidgetsBindingObserver {
  static const _system = MethodChannel('kzplay/system');
  bool _waitingBrowser = false;
  late final WebViewController _web;
  bool _exchanging = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(KzColors.bg)
      ..setNavigationDelegate(NavigationDelegate(onNavigationRequest: (req) {
        if (req.url.startsWith(Psn.redirectUri)) {
          final code = Uri.parse(req.url).queryParameters['code'];
          if (code != null && code.isNotEmpty) _exchange(code);
          return NavigationDecision.prevent;
        }
        return NavigationDecision.navigate;
      }));
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  static String? _codeFrom(String? text) {
    if (text == null) return null;
    final i = text.indexOf(Psn.redirectUri);
    if (i < 0) return null;
    final url = text.substring(i).split(RegExp(r'\s')).first;
    final code = Uri.tryParse(url)?.queryParameters['code'];
    return (code == null || code.isEmpty) ? null : code;
  }

  /// Passkeys only work in a real browser: log in there, then share (or copy)
  /// the final "redirect" page URL back to the app.
  Future<void> _loginInBrowser() async {
    setState(() {
      _waitingBrowser = true;
      _error = null;
    });
    await _system.invokeMethod('openUrl', {'url': Psn.loginUri(_duid).toString()});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingBrowser) _pickUpCode();
  }

  Future<void> _pickUpCode() async {
    var code = _codeFrom(await _system.invokeMethod<String>('takeSharedText'));
    if (code == null) {
      final clip = await Clipboard.getData(Clipboard.kTextPlain);
      code = _codeFrom(clip?.text);
      // the code is a credential: don't leave it on the clipboard
      if (code != null) await Clipboard.setData(const ClipboardData(text: ''));
    }
    if (code != null) {
      _waitingBrowser = false;
      _exchange(code);
    }
  }

  late String _duid;

  Future<void> _open() async {
    _duid = await Store.instance.duid(() => KzNative.instance.generateDuid());
    await WebViewCookieManager().clearCookies();
    await _web.loadRequest(Psn.loginUri(_duid));
  }

  Future<void> _exchange(String code) async {
    if (_exchanging) return;
    setState(() {
      _exchanging = true;
      _error = null;
    });
    try {
      final auth = await Psn.loginWithCode(code);
      if (mounted) Navigator.of(context).pop(auth);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _exchanging = false;
        _error = errorText(context.l10n, e);
      });
      _web.loadRequest(Psn.loginUri(_duid));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.psnLogin)),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(color: KzColors.bg, border: Border(top: BorderSide(color: KzColors.line))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_waitingBrowser)
              Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  context.l10n.psnLoginBrowserHint,
                  style: TextStyle(fontSize: 14, color: KzColors.sub, height: 1.4),
                ),
              ),
            OutlinedButton(
              onPressed: _exchanging ? null : _loginInBrowser,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 44),
                foregroundColor: KzColors.text,
                side: const BorderSide(color: KzColors.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(context.l10n.psnLoginPasskey, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _web),
          if (_exchanging)
            const ColoredBox(
              color: KzColors.bg,
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Material(
                color: KzColors.surface,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(_error!, style: const TextStyle(fontSize: 14)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
