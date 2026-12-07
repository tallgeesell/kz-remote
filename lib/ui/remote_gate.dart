import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/ads.dart';
import '../core/app_remote_config.dart';
import '../core/device_reporter.dart';
import '../l10n/l10n.dart';
import '../main.dart' show KzColors;

enum _GateStatus { loading, ok, maintenance, forceUpdate }

/// 앱 진입 전 원격 설정 확인.
/// - 점검 모드 → 점검 화면(다시 시도)
/// - 현재 빌드 < 최소 빌드 → 강제 업데이트 화면(스토어로, 닫기 없음)
/// - 그 외/네트워크 실패 → 정상 진입
class RemoteGate extends StatefulWidget {
  final Widget child;
  const RemoteGate({super.key, required this.child});

  @override
  State<RemoteGate> createState() => _RemoteGateState();
}

class _RemoteGateState extends State<RemoteGate> with WidgetsBindingObserver {
  _GateStatus _status = _GateStatus.loading;
  AppRemoteConfig? _cfg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DeviceReporter.report();
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 스토어에 갔다가 업데이트 없이 돌아와도 다시 막는다.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    DeviceReporter.report();
    if (_status != _GateStatus.ok) _check();
  }

  Future<void> _check() async {
    if (_status != _GateStatus.loading) setState(() => _status = _GateStatus.loading);
    final cfg = await AppRemoteConfigService.fetch();
    if (!mounted) return;
    if (cfg == null) {
      setState(() => _status = _GateStatus.ok);
      Ads.start();
      return;
    }
    Ads.enabled.value = cfg.adsBanner;
    final build = await AppRemoteConfigService.currentBuild();
    if (!mounted) return;
    setState(() {
      _cfg = cfg;
      _status = cfg.maintenance
          ? _GateStatus.maintenance
          : (build < cfg.minBuild ? _GateStatus.forceUpdate : _GateStatus.ok);
    });
    if (_status == _GateStatus.ok && cfg.adsBanner) Ads.start();
  }

  Future<void> _openStore() async {
    final uri = Uri.tryParse(_cfg?.updateUrl ?? '');
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    switch (_status) {
      case _GateStatus.ok:
        return widget.child;
      case _GateStatus.loading:
        return const Scaffold(
          backgroundColor: KzColors.bg,
          body: Center(child: CircularProgressIndicator(color: KzColors.accent, strokeWidth: 2.5)),
        );
      case _GateStatus.maintenance:
        return _GateMessage(
          icon: Icons.build_rounded,
          title: context.l10n.gateMaintenanceTitle,
          // 점검 문구(원격 설정)는 한국어로만 쓰므로 다른 언어에선 기본 문구.
          body: (Localizations.localeOf(context).languageCode == 'ko' ? _cfg?.maintenanceMessage : null) ??
              context.l10n.gateMaintenanceBody,
          action: context.l10n.retry,
          onAction: _check,
        );
      case _GateStatus.forceUpdate:
        return _GateMessage(
          icon: Icons.system_update_rounded,
          title: context.l10n.gateUpdateTitle,
          body: context.l10n.gateUpdateBody,
          action: context.l10n.gateUpdateAction,
          onAction: _openStore,
        );
    }
  }
}

class _GateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;
  const _GateMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: KzColors.bg,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 56, color: KzColors.accent),
                  const SizedBox(height: 20),
                  Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: KzColors.text)),
                  const SizedBox(height: 12),
                  Text(body,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, height: 1.5, color: KzColors.sub)),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(onPressed: onAction, child: Text(action)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
