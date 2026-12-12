/// Central tuning constants for Paposh Zombie.
///
/// Everything gameplay-critical is data-driven via JSON (assets/data), these
/// constants cover engine-level tuning that does not change per level.
class GameConfig {
  GameConfig._();

  /// World units per grid tile (matches tile art size).
  static const double tile = 32;

  /// Fixed internal resolution of the game camera (16:9 landscape).
  static const double cameraW = 960;
  static const double cameraH = 540;

  // ---- player physics ----
  static const double gravity = 1900;
  static const double maxFallSpeed = 900;
  static const double runSpeed = 210;
  static const double runAccel = 1600;
  static const double groundFriction = 1400;
  static const double airAccel = 900;
  static const double airFriction = 250;
  static const double jumpStrength = 640;
  static const double airControl = 0.75;
  /// Grace period (seconds) after leaving a ledge where a jump still counts.
  static const double coyoteTime = 0.09;
  /// A jump press is remembered for this long before landing.
  static const double jumpBuffer = 0.12;
  /// Post-damage invulnerability window.
  static const double hurtInvuln = 1.1;
  /// Hit pushback on the hero.
  static const double knockback = 180;

  // ---- combat ----
  static const double bulletGravity = 0;
  static const double muzzleFlashTime = 0.06;

  // ---- world limits ----
  static const double killFloorY = 2000;

  // ---- spawner ----
  /// Zombies activate when the camera right edge gets within this distance.
  static const double spawnAhead = 960;

  // ---- camera ----
  static const double cameraMaxSpeed = 220;
  static const double cameraShakeSmall = 3.0;
  static const double cameraShakeBig = 8.0;
}
