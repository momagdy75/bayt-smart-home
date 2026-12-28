import 'package:flutter/widgets.dart';

import '../domain/devices.dart';

/// Hand-written bilingual strings. A test checks both languages stay complete.
class Strings {
  const Strings(this.arabic);
  final bool arabic;

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode == 'ar');

  static const table = <String, (String, String)>{
    'app': ('Bayt', 'بيت'),
    'subtitle': ('Everything at home', 'كل شيء في البيت'),
    'language': ('العربية', 'English'),
    'arrive': ("I'm home", 'وصلت البيت'),
    'sleep': ('Good night', 'تصبحون على خير'),
    'automations': ('Automations', 'الأتمتة'),
    'living': ('Living room', 'غرفة المعيشة'),
    'bedroom': ('Bedroom', 'غرفة النوم'),
    'kitchen': ('Kitchen', 'المطبخ'),
    'light': ('Light', 'الإضاءة'),
    'climate': ('Air conditioner', 'التكييف'),
    'shutter': ('Shutter', 'الشيش'),
    'motion': ('Motion sensor', 'حساس الحركة'),
    'thermometer': ('Temperature', 'درجة الحرارة'),
    'on': ('On', 'يعمل'),
    'off': ('Off', 'مغلق'),
    'detected': ('Motion detected', 'تم رصد حركة'),
    'clear': ('No motion', 'لا توجد حركة'),
    'coolDown': (
      'When the living room passes 28°, cool it and lower the shutter',
      'عندما تتجاوز غرفة المعيشة ٢٨°، شغّل التكييف وأنزل الشيش',
    ),
    'kitchenMotion': (
      'When someone enters the kitchen, turn on its light',
      'عند دخول أحد إلى المطبخ، أضئ النور',
    ),
    'nightLight': (
      'When someone moves in the bedroom at night, light it dimly',
      'عند الحركة في غرفة النوم ليلًا، أضئ نورًا خافتًا',
    ),
    'lastFired': ('Just ran', 'نُفّذت الآن'),
  };

  String call(String key) {
    final (en, ar) = table[key]!;
    return arabic ? ar : en;
  }

  String room(Room room) => call(room.name);
  String kind(DeviceKind kind) => call(kind.name);

  /// Arabic-Indic digits in Arabic, Western digits in English.
  String number(int value) {
    if (!arabic) return '$value';
    return '$value'.split('').map((c) {
      final digit = int.tryParse(c);
      return digit == null ? c : String.fromCharCode(0x0660 + digit);
    }).join();
  }

  String level(Device d) => switch (d.kind) {
        DeviceKind.climate || DeviceKind.thermometer => '${number(d.level)}°',
        _ => arabic ? '${number(d.level)}٪' : '${number(d.level)}%',
      };
}
