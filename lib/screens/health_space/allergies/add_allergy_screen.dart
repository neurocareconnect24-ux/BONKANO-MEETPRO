import '../health_space_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../components/app_scaffold.dart';
import '../../../main.dart';
import '../../../utils/colors.dart';
import 'allergy_controller.dart';

class AddAllergyScreen extends StatelessWidget {
  AddAllergyScreen({super.key});

  final AllergyController controller = Get.find();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController nameCont = TextEditingController();
  final TextEditingController reactionCont = TextEditingController();
  final TextEditingController diagnosedDateCont = TextEditingController();
  final RxString selectedAllergyType = 'medication'.obs;
  final RxString selectedSeverity = 'mild'.obs;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBartitleText: getHealthLocale('addAllergy'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              Text(getHealthLocale('name'), style: boldTextStyle(size: 14)),
              8.height,
              AppTextField(
                controller: nameCont,
                textFieldType: TextFieldType.NAME,
                decoration: inputDecoration(context, labelText: getHealthLocale('name')),
              ),
              16.height,

              // Allergy Type dropdown
              Text(getHealthLocale('allergyType'), style: boldTextStyle(size: 14)),
              8.height,
              Obx(() => DropdownButtonFormField<String>(
                    value: selectedAllergyType.value,
                    decoration: inputDecoration(context, labelText: getHealthLocale('allergyType')),
                    items: [
                      DropdownMenuItem(value: 'medication', child: Text(getHealthLocale('medication'))),
                      DropdownMenuItem(value: 'food', child: Text(getHealthLocale('food'))),
                      DropdownMenuItem(value: 'environment', child: Text(getHealthLocale('environment'))),
                    ],
                    onChanged: (v) => selectedAllergyType(v),
                  )),
              16.height,

              // Severity dropdown
              Text(getHealthLocale('severity'), style: boldTextStyle(size: 14)),
              8.height,
              Obx(() => DropdownButtonFormField<String>(
                    value: selectedSeverity.value,
                    decoration: inputDecoration(context, labelText: getHealthLocale('severity')),
                    items: [
                      DropdownMenuItem(value: 'mild', child: Text(getHealthLocale('mild'))),
                      DropdownMenuItem(value: 'moderate', child: Text(getHealthLocale('moderate'))),
                      DropdownMenuItem(value: 'severe', child: Text(getHealthLocale('severe'))),
                    ],
                    onChanged: (v) => selectedSeverity(v),
                  )),
              16.height,

              // Reaction
              Text(getHealthLocale('reaction'), style: boldTextStyle(size: 14)),
              8.height,
              AppTextField(
                controller: reactionCont,
                textFieldType: TextFieldType.NAME,
                decoration: inputDecoration(context, labelText: getHealthLocale('reaction')),
              ),
              16.height,

              // Diagnosed Date
              Text(getHealthLocale('diagnosedDate'), style: boldTextStyle(size: 14)),
              8.height,
              AppTextField(
                controller: diagnosedDateCont,
                textFieldType: TextFieldType.NAME,
                readOnly: true,
                decoration: inputDecoration(context, labelText: getHealthLocale('diagnosedDate'), suffixIcon: const Icon(Icons.calendar_today, size: 18)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    diagnosedDateCont.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                  }
                },
              ),
              32.height,

              // Submit
              AppButton(
                width: Get.width,
                text: getHealthLocale('save'),
                color: appColorPrimary,
                textStyle: boldTextStyle(color: Colors.white),
                onTap: () {
                  if (_formKey.currentState!.validate()) {
                    controller.saveItem({
                      'allergy_type': selectedAllergyType.value,
                      'name': nameCont.text.trim(),
                      'severity': selectedSeverity.value,
                      'reaction': reactionCont.text.trim(),
                      'diagnosed_date': diagnosedDateCont.text.trim(),
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration inputDecoration(BuildContext context, {String? labelText, Widget? suffixIcon}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: secondaryTextStyle(),
      enabledBorder: OutlineInputBorder(borderRadius: radius(12), borderSide: BorderSide(color: borderColor.withValues(alpha: 0.5))),
      focusedBorder: OutlineInputBorder(borderRadius: radius(12), borderSide: const BorderSide(color: appColorPrimary)),
      errorBorder: OutlineInputBorder(borderRadius: radius(12), borderSide: const BorderSide(color: cancelStatusColor)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius(12), borderSide: const BorderSide(color: cancelStatusColor)),
      suffixIcon: suffixIcon,
    );
  }
}
