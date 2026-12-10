import 'package:web/web.dart' as web;

Future<bool> saveCsv(String csv) async {
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = 'data:text/csv;charset=utf-8,${Uri.encodeComponent(csv)}';
  anchor.download = 'kharcha_expenses.csv';
  anchor.click();
  return true;
}
