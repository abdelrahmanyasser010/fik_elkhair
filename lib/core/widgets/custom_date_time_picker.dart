import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// يفتح BottomSheet مخصص لاختيار التاريخ والوقت بأسلوب أنيق وسلس
Future<DateTime?> showAppDateTimePicker({
  required BuildContext context,
  required DateTime initialDateTime,
  DateTime? firstDate,
  DateTime? lastDate,
  String title = 'اختر موعد المشوار',
}) async {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AppDateTimePickerSheet(
      title: title,
      initial: initialDateTime,
      firstDate: firstDate ?? DateTime.now(),
      lastDate: lastDate ?? DateTime.now().add(const Duration(days: 90)),
    ),
  );
}

class _AppDateTimePickerSheet extends StatefulWidget {
  final String title;
  final DateTime initial;
  final DateTime firstDate;
  final DateTime lastDate;

  const _AppDateTimePickerSheet({
    required this.title,
    required this.initial,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_AppDateTimePickerSheet> createState() => _AppDateTimePickerSheetState();
}

class _AppDateTimePickerSheetState extends State<_AppDateTimePickerSheet> {
  late DateTime _selectedDate;
  late int _selectedHour12;
  late int _selectedMinute;
  late bool _isPm;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(widget.initial.year, widget.initial.month, widget.initial.day);

    final hour = widget.initial.hour;
    _isPm = hour >= 12;
    _selectedHour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    _selectedMinute = (widget.initial.minute / 5).round() * 5;
    if (_selectedMinute >= 60) _selectedMinute = 55;
  }

  DateTime get _composedDateTime {
    int hour24 = _selectedHour12;
    if (_isPm) {
      if (hour24 < 12) hour24 += 12;
    } else {
      if (hour24 == 12) hour24 = 0;
    }
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      hour24,
      _selectedMinute,
    );
  }

  void _applyQuickShortcut(Duration offset, {int? setHour, int? setMinute, bool? setPm}) {
    final now = DateTime.now().add(offset);
    setState(() {
      _selectedDate = DateTime(now.year, now.month, now.day);
      if (setHour != null) {
        _selectedHour12 = setHour;
        _selectedMinute = setMinute ?? 0;
        _isPm = setPm ?? false;
      } else {
        final h = now.hour;
        _isPm = h >= 12;
        _selectedHour12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
        _selectedMinute = (now.minute / 5).round() * 5;
        if (_selectedMinute >= 60) _selectedMinute = 55;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final composed = _composedDateTime;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // مقبض السحب
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 14),

            // العنوان
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. اختصارات سريعة
                    Text(
                      'اختصارات سريعة',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _QuickChip(
                            label: 'الآن (خلال 30 د)',
                            onTap: () => _applyQuickShortcut(const Duration(minutes: 30)),
                          ),
                          const SizedBox(width: 8),
                          _QuickChip(
                            label: 'اليوم 6:00 م',
                            onTap: () => _applyQuickShortcut(Duration.zero, setHour: 6, setMinute: 0, setPm: true),
                          ),
                          const SizedBox(width: 8),
                          _QuickChip(
                            label: 'غداً 8:00 ص',
                            onTap: () => _applyQuickShortcut(const Duration(days: 1), setHour: 8, setMinute: 0, setPm: false),
                          ),
                          const SizedBox(width: 8),
                          _QuickChip(
                            label: 'غداً 1:00 م',
                            onTap: () => _applyQuickShortcut(const Duration(days: 1), setHour: 1, setMinute: 0, setPm: true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 2. اختيار اليوم
                    Text(
                      'اليوم',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 74,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 14,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final date = DateTime.now().add(Duration(days: index));
                          final isSelected = date.year == _selectedDate.year &&
                              date.month == _selectedDate.month &&
                              date.day == _selectedDate.day;

                          String dayTitle;
                          if (index == 0) {
                            dayTitle = 'اليوم';
                          } else if (index == 1) {
                            dayTitle = 'غداً';
                          } else {
                            dayTitle = _weekdayName(date.weekday);
                          }

                          return InkWell(
                            onTap: () => setState(() {
                              _selectedDate = DateTime(date.year, date.month, date.day);
                            }),
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 68,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : AppColors.border,
                                  width: 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary.withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        )
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dayTitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                      color: isSelected ? Colors.white : AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${date.day} ${_monthName(date.month)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isSelected ? Colors.white.withValues(alpha: 0.9) : AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. اختيار الوقت
                    Row(
                      children: [
                        Text(
                          'الوقت',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        // تبديل ص / م
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              _PeriodButton(
                                label: 'صباحاً (ص)',
                                selected: !_isPm,
                                onTap: () => setState(() => _isPm = false),
                              ),
                              _PeriodButton(
                                label: 'مساءً (م)',
                                selected: _isPm,
                                onTap: () => setState(() => _isPm = true),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // الساعات (1 إلى 12)
                    Text('الساعة', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(12, (index) {
                        final h = index + 1;
                        final isSelected = h == _selectedHour12;
                        return InkWell(
                          onTap: () => setState(() => _selectedHour12 = h),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 44,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border,
                              ),
                            ),
                            child: Text(
                              '$h',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.ink,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 14),

                    // الدقائق (00, 15, 30, 45)
                    Text('الدقيقة', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [0, 15, 30, 45].map((m) {
                        final isSelected = m == _selectedMinute;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: InkWell(
                              onTap: () => setState(() => _selectedMinute = m),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  m.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    color: isSelected ? Colors.white : AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),

                    // معاينة الوقت المختار
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time_filled_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'الموعد: ${_formatPreview(composed)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // زر التأكيد
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('تأكيد هذا الموعد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      onPressed: () => Navigator.pop(context, composed),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _weekdayName(int day) => switch (day) {
        DateTime.saturday => 'السبت',
        DateTime.sunday => 'الأحد',
        DateTime.monday => 'الإثنين',
        DateTime.tuesday => 'الثلاثاء',
        DateTime.wednesday => 'الأربعاء',
        DateTime.thursday => 'الخميس',
        DateTime.friday => 'الجمعة',
        _ => '',
      };

  static String _monthName(int month) => switch (month) {
        1 => 'يناير',
        2 => 'فبراير',
        3 => 'مارس',
        4 => 'أبريل',
        5 => 'مايو',
        6 => 'يونيو',
        7 => 'يوليو',
        8 => 'أغسطس',
        9 => 'سبتمبر',
        10 => 'أكتوبر',
        11 => 'نوفمبر',
        12 => 'ديسمبر',
        _ => '',
      };

  static String _formatPreview(DateTime d) {
    final dayStr = '${_weekdayName(d.weekday)} ${d.day} ${_monthName(d.month)}';
    final h = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    final period = d.hour >= 12 ? 'مساءً' : 'صباحاً';
    final timeStr = '$h:${d.minute.toString().padLeft(2, '0')} $period';
    return '$dayStr • $timeStr';
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      backgroundColor: AppColors.background,
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onPressed: onTap,
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
