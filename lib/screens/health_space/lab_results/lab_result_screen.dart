import '../health_space_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../components/app_scaffold.dart';
import '../../../main.dart';
import '../../../utils/colors.dart';
import 'add_lab_result_screen.dart';
import 'lab_result_controller.dart';

class LabResultScreen extends StatelessWidget {
  LabResultScreen({super.key});

  final LabResultController controller = Get.put(LabResultController());

  static const Color _iconColor = Color(0xFF48D0B8);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBartitleText: getHealthLocale('labResults'),
      isLoading: controller.isLoading,
      body: Obx(
        () => controller.hasError.value
            ? _errorState()
            : controller.list.isEmpty
                ? _emptyState()
                : RefreshIndicator(
                onRefresh: () async => controller.loadData(),
                child: AnimatedListView(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.list.length,
                  itemBuilder: (context, index) {
                    final item = controller.list[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: boxDecorationDefault(color: context.cardColor, borderRadius: radius(16)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: boxDecorationDefault(shape: BoxShape.circle, color: _iconColor.withValues(alpha: 0.1)),
                          child: const Icon(Icons.science_rounded, color: _iconColor, size: 22),
                        ),
                        title: Text(item.testName, style: boldTextStyle(size: 14)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            4.height,
                            if (item.date.isNotEmpty) Text(item.date, style: secondaryTextStyle(size: 12)),
                            if (item.result.isNotEmpty) Text('${item.result}${item.unit.isNotEmpty ? ' ${item.unit}' : ''}', style: secondaryTextStyle(size: 12)),
                            if (item.normalRange.isNotEmpty) Text('${getHealthLocale('normalRange')}: ${item.normalRange}', style: secondaryTextStyle(size: 12)),
                            if (item.labName.isNotEmpty) Text(item.labName, style: secondaryTextStyle(size: 12)),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: cancelStatusColor, size: 20),
                          onPressed: () => _confirmDelete(context, item.id),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
      fabWidget: FloatingActionButton(
        backgroundColor: appColorPrimary,
        onPressed: () => Get.to(() => AddLabResultScreen()),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.science_rounded, size: 60, color: secondaryTextColor),
          16.height,
          Text(getHealthLocale('noDataYet'), style: secondaryTextStyle(size: 16)),
        ],
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, size: 60, color: cancelStatusColor),
          16.height,
          Text(controller.errorMessage.value, style: secondaryTextStyle(size: 16)),
          16.height,
          TextButton.icon(
            onPressed: () => controller.loadData(),
            icon: const Icon(Icons.refresh, color: appColorPrimary),
            label: Text(getHealthLocale('retry'), style: boldTextStyle(size: 14, color: appColorPrimary)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int id) {
    showConfirmDialogCustom(
      context,
      primaryColor: appColorPrimary,
      title: getHealthLocale('confirmDelete'),
      positiveText: getHealthLocale('delete'),
      negativeText: getHealthLocale('cancel'),
      onAccept: (_) => controller.deleteItem(id),
    );
  }
}
