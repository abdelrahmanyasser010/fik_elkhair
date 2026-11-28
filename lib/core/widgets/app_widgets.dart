import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../constants/map_constants.dart';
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
      decoration: BoxDecoration(color: c.withValues(alpha: .08), borderRadius: BorderRadius.circular(99)),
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

class PlacePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  const PlacePickerTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.selected = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: AppColors.primary, size: 21),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: selected ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ]),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}

class RouteMapPreview extends StatelessWidget {
  final String origin;
  final String destination;
  final String? badge;
  final bool showRoute;
  final double? originLat;
  final double? originLng;
  final double? destinationLat;
  final double? destinationLng;

  const RouteMapPreview({
    super.key,
    required this.origin,
    required this.destination,
    this.badge,
    this.showRoute = true,
    this.originLat,
    this.originLng,
    this.destinationLat,
    this.destinationLng,
  });

  @override
  Widget build(BuildContext context) {
    final hasOrigin = originLat != null && originLng != null;
    final hasDest = destinationLat != null && destinationLng != null;

    if (hasOrigin) {
      final originPoint = LatLng(originLat!, originLng!);
      final destPoint = hasDest ? LatLng(destinationLat!, destinationLng!) : null;
      final center = destPoint != null
          ? LatLng((originPoint.latitude + destPoint.latitude) / 2, (originPoint.longitude + destPoint.longitude) / 2)
          : originPoint;

      return Container(
        height: 205,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: hasDest ? 12.0 : 14.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: MapConstants.tileUrlTemplate,
                  userAgentPackageName: 'com.feekalkhair.app',
                  maxZoom: 19,
                ),
                if (destPoint != null && showRoute)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [originPoint, destPoint],
                        strokeWidth: 4,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: originPoint,
                      width: 32,
                      height: 32,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                        child: const Icon(Icons.my_location_rounded, color: Colors.white, size: 16),
                      ),
                    ),
                    if (destPoint != null)
                      Marker(
                        point: destPoint,
                        width: 32,
                        height: 32,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7B955),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                          ),
                          child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 12,
              left: 12,
              bottom: 11,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .96),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$origin  ←  $destination',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.ink),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        badge!,
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 205,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5F2),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(children: [
        ...List.generate(
          7,
          (i) => Positioned(
            top: 18.0 + i * 29,
            left: i.isEven ? -28 : 38,
            right: i.isEven ? 28 : -38,
            child: Transform.rotate(
              angle: i.isEven ? -.1 : .08,
              child: Container(height: 8, color: Colors.white),
            ),
          ),
        ),
        ...List.generate(
          5,
          (i) => Positioned(
            left: 32.0 + i * 92,
            top: -10,
            bottom: -10,
            child: Transform.rotate(angle: .05, child: Container(width: 7, color: Colors.white)),
          ),
        ),
        if (showRoute)
          Positioned(
            left: 64,
            right: 64,
            top: 94,
            child: Container(
              height: 4,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: .72), borderRadius: BorderRadius.circular(99)),
            ),
          ),
        const Positioned(right: 44, top: 73, child: Icon(Icons.my_location_rounded, color: AppColors.primaryDark, size: 25)),
        const Positioned(left: 48, top: 70, child: Icon(Icons.location_on_rounded, color: AppColors.warm, size: 30)),
        Positioned(
          right: 12,
          left: 12,
          bottom: 11,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .96), borderRadius: BorderRadius.circular(13)),
            child: Row(children: [
              Expanded(
                child: Text(
                  '$origin  ←  $destination',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Text(badge!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}
