import 'package:flutter/material.dart';

/// 分类图标映射（覆盖全部种子分类：44 支出 + 6 收入）
///
/// 记账页分类网格、账单列表、首页速览共用，避免三处重复维护。
/// 优先精确匹配分类名，未命中时按包含关系匹配，最终回退默认图标。
const Map<String, IconData> _categoryIcons = {
  // —— 支出：餐饮 ——
  '餐饮': Icons.restaurant,
  '早餐': Icons.free_breakfast,
  '午餐': Icons.lunch_dining,
  '晚餐': Icons.dinner_dining,
  '外卖': Icons.delivery_dining,
  '饮料': Icons.local_cafe,
  // —— 支出：交通 ——
  '交通': Icons.directions_bus,
  '地铁公交': Icons.subway,
  '打车': Icons.local_taxi,
  '加油': Icons.local_gas_station,
  '停车费': Icons.local_parking,
  // —— 支出：购物 ——
  '购物': Icons.shopping_cart,
  '超市生活': Icons.local_grocery_store,
  '美妆护肤': Icons.face_retouching_natural,
  '衣物鞋帽': Icons.checkroom,
  '数码电器': Icons.devices_other,
  // —— 支出：居住 ——
  '居住': Icons.home,
  '房租': Icons.key,
  '水电燃气': Icons.bolt,
  '物业': Icons.apartment,
  '家具家电': Icons.chair,
  // —— 支出：娱乐 ——
  '娱乐': Icons.sports_esports,
  '游戏': Icons.sports_esports,
  '视频会员': Icons.movie,
  '电影演出': Icons.theater_comedy,
  // —— 支出：医疗 ——
  '医疗': Icons.medical_services,
  '看病拿药': Icons.medication,
  '保健品': Icons.spa,
  // —— 支出：教育 ——
  '教育': Icons.school,
  '课程费': Icons.menu_book,
  '书籍': Icons.auto_stories,
  '考试费': Icons.edit_note,
  // —— 支出：人情 ——
  '人情': Icons.card_giftcard,
  '红包': Icons.redeem,
  '礼物': Icons.card_giftcard,
  '聚餐AA': Icons.restaurant_menu,
  // —— 支出：通讯 ——
  '通讯': Icons.phone_android,
  '话费': Icons.phone_android,
  '流量': Icons.wifi,
  // —— 支出：旅游 ——
  '旅游': Icons.flight,
  '机票': Icons.flight_takeoff,
  '酒店': Icons.hotel,
  '景点': Icons.photo_camera,
  // —— 支出：其他 ——
  '其他支出': Icons.category_outlined,
  // —— 收入 ——
  '工资': Icons.payments,
  '奖金': Icons.emoji_events,
  '理财收益': Icons.trending_up,
  '兼职加班': Icons.work,
  '红包收入': Icons.redeem,
  '其他收入': Icons.savings,
};

/// 取分类图标：精确匹配 → 包含匹配 → 默认
IconData categoryIconFor(String? name) {
  if (name == null) {
    return Icons.category_outlined;
  }
  final exact = _categoryIcons[name];
  if (exact != null) {
    return exact;
  }
  for (final entry in _categoryIcons.entries) {
    if (name.contains(entry.key) || entry.key.contains(name)) {
      return entry.value;
    }
  }
  return Icons.category_outlined;
}

/// 可选图标池：新建/编辑分类时选择，存储图标名（如 'restaurant'）
const Map<String, IconData> selectableIconMap = {
  'restaurant': Icons.restaurant,
  'free_breakfast': Icons.free_breakfast,
  'lunch_dining': Icons.lunch_dining,
  'dinner_dining': Icons.dinner_dining,
  'delivery_dining': Icons.delivery_dining,
  'local_cafe': Icons.local_cafe,
  'local_bar': Icons.local_bar,
  'cake': Icons.cake,
  'subway': Icons.subway,
  'local_taxi': Icons.local_taxi,
  'directions_car': Icons.directions_car,
  'local_gas_station': Icons.local_gas_station,
  'flight': Icons.flight,
  'hotel': Icons.hotel,
  'shopping_cart': Icons.shopping_cart,
  'local_grocery_store': Icons.local_grocery_store,
  'checkroom': Icons.checkroom,
  'devices_other': Icons.devices_other,
  'home': Icons.home,
  'apartment': Icons.apartment,
  'bolt': Icons.bolt,
  'chair': Icons.chair,
  'sports_esports': Icons.sports_esports,
  'movie': Icons.movie,
  'theater_comedy': Icons.theater_comedy,
  'medical_services': Icons.medical_services,
  'medication': Icons.medication,
  'fitness_center': Icons.fitness_center,
  'school': Icons.school,
  'menu_book': Icons.menu_book,
  'auto_stories': Icons.auto_stories,
  'redeem': Icons.redeem,
  'card_giftcard': Icons.card_giftcard,
  'phone_android': Icons.phone_android,
  'wifi': Icons.wifi,
  'pets': Icons.pets,
  'child_care': Icons.child_care,
  'payments': Icons.payments,
  'emoji_events': Icons.emoji_events,
  'trending_up': Icons.trending_up,
  'work': Icons.work,
  'savings': Icons.savings,
  'category_outlined': Icons.category_outlined,
};

/// 按存储的图标名取图标；未设置/未命中回退 fallback（默认通用分类图标）
IconData iconFromStored(String? iconName, {IconData fallback = Icons.category_outlined}) =>
    (iconName == null || iconName.isEmpty)
        ? fallback
        : (selectableIconMap[iconName] ?? fallback);
