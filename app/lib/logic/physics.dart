import 'dart:math';
import 'dart:ui' show Offset, Rect;

/// A small rigid-body world for a few dozen boxes: they fall, turn, pile up, and can be grabbed and
/// thrown. Sequential impulses with warm starting, after Erin Catto's Box2D Lite.
/// Lengths are logical pixels, times are seconds, y points down.
class Body {
  Body({required this.position, required double width, required double height, this.angle = 0})
      : half = Offset(width / 2, height / 2),
        inverseMass = 1 / (width * height),
        inverseInertia = 12 / (width * height * (width * width + height * height));

  /// Never moves: floors, walls and the things words land on.
  Body.fixed(Rect r)
      : position = r.center,
        half = Offset(r.width / 2, r.height / 2),
        angle = 0,
        inverseMass = 0,
        inverseInertia = 0;

  final Offset half;
  final double inverseMass, inverseInertia;
  Offset position, velocity = Offset.zero;
  double angle, spin = 0;

  /// Moves overlapping bodies apart without leaving any speed behind, which would keep a pile trembling.
  Offset _shift = Offset.zero;
  double _shiftSpin = 0;

  bool get isFixed => inverseMass == 0;

  Offset toLocal(Offset p) => _turn(p - position, -angle);
  Offset toWorld(Offset p) => position + _turn(p, angle);

  bool contains(Offset p, {double slack = 0}) {
    final l = toLocal(p);
    return l.dx.abs() <= half.dx + slack && l.dy.abs() <= half.dy + slack;
  }

  Offset _velocityAt(Offset r) => velocity + _crossSpin(spin, r);

  void _push(Offset impulse, Offset r) {
    velocity += impulse * inverseMass;
    spin += inverseInertia * _cross(r, impulse);
  }

  void _nudge(Offset impulse, Offset r) {
    _shift += impulse * inverseMass;
    _shiftSpin += inverseInertia * _cross(r, impulse);
  }
}

class World {
  World({this.friction = .55, this.bounce = .22});

  final double friction, bounce;
  final bodies = <Body>[];
  Offset gravity = const Offset(0, earth);

  /// One g. Lower than life-size, so falling words stay readable.
  static const earth = 2200.0;
  static const step = 1 / 120;
  static const _iterations = 10, _maxSpeed = 3200.0, _maxSpin = 22.0, _overlap = .4, _stiffness = .2;

  final _contacts = <(Body, Body), List<_Contact>>{};
  Body? _held;
  Offset _heldAt = Offset.zero, _target = Offset.zero;

  /// How long nothing has really moved.
  double _quiet = 0;
  bool get resting => _held == null && _quiet > .35;
  void wake() => _quiet = 0;

  Body? bodyAt(Offset p, {double slack = 5}) {
    for (final b in bodies.reversed) {
      if (!b.isFixed && b.contains(p, slack: slack)) return b;
    }
    return null;
  }

  bool grab(Offset p) {
    final b = bodyAt(p);
    if (b == null) return false;
    _held = b;
    _heldAt = b.toLocal(p);
    _target = p;
    wake();
    return true;
  }

  void drag(Offset p) => _target = p;

  /// The body keeps the speed of the finger, so it can be thrown.
  void release() {
    _held = null;
    wake();
  }

  void tick() {
    _findContacts();
    for (final b in bodies) {
      if (!b.isFixed) b.velocity += gravity * step;
    }
    for (final list in _contacts.values) {
      for (final c in list) {
        c.prepare(friction, bounce);
      }
    }
    // Only now: a kept impulse changes speeds, and would look like a hit to the contacts prepared later.
    for (final list in _contacts.values) {
      for (final c in list) {
        c.resume();
      }
    }
    for (var i = 0; i < _iterations; i++) {
      _pullHeld();
      for (final list in _contacts.values) {
        for (final c in list) {
          c.solve();
        }
      }
    }
    var moving = false;
    for (final b in bodies) {
      if (b.isFixed) continue;
      final speed = b.velocity.distance;
      if (speed > _maxSpeed) b.velocity *= _maxSpeed / speed;
      b
        ..velocity *= .997
        ..spin = (b.spin * .99).clamp(-_maxSpin, _maxSpin)
        ..position += (b.velocity + b._shift) * step
        ..angle += (b.spin + b._shiftSpin) * step
        .._shift = Offset.zero
        .._shiftSpin = 0;
      moving = moving || speed > 9 || b.spin.abs() > .12;
    }
    _quiet = moving ? 0 : _quiet + step;
  }

