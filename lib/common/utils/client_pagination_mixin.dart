// client_pagination_mixin.dart — ported from the Denim app.

import 'package:get/get.dart';

/// An instance-based client-side pagination manager for list [T].
/// Using instances prevents name collisions when a screen or controller
/// manages multiple lists or tabs.
class ClientPagination<T> {
  final currentPage = 1.obs;
  final pageSize = 10.obs;
  final totalPages = 1.obs;
  final pagedItems = <T>[].obs;

  void updatePagedItems(List<T> fullList) {
    final total = fullList.length;
    final pages = (total / pageSize.value).ceil();
    totalPages.value = pages < 1 ? 1 : pages;

    if (total == 0) {
      currentPage.value = 1;
      pagedItems.clear();
      return;
    }

    if (currentPage.value > totalPages.value) {
      currentPage.value = 1;
    }

    final startIndex = (currentPage.value - 1) * pageSize.value;
    final endIndex = (startIndex + pageSize.value > total)
        ? total
        : startIndex + pageSize.value;

    pagedItems.assignAll(fullList.sublist(startIndex, endIndex));
  }

  void goToPage(int page, List<T> fullList) {
    if (page < 1 || page > totalPages.value || page == currentPage.value) {
      return;
    }
    currentPage.value = page;
    updatePagedItems(fullList);
  }

  void setPageSize(int size, List<T> fullList) {
    if (pageSize.value != size) {
      pageSize.value = size;
      currentPage.value = 1;
      updatePagedItems(fullList);
    }
  }

  void reset() {
    currentPage.value = 1;
    pageSize.value = 10;
    totalPages.value = 1;
    pagedItems.clear();
  }
}
