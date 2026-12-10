import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/category_controller.dart';
import '../controllers/summary_controller.dart';
import '../core/app_colors.dart';
import '../core/helpers.dart';

class DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  const DonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 24.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    double total = 0;
    for (final value in values) {
      total += value;
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    if (total == 0) {
      paint.color = AppColors.border;
      canvas.drawArc(rect, 0, 2 * pi, false, paint);
      return;
    }
    final gap = values.length > 1 ? 0.04 : 0.0;
    double startAngle = -pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * pi;
      paint.color = colors[i];
      canvas.drawArc(
        rect,
        startAngle + gap / 2,
        max(0.0, sweep - gap),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(DonutPainter oldDelegate) => true;
}

class SummaryScreen extends GetView<SummaryController> {
  const SummaryScreen({super.key});

  Widget tabSwitcher() {
    const labels = ['Week', 'Month', 'Year'];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => controller.setTab(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: controller.tab.value == i
                        ? AppColors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: controller.tab.value == i
                          ? AppColors.dark
                          : AppColors.subtitle,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget periodSwitcher() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => controller.move(-1),
          child: const Icon(
            Icons.chevron_left,
            size: 22,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          controller.periodLabel,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => controller.move(1),
          child: const Icon(
            Icons.chevron_right,
            size: 22,
            color: AppColors.dark,
          ),
        ),
      ],
    );
  }

  Widget legendRow(String name, Color color, int percent) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.dark,
              ),
            ),
          ),
          Text(
            '$percent%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget cardBox(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();

    return SafeArea(
      bottom: false,
      child: Obx(() {
        final data = controller.data;
        final donutColors = data.names
            .map((n) => categoryController.categoryFor(n).chart)
            .toList();
        final donutValues = data.names.map((n) => data.byCategory[n]!).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          children: [
            const Text(
              'Summary',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 16),
            tabSwitcher(),
            const SizedBox(height: 16),
            periodSwitcher(),
            const SizedBox(height: 16),
            cardBox(
              Row(
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(140, 140),
                          painter: DonutPainter(
                            values: donutValues,
                            colors: donutColors,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.subtitle,
                                  ),
                                ),
                                Text(
                                  formatAmount(data.total),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 22),
                  Expanded(
                    child: data.names.isEmpty
                        ? const Text(
                            'No expenses in this period',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.subtitle,
                            ),
                          )
                        : Column(
                            children: [
                              for (final name in data.names)
                                legendRow(
                                  name,
                                  categoryController.categoryFor(name).chart,
                                  (data.byCategory[name]! / data.total * 100)
                                      .round(),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            cardBox(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        controller.chartTitle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.dark,
                        ),
                      ),
                      if (data.highestIndex != -1)
                        Text(
                          'Highest: ${controller.highestLabel(data.highestIndex)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.subtitle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < data.buckets.length; i++)
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    shortAmount(data.buckets[i]),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.dark,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: data.highest == 0
                                      ? 4
                                      : 4 + data.buckets[i] / data.highest * 80,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: data.buckets.length > 7 ? 2 : 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: i == data.highestIndex
                                        ? AppColors.primary
                                        : const Color(0xFF9FD3BE),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (int i = 0; i < data.buckets.length; i++)
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                controller.bucketLabel(i),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.subtitle,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
