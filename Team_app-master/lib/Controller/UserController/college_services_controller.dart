import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import 'package:team_app/Model/college_services_model.dart';
import 'package:team_app/View/UserScreens/IT_college/Get_to_halls/selectRoutePage.dart';

class CollegeServicesController {
  // قائمة الخدمات الأربع لكلية الهندسة المعلوماتية
  List<CollegeServiceModel> getServices() {
    return const [
      CollegeServiceModel(
        id: 'room_navigation',
        title: 'الوصول للقاعات',
        subtitle: 'دليل مصوّر خطوة بخطوة للوصول إلى المدرجات والمخابر',
        icon: Icons.explore_rounded,
        primaryColor: Color(0xFF1E88E5),
        badgeText: 'ملاحة ذكية',
        routeName: '/room-navigation',
      ),
      CollegeServiceModel(
        id: 'exam_distribution',
        title: 'التوزيع الامتحاني',
        subtitle: 'استعلم عن قاعتك ورقم جلوسك ودرجة العملي بسهولة',
        icon: Icons.event_seat_rounded,
        primaryColor: Color(0xFF00897B),
        badgeText: 'الامتحانات',
        routeName: '/exam-distribution',
      ),
      CollegeServiceModel(
        id: 'lab_attendance',
        title: 'حضور الجلسات العملية',
        subtitle: 'تسجيل التفقد عبر البصمة ضمن شبكة الكلية',
        icon: Icons.fingerprint_rounded,
        primaryColor: Color(0xFF5E35B1),
        badgeText: 'تفقد بالبصمة',
        routeName: '/lab-attendance',
      ),
      CollegeServiceModel(
        id: 'admin_services',
        title: 'خدمات إدارية',
        subtitle: 'الوثائق الجامعية، الإعلانات الإدارية، وشؤون الطلاب',
        icon: Icons.account_balance_rounded,
        primaryColor: Color(0xFFFB8C00),
        badgeText: 'شؤون الكلية',
        routeName: '/admin-services',
      ),
    ];
  }

  // التعامل مع الضغط على كارد الخدمة
  void onServiceSelected(BuildContext context, CollegeServiceModel service) {
    switch (service.id) {
      case 'room_navigation':
        Get.to(
          () => SelectRoutePage(),
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 300),
        );
        break;
      case 'exam_distribution':
        // TODO: فتح شاشة التوزيع الامتحاني (MySQL API)
        _showPlaceholderSnackBar(context, 'فتح خدمة: ${service.title}');
        break;
      case 'lab_attendance':
        // TODO: فتح شاشة حضور الجلسات العملية
        _showPlaceholderSnackBar(context, 'فتح خدمة: ${service.title}');
        break;
      case 'admin_services':
        // TODO: فتح شاشة الخدمات الإدارية
        _showPlaceholderSnackBar(context, 'فتح خدمة: ${service.title}');
        break;
    }
  }

  void _showPlaceholderSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
