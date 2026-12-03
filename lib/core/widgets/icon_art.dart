import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';
import '../services/content_service.dart';
import 'hanzi_view.dart';

/// A category/unit icon: the illustration with that key, else the pictogram's character,
/// else a matching Material icon.
class IconArt extends StatelessWidget {
  const IconArt(this.name, {super.key, this.size = 48, this.color = AppColors.inkSoft});

  final String name;
  final double size;
  final Color color;

  static const _fallback = <String, IconData>{
    'hello': Icons.waving_hand_rounded,
    'name': Icons.badge_rounded,
    'family': Icons.family_restroom_rounded,
    'noodles': Icons.ramen_dining_rounded,
    'rice': Icons.rice_bowl_rounded,
    'tea': Icons.emoji_food_beverage_rounded,
    'clock': Icons.schedule_rounded,
    'calendar': Icons.calendar_month_rounded,
    'house': Icons.home_rounded,
    'hotel': Icons.hotel_rounded,
    'buy': Icons.shopping_bag_rounded,
    'money': Icons.payments_rounded,
    'weather': Icons.wb_sunny_rounded,
    'sun': Icons.wb_sunny_rounded,
    'panda': Icons.pets_rounded,
    'dog': Icons.pets_rounded,
    'cat': Icons.pets_rounded,
    'taxi': Icons.local_taxi_rounded,
    'bus': Icons.directions_bus_rounded,
    'train': Icons.train_rounded,
    'plane': Icons.flight_rounded,
    'map': Icons.map_rounded,
    'play': Icons.sports_esports_rounded,
    'doctor': Icons.medical_services_rounded,
    'hospital': Icons.local_hospital_rounded,
    'phone': Icons.phone_iphone_rounded,
    'book': Icons.menu_book_rounded,
    'school': Icons.school_rounded,
    'work': Icons.work_rounded,
    'friend': Icons.people_rounded,
    'talk': Icons.forum_rounded,
    'help': Icons.support_rounded,
    'restaurant': Icons.restaurant_rounded,
    'color': Icons.palette_rounded,
    'number': Icons.pin_rounded,
    'body': Icons.accessibility_new_rounded,
    'clothes': Icons.checkroom_rounded,
    'fruit': Icons.apple_rounded,
    'tree': Icons.park_rounded,
    'yes': Icons.check_circle_rounded,
    'speak': Icons.record_voice_over_rounded,
    'police': Icons.local_police_rounded,
    'sick': Icons.sick_rounded,
    'study': Icons.school_rounded,
    'worker': Icons.engineering_rounded,
    'run': Icons.directions_run_rounded,
    'beautiful': Icons.local_florist_rounded,
    'friends': Icons.people_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final content = ContentService.to;
    if (content.hasIllustration(name)) {
      return SvgPicture.asset('assets/illustrations/$name.svg', width: size, height: size, fit: BoxFit.contain, excludeFromSemantics: true);
    }
    if (name.startsWith('pic_')) {
      final p = content.pictograms.where((p) => p.illustration == name).firstOrNull;
      if (p != null) return HanziView(char: p.char, size: size, color: color);
    }
    return SizedBox.square(
      dimension: size,
      child: Icon(_fallback[name] ?? Icons.auto_awesome_rounded, size: size * 0.72, color: color),
    );
  }
}
