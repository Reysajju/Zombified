import 'package:flutter/material.dart';

import '../../core/services/monetization_service.dart';
import '../../core/services/settings_service.dart';

/// Settings: volumes, screen shake, control size/opacity, left-handed layout,
/// plus Billing & Ad preferences. Everything persists immediately.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.settings,
    this.monetization,
    super.key,
  });

  final SettingsService settings;
  final MonetizationService? monetization;

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      settings,
      if (monetization != null) monetization!,
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF0d1119),
      appBar: AppBar(
        title: const Text('SETTINGS'),
        backgroundColor: const Color(0xFF141a24),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge(listenables),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _slider(
              'Music volume',
              settings.music,
              (v) => settings.setMusic(v),
            ),
            _slider(
              'SFX volume',
              settings.sfx,
              (v) => settings.setSfx(v),
            ),
            _slider(
              'Touch control size',
              settings.controlScale,
              (v) => settings.setControlScale(v),
              min: 0.7,
              max: 1.3,
            ),
            _slider(
              'Touch control opacity',
              settings.controlOpacity,
              (v) => settings.setControlOpacity(v),
              min: 0.3,
              max: 1.0,
            ),
            SwitchListTile(
              title: const Text('Screen shake', style: TextStyle(color: Colors.white70)),
              subtitle: const Text('Camera kick on damage and boss slams'),
              value: settings.screenShake,
              onChanged: (v) => settings.setScreenShake(v),
            ),
            SwitchListTile(
              title: const Text('Left-handed layout', style: TextStyle(color: Colors.white70)),
              subtitle: const Text('Swaps joystick and action buttons'),
              value: settings.leftHanded,
              onChanged: (v) => settings.setLeftHanded(v),
            ),
            if (monetization != null) ...[
              const Divider(color: Color(0xFF22303c), height: 32),
              const Text(
                'BILLING & AD SETTINGS',
                style: TextStyle(
                  color: Color(0xFFf5c542),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Personalized ads', style: TextStyle(color: Colors.white70)),
                subtitle: const Text('Allow relevant ads (rewarded continues stay available)'),
                value: monetization!.personalizedAds,
                onChanged: (v) => monetization!.setPersonalizedAds(v),
              ),
              ListTile(
                leading: const Icon(Icons.block, color: Color(0xFFf5c542)),
                title: Text(
                  monetization!.adsRemoved ? 'Ad-Free Active' : 'Remove Ads',
                  style: const TextStyle(color: Colors.white70),
                ),
                subtitle: Text(
                  monetization!.adsRemoved
                      ? 'Interstitial ads are disabled.'
                      : 'Remove interstitial ads via Google Play Billing.',
                ),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1d6a6a),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: monetization!.adsRemoved || monetization!.busy
                      ? null
                      : () => monetization!.buyProduct(StoreProducts.removeAds),
                  child: Text(monetization!.adsRemoved
                      ? 'OWNED'
                      : monetization!.priceFor(StoreProducts.removeAds, '\$2.99')),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.restore, color: Color(0xFF2c8a89)),
                title: const Text('Restore purchases', style: TextStyle(color: Colors.white70)),
                subtitle: const Text('Sync previous Google Play purchases on this device'),
                trailing: TextButton(
                  onPressed: monetization!.busy
                      ? null
                      : () => monetization!.restorePurchases(),
                  child: const Text('RESTORE'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.storefront, color: Color(0xFF3fae60)),
                title: Text(
                  'Store & Extra Lives (${monetization!.extraLives} left)',
                  style: const TextStyle(color: Colors.white70),
                ),
                subtitle: const Text('Get extra lives via rewarded ads or Play Store'),
                trailing: TextButton(
                  onPressed: () => Navigator.of(context).pushNamed('/store'),
                  child: const Text('OPEN STORE'),
                ),
              ),
              if (monetization!.statusMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    monetization!.statusMessage!,
                    style: const TextStyle(color: Color(0xFFf5c542), fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Zombified keeps your campaign save on this device. Optional rewarded '
              'ads and Google Play Billing let you continue after defeat or remove ads.',
              style: TextStyle(color: Colors.white38, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(String label, double value, ValueChanged<double> onChanged,
      {double min = 0, double max = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${(value * 100).round()}%',
            style: const TextStyle(color: Colors.white70)),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: const Color(0xFF2c8a89),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
