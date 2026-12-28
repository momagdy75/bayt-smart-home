import 'package:flutter/material.dart';

import '../domain/devices.dart';
import '../domain/home_controller.dart';
import '../l10n/strings.dart';

const ink = Color(0xFF2B2140);
const plaster = Color(0xFFF7F1EA);
const saffron = Color(0xFFF2A93B);
const plum = Color(0xFF6A4C93);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.home, required this.onToggleLanguage});

  final HomeController home;
  final VoidCallback onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: home,
          builder: (context, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s('app'),
                                style: const TextStyle(
                                    fontSize: 34,
                                    height: 1.3,
                                    fontWeight: FontWeight.w700)),
                            Text(s('subtitle'),
                                style: TextStyle(color: ink.withAlpha(170))),
                          ],
                        ),
                      ),
                      TextButton(onPressed: onToggleLanguage, child: Text(s('language'))),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => home.runScene(arriveScene),
                          icon: const Icon(Icons.wb_sunny_outlined),
                          label: Text(s('arrive')),
                          style: FilledButton.styleFrom(
                              backgroundColor: saffron, foregroundColor: ink),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => home.runScene(sleepScene),
                          icon: const Icon(Icons.nightlight_outlined),
                          label: Text(s('sleep')),
                          style: FilledButton.styleFrom(backgroundColor: ink),
                        ),
                      ),
                    ],
                  ),
                  for (final room in Room.values) ...[
                    _Heading(s.room(room)),
                    for (final device in home.inRoom(room))
                      _DeviceRow(
                          key: ValueKey(device.id), device: device, onCommand: home.send),
                  ],
                  _Heading(s('automations')),
                  for (final rule in home.engine.automations)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(s(rule.id), style: const TextStyle(fontSize: 15)),
                      subtitle: home.lastFired == rule.id
                          ? Text(s('lastFired'), style: const TextStyle(color: plum))
                          : null,
                      value: !home.disabled.contains(rule.id),
                      onChanged: (value) => home.setAutomationEnabled(rule.id, value),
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

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 8),
        child:
            Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      );
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({super.key, required this.device, required this.onCommand});

  final Device device;
  final ValueChanged<Command> onCommand;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final (min, max) = device.range;
    final active = device.on && device.kind != DeviceKind.thermometer;
    final status = switch (device.kind) {
      DeviceKind.motion => s(device.on ? 'detected' : 'clear'),
      DeviceKind.thermometer => s.level(device),
      _ => device.on ? s.level(device) : s('off'),
    };
    final showSlider =
        device.kind == DeviceKind.thermometer || (device.on && !device.isSensor);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 10, 8),
      decoration: BoxDecoration(
        color: active ? Colors.white : Colors.white.withAlpha(110),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(_icon, color: active ? plum : ink.withAlpha(120)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(s.kind(device.kind),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              ),
              Text(status, style: TextStyle(color: ink.withAlpha(180))),
              const SizedBox(width: 6),
              if (device.kind != DeviceKind.thermometer)
                Switch(
                  value: device.on,
                  onChanged: (value) => onCommand(Command(device.id, on: value)),
                )
              else
                const SizedBox(height: 48),
            ],
          ),
          if (showSlider)
            Slider(
              value: device.level.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              label: s.level(device),
              onChanged: (value) => onCommand(Command(device.id, level: value.round())),
            ),
        ],
      ),
    );
  }

  IconData get _icon => switch (device.kind) {
        DeviceKind.light => Icons.lightbulb_outline,
        DeviceKind.climate => Icons.ac_unit,
        DeviceKind.shutter => Icons.blinds_outlined,
        DeviceKind.motion => Icons.directions_walk,
        DeviceKind.thermometer => Icons.thermostat,
      };
}
