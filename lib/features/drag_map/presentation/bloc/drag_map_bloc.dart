import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_maps_app/core/client/i_maps_client.dart';
import 'package:flutter_maps_app/core/model/map_models.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:stream_transform/stream_transform.dart';

part 'drag_map_event.dart';
part 'drag_map_state.dart';

class DragMapBloc extends Bloc<DragMapEvent, DragMapState> {
  DragMapBloc({required this.mapsClient}) : super(DragMapState.initial()) {
    on<GetInitialPositionEvent>(_onGetInitialPosition);
    on<DragMarkerEvent>(_onDragMarker);
    on<GetAddressEvent>(
      _onGetAddress,
      // transformer in bloc is used to dictates how a BLoC processes incoming events, especially when they occur rapidly or simultaneously
      // transform the stream to prevent multiple requests when user is moving the marker
      transformer: (events, mapper) {
        // debounce to prevent multiple requests when user is moving the marker
        return events.debounce(const Duration(seconds: 3)).switchMap(mapper);
      },
    );
  }

  final IMapsClient mapsClient;

  Future<void> _onGetInitialPosition(
    GetInitialPositionEvent event,
    Emitter<DragMapState> emit,
  ) async {
    final markerId = MarkerId(event.idMarker);
    final updatedMarkers = Map<MarkerId, Marker>.from(state.markers);
    updatedMarkers[markerId] = Marker(
      markerId: markerId,
      position: event.latLng,
    );
    emit(state.copyWith(markers: updatedMarkers, isFirstTime: true));

    await Future<void>.delayed(const Duration(seconds: 3));
    emit(state.copyWith(isFirstTime: false));
  }

  void _onDragMarker(DragMarkerEvent event, Emitter<DragMapState> emit) {
    final markerId = MarkerId(event.idMarker);
    final updatedMarker = state.markers[markerId]?.copyWith(
      positionParam: event.latLng,
    );

    if (updatedMarker != null) {
      final updatedMarkers = Map<MarkerId, Marker>.from(state.markers);
      updatedMarkers[markerId] = updatedMarker;

      emit(state.copyWith(markers: updatedMarkers));
    }
  }

  Future<void> _onGetAddress(
    GetAddressEvent event,
    Emitter<DragMapState> emit,
  ) async {
    emit(state.copyWith(isLoadingAddress: true, clearError: true));

    try {
      final address = await mapsClient.getAddressFromPosition(
        position: (lat: event.lat, lng: event.lng),
      );

      emit(
        state.copyWith(
          dragMapData: address != null
              ? DragMapData(
                  position: (lat: event.lat, lng: event.lng),
                  formattedAddress: address,
                )
              : null,
          isLoadingAddress: false,
          clearError: address != null,
          errorMessage: address == null ? 'Unable to fetch address' : null,
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          isLoadingAddress: false,
          errorMessage: 'Failed to load address: $error',
        ),
      );
    }
  }
}
