import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/order.dart';

enum OrderStage { cooking, packed, onTheWay, delivered }

/// Plays an order from the kitchen to the door in about a minute.
///
/// There is no real kitchen or rider behind the app, so the whole wait is
/// squeezed into [_playTime].
class OrderTracker extends ChangeNotifier {
  OrderTracker(this.order) {
    _timer = Timer.periodic(_tick, (_) => _advance());
  }

  static const _tick = Duration(milliseconds: 100);
  static const _playTime = Duration(seconds: 60);

  static const _packedBefore = Duration(minutes: 18);
  static const _leavesBefore = Duration(minutes: 14);

  // How far through the simulation each stage starts.
  static const _packedFrom = .3;
  static const _leavesFrom = .42;

  final Order order;
  late final Timer _timer;
  int _ticks = 0;

  double get _progress =>
      _ticks * _tick.inMilliseconds / _playTime.inMilliseconds;

  void _advance() {
    _ticks++;
    if (_progress >= 1) _timer.cancel();
    notifyListeners();
  }

  OrderStage get stage => switch (_progress) {
    >= 1 => OrderStage.delivered,
    >= _leavesFrom => OrderStage.onTheWay,
    >= _packedFrom => OrderStage.packed,
    _ => OrderStage.cooking,
  };

  /// How much of the ride is done, from 0 at the restaurant to 1 at the door.
  double get ride =>
      ((_progress - _leavesFrom) / (1 - _leavesFrom)).clamp(0.0, 1.0);

  int get minutesAway => ((1 - ride) * _leavesBefore.inMinutes).ceil();

  /// When [stage] starts, in the order's own time.
  DateTime startOf(OrderStage stage) => switch (stage) {
    OrderStage.cooking => order.placedAt,
    OrderStage.packed => order.arrivesAt.subtract(_packedBefore),
    OrderStage.onTheWay => order.arrivesAt.subtract(_leavesBefore),
    OrderStage.delivered => order.arrivesAt,
  };

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
