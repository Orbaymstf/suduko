import 'package:flutter/material.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';
import '../services/ad_service.dart';

/// Alt kısımda Unity Ads banner gösteren yardımcı widget.
class UnityBannerWidget extends StatefulWidget {
  const UnityBannerWidget({super.key});

  @override
  State<UnityBannerWidget> createState() => _UnityBannerWidgetState();
}

class _UnityBannerWidgetState extends State<UnityBannerWidget> {
  bool _hasFailed = false;

  @override
  Widget build(BuildContext context) {
    final adService = AdService.instance;
    if (!adService.isSupportedPlatform || _hasFailed) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: BannerSize.standard.height.toDouble(),
      child: Center(
        child: UnityBannerAd(
          placementId: adService.bannerPlacementId,
          size: BannerSize.standard,
          onFailed: (placementId, error, message) {
            debugPrint('Banner failed ($placementId): $error - $message');
            if (mounted) {
              setState(() => _hasFailed = true);
            }
          },
        ),
      ),
    );
  }
}
