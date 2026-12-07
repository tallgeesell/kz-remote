import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/ads.dart';
import '../main.dart' show KzColors;

/// 홈 화면 맨 아래 적응형 배너. 광고가 없거나 꺼져 있으면 자리도 차지하지 않는다.
class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _width;

  @override
  void initState() {
    super.initState();
    Ads.ready.addListener(_maybeLoad);
    Ads.enabled.addListener(_onEnabled);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final w = MediaQuery.sizeOf(context).width.truncate();
    if (w != _width) {
      _width = w;
      _dispose();
      _maybeLoad();
    }
  }

  void _onEnabled() {
    if (!Ads.enabled.value) {
      setState(_dispose);
    } else {
      _maybeLoad();
    }
  }

  Future<void> _maybeLoad() async {
    final unit = Ads.bannerUnitId;
    final w = _width;
    if (_ad != null || unit == null || w == null || !Ads.ready.value || !Ads.enabled.value) return;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(w);
    if (!mounted || size == null || _ad != null) return;
    final ad = BannerAd(
      adUnitId: unit,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
          }
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  void _dispose() {
    _ad?.dispose();
    _ad = null;
    _loaded = false;
  }

  @override
  void dispose() {
    Ads.ready.removeListener(_maybeLoad);
    Ads.enabled.removeListener(_onEnabled);
    _dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded || !Ads.enabled.value) return const SizedBox.shrink();
    return Container(
      color: KzColors.bg,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: KzColors.line))),
          alignment: Alignment.center,
          width: double.infinity,
          height: ad.size.height.toDouble(),
          child: SizedBox(width: ad.size.width.toDouble(), height: ad.size.height.toDouble(), child: AdWidget(ad: ad)),
        ),
      ),
    );
  }
}
