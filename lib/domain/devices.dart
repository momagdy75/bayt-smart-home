import 'package:flutter/foundation.dart';

enum Room { living, bedroom, kitchen }

enum DeviceKind { light, climate, shutter, motion, thermometer }

@immutable
class Device {
  const Device({
    required this.id,
    required this.kind,
    required this.room,
    this.on = false,
    this.level = 0,
  });

  final String id;
  final DeviceKind kind;
  final Room room;
  final bool on;

  /// Brightness %, target °C, shutter opening % or measured °C, by [kind].
  final int level;

  bool get isSensor => kind == DeviceKind.motion || kind == DeviceKind.thermometer;

  (int, int) get range => switch (kind) {
        DeviceKind.climate => (16, 30),
        DeviceKind.thermometer => (-10, 50),
        _ => (0, 100),
      };

  Device copyWith({bool? on, int? level}) => Device(
        id: id,
        kind: kind,
        room: room,
        on: on ?? this.on,
        level: (level ?? this.level).clamp(range.$1, range.$2),
      );

  @override
  bool operator ==(Object other) =>
      other is Device && other.id == id && other.on == on && other.level == level;

  @override
  int get hashCode => Object.hash(id, on, level);
}

/// A requested change. Fields left null stay as they are.
@immutable
class Command {
  const Command(this.deviceId, {this.on, this.level});
  final String deviceId;
  final bool? on;
  final int? level;
}
