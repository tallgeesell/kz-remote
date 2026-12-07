// SPDX-License-Identifier: AGPL-3.0-only
import 'home_banner.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/models.dart';
import '../core/psn.dart';
import '../core/remote.dart';
import '../core/store.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'app_settings_screen.dart';
import 'coach_mark.dart';
import 'pad_test_screen.dart';
import 'psn_login_screen.dart';
import 'register_screen.dart';
import 'stream_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // 처음 안내(코치 마크)가 가리킬 곳
  final _kTop = GlobalKey(), _kLan = GlobalKey(), _kPadTest = GlobalKey(), _kSettings = GlobalKey();

  void _coach() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final l = context.l10n;
      await showCoachOnce(context, CoachFlags.home, [
        CoachStep(target: _kTop, title: l.coachHomePsnTitle, body: l.coachHomePsnBody),
        CoachStep(target: _kLan, title: l.coachHomeLanTitle, body: l.coachHomeLanBody),
        CoachStep(target: _kPadTest, title: l.coachHomePadTitle, body: l.coachHomePadBody),
        CoachStep(target: _kSettings, title: l.coachHomeSettingsTitle, body: l.coachHomeSettingsBody),
      ]);
    });
  }

  /// 비동기 뒤(await 다음)에도 쓸 수 있게 잡아 둔 문구. 언어를 바꾸면 다시 잡힌다.
  late AppLocalizations _l;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _l = context.l10n;
  }

  Discovery? _discovery;
  StreamSubscription<List<DiscoveredHost>>? _sub;
  List<DiscoveredHost> _found = [];
  List<RegisteredConsole> _registered = [];
  String? _accountId;
  bool _hasPsnAuth = false;
  List<PsnConsole> _psnConsoles = [];
  bool _psnLoading = false;
  String? _psnError;
  String? _error;
  String? _busyId; // console currently waking up / starting
  bool _lanSearchTimedOut = false;
  Timer? _lanTimer;
  bool _lanPermission = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load().then((_) {
      _checkLaunchAction();
      _coach();
    });
    _initLan();
    CoachFlags.replay.addListener(_coach);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkLaunchAction();
  }

  // ------------------------------------------------------------------ ⑧ 홈 화면 위젯 [켜기] [연결]

  bool _handlingLaunch = false;

  Future<void> _checkLaunchAction() async {
    if (_handlingLaunch) return;
    Map<String, dynamic>? a;
    try {
      a = (await const MethodChannel('kzplay/system').invokeMethod<Map>('takeLaunchAction'))?.cast<String, dynamic>();
    } catch (_) {}
    if (a == null || !mounted) return;
    if (ModalRoute.of(context)?.isCurrent != true) return; // 이미 플레이 중이면 무시
    _handlingLaunch = true;
    try {
      final action = a['action'] as String, kind = a['kind'] as String, id = a['id'] as String;
      if (kind == 'psn') {
        if (action == 'wake') {
          _snack(context.l10n.homeWakePsnHint);
          return;
        }
        if (_psnConsoles.isEmpty) await _loadPsnConsoles();
        final c = _psnConsoles.where((e) => e.duid == id).firstOrNull;
        if (c == null) {
          _snack(_l.homePsnConsoleNotFound);
          return;
        }
        await _playPsn(c);
        return;
      }
      final c = _registered.where((e) => e.id == id).firstOrNull;
      if (c == null) {
        _snack(context.l10n.homeRegisteredNotFound);
        return;
      }
      setState(() => _busyId = c.id);
      final host = await _findHost(c.id, const Duration(seconds: 5));
      if (action == 'wake') {
        if (host != null && host.isReady) {
          _snack(_l.homeAlreadyOn);
        } else {
          final addr = host?.addr ?? c.lastAddr;
          if (addr.isEmpty) {
            _snack(_l.homeLanNotFound);
          } else {
            wakeupConsole(addr, c);
            _snack(_l.homeWaking(c.nickname));
          }
        }
        return;
      }
      if (mounted) setState(() => _busyId = null);
      if (host != null) {
        await _play(host, c);
        return;
      }
      // 목록에 아직 안 보이면 마지막 주소로 깨우고 켜질 때까지 기다린다.
      if (c.lastAddr.isEmpty) {
        _snack(_l.homeLanNotFound);
        return;
      }
      setState(() => _busyId = c.id);
      wakeupConsole(c.lastAddr, c);
      final ready = await _findHost(c.id, const Duration(seconds: 40), ready: true);
      if (mounted) setState(() => _busyId = null);
      if (ready == null) {
        _snack(_l.homeWakeFailedLan);
      } else {
        await _play(ready, c);
      }
    } finally {
      _handlingLaunch = false;
      if (mounted && _busyId != null) setState(() => _busyId = null);
    }
  }

  /// 같은 와이파이 검색 결과에서 [id] 콘솔을 기다린다.
  Future<DiscoveredHost?> _findHost(String id, Duration timeout, {bool ready = false}) async {
    bool ok(DiscoveredHost h) => h.id == id && (!ready || h.isReady);
    final now = _found.where(ok).firstOrNull;
    if (now != null) return now;
    final d = _discovery;
    if (d == null) return null;
    try {
      return await d.hosts.map((l) => l.where(ok).firstOrNull).firstWhere((h) => h != null).timeout(timeout);
    } catch (_) {
      return null;
    }
  }

  Future<void> _initLan() async {
    bool ok = true;
    try {
      ok = await const MethodChannel('kzplay/system').invokeMethod<bool>('localNetwork') ?? true;
    } catch (_) {}
    if (!mounted) return;
    setState(() => _lanPermission = ok);
    _startDiscovery();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CoachFlags.replay.removeListener(_coach);
    _stopDiscovery();
    super.dispose();
  }

  Future<void> _load() async {
    final acc = await Store.instance.accountId();
    final list = await Store.instance.consoles();
    final auth = await Store.instance.psnAuth();
    if (!mounted) return;
    setState(() {
      _accountId = acc;
      _registered = list;
      _hasPsnAuth = auth != null;
    });
    if (auth != null) _loadPsnConsoles();
  }

  Future<void> _loadPsnConsoles() async {
    if (_psnLoading) return;
    setState(() {
      _psnLoading = true;
      _psnError = null;
    });
    try {
      final auth = await Psn.validAuth();
      final list = await listPsnConsoles(auth.accessToken);
      if (mounted) setState(() => _psnConsoles = list);
    } on PsnAuthExpired {
      await Store.instance.clearPsn();
      if (mounted) setState(() => _hasPsnAuth = false);
    } catch (e) {
      if (mounted) setState(() => _psnError = context.l10n.homePsnListFailed(errorText(context.l10n, e)));
    } finally {
      if (mounted) setState(() => _psnLoading = false);
    }
  }

  void _startDiscovery() {
    _lanTimer?.cancel();
    _lanSearchTimedOut = false;
    _lanTimer = Timer(const Duration(seconds: 8), () {
      if (mounted && _found.isEmpty) setState(() => _lanSearchTimedOut = true);
    });
    try {
      final d = Discovery();
      _sub = d.hosts.listen((hosts) {
        if (mounted) setState(() => _found = hosts);
      });
      d.start();
      _discovery = d;
      _error = null;
    } catch (e) {
      setState(() => _error = context.l10n.homeLanSearchFailed(errorText(context.l10n, e)));
    }
  }

  void _stopDiscovery() {
    _lanTimer?.cancel();
    _sub?.cancel();
    _sub = null;
    _discovery?.dispose();
    _discovery = null;
  }

  RegisteredConsole? _registeredFor(DiscoveredHost h) {
    for (final c in _registered) {
      if (c.id == h.id) return c;
    }
    return null;
  }

  Future<String?> _ensureAccount() async {
    if (_accountId != null && _hasPsnAuth) return _accountId;
    return _login();
  }

  Future<String?> _login() async {
    final auth = await Navigator.of(context).push<PsnAuth>(MaterialPageRoute(builder: (_) => const PsnLoginScreen()));
    if (auth == null) return null;
    if (mounted) {
      setState(() {
        _accountId = auth.accountId;
        _hasPsnAuth = true;
      });
      _loadPsnConsoles();
    }
    return auth.accountId;
  }

  Future<void> _playPsn(PsnConsole c) async {
    if (_busyId != null) return;
    setState(() => _busyId = c.duid);
    try {
      final auth = await Psn.validAuth();
      if (!mounted) return;
      _stopDiscovery();
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => StreamScreen.psn(psnConsole: c, accessToken: auth.accessToken, accountId: auth.accountId),
      ));
    } on PsnAuthExpired {
      await Store.instance.clearPsn();
      if (mounted) setState(() => _hasPsnAuth = false);
      _snack(_l.homePsnExpired);
    } catch (e) {
      _snack(_l.connectFailed(errorText(_l, e)));
    } finally {
      if (mounted) {
        setState(() => _busyId = null);
        if (_discovery == null) _startDiscovery();
      }
    }
  }

  Future<void> _register(DiscoveredHost h) async {
    final acc = await _ensureAccount();
    if (acc == null || !mounted) return;
    final c = await Navigator.of(context).push<RegisteredConsole>(
      MaterialPageRoute(builder: (_) => RegisterScreen(host: h, accountId: acc)),
    );
    if (c != null) {
      await Store.instance.upsertConsole(c);
      await _load();
    }
  }

  Future<void> _play(DiscoveredHost h, RegisteredConsole c) async {
    final acc = await _ensureAccount();
    if (acc == null || !mounted) return;
    setState(() => _busyId = c.id);
    try {
      var host = h;
      if (!h.isReady) {
        wakeupConsole(h.addr, c);
        host = await _discovery!.hosts
            .map((list) => list.where((e) => e.id == c.id && e.isReady))
            .firstWhere((e) => e.isNotEmpty)
            .then((e) => e.first)
            .timeout(const Duration(seconds: 40));
      }
      c.lastAddr = host.addr;
      await Store.instance.upsertConsole(c);
      if (!mounted) return;
      _stopDiscovery();
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => StreamScreen(host: host.addr, console: c, accountId: acc),
      ));
    } on TimeoutException {
      _snack(_l.homeWakeFailedRemote);
    } catch (e) {
      _snack(_l.connectFailed(errorText(_l, e)));
    } finally {
      if (mounted) {
        setState(() => _busyId = null);
        if (_discovery == null) _startDiscovery();
      }
    }
  }

  Future<void> _forget(RegisteredConsole c) async {
    await Store.instance.removeConsole(c.id);
    await _load();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: const TextStyle(fontSize: 14))));
  }

  @override
  Widget build(BuildContext context) {
    final offline = _registered.where((c) => !_found.any((h) => h.id == c.id)).toList();
    return Scaffold(
      bottomNavigationBar: const HomeBanner(),
      appBar: AppBar(
        title: const Text('KZ remote'),
        actions: [
          IconButton(
            key: _kPadTest,
            tooltip: context.l10n.controllerTest,
            icon: const Icon(Icons.sports_esports_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PadTestScreen())),
          ),
          IconButton(
            key: _kSettings,
            tooltip: context.l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppSettingsScreen())),
          ),
          if (_hasPsnAuth)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (v) async {
                if (v == 'logout') {
                  await Store.instance.clearPsn();
                  setState(() {
                    _accountId = null;
                    _hasPsnAuth = false;
                    _psnConsoles = [];
                  });
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'logout', child: Text(context.l10n.psnUnlink, style: TextStyle(fontSize: 15))),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _stopDiscovery();
          setState(() => _found = []);
          _startDiscovery();
          if (_hasPsnAuth) await _loadPsnConsoles();
          await Future<void>.delayed(const Duration(seconds: 2));
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (!_hasPsnAuth) KeyedSubtree(key: _kTop, child: _AccountCard(onTap: _login)),
            if (_hasPsnAuth) ...[
              KeyedSubtree(key: _kTop, child: _SectionLabel(context.l10n.homeSectionPsn)),
              if (_psnLoading && _psnConsoles.isEmpty) _Hint(context.l10n.homePsnLoading),
              if (_psnError != null) _Hint(_psnError!),
              if (!_psnLoading && _psnError == null && _psnConsoles.isEmpty)
                _Hint(context.l10n.homePsnEmpty),
              for (final c in _psnConsoles)
                _ConsoleTile(
                  title: c.name,
                  isPs5: c.isPs5,
                  status: c.remotePlayEnabled ? context.l10n.statusPsnAvailable : context.l10n.statusRemotePlayOff,
                  statusOn: c.remotePlayEnabled,
                  busy: _busyId == c.duid,
                  actionLabel: context.l10n.play,
                  onAction: _busyId != null || !c.remotePlayEnabled ? null : () => _playPsn(c),
                ),
            ],
            KeyedSubtree(key: _kLan, child: _SectionLabel(context.l10n.homeSectionLan)),
            if (_error != null) _Hint(_error!),
            if (_found.isEmpty && _error == null && !_lanPermission)
              _Hint(context.l10n.homeLanNoPermission),
            if (_found.isEmpty && _error == null && _lanPermission && !_lanSearchTimedOut)
              _Hint(context.l10n.homeLanSearching),
            if (_found.isEmpty && _error == null && _lanPermission && _lanSearchTimedOut)
              _Hint(context.l10n.homeLanNotFoundHint),
            for (final h in _found)
              _ConsoleTile(
                title: _registeredFor(h)?.nickname ?? h.name,
                isPs5: h.isPs5,
                status: h.isReady ? context.l10n.statusOn : (h.isStandby ? context.l10n.statusStandby : context.l10n.statusChecking),
                statusOn: h.isReady,
                busy: _busyId != null && _busyId == _registeredFor(h)?.id,
                actionLabel: _registeredFor(h) != null ? context.l10n.play : context.l10n.register,
                onAction: _busyId != null
                    ? null
                    : () {
                        final c = _registeredFor(h);
                        c != null ? _play(h, c) : _register(h);
                      },
              ),
            if (offline.isNotEmpty) ...[
              _SectionLabel(context.l10n.homeSectionRegistered),
              for (final c in offline)
                _ConsoleTile(
                  title: c.nickname,
                  isPs5: c.isPs5,
                  status: context.l10n.statusNotFound,
                  statusOn: false,
                  actionLabel: context.l10n.delete,
                  onAction: () => _forget(c),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: KzColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.accountCardTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(context.l10n.accountCardBody,
              style: TextStyle(fontSize: 14, color: KzColors.sub)),
          const SizedBox(height: 12),
          FilledButton(onPressed: onTap, child: Text(context.l10n.psnLogin)),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 16, 0, 8),
        child: Text(text, style: const TextStyle(fontSize: 14, color: KzColors.sub, fontWeight: FontWeight.w600)),
      );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(text, style: const TextStyle(fontSize: 14, color: KzColors.sub)),
      );
}

class _ConsoleTile extends StatelessWidget {
  const _ConsoleTile({
    required this.title,
    required this.isPs5,
    required this.status,
    required this.statusOn,
    required this.actionLabel,
    required this.onAction,
    this.busy = false,
  });

  final String title;
  final bool isPs5;
  final String status;
  final bool statusOn;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: KzColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KzColors.line),
      ),
      child: Row(
        children: [
          // 콘솔 사진 (출처: assets/consoles/CREDITS.md — 퍼블릭 도메인/CC0). PS4는 검은 본체라 바탕을 밝게.
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isPs5 ? KzColors.bg : const Color(0xFF3A3D44),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              isPs5 ? 'assets/consoles/ps5.png' : 'assets/consoles/ps4.png',
              fit: BoxFit.contain,
              semanticLabel: isPs5 ? 'PS5' : 'PS4',
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusOn ? KzColors.accent : KzColors.sub,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(status, style: const TextStyle(fontSize: 14, color: KzColors.sub)),
                ]),
              ],
            ),
          ),
          busy
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                )
              : FilledButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
