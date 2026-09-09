import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';

class HelperRouteIntentScreen extends StatefulWidget {
  const HelperRouteIntentScreen({super.key});

  @override
  State<HelperRouteIntentScreen> createState() => _HelperRouteIntentScreenState();
}

class _HelperRouteIntentScreenState extends State<HelperRouteIntentScreen> {
  final pickup = TextEditingController(text: 'موقعي الحالي');
  final destination = TextEditingController(text: 'وسط البلد');
  late DateTime departureAt;
  int maxDetour = 10;
  late Set<NeedReason> reasons;

  @override
  void initState() {
    super.initState();
    departureAt = DateTime.now().add(const Duration(minutes: 10));
    final state = context.read<AlkhairCubit>().state;
    maxDetour = state.helperMaxDetourMinutes;
    reasons = Set<NeedReason>.from(state.helperReasons);
  }

  @override
  void dispose() {
    pickup.dispose();
    destination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أنا خارج دلوقتي')),
      body: PageContainer(
        child: ListView(children: [
          Text('حدد مشوارك مرة واحدة', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text('هنرتب لك الحالات اللي تدخل في طريقك من غير ما نحول المساعدة لعبء.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          TextField(controller: pickup, decoration: const InputDecoration(labelText: 'من', prefixIcon: Icon(Icons.my_location_rounded))),
          const SizedBox(height: 10),
          TextField(controller: destination, decoration: const InputDecoration(labelText: 'رايح', prefixIcon: Icon(Icons.location_on_outlined))),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              onTap: _pickTime,
              leading: const Icon(Icons.schedule_rounded, color: AppColors.primary),
              title: const Text('هتتحرك إمتى؟'),
              subtitle: Text(_time(departureAt)),
              trailing: const Icon(Icons.edit_calendar_rounded),
            ),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text('أقصى انحراف عن طريقك', style: Theme.of(context).textTheme.titleMedium)),
            InfoPill(icon: Icons.add_road_rounded, text: '$maxDetour دقيقة'),
          ]),
          Slider(
            value: maxDetour.toDouble(),
            min: 5,
            max: 25,
            divisions: 4,
            label: '$maxDetour دقيقة',
            onChanged: (v) => setState(() => maxDetour = v.round()),
          ),
          Text('اختار رقم مريح ليك؛ لو الحالة هتزود الطريق أكتر مش هنضغط عليك بيها.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          Text('إيه أنواع الطلبات اللي تحب تظهر لك؟', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          Text('دي فئات عامة فقط، مش تشخيصات أو تفاصيل مرضية.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: NeedReason.values.map((reason) => FilterChip(
              label: Text(reason.label),
              selected: reasons.contains(reason),
              onSelected: (selected) => setState(() {
                if (selected) {
                  reasons.add(reason);
                } else if (reasons.length > 1) {
                  reasons.remove(reason);
                }
              }),
            )).toList(),
          ),
          const SizedBox(height: 18),
          const MockMap(label: 'Google Maps/Routes عند الربط الحقيقي'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.route_outlined, color: AppColors.primary),
              const SizedBox(width: 9),
              Expanded(child: Text('الـDemo يرتب النتائج بانحراف تجريبي. في الإنتاج، الـBackend سيحسب تطابق المسار والزمن عبر Google Maps Routes API.', style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: _start, icon: const Icon(Icons.favorite_rounded), label: const Text('شوف مين في سكتي')),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('مش هساعد دلوقتي')),
        ]),
      ),
    );
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(departureAt));
    if (t == null) return;
    final now = DateTime.now();
    setState(() => departureAt = DateTime(now.year, now.month, now.day, t.hour, t.minute));
  }

  void _start() {
    context.read<AlkhairCubit>().startHelperRoute(
      pickup: pickup.text.trim().isEmpty ? 'موقعي الحالي' : pickup.text.trim(),
      destination: destination.text.trim().isEmpty ? 'وجهتي' : destination.text.trim(),
      departureAt: departureAt,
      maxDetourMinutes: maxDetour,
      acceptedReasons: reasons,
    );
    Navigator.pop(context);
  }

  String _time(DateTime d) => '${d.hour > 12 ? d.hour - 12 : d.hour}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
}
