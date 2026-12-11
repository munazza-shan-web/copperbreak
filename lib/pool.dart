import 'dart:math' as math;
import 'dart:ui';

const tableWidth = 360.0;
const tableHeight = 680.0;
const ballRadius = 10.0;
const pockets = [
  Offset(0, 0),
  Offset(360, 0),
  Offset(0, 340),
  Offset(360, 340),
  Offset(0, 680),
  Offset(360, 680),
];

class Ball {
  Ball(this.number, this.position);

  final int number;
  Offset position;
  Offset velocity = Offset.zero;
  bool sunk = false;
}

class Drill {
  const Drill(this.title, this.description, this.shots, this.positions);

  final String title;
  final String description;
  final int shots;
  final List<Offset> positions;
}

const drills = [
  Drill('Corner Pocket', 'Sink one ball to get a feel for the cue.', 3, [
    Offset(68, 92),
  ]),
  Drill('Side Pocket', 'Try a shot across the table.', 4, [
    Offset(190, 340),
    Offset(288, 105),
  ]),
  Drill('Three Angles', 'Clear balls spread across both sides.', 5, [
    Offset(294, 92),
    Offset(78, 305),
    Offset(285, 515),
  ]),
  Drill('Traffic', 'Work around a tight cluster near the top rail.', 6, [
    Offset(164, 142),
    Offset(187, 145),
    Offset(179, 169),
    Offset(70, 240),
  ]),
  Drill('Long Table', 'Pick your angles from end to end.', 7, [
    Offset(75, 70),
    Offset(289, 89),
    Offset(188, 246),
    Offset(72, 486),
    Offset(291, 588),
  ]),
  Drill('Closing Time', 'Clear the final six-ball layout.', 8, [
    Offset(110, 99),
    Offset(181, 128),
    Offset(216, 184),
    Offset(285, 292),
    Offset(78, 408),
    Offset(251, 568),
  ]),
];

enum RackState { aiming, rolling, cleared, failed }

class PoolRack {
  PoolRack(this.drill) {
    final layout =
        drill?.positions ??
        [
          for (var row = 0; row < 5; row++)
            for (var column = 0; column <= row; column++)
              Offset(180 + (column - row / 2) * 21, 248 - row * 18.5),
        ];
    balls = [
      Ball(0, const Offset(180, 515)),
      for (var index = 0; index < layout.length; index++)
        Ball(index + 1, layout[index]),
    ];
    aimAt(layout.first);
  }

  final Drill? drill;
  late final List<Ball> balls;
  Ball get cue => balls.first;
  RackState state = RackState.aiming;
  int shots = 0;
  int scratches = 0;
  Offset direction = const Offset(0, -1);

  int get remaining => balls.skip(1).where((ball) => !ball.sunk).length;
  int? get shotsLeft =>
      drill == null ? null : math.max(0, drill!.shots - shots);

  void aimAt(Offset target) {
    final delta = target - cue.position;
    if (state == RackState.aiming && delta.distance > 2) {
      direction = delta / delta.distance;
    }
  }

  void rotate(double radians) {
    if (state != RackState.aiming) return;
    final angle = direction.direction + radians;
    direction = Offset(math.cos(angle), math.sin(angle));
  }

  void shoot(double power) {
    if (state != RackState.aiming) return;
    shots++;
    cue.velocity = direction * (140 + 1100 * power.clamp(0.0, 1.0));
    state = RackState.rolling;
  }

  double guideLength() {
    var length = 440.0;
    final origin = cue.position;
    if (direction.dx.abs() > 0.00001) {
      final wall = direction.dx > 0 ? tableWidth - ballRadius : ballRadius;
      length = math.min(length, (wall - origin.dx) / direction.dx);
    }
    if (direction.dy.abs() > 0.00001) {
      final wall = direction.dy > 0 ? tableHeight - ballRadius : ballRadius;
      length = math.min(length, (wall - origin.dy) / direction.dy);
    }
    for (final ball in balls.skip(1).where((ball) => !ball.sunk)) {
      final delta = ball.position - origin;
      final along = dot(delta, direction);
      final perpendicularSquared = delta.distanceSquared - along * along;
      const diameterSquared = 4 * ballRadius * ballRadius;
      if (along > 0 && perpendicularSquared <= diameterSquared) {
        final hit = along - math.sqrt(diameterSquared - perpendicularSquared);
        length = math.min(length, hit);
      }
    }
    return math.max(0, length);
  }

  void step(double seconds) {
    if (state != RackState.rolling) return;
    for (final ball in balls.where((ball) => !ball.sunk)) {
      ball.position += ball.velocity * seconds;
      final speed = ball.velocity.distance;
      ball.velocity = speed <= 12
          ? Offset.zero
          : ball.velocity * (math.max(0.0, speed - 155 * seconds) / speed);
      _checkRails(ball);
    }

    for (var first = 0; first < balls.length; first++) {
      final a = balls[first];
      if (a.sunk) continue;
      for (var second = first + 1; second < balls.length; second++) {
        final b = balls[second];
        if (!b.sunk) _collide(a, b);
      }
    }

    // Contact correction can push a ball into a pocket or cushion.
    for (final ball in balls.where((ball) => !ball.sunk)) {
      _checkRails(ball);
    }
    if (balls.every((ball) => ball.sunk || ball.velocity == Offset.zero)) {
      _finishShot();
    }
  }

  void _checkRails(Ball ball) {
    if (pockets.any((pocket) => (ball.position - pocket).distance < 23)) {
      ball.sunk = true;
      ball.velocity = Offset.zero;
      if (ball.number == 0) scratches++;
      return;
    }

    final x = ball.position.dx
        .clamp(ballRadius, tableWidth - ballRadius)
        .toDouble();
    final y = ball.position.dy
        .clamp(ballRadius, tableHeight - ballRadius)
        .toDouble();
    var vx = ball.velocity.dx;
    var vy = ball.velocity.dy;
    if (x != ball.position.dx && (x - ball.position.dx) * vx < 0) vx *= -0.80;
    if (y != ball.position.dy && (y - ball.position.dy) * vy < 0) vy *= -0.80;
    ball.position = Offset(x, y);
    ball.velocity = Offset(vx, vy);
  }

  void _collide(Ball a, Ball b) {
    final delta = b.position - a.position;
    final distance = delta.distance;
    const diameter = 2 * ballRadius;
    if (distance >= diameter) return;
    final normal = distance < 0.0001 ? const Offset(1, 0) : delta / distance;
    final correction = normal * ((diameter - distance) / 2);
    a.position -= correction;
    b.position += correction;
    final approach = dot(a.velocity - b.velocity, normal);
    if (approach <= 0) return;
    final impulse = normal * (approach * 0.96);
    a.velocity -= impulse;
    b.velocity += impulse;
  }

  void _finishShot() {
    if (remaining == 0) {
      state = RackState.cleared;
      return;
    }
    if (shotsLeft == 0) {
      state = RackState.failed;
      return;
    }
    state = RackState.aiming;
    if (!cue.sunk) return;
    for (var y = 515.0; y >= 35; y -= 24) {
      for (final x in [180.0, 145.0, 215.0, 110.0, 250.0, 75.0, 285.0]) {
        final candidate = Offset(x, y);
        if (balls
            .skip(1)
            .every(
              (ball) =>
                  ball.sunk ||
                  (ball.position - candidate).distance > 2 * ballRadius + 1,
            )) {
          cue.position = candidate;
          cue.sunk = false;
          aimAt(balls.skip(1).firstWhere((ball) => !ball.sunk).position);
          return;
        }
      }
    }
  }
}

double dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;