  void _findContacts() {
    for (var i = 0; i < bodies.length; i++) {
      for (var j = i + 1; j < bodies.length; j++) {
        final a = bodies[i], b = bodies[j], key = (a, b);
        if (a.isFixed && b.isFixed) continue;
        final found = _collide(a, b);
        if (found.isEmpty) {
          _contacts.remove(key);
          continue;
        }
        // The same corner keeps its impulse from the last step: that is what keeps a pile still.
        for (final old in _contacts[key] ?? const <_Contact>[]) {
          for (final c in found) {
            if ((c.point - old.point).distanceSquared < 25 && _dot(c.normal, old.normal) > .95) {
              c
                ..normalImpulse = old.normalImpulse
                ..tangentImpulse = old.tangentImpulse;
              break;
            }
          }
        }
        _contacts[key] = found;
      }
    }
  }

  void _pullHeld() {
    final b = _held;
    if (b == null) return;
    final r = _turn(_heldAt, b.angle);
    var want = (_target - b.position - r) * 22;
    if (want.distance > _maxSpeed) want *= _maxSpeed / want.distance;
    final gap = want - b._velocityAt(r);
    final kx = b.inverseMass + b.inverseInertia * r.dy * r.dy, ky = b.inverseMass + b.inverseInertia * r.dx * r.dx, kxy = -b.inverseInertia * r.dx * r.dy;
    final det = kx * ky - kxy * kxy;
    // Softer than a contact, so a held word pushes the others instead of passing through them.
    b._push(Offset((ky * gap.dx - kxy * gap.dy) / det, (kx * gap.dy - kxy * gap.dx) / det) * .35, r);
  }
}

class _Contact {
  _Contact(this.a, this.b, this.point, this.normal, this.separation);
  final Body a, b;

  /// [normal] points from [a] to [b].
  final Offset point, normal;
  final double separation;
  double normalImpulse = 0, tangentImpulse = 0;
  late Offset _ra, _rb, _tangent;
  late double _normalMass, _tangentMass, _rebound, _apart, _friction;
  double _apartImpulse = 0;

  void prepare(double friction, double bounce) {
    _friction = friction;
    _ra = point - a.position;
    _rb = point - b.position;
    _tangent = Offset(-normal.dy, normal.dx);
    double mass(Offset axis) {
      final ca = _cross(_ra, axis), cb = _cross(_rb, axis);
      return 1 / (a.inverseMass + b.inverseMass + a.inverseInertia * ca * ca + b.inverseInertia * cb * cb);
    }

    _normalMass = mass(normal);
    _tangentMass = mass(_tangent);
    final closing = -_dot(_gap, normal);
    _rebound = closing > 140 ? closing * bounce : 0;
    _apart = World._stiffness / World.step * max(0, -separation - World._overlap);
  }

  void resume() => _apply(normal * normalImpulse + _tangent * tangentImpulse);

  Offset get _gap => b._velocityAt(_rb) - a._velocityAt(_ra);

  void _apply(Offset impulse) {
    a._push(-impulse, _ra);
    b._push(impulse, _rb);
  }

