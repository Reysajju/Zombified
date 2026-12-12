import 'package:flutter/material.dart';

import '../../core/services/monetization_service.dart';

/// In-game Store for Play Billing 8.0.0 products and Rewarded Ad extra lives.
class StoreScreen extends StatefulWidget {
  const StoreScreen({required this.monetization, super.key});

  final MonetizationService monetization;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  bool _watchingAd = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0d1119),
      appBar: AppBar(
        title: const Text('ZOMBIFIED STORE'),
        backgroundColor: const Color(0xFF141a24),
        actions: [
          TextButton.icon(
            onPressed: widget.monetization.busy
                ? null
                : () => widget.monetization.restorePurchases(),
            icon: const Icon(Icons.restore, color: Color(0xFFf5c542), size: 18),
            label: const Text('RESTORE', style: TextStyle(color: Color(0xFFf5c542))),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: widget.monetization,
        builder: (context, _) {
          final m = widget.monetization;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _StatusBanner(
                adsRemoved: m.adsRemoved,
                extraLives: m.extraLives,
                statusMessage: m.statusMessage,
              ),
              const SizedBox(height: 16),
              _StoreCard(
                icon: Icons.ondemand_video,
                iconColor: const Color(0xFF3fae60),
                title: 'FREE EXTRA LIFE (WATCH AD)',
                subtitle: 'Watch a short rewarded ad to earn +1 Extra Life for continues.',
                buttonLabel: _watchingAd ? 'LOADING...' : 'WATCH AD',
                buttonColor: const Color(0xFF2b6b45),
                onPressed: _watchingAd
                    ? null
                    : () async {
                        setState(() => _watchingAd = true);
                        final earned = await m.watchAdForExtraLife();
                        if (mounted) {
                          setState(() => _watchingAd = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                earned
                                    ? '+1 Extra Life added!'
                                    : 'Rewarded ad not ready yet. Try again shortly.',
                              ),
                            ),
                          );
                        }
                      },
              ),
              _StoreCard(
                icon: Icons.favorite,
                iconColor: const Color(0xFFd95050),
                title: '5 EXTRA LIVES PACK',
                subtitle: 'Continue from your checkpoint immediately without watching ads.',
                buttonLabel: m.priceFor(StoreProducts.extraLives5, '\$0.99'),
                buttonColor: const Color(0xFF1d6a6a),
                onPressed: m.busy ? null : () => m.buyProduct(StoreProducts.extraLives5),
              ),
              _StoreCard(
                icon: Icons.block,
                iconColor: const Color(0xFFf5c542),
                title: 'REMOVE ADS',
                subtitle: m.adsRemoved
                    ? 'Active: Interstitial ads are permanently disabled.'
                    : 'Remove all interstitial ads permanently.',
                buttonLabel: m.adsRemoved
                    ? 'OWNED'
                    : m.priceFor(StoreProducts.removeAds, '\$2.99'),
                buttonColor: m.adsRemoved ? Colors.white24 : const Color(0xFF1d6a6a),
                onPressed: (m.adsRemoved || m.busy)
                    ? null
                    : () => m.buyProduct(StoreProducts.removeAds),
              ),
              _StoreCard(
                icon: Icons.local_fire_department,
                iconColor: const Color(0xFFff8f7a),
                title: 'SURVIVAL STARTER PACK',
                subtitle: 'Remove Ads + 5 Extra Lives bundle.',
                buttonLabel: m.priceFor(StoreProducts.starterPack, '\$3.49'),
                buttonColor: const Color(0xFF8c4a1c),
                onPressed: m.busy ? null : () => m.buyProduct(StoreProducts.starterPack),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.adsRemoved,
    required this.extraLives,
    this.statusMessage,
  });

  final bool adsRemoved;
  final int extraLives;
  final String? statusMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141a24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF22303c)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.favorite, color: Color(0xFFd95050), size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Extra Lives: $extraLives',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: adsRemoved ? const Color(0xFF1b4d32) : const Color(0xFF22303c),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  adsRemoved ? 'AD-FREE ACTIVE' : 'ADS ENABLED',
                  style: TextStyle(
                    color: adsRemoved ? const Color(0xFF3fae60) : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (statusMessage != null) ...[
            const SizedBox(height: 8),
            Text(statusMessage!,
                style: const TextStyle(color: Color(0xFFf5c542), fontSize: 12)),
          ],
        ],
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.buttonColor,
    required this.onPressed,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final Color buttonColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF141a24),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Color(0xFFf5c542),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: Colors.white,
              ),
              onPressed: onPressed,
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
