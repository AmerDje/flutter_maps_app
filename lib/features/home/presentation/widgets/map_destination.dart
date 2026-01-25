import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_maps_app/features/home/presentation/bloc/map_bloc.dart';
import 'package:flutter_maps_app/l10n/app_localizations.dart';

class MapDestination extends StatelessWidget {
  const MapDestination({
    required this.onClearMap,
    required this.onGoToDestination,
    required this.onCalculateRoute,
    super.key,
  });

  final VoidCallback onClearMap;
  final VoidCallback? onGoToDestination;
  final VoidCallback? onCalculateRoute;

  @override
  Widget build(BuildContext context) {
    final isCurrentLocation = context.select<MapBloc, bool>(
      (bloc) => bloc.state.isCurrentLocation,
    );

    final currentAddress = context.select<MapBloc, String>(
      (bloc) => isCurrentLocation
          ? AppLocalizations.of(context)!.currentLocationMarkerTitle
          : bloc.state.address ??
                AppLocalizations.of(context)!.selectedLocation,
    );

    final buttonOptions = [
      (
        function: onGoToDestination,
        backgroundColor: const Color(0xFF3C4043),
        icon: Icons.place,
        text: AppLocalizations.of(context)!.viewAction,
      ),
      if (!isCurrentLocation)
        (
          function: onCalculateRoute,
          backgroundColor: const Color(0xFF4285F4),
          icon: Icons.directions_car,
          text: AppLocalizations.of(context)!.routeAction,
        ),
    ];

    return SafeArea(
      child: Padding(
        padding: const .fromLTRB(16, 16, 16, 80),
        child: Container(
          padding: const .all(16),
          decoration: BoxDecoration(
            borderRadius: .circular(16),
            color: const Color(0xFF2C2C2C),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black.withValues(alpha: .3),
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            spacing: 12,
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: <Widget>[
              Row(
                spacing: 12,
                children: <Widget>[
                  const Icon(Icons.location_on, color: Color(0xFF4285F4)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: <Widget>[
                        Text(
                          AppLocalizations.of(context)!.destinationTitle,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          currentAddress,
                          maxLines: 2,
                          overflow: .ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: .w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54),
                    onPressed: onClearMap,
                    tooltip: AppLocalizations.of(
                      context,
                    )!.clearDestinationTooltip,
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: <Widget>[
                  for (final item in buttonOptions)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: item.function,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const .symmetric(vertical: 12),
                          backgroundColor: item.backgroundColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: .circular(12),
                          ),
                        ),
                        icon: Icon(item.icon, size: 20),
                        label: Text(item.text),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