  void solve() {
    final before = normalImpulse;
    normalImpulse = max(0, before + _normalMass * (_rebound - _dot(_gap, normal)));
    _apply(normal * (normalImpulse - before));

    final limit = _friction * normalImpulse, slid = tangentImpulse;
    tangentImpulse = (slid - _tangentMass * _dot(_gap, _tangent)).clamp(-limit, limit);
    _apply(_tangent * (tangentImpulse - slid));

    if (_apart == 0) return;
    final shift = b._shift + _crossSpin(b._shiftSpin, _rb) - a._shift - _crossSpin(a._shiftSpin, _ra), pushed = _apartImpulse;
    _apartImpulse = max(0, pushed + _normalMass * (_apart - _dot(shift, normal)));
    a._nudge(-normal * (_apartImpulse - pushed), _ra);
    b._nudge(normal * (_apartImpulse - pushed), _rb);
  }
}

double _dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;
double _cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;
Offset _crossSpin(double w, Offset r) => Offset(-w * r.dy, w * r.dx);

Offset _turn(Offset v, double angle) {
  final c = cos(angle), s = sin(angle);
  return Offset(c * v.dx - s * v.dy, s * v.dx + c * v.dy);
}

/// Up to two contact points between two boxes: the side with the least overlap is the reference,
/// and the facing side of the other box is clipped against it.
List<_Contact> _collide(Body a, Body b) {
  final reach = a.half.distance + b.half.distance, d = b.position - a.position;
  if (!a.isFixed && !b.isFixed && d.distanceSquared > reach * reach) return const [];

  final ax = _turn(const Offset(1, 0), a.angle), bx = _turn(const Offset(1, 0), b.angle);
  final ay = Offset(-ax.dy, ax.dx), by = Offset(-bx.dy, bx.dx);
  double extent(Body o, Offset ox, Offset oy, Offset axis) => o.half.dx * _dot(ox, axis).abs() + o.half.dy * _dot(oy, axis).abs();

  var best = double.negativeInfinity, side = 0;
  final axes = [ax, ay, bx, by];
  for (var i = 0; i < 4; i++) {
    final gap = _dot(d, axes[i]).abs() - extent(a, ax, ay, axes[i]) - extent(b, bx, by, axes[i]);
    if (gap > 0) return const [];
    // A little preference for the earlier axis, so the choice does not flicker between steps.
    if (i == 0 || gap > best * .95 + .1) {
      best = gap;
      side = i;
    }
  }

  final normal = _dot(d, axes[side]) < 0 ? -axes[side] : axes[side], fromA = side < 2;
  final reference = fromA ? a : b, other = fromA ? b : a, out = fromA ? normal : -normal;
  final along = axes[side.isEven ? side + 1 : side - 1];
  final deep = side.isEven ? reference.half.dx : reference.half.dy, wide = side.isEven ? reference.half.dy : reference.half.dx;

  // The side of the other box that faces the reference side the most.
  final ox = fromA ? bx : ax, oy = fromA ? by : ay, nx = _dot(out, ox), ny = _dot(out, oy);
  final (Offset p, Offset q) = nx.abs() > ny.abs()
      ? (ox * (nx > 0 ? -other.half.dx : other.half.dx) + oy * other.half.dy, ox * (nx > 0 ? -other.half.dx : other.half.dx) - oy * other.half.dy)
      : (oy * (ny > 0 ? -other.half.dy : other.half.dy) + ox * other.half.dx, oy * (ny > 0 ? -other.half.dy : other.half.dy) - ox * other.half.dx);
  var from = other.position + p - reference.position, to = other.position + q - reference.position;

  for (final way in const [1.0, -1.0]) {
    final s = _dot(from, along) * way - wide, e = _dot(to, along) * way - wide;
    if (s > 0 && e > 0) return const [];
    if (s > 0) from = from + (to - from) * (s / (s - e));
    if (e > 0) to = to + (from - to) * (e / (e - s));
  }

  return [
    for (final v in [from, to])
      if (_dot(v, out) - deep case final gap when gap <= 0) _Contact(a, b, reference.position + v - out * gap, normal, gap),
  ];
}
