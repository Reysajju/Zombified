import 'package:flutter/material.dart';

import '../../core/save/save_service.dart';
import '../../game/game_session.dart';

/// Mission results: star rating, rewards, and next steps.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
    final stars = args['stars'] as int;
    final session = args['session'] as GameSession;
    final reward = args['reward'] as LevelReward?;

    return Scaffold(
      backgroundColor: const Color(0xFF0d1119),
      body: SafeArea(
        child: Center(
          child: Card(
            color: const Color(0xFF12241a),
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('MISSION REPORT',
                      style: TextStyle(
                          color: Color(0xFF3fae60),
                          letterSpacing: 3,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text('Level 1 - Outbreak Streets: The Beginning',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 18),
                  Row(
                    children: List.generate(3, (i) {
                      return Image.asset(
                        i < stars
                            ? 'assets/images/ui/star.png'
                            : 'assets/images/ui/star_empty.png',
                        width: 52,
                        height: 52,
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  _row('Kills', '${session.kills}'),
                  _row('Coins collected', '${session.coins} / ${session.coinTotal}'),
                  _row('Deaths', '${session.deaths}'),
                  _row('Time', '${session.elapsed.toStringAsFixed(0)}s'),
                  if (reward != null) ...[
                    const Divider(color: Color(0xFF22303c), height: 28),
                    _row('Coins earned', '+${reward.coins.round()}'),
                    _row('XP earned', '+${reward.xp.round()}'),
                    if (!reward.firstCompletion)
                      const Text(
                        '(replay: star bonus only, no double rewards)',
                        style: TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1d6a6a)),
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('BACK TO MENU', style: TextStyle(letterSpacing: 2)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value,
              style: const TextStyle(
                  color: Color(0xFFf5c542), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
