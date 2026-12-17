// home_viewmodel.dart
// Bottom navigation state: selected tab and the Approvals badge.

import 'package:get/get.dart';

class HomeViewModel extends GetxController {
  static HomeViewModel get to => Get.find<HomeViewModel>();

  final RxInt currentIndex = 0.obs;
  final RxInt approvalBadge = 0.obs;

  /// Tabs opened so far (built once, then kept alive).
  final Set<int> visited = {0};

  void changeTab(int index) => currentIndex.value = index;
}
