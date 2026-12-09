// The iOS app's own text in every language, with English as the fallback.

import 'pooja_en.dart';
import 'pooja_hi.dart';
import 'pooja_bn.dart';
import 'pooja_es.dart';
import 'pooja_gu.dart';
import 'pooja_kn.dart';
import 'pooja_ml.dart';
import 'pooja_mr.dart';
import 'pooja_pa.dart';
import 'pooja_ta.dart';
import 'pooja_te.dart';

const poojaTextTables = <String, Map<String, String>>{
  'en': poojaTextEn,
  'hi': poojaTextHi,
  'bn': poojaTextBn,
  'es': poojaTextEs,
  'gu': poojaTextGu,
  'kn': poojaTextKn,
  'ml': poojaTextMl,
  'mr': poojaTextMr,
  'pa': poojaTextPa,
  'ta': poojaTextTa,
  'te': poojaTextTe,
};

const poojaAppTables = <String, Map<String, String>>{
  'en': poojaAppEn,
  'hi': poojaAppHi,
  'bn': poojaAppBn,
  'es': poojaAppEs,
  'gu': poojaAppGu,
  'kn': poojaAppKn,
  'ml': poojaAppMl,
  'mr': poojaAppMr,
  'pa': poojaAppPa,
  'ta': poojaAppTa,
  'te': poojaAppTe,
};

/// Fills {name} placeholders.
String fillPlaceholders(String text, Map<String, Object> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
  return out;
}
