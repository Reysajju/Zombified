/// Pure hero vitals: health, damage, invulnerability window, death.
/// No Flame/Flutter dependency - unit tested in test/unit/player_stats_test.
class PlayerStats {
  PlayerStats.full(this.maxHealth) : health = maxHealth;

  final double maxHealth;
  double health;

  double _invulnTimer = 0;
  int _deaths = 0;

  bool get isAlive => health > 0;
  bool get isInvulnerable => _invulnTimer > 0;
  int get deaths => _deaths;
  double get healthFraction => (health / maxHealth).clamp(0.0, 1.0);

  void update(double dt) {
    _invulnTimer = (_invulnTimer - dt).clamp(0, 10);
  }

  /// Applies [damage]; ignored while invulnerable. Returns whether damage
  /// landed (used by enemies to avoid consuming cooldowns on whiffs).
  bool takeDamage(double damage, {required double invulnWindow}) {
    if (!isAlive || _invulnTimer > 0 || damage <= 0) {
      return false;
    }
    health = (health - damage).clamp(0, maxHealth);
    _invulnTimer = invulnWindow;
    if (!isAlive) {
      _deaths++;
    }
    return true;
  }

  void heal(double amount) {
    if (!isAlive) return;
    health = (health + amount).clamp(0, maxHealth);
  }

  void fullRespawn() {
    health = maxHealth;
    _invulnTimer = 0;
  }
}
