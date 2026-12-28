import 'package:flutter/foundation.dart';

import 'automation.dart';
import 'devices.dart';

class HomeController extends ChangeNotifier {
  HomeController({List<Device>? devices, List<Automation>? automations})
      : _devices = {for (final d in devices ?? demoDevices) d.id: d},
        engine = AutomationEngine(automations ?? demoAutomations) {
    engine.prime(_devices);
  }

  /// Rules can trigger other rules. The limit stops two rules that undo each
  /// other from looping forever.
  static const maxCascade = 8;

  final Map<String, Device> _devices;
  final AutomationEngine engine;
  final Set<String> disabled = {};
  String? lastFired;

  Iterable<Device> get devices => _devices.values;
  Iterable<Device> inRoom(Room room) => devices.where((d) => d.room == room);
  Device operator [](String id) => _devices[id]!;

  void send(Command command) {
    _apply(command);
    for (var depth = 0; depth < maxCascade; depth++) {
      final fired = engine.evaluate(_devices, disabled: disabled);
      if (fired.isEmpty) break;
      for (final rule in fired) {
        lastFired = rule.id;
        rule.then.forEach(_apply);
      }
    }
    notifyListeners();
  }

  void runScene(List<Command> scene) => scene.forEach(send);

  void setAutomationEnabled(String id, bool enabled) {
    enabled ? disabled.remove(id) : disabled.add(id);
    notifyListeners();
  }

  void _apply(Command command) {
    final device = _devices[command.deviceId];
    if (device == null) return;
    _devices[device.id] = device.copyWith(on: command.on, level: command.level);
  }
}

const demoDevices = [
  Device(
      id: 'living.light', kind: DeviceKind.light, room: Room.living, on: true, level: 70),
  Device(id: 'living.climate', kind: DeviceKind.climate, room: Room.living, level: 24),
  Device(
      id: 'living.shutter',
      kind: DeviceKind.shutter,
      room: Room.living,
      on: true,
      level: 80),
  Device(
      id: 'living.temp',
      kind: DeviceKind.thermometer,
      room: Room.living,
      on: true,
      level: 26),
  Device(id: 'bedroom.light', kind: DeviceKind.light, room: Room.bedroom, level: 30),
  Device(
      id: 'bedroom.climate',
      kind: DeviceKind.climate,
      room: Room.bedroom,
      on: true,
      level: 22),
  Device(id: 'bedroom.motion', kind: DeviceKind.motion, room: Room.bedroom),
  Device(id: 'kitchen.light', kind: DeviceKind.light, room: Room.kitchen, level: 90),
  Device(id: 'kitchen.motion', kind: DeviceKind.motion, room: Room.kitchen),
];

const demoAutomations = [
  Automation(
    id: 'coolDown',
    when: LevelAbove('living.temp', 28),
    then: [
      Command('living.climate', on: true, level: 23),
      Command('living.shutter', on: true, level: 20),
    ],
  ),
  Automation(
    id: 'kitchenMotion',
    when: IsOn('kitchen.motion'),
    then: [Command('kitchen.light', on: true, level: 90)],
  ),
  Automation(
    id: 'nightLight',
    when: AllOf([IsOn('bedroom.motion'), IsOn('living.light', value: false)]),
    then: [Command('bedroom.light', on: true, level: 10)],
  ),
];

const sleepScene = [
  Command('living.light', on: false),
  Command('kitchen.light', on: false),
  Command('bedroom.light', on: false),
  Command('living.shutter', on: false, level: 0),
  Command('bedroom.climate', on: true, level: 24),
];

const arriveScene = [
  Command('living.light', on: true, level: 80),
  Command('living.climate', on: true, level: 23),
  Command('living.shutter', on: true, level: 70),
];
