import 'devices.dart';

/// A condition over the state of the house.
sealed class Condition {
  const Condition();
  bool holds(Map<String, Device> devices);
}

class IsOn extends Condition {
  const IsOn(this.deviceId, {this.value = true});
  final String deviceId;
  final bool value;
  @override
  bool holds(Map<String, Device> devices) => devices[deviceId]?.on == value;
}

class LevelAbove extends Condition {
  const LevelAbove(this.deviceId, this.threshold);
  final String deviceId;
  final int threshold;
  @override
  bool holds(Map<String, Device> devices) =>
      (devices[deviceId]?.level ?? threshold) > threshold;
}

class AllOf extends Condition {
  const AllOf(this.conditions);
  final List<Condition> conditions;
  @override
  bool holds(Map<String, Device> devices) => conditions.every((c) => c.holds(devices));
}

class Automation {
  const Automation({required this.id, required this.when, required this.then});
  final String id;
  final Condition when;
  final List<Command> then;
}

/// Edge-triggered rule engine.
///
/// A rule fires when its condition *becomes* true, not on every update while it
/// stays true, so turning a light off by hand is not undone by the same rule.
class AutomationEngine {
  AutomationEngine(this.automations);

  final List<Automation> automations;
  final Map<String, bool> _previous = {};

  /// Records the starting state so rules that already hold don't fire at launch.
  void prime(Map<String, Device> devices) {
    for (final rule in automations) {
      _previous[rule.id] = rule.when.holds(devices);
    }
  }

  List<Automation> evaluate(Map<String, Device> devices,
      {Set<String> disabled = const {}}) {
    final fired = <Automation>[];
    for (final rule in automations) {
      final now = rule.when.holds(devices);
      if (now && _previous[rule.id] != true && !disabled.contains(rule.id)) {
        fired.add(rule);
      }
      _previous[rule.id] = now;
    }
    return fired;
  }
}
