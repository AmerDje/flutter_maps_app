import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_maps_app/core/bloc/locale_bloc.dart';
import 'package:flutter_maps_app/core/bloc/settings_bloc.dart';
import 'package:flutter_maps_app/core/client/i_maps_client.dart';
import 'package:flutter_maps_app/core/model/map_models.dart';
import 'package:flutter_maps_app/core/model/response/directions/compute_routes_response.dart';
import 'package:flutter_maps_app/core/style/app_style.dart';
import 'package:flutter_maps_app/core/utils/error_handler.dart';
import 'package:flutter_maps_app/features/home/presentation/bloc/map_bloc.dart';
import 'package:flutter_maps_app/features/search_place/presentation/view/search_place_view.dart';
import 'package:flutter_maps_app/l10n/app_localizations.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

part '../widgets/map_destination.dart';
part '../widgets/map_style_bottom_sheet.dart';
part '../widgets/map_widget.dart';
part '../widgets/route_info_card.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MapBloc(mapsClient: context.read<IMapsClient>()),
      child: const MapView(),
    );
  }
}

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  bool _isRouteActivated = false;
  GoogleMapController? _googleMapController;

  @override
  void initState() {
    super.initState();

    context.read<SettingsBloc>()
      ..add(const StartPositionStreamEvent())
      ..add(const InitMapModeEvent());
  }

  @override
  void dispose() {
    _googleMapController?.dispose();
    _googleMapController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (_, current) => current.position != null,
      listener: (_, state) => context.read<MapBloc>().add(
        SetOriginMarkerEvent(
          lat: state.position!.latitude,
          lng: state.position!.longitude,
          title: AppLocalizations.of(context)!.currentLocationMarkerTitle,
          snippet: AppLocalizations.of(context)!.currentLocationMarkerSnippet,
        ),
      ),
      child: Scaffold(
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (_, state) {
            final size = MediaQuery.sizeOf(context);
            if (state.position != null) {
              return SizedBox.fromSize(
                size: Size(size.width, size.height),
                child: BlocListener<MapBloc, MapState>(
                  listenWhen: (previous, current) =>
                      previous.destination != current.destination ||
                      previous.routeData != current.routeData,
                  listener: (_, mapState) {
                    if (mapState.errorMessage != null) {
                      showErrorSnackBar(context, mapState.errorMessage!);
                    }

                    // Only go to destination if we are NOT currently viewing a route
                    if (mapState.destination != null && !_isRouteActivated) {
                      _goToDestination();
                    }

                    if (mapState.polylines.isNotEmpty && _isRouteActivated) {
                      if (mapState.routeData != null) {
                        _setFixCamera(mapState.routeData!.bounds);
                      }
                    }
                  },
                  child: MapWidget(
                    onMapCreated: (controller) {
                      _googleMapController = controller;
                    },
                    onGoToDestination: _goToDestination,
                    onCalculateRoute: _setRoutePolyline,
                    onClearMap: _clearMap,
                    onStartNavigation: _launchExternalMap,
                  ),
                ),
              );
            } else if (state.errorMessage != null) {
              return SizedBox.fromSize(
                size: Size(size.width, size.height),
                child: Center(
                  child: Text(
                    translateError(context, state.errorMessage!),
                    style: const TextStyle(fontSize: 25, color: Colors.red),
                  ),
                ),
              );
            } else {
              return SizedBox.fromSize(
                size: Size(size.width, size.height),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
          },
        ),
        floatingActionButton: BlocSelector<SettingsBloc, SettingsState, bool>(
          selector: (state) => state.position != null,
          builder: (_, state) => switch (state) {
            false => const Offstage(),
            true => FloatingActionButton(
              heroTag: 'Location',
              onPressed: _goToOrigin,
              tooltip: AppLocalizations.of(context)!.currentLocationTooltip,
              backgroundColor: const Color(0xFF4285F4),
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          },
        ),
      ),
    );
  }

  void _goToOrigin() {
    final origin = context.read<MapBloc>().state.origin;
    if (origin == null) return;

    _googleMapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(origin.lat, origin.lng), zoom: 16),
      ),
    );
  }

  void _goToDestination() {
    final destination = context.read<MapBloc>().state.destination;
    if (destination == null) return;

    _isRouteActivated = false;

    final currentLatLng = LatLng(destination.lat, destination.lng);
    _googleMapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        // bearing and tilt are used to rotate the map
        CameraPosition(target: currentLatLng, zoom: 16, bearing: 90, tilt: 45),
      ),
    );
  }

  void _setRoutePolyline() {
    final state = context.read<MapBloc>().state;
    if (state.origin == null || state.destination == null) return;

    _isRouteActivated = true;
    final settingState = context.read<SettingsBloc>().state;

    context.read<MapBloc>().add(
      SetPolylineEvent(
        origin: (lat: state.origin!.lat, lng: state.origin!.lng),
        destination: (lat: state.destination!.lat, lng: state.destination!.lng),
        polylineColor: AppColors.primary,
        optionParams: (
          showTraffic: settingState.showTraffic,
          isTransport: settingState.showTransport,
        ),
      ),
    );
  }

  void _setFixCamera(DirectionBounds bounds) {
    _googleMapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(bounds.southwest.lat, bounds.southwest.lng),
          northeast: LatLng(bounds.northeast.lat, bounds.northeast.lng),
        ),
        40,
      ),
    );
  }

  void _clearMap() {
    _isRouteActivated = false;
    context.read<MapBloc>().add(const ClearMapEvent());
    _goToOrigin();
  }

  Future<void> _launchExternalMap() async {
    final state = context.read<MapBloc>().state;
    if (state.destination == null) return;

    final lat = state.destination!.lat;
    final lng = state.destination!.lng;

    // 1. Try Google Maps Native Intent (Android)
    final googleNavUri = Uri.parse('google.navigation:q=$lat,$lng&mode=d');

    // 2. Apple Maps (iOS Native)
    final appleMapsUri = Uri.parse('https://maps.apple.com/?daddr=$lat,$lng');

    // 3. Google Maps Web Fallback (Works everywhere)
    final googleWebUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );

    try {
      if (Platform.isAndroid && await canLaunchUrl(googleNavUri)) {
        await launchUrl(googleNavUri);
      } else if (Platform.isIOS && await canLaunchUrl(appleMapsUri)) {
        await launchUrl(appleMapsUri);
      } else {
        // If native apps aren't found, launch the web version
        // in an external browser
        await launchUrl(googleWebUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Handle cases where no browser or map app is available
      debugPrint('Could not launch map: $e');
    }
  }
}
