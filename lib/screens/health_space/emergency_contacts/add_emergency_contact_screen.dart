import '../health_space_locale.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';

import '../../../components/app_scaffold.dart';
import '../../../main.dart';
import '../../../utils/colors.dart';
import 'emergency_contact_controller.dart';

class AddEmergencyContactScreen extends StatelessWidget {
  AddEmergencyContactScreen({super.key});

  final EmergencyContactController controller = Get.find();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController nameCont = TextEditingController();
  final TextEditingController phoneCont = TextEditingController();
  final RxString selectedRelationship = 'parents'.obs;
  final RxBool isPrimary = false.obs;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBartitleText: getHealthLocale('addEmergencyContact'),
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

              // Phone
              Text(getHealthLocale('contactNumber'), style: boldTextStyle(size: 14)),
              8.height,
              AppTextField(
                controller: phoneCont,
                textFieldType: TextFieldType.PHONE,
                decoration: inputDecoration(context, labelText: getHealthLocale('contactNumber')),
              ),
              16.height,

              // Relationship dropdown
              Text(getHealthLocale('relationship'), style: boldTextStyle(size: 14)),
              8.height,
              Obx(() => DropdownButtonFormField<String>(
                    value: selectedRelationship.value,
                    decoration: inputDecoration(context, labelText: getHealthLocale('relationship')),
                    items: [
                      DropdownMenuItem(value: 'parents', child: Text(getHealthLocale('parents'))),
                      DropdownMenuItem(value: 'spouse', child: Text(getHealthLocale('spouse'))),
                      DropdownMenuItem(value: 'brother', child: Text(getHealthLocale('brother'))),
                      DropdownMenuItem(value: 'siblings', child: Text(getHealthLocale('siblings'))),
                      DropdownMenuItem(value: 'relative', child: Text(getHealthLocale('relative'))),
                      DropdownMenuItem(value: 'other', child: Text(getHealthLocale('other'))),
                    ],
                    onChanged: (v) => selectedRelationship(v),
                  )),
              16.height,

              // Is Primary
              Obx(() => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(getHealthLocale('isPrimary'), style: boldTextStyle(size: 14)),
                    value: isPrimary.value,
                    activeColor: appColorPrimary,
                    onChanged: (v) => isPrimary(v),
                  )),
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
                      'name': nameCont.text.trim(),
                      'phone': phoneCont.text.trim(),
                      'relationship': selectedRelationship.value,
                      'is_primary': isPrimary.value,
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
