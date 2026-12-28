import 'package:bayt/domain/automation.dart';
import 'package:bayt/domain/devices.dart';
import 'package:bayt/domain/home_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HomeController home;
  setUp(() => home = HomeController());

  test('heat turns on the air conditioner and lowers the shutter', () {
    home.send(const Command('living.temp', level: 31));
    expect(home['living.climate'].on, isTrue);
    expect(home['living.climate'].level, 23);
    expect(home['living.shutter'].level, 20);
    expect(home.lastFired, 'coolDown');
  });

  test('a rule does not fight a manual change while its condition still holds', () {
    home.send(const Command('kitchen.motion', on: true));
    expect(home['kitchen.light'].on, isTrue);
    home.send(const Command('kitchen.light', on: false));
    expect(home['kitchen.light'].on, isFalse);
  });

  test('a rule fires again after its condition clears', () {
    home.send(const Command('kitchen.motion', on: true));
    home.send(const Command('kitchen.light', on: false));
    home.send(const Command('kitchen.motion', on: false));
    home.send(const Command('kitchen.motion', on: true));
    expect(home['kitchen.light'].on, isTrue);
  });

  test('compound conditions need every part', () {
    home.send(const Command('bedroom.motion', on: true));
    expect(home['bedroom.light'].on, isFalse);
    home.send(const Command('living.light', on: false));
    expect(home['bedroom.light'].on, isTrue);
    expect(home['bedroom.light'].level, 10);
  });

  test('disabled rules stay quiet', () {
    home.setAutomationEnabled('kitchenMotion', false);
    home.send(const Command('kitchen.motion', on: true));
    expect(home['kitchen.light'].on, isFalse);
  });

  test('two rules that undo each other cannot hang the app', () {
    final loop = HomeController(
      devices: const [Device(id: 'a', kind: DeviceKind.light, room: Room.living)],
      automations: const [
        Automation(id: 'x', when: IsOn('a'), then: [Command('a', on: false)]),
        Automation(
            id: 'y', when: IsOn('a', value: false), then: [Command('a', on: true)]),
      ],
    );
    loop.send(const Command('a', on: true));
    expect(loop.lastFired, isNotNull);
  });

  test('levels are clamped to what the device supports', () {
    home.send(const Command('living.climate', level: 99));
    expect(home['living.climate'].level, 30);
  });
}
