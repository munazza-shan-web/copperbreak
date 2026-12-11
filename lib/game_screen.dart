import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'pool.dart';

const copper = Color(0xffefaa73);

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.drillIndex});
  final int? drillIndex;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const tickSeconds = 1 / 240;
  late final Ticker ticker;
  late int? drillIndex = widget.drillIndex;
  Drill? get drill => drillIndex == null ? null : drills[drillIndex!];
  late PoolRack rack = PoolRack(drill);
  Duration previous = Duration.zero;
  double accumulator = 0;
  double power = 0.58;

  @override
  void initState() {
    super.initState();
    ticker = createTicker(_tick);
  }

  void _tick(Duration elapsed) {
    accumulator += math.min(0.05, (elapsed - previous).inMicroseconds / 1e6);
    previous = elapsed;
    while (accumulator >= tickSeconds && rack.state == RackState.rolling) {
      rack.step(tickSeconds);
      accumulator -= tickSeconds;
    }
    if (rack.state != RackState.rolling) ticker.stop();
    setState(() {});
  }

  void _shoot() {
    rack.shoot(power);
    if (rack.state != RackState.rolling) return;
    previous = Duration.zero;
    accumulator = 0;
    ticker.start();
    setState(() {});
  }

  void _reset({bool advance = false}) {
    ticker.stop();
    setState(() {
      if (advance) drillIndex = drillIndex! + 1;
      rack = PoolRack(drill);
      power = 0.58;
    });
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aiming = rack.state == RackState.aiming;
    final cleared = rack.state == RackState.cleared;
    final finished = cleared || rack.state == RackState.failed;
    final next =
        cleared && drillIndex != null && drillIndex! + 1 < drills.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(drill?.title ?? 'Free Play'),
        actions: [
          IconButton(
            tooltip: 'Restart rack',
            onPressed: () => _reset(),
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 9),
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      _Stat('Balls left', rack.remaining),
                      _Stat(
                        rack.shotsLeft == null ? 'Shots' : 'Shots left',
                        rack.shotsLeft ?? rack.shots,
                      ),
                      _Stat('Scratches', rack.scratches),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 408 / 728,
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final scale = box.maxWidth / 408;
                            void aim(Offset local) {
                              if (aiming)
                                setState(
                                  () => rack.aimAt(
                                    local / scale - const Offset(24, 24),
                                  ),
                                );
                            }

                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTapDown: (event) =>
                                      aim(event.localPosition),
                                  onPanStart: (event) =>
                                      aim(event.localPosition),
                                  onPanUpdate: (event) =>
                                      aim(event.localPosition),
                                  child: CustomPaint(
                                    painter: _PoolPainter(rack, power),
                                  ),
                                ),
                                if (finished)
                                  Center(
                                    child: Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              cleared
                                                  ? 'Rack cleared'
                                                  : 'Out of shots',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge,
                                            ),
                                            Text('${rack.shots} shots taken'),
                                            const SizedBox(height: 8),
                                            FilledButton(
                                              onPressed: () =>
                                                  _reset(advance: next),
                                              child: Text(
                                                next
                                                    ? 'Next challenge'
                                                    : 'Play again',
                                              ),
                                            ),
                                            if (next)
                                              TextButton(
                                                onPressed: () => _reset(),
                                                child: const Text(
                                                  'Replay challenge',
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Text(switch (rack.state) {
                    RackState.aiming => 'Tap or drag on the table to aim',
                    RackState.rolling => 'Balls in motion',
                    RackState.cleared => 'All target balls pocketed',
                    RackState.failed => 'Try the layout again',
                  }, textAlign: TextAlign.center),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Rotate aim counterclockwise',
                        onPressed: aiming
                            ? () => setState(() => rack.rotate(-0.01745))
                            : null,
                        icon: const Icon(Icons.rotate_left),
                      ),
                      IconButton(
                        tooltip: 'Rotate aim clockwise',
                        onPressed: aiming
                            ? () => setState(() => rack.rotate(0.01745))
                            : null,
                        icon: const Icon(Icons.rotate_right),
                      ),
                      Expanded(
                        child: Slider(
                          value: power,
                          semanticFormatterCallback: (value) =>
                              'Power ${(value * 100).round()} percent',
                          onChanged: aiming
                              ? (value) => setState(() => power = value)
                              : null,
                        ),
                      ),
                      FilledButton(
                        onPressed: aiming ? _shoot : null,
                        child: const Text('Shoot'),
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

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff192838),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text('$label  $value', style: const TextStyle(color: copper)),
      ),
    );
  }
}

