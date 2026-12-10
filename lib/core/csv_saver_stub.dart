import 'package:flutter/services.dart';

Future<bool> saveCsv(String csv) async {
  await Clipboard.setData(ClipboardData(text: csv));
  return false;
}
