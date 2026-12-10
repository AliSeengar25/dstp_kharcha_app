import 'package:get/get.dart';

import '../core/helpers.dart';
import '../models/summary_data.dart';
import 'expense_controller.dart';

class SummaryController extends GetxController {
  final tab = 1.obs;
  final anchor = DateTime.now().obs;

  DateTime get periodStart {
    final a = anchor.value;
    if (tab.value == 0) {
      return DateTime(a.year, a.month, a.day - (a.weekday - 1));
    }
    if (tab.value == 1) {
      return DateTime(a.year, a.month);
    }
    return DateTime(a.year);
  }

  DateTime get periodEnd {
    final a = anchor.value;
    final from = periodStart;
    if (tab.value == 0) {
      return DateTime(from.year, from.month, from.day + 7);
    }
    if (tab.value == 1) {
      return DateTime(a.year, a.month + 1);
    }
    return DateTime(a.year + 1);
  }

  String get periodLabel {
    final a = anchor.value;
    final from = periodStart;
    if (tab.value == 0) {
      final last = DateTime(from.year, from.month, from.day + 6);
      return '${from.day} ${shortMonths[from.month - 1]} - ${last.day} ${shortMonths[last.month - 1]}';
    }
    if (tab.value == 1) {
      return '${monthNames[a.month - 1]} ${a.year}';
    }
    return '${a.year}';
  }

  String get chartTitle {
    if (tab.value == 0) {
      return 'Spending by day';
    }
    if (tab.value == 1) {
      return 'Spending by week';
    }
    return 'Spending by month';
  }

  int get bucketCount {
    final a = anchor.value;
    if (tab.value == 0) {
      return 7;
    }
    if (tab.value == 1) {
      return (DateTime(a.year, a.month + 1, 0).day + 6) ~/ 7;
    }
    return 12;
  }

  int bucketOf(DateTime date) {
    if (tab.value == 0) {
      return date.weekday - 1;
    }
    if (tab.value == 1) {
      return (date.day - 1) ~/ 7;
    }
    return date.month - 1;
  }

  String bucketLabel(int index) {
    if (tab.value == 0) {
      return weekdayNames[index];
    }
    if (tab.value == 1) {
      return 'Wk ${index + 1}';
    }
    return shortMonths[index];
  }

  String highestLabel(int index) {
    if (tab.value == 0) {
      return weekdayNames[index];
    }
    if (tab.value == 1) {
      return 'Week ${index + 1}';
    }
    return shortMonths[index];
  }

  void setTab(int index) {
    tab.value = index;
    anchor.value = DateTime.now();
  }

  void move(int step) {
    final a = anchor.value;
    if (tab.value == 0) {
      anchor.value = DateTime(a.year, a.month, a.day + step * 7);
    } else if (tab.value == 1) {
      anchor.value = DateTime(a.year, a.month + step);
    } else {
      anchor.value = DateTime(a.year + step);
    }
  }

  SummaryData get data {
    final from = periodStart;
    final to = periodEnd;
    final items = Get.find<ExpenseController>().expenses
        .where((e) => !e.date.isBefore(from) && e.date.isBefore(to))
        .toList();

    double total = 0;
    final byCategory = <String, double>{};
    final buckets = List<double>.filled(bucketCount, 0);
    for (final e in items) {
      total += e.amount;
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
      buckets[bucketOf(e.date)] += e.amount;
    }

    final names = byCategory.keys.toList();
    names.sort((a, b) => byCategory[b]!.compareTo(byCategory[a]!));

    double highest = 0;
    int highestIndex = -1;
    for (int i = 0; i < buckets.length; i++) {
      if (buckets[i] > highest) {
        highest = buckets[i];
        highestIndex = i;
      }
    }

    return SummaryData(
      total: total,
      byCategory: byCategory,
      names: names,
      buckets: buckets,
      highest: highest,
      highestIndex: highestIndex,
    );
  }
}
