import 'package:flutter/material.dart';

import '../../game/data/models.dart';

/// Level briefing card before the mission starts.
class BriefingScreen extends StatelessWidget {
  const BriefingScreen({required this.level, super.key});

  final LevelDef level;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0d1119),
      body: SafeArea(
        child: Center(
          child: Card(
            color: const Color(0xFF141a24),
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LEVEL ${level.index}',
                    style: const TextStyle(color: Color(0xFF2c8a89), letterSpacing: 3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    level.displayName,
                    style: const TextStyle(
                        color: Color(0xFFf5c542), fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 520,
                    child: Text(
                      level.briefing,
                      style: const TextStyle(color: Colors.white70, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('OBJECTIVES',
                      style: TextStyle(color: Color(0xFF2c8a89), letterSpacing: 2, fontSize: 12)),
                  const SizedBox(height: 6),
                  ...level.objectives.map((o) => Row(
                        children: [
                          const Icon(Icons.flag, color: Color(0xFFf5c542), size: 14),
                          const SizedBox(width: 8),
                          Expanded(child: Text(o.text, style: const TextStyle(color: Colors.white70))),
                        ],
                      )),
                  const Divider(height: 32, color: Color(0xFF22303c)),
                  const Text('CONTROLS',
                      style: TextStyle(color: Color(0xFF2c8a89), letterSpacing: 2, fontSize: 12)),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 520,
                    child: Text(
                      'Left stick: move - JUMP: jump - FIRE: hold to shoot\n'
                      'RELOAD: pistol mag is 8 rounds - INTERACT: use at the exit\n'
                      'Keyboard (dev): WASD/arrows + Space, J fire, R reload, E interact, P pause',
                      style: const TextStyle(color: Colors.white60, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('BACK'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1d6a6a), foregroundColor: Colors.white),
                        onPressed: () =>
                            Navigator.of(context).pushReplacementNamed('/game'),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                          child: Text('LAUNCH MISSION', style: TextStyle(letterSpacing: 2)),
                        ),
                      ),
                    ],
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
