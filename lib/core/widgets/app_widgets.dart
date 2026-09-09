import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PageContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const PageContainer({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24)});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class AlkhairLogo extends StatelessWidget {
  final double size;
  final bool showName;
  const AlkhairLogo({super.key, this.size = 70, this.showName = true});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(size * .3),
            boxShadow: const [BoxShadow(color: Color(0x1A0B5C4C), blurRadius: 20, offset: Offset(0, 8))],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.favorite_rounded, color: Colors.white, size: size * .45),
              Positioned(
                bottom: size * .18,
                child: Container(width: size * .36, height: size * .07, decoration: BoxDecoration(color: AppColors.warm, borderRadius: BorderRadius.circular(99))),
              ),
            ],
          ),
        ),
        if (showName) ...[
          const SizedBox(height: 12),
          Text('فيك الخير', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.primaryDark)),
          Text('لو في سكتك.. اعمل خير', style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}

class InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const InfoPill({super.key, required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: c.withOpacity(.08), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: c), const SizedBox(width: 6), Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c, fontWeight: FontWeight.w700))]),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const EmptyState({super.key, required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(children: [
        Container(width: 72, height: 72, decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle), child: Icon(icon, color: AppColors.primary, size: 31)),
        const SizedBox(height: 14),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 5),
        Text(subtitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

class MockMap extends StatelessWidget {
  final String? label;
  final bool route;
  const MockMap({super.key, this.label, this.route = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: const Color(0xFFF0F5F2), borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
      child: Stack(children: [
        ...List.generate(7, (i) => Positioned(top: 20.0 + i * 29, left: i.isEven ? -30 : 40, right: i.isEven ? 30 : -40, child: Transform.rotate(angle: i.isEven ? -.1 : .08, child: Container(height: 8, color: Colors.white)))),
        ...List.generate(5, (i) => Positioned(left: 35.0 + i * 92, top: -10, bottom: -10, child: Transform.rotate(angle: .05, child: Container(width: 7, color: Colors.white)))),
        if (route) Positioned(left: 65, right: 64, top: 93, child: Container(height: 4, decoration: BoxDecoration(color: AppColors.primary.withOpacity(.7), borderRadius: BorderRadius.circular(99)))),
        const Positioned(right: 46, top: 73, child: Icon(Icons.location_on_rounded, color: AppColors.primaryDark, size: 30)),
        const Positioned(left: 50, top: 71, child: Icon(Icons.favorite_rounded, color: AppColors.warm, size: 28)),
        if (label != null) Positioned(right: 12, bottom: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: Text(label!, style: Theme.of(context).textTheme.bodySmall))),
      ]),
    );
  }
}
