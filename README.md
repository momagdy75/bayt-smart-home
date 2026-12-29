# Bayt · بيت

A smart home controller in Arabic and English, built with Flutter. Switching language flips the whole layout, the digits and the sliders.

**[Try the live demo](https://momagdy75.github.io/bayt-smart-home/)** in your browser. Nothing to install.

<img src="docs/arabic.png" width="280" alt="Bayt in Arabic, laid out right to left"> <img src="docs/english.png" width="280" alt="Bayt in English, laid out left to right">

The devices are simulated, so you can try everything without hardware. Raise the living room temperature above 28° and watch the air conditioner and shutter react.

## Why it is interesting

**Automations respect people.** A simple rule engine checks "is there motion?" on every update, so it turns the light back on the moment you switch it off. This one fires only when a condition *becomes* true. Your manual change stays until the condition clears and happens again.

**Rules can't loop forever.** One automation may trigger another, so cascades have a depth limit. A test pairs two rules that undo each other and checks that the app keeps going.

**Right to left is not an afterthought.** Spacing uses directional insets, numbers use Arabic-Indic digits, and a test fails if a string is missing in either language.

## Structure

```
lib/domain   devices, conditions and the automation engine, no widgets
lib/l10n     both languages side by side
lib/ui       one screen
```

## Run it

```bash
flutter pub get
flutter run
flutter test
```

## Limits

State lives in memory and there is no device integration yet. `HomeController.send` is the single place where commands go out, so that is where an MQTT or Matter client would connect.

MIT licensed. The Cairo font is under the SIL Open Font License.
