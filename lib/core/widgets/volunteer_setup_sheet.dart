import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/app_colors.dart';
import '../../features/alkhair/presentation/cubit/alkhair_cubit.dart';

/// نافذة سريعة لتجهيز المتطوع عند التحويل لوضع المساعدة
Future<bool?> showVolunteerSetupSheet(BuildContext context) async {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _VolunteerSetupModal(),
  );
}

class _VolunteerSetupModal extends StatefulWidget {
  const _VolunteerSetupModal();

  @override
  State<_VolunteerSetupModal> createState() => _VolunteerSetupModalState();
}

class _VolunteerSetupModalState extends State<_VolunteerSetupModal> {
  String _selectedVehicle = 'سيارة';
  late final TextEditingController _vehicleLabel;

  @override
  void initState() {
    super.initState();
    final p = context.read<AlkhairCubit>().state.profile;
    _vehicleLabel = TextEditingController(text: p?.vehicleLabel.isNotEmpty == true ? p?.vehicleLabel : '');
    if (p?.vehicleType.isNotEmpty == true) {
      _selectedVehicle = p!.vehicleType;
    }
  }

  @override
  void dispose() {
    _vehicleLabel.dispose();
    super.dispose();
  }

  void _confirm() async {
    final cubit = context.read<AlkhairCubit>();
    await cubit.submitHelperVerification(
      vehicleType: _selectedVehicle,
      vehicleLabel: _vehicleLabel.text.trim().isNotEmpty
          ? _vehicleLabel.text.trim()
          : (_selectedVehicle == 'سيارة' ? 'سيارة ملاكي' : _selectedVehicle),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.volunteer_activism_rounded, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الانتقال لوضع المتطوع 🚗',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'حدد وسيلة المساعدة اللي معاك عشان تظهر لك الحالات المناسبة',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'وسيلة المساعدة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _VehicleChoiceTile(
              title: 'سيارة',
              subtitle: 'مناسبة لنقل الحالات الطبية والطلاب وكبار السن',
              icon: Icons.directions_car_rounded,
              selected: _selectedVehicle == 'سيارة',
              onTap: () => setState(() => _selectedVehicle = 'سيارة'),
            ),
            const SizedBox(height: 8),
            _VehicleChoiceTile(
              title: 'موتوسيكل',
              subtitle: 'مناسب لنقل فرد واحد أو المشاوير السريعة',
              icon: Icons.two_wheeler_rounded,
              selected: _selectedVehicle == 'موتوسيكل',
              onTap: () => setState(() => _selectedVehicle = 'موتوسيكل'),
            ),
            const SizedBox(height: 8),
            _VehicleChoiceTile(
              title: 'توصيل طلبات / دواء فقط',
              subtitle: 'توصيل روشتات وأدوية ومستلزمات بدون ركاب',
              icon: Icons.local_shipping_rounded,
              selected: _selectedVehicle == 'توصيل طلبات/دواء فقط',
              onTap: () => setState(() => _selectedVehicle = 'توصيل طلبات/دواء فقط'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _vehicleLabel,
              decoration: const InputDecoration(
                labelText: 'نوع وموديل المركبة (اختياري)',
                hintText: 'مثال: فيرنا 2015 أو دايو لانوس',
                prefixIcon: Icon(Icons.drive_file_rename_outline_rounded),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _confirm,
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text(
                'تأكيد والدخول كمتطوع',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleChoiceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _VehicleChoiceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.mint.withValues(alpha: 0.6) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: selected ? Colors.white : AppColors.muted, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                      color: selected ? AppColors.primaryDark : AppColors.ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