class _PoolPainter extends CustomPainter {
  _PoolPainter(this.rack, this.power);
  final PoolRack rack;
  final double power;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 408);
    canvas.translate(24, 24);
    final outer = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-21, -21, 402, 722),
      const Radius.circular(27),
    );
    canvas.drawRRect(outer, Paint()..color = const Color(0xff2e1c1c));
    canvas.drawRRect(
      outer.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = copper,
    );
    canvas.drawRRect(
      outer.deflate(8),
      Paint()..color = const Color(0xff794831),
    );

    final felt = const Rect.fromLTWH(0, 0, tableWidth, tableHeight);
    canvas.drawRRect(
      RRect.fromRectAndRadius(felt.inflate(4), const Radius.circular(11)),
      Paint()..color = const Color(0xff122e3c),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(felt, const Radius.circular(8)),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.25, -0.45),
          radius: 1,
          colors: [Color(0xff357589), Color(0xff204658)],
        ).createShader(felt),
    );

    final markerPaint = Paint()..color = const Color(0xffd4a07e);
    for (final y in [85.0, 170.0, 255.0, 425.0, 510.0, 595.0]) {
      canvas.drawCircle(Offset(-11, y), 2.1, markerPaint);
      canvas.drawCircle(Offset(371, y), 2.1, markerPaint);
    }
    for (final x in [90.0, 180.0, 270.0]) {
      canvas.drawCircle(Offset(x, -11), 2.1, markerPaint);
      canvas.drawCircle(Offset(x, 691), 2.1, markerPaint);
    }
    for (final pocket in pockets) {
      canvas.drawCircle(pocket, 18, Paint()..color = const Color(0xffad7856));
      canvas.drawCircle(pocket, 15.5, Paint()..color = const Color(0xff0a121b));
      canvas.drawArc(
        Rect.fromCircle(center: pocket, radius: 13),
        0.3,
        2.5,
        false,
        Paint()
          ..color = const Color(0xff243141)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    if (rack.state == RackState.aiming) _drawAim(canvas);
    for (final ball in rack.balls.where((ball) => !ball.sunk)) {
      _drawBall(canvas, ball);
    }
    canvas.restore();
  }

  void _drawAim(Canvas canvas) {
    final origin = rack.cue.position;
    final direction = rack.direction;
    final length = rack.guideLength();
    final guide = Paint()
      ..color = const Color(0xffd6edf0).withValues(alpha: 0.66);
    for (var d = 16.0; d < length; d += 10) {
      canvas.drawCircle(origin + direction * d, 1.7, guide);
    }
    if (length > 11) {
      canvas.drawCircle(
        origin + direction * length,
        ballRadius,
        guide
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
    final tip = origin - direction * (15 + power * 12);
    final tail = tip - direction * 122;
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(-18, -18, 396, 716));
    canvas.drawLine(
      tail,
      tip,
      Paint()
        ..color = const Color(0xff422517)
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      tail + direction * 15,
      tip,
      Paint()
        ..color = copper
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      tip - direction * 7,
      tip,
      Paint()
        ..color = const Color(0xffe9e6dd)
        ..strokeWidth = 4,
    );
    canvas.restore();
  }

  static const colors = [
    Color(0xffeeb951),
    Color(0xff498bf0),
    Color(0xffec605b),
    Color(0xffa272da),
    Color(0xffe3823e),
    Color(0xff58aa77),
    Color(0xffa64062),
    Color(0xff293044),
  ];

  void _drawBall(Canvas canvas, Ball ball) {
    final position = ball.position;
    final bounds = Rect.fromCircle(center: position, radius: ballRadius);
    const white = Color(0xfffcf8e8);
    final color = ball.number == 0
        ? white
        : colors[(ball.number - 1) % colors.length];
    final stripe = ball.number > 8;
    canvas.drawCircle(
      position + const Offset(1.3, 2.3),
      10.5,
      Paint()..color = const Color(0x6609161d),
    );
    canvas.drawCircle(
      position,
      ballRadius,
      Paint()..color = stripe ? white : color,
    );
    if (stripe) {
      canvas.save();
      canvas.clipPath(Path()..addOval(bounds));
      canvas.drawRect(
        Rect.fromCenter(center: position, width: 22, height: 10),
        Paint()..color = color,
      );
      canvas.restore();
    }
    canvas.drawCircle(
      position,
      ballRadius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.45, -0.6),
          radius: 1,
          colors: [Color(0x80ffffff), Color(0x00000000), Color(0x76000000)],
          stops: [0, 0.45, 1],
        ).createShader(bounds),
    );
    if (ball.number == 0) return;
    canvas.drawCircle(position, 5.4, Paint()..color = white);
    final number = TextPainter(
      text: TextSpan(
        text: '${ball.number}',
        style: const TextStyle(
          color: Color(0xff101b2a),
          fontSize: 6.8,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    number.paint(
      canvas,
      position - Offset(number.width / 2, number.height / 2),
    );
    number.dispose();
  }

  @override
  bool shouldRepaint(covariant _PoolPainter oldDelegate) => true;
}
