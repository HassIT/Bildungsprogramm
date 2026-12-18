import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../config/map_config.dart';
import '../l10n/l10n.dart';
import '../models/models.dart';

/// Karte mit einem oder mehreren Veranstaltungsstandorten.
///
/// Die Karte nutzt die in [MapConfig] konfigurierten Kacheln und zeigt für
/// jeden Termin mit hinterlegter Geolocation einen Marker. Ein Tipp auf den
/// Marker wählt den Termin aus.
class EventMap extends StatefulWidget {
  const EventMap({
    super.key,
    required this.events,
    this.height = 240,
    this.selectedId,
    this.onEventSelected,
    this.onEventOpen,
    this.zoom = 16,
    this.showAttribution = true,
  });

  final List<CourseEvent> events;
  final double height;
  final String? selectedId;
  final ValueChanged<CourseEvent>? onEventSelected;
  final ValueChanged<CourseEvent>? onEventOpen;
  final double zoom;
  final bool showAttribution;

  /// Alle Termine, für die tatsächlich Koordinaten vorliegen.
  List<CourseEvent> get located =>
      events.where((event) => event.hasCoordinates).toList(growable: false);

  @override
  State<EventMap> createState() => _EventMapState();
}

class _EventMapState extends State<EventMap> {
  final MapController _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<LatLng> get _points => widget.located
      .map((event) => LatLng(event.latitude!, event.longitude!))
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final located = widget.located;

    if (located.isEmpty) {
      return Container(
        height: widget.height,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l.eventMap_noCoordinates,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    final points = _points;
    CourseEvent? selected;
    for (final event in located) {
      if (event.id == widget.selectedId) {
        selected = event;
        break;
      }
    }

    final options = points.length == 1
        ? MapOptions(
            initialCenter: points.first,
            initialZoom: widget.zoom,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          )
        : MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: LatLngBounds.fromPoints(points),
              padding: const EdgeInsets.all(48),
              maxZoom: widget.zoom,
            ),
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          );

    return Container(
      height: widget.height,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: options,
            children: [
              TileLayer(
                urlTemplate: MapConfig.tileUrlTemplate,
                userAgentPackageName: MapConfig.userAgentPackageName,
                maxNativeZoom: MapConfig.maxNativeZoom,
              ),
              MarkerLayer(
                markers: [
                  for (final event in located)
                    _marker(
                      event,
                      selectedId: selected?.id,
                      color: theme.colorScheme.primary,
                      selectedColor: theme.colorScheme.error,
                    ),
                ],
              ),
              if (widget.showAttribution)
                SimpleAttributionWidget(
                  source: Text(
                    l10n.map_attribution,
                    style: theme.textTheme.labelSmall,
                  ),
                  backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.85),
                ),
            ],
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Column(
              children: [
                _zoomButton(
                  theme,
                  icon: Icons.add,
                  tooltip: l.eventMap_zoomIn,
                  onPressed: () => _controller.move(
                    _controller.camera.center,
                    (_controller.camera.zoom + 1).clamp(2, 19),
                  ),
                ),
                const SizedBox(height: 6),
                _zoomButton(
                  theme,
                  icon: Icons.remove,
                  tooltip: l.eventMap_zoomOut,
                  onPressed: () => _controller.move(
                    _controller.camera.center,
                    (_controller.camera.zoom - 1).clamp(2, 19),
                  ),
                ),
              ],
            ),
          ),
          if (selected != null)
            Positioned(
              left: 10,
              right: 64,
              bottom: 10,
              child: _SelectedEventBadge(
                event: selected,
                onOpen: widget.onEventOpen == null
                    ? null
                    : () => widget.onEventOpen!(selected!),
              ),
            ),
        ],
      ),
    );
  }

  Marker _marker(
    CourseEvent event, {
    required String? selectedId,
    required Color color,
    required Color selectedColor,
  }) {
    final isSelected = event.id == selectedId;
    return Marker(
      point: LatLng(event.latitude!, event.longitude!),
      width: isSelected ? 52 : 42,
      height: isSelected ? 52 : 42,
      alignment: Alignment.bottomCenter,
      child: GestureDetector(
        onTap: () => widget.onEventSelected?.call(event),
        child: Icon(
          Icons.location_on,
          size: isSelected ? 48 : 38,
          color: isSelected ? selectedColor : color,
          shadows: const [
            Shadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
      ),
    );
  }

  Widget _zoomButton(
    ThemeData theme, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: theme.colorScheme.surface.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(8),
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
      ),
    );
  }
}

class _SelectedEventBadge extends StatelessWidget {
  const _SelectedEventBadge({required this.event, this.onOpen});

  final CourseEvent event;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (event.location != null)
                  Text(
                    event.location!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (onOpen != null)
            TextButton(
              onPressed: onOpen,
              child: Text(l.eventMap_details),
            ),
        ],
      ),
    );
  }
}
