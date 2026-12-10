import 'package:get/get.dart';

class CategorySheetController extends GetxController {
  final selected = 'Food'.obs;

  void prepare(String current) {
    selected.value = current;
  }

  void select(String name) {
    selected.value = name;
  }
}
