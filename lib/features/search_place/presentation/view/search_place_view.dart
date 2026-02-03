import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_maps_app/core/client/i_maps_client.dart';
import 'package:flutter_maps_app/core/model/map_models.dart';
import 'package:flutter_maps_app/core/model/response/places/place_search_result.dart';
import 'package:flutter_maps_app/core/utils/error_handler.dart';
import 'package:flutter_maps_app/features/drag_map/presentation/view/drag_map_view.dart';
import 'package:flutter_maps_app/features/search_place/presentation/bloc/search_place_bloc.dart';
import 'package:flutter_maps_app/l10n/app_localizations.dart';

class SearchPlacePage extends StatelessWidget {
  const SearchPlacePage({required this.lat, required this.lng, super.key});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchPlaceBloc(
        mapsClient: context.read<IMapsClient>(),
      ),
      child: SearchPlaceView(lat: lat, lng: lng),
    );
  }
}

class SearchPlaceView extends StatefulWidget {
  const SearchPlaceView({required this.lat, required this.lng, super.key});

  final double lat;
  final double lng;

  @override
  State<SearchPlaceView> createState() => _SearchPlaceViewState();
}

class _SearchPlaceViewState extends State<SearchPlaceView> {
  late final TextEditingController _textController;
  bool _showCancelButton = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _textController
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final shouldShow = _textController.text.isNotEmpty;
    if (_showCancelButton != shouldShow) {
      setState(() => _showCancelButton = shouldShow);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textFieldBorder = OutlineInputBorder(
      borderRadius: .circular(16),
      borderSide: const BorderSide(width: 2, color: Color(0xFF4285F4)),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: const Color(0xFF2C2C2C),
        title: Text(
          AppLocalizations.of(context)!.searchAddressTitle,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const .all(16),
        child: Column(
          spacing: 16,
          children: <Widget>[
            TextField(
              controller: _textController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                border: .none,
                fillColor: const Color(0xFF2C2C2C),
                hintText: AppLocalizations.of(context)!.searchAddressHint,
                contentPadding: const .symmetric(horizontal: 16),
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF4285F4)),
                focusedBorder: textFieldBorder,
                enabledBorder: textFieldBorder,
                suffixIcon: _showCancelButton
                    ? IconButton(
                        icon: const Icon(Icons.cancel, color: Colors.white54),
                        onPressed: () {
                          _textController.clear();
                          _onSearchPlace(context);
                        },
                      )
                    : null,
              ),
              onChanged: (value) => _onSearchPlace(context, value: value),
            ),
            ElevatedButton.icon(
              onPressed: () => _onDragMap(context),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const .fromHeight(48),
                padding: const .symmetric(vertical: 14),
                backgroundColor: const Color(0xFF4285F4),
                shape: RoundedRectangleBorder(borderRadius: .circular(16)),
              ),
              icon: const Icon(Icons.map, size: 22),
              label: Text(
                AppLocalizations.of(context)!.selectLocationOnMap,
                style: const TextStyle(fontSize: 16, fontWeight: .w500),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.my_location, color: Color(0xFF4285F4)),
              title: Text(
                AppLocalizations.of(context)!.useMyCurrentLocation,
                style: const TextStyle(color: Colors.white, fontWeight: .w500),
              ),
              onTap: () => _useCurrentLocation(context),
            ),
            Expanded(
              child: BlocConsumer<SearchPlaceBloc, SearchPlaceState>(
                listener: (_, state) {
                  if (state.errorMessage != null) {
                    showErrorSnackBar(context, state.errorMessage!);
                  }
                },
                builder: (_, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.places.isNotEmpty) {
                    return ListView.builder(
                      itemCount: state.places.length,
                      itemBuilder: (_, index) {
                        final place = state.places[index];
                        return ListTile(
                          leading: Icon(
                            index == 0 ? Icons.star : Icons.star_border,
                            color: index == 0
                                ? const Color(0xFF4285F4)
                                : Colors.white54,
                          ),
                          title: RichText(
                            text: TextSpan(
                              children: _highlightOccurrences(
                                place.name,
                                _textController.text,
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: .w500,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          subtitle: Text(
                            place.formattedAddress,
                            style: const TextStyle(color: Colors.white54),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white24,
                            size: 16,
                          ),
                          onTap: () => _selectPlace(context, place),
                        );
                      },
                    );
                  }

                  return const Offstage();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onSearchPlace(BuildContext context, {String? value}) {
    context.read<SearchPlaceBloc>().add(
      SearchPlaceQueryEvent(
        query: value ?? '',
        position: (lat: widget.lat, lng: widget.lng),
      ),
    );
  }

  void _selectPlace(BuildContext context, PlaceSearchResult place) {
    FocusScope.of(context).requestFocus(FocusNode());

    _returnToMapScreen(
      context,
      DragMapData(
        position: (lat: place.lat, lng: place.lng),
        formattedAddress: place.formattedAddress,
      ),
    );
  }

  Future<void> _onDragMap(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute<DragMapData>(
        builder: (_) => DragMapPage(lat: widget.lat, lng: widget.lng),
      ),
    );
    if (result != null && context.mounted) _returnToMapScreen(context, result);
  }

  void _returnToMapScreen(BuildContext context, DragMapData mapData) {
    Navigator.of(context).pop(
      <dynamic>[
        mapData.formattedAddress,
        mapData.position.lat,
        mapData.position.lng,
        // added isCurrentLocation to pass it to the map screen
        mapData.isCurrentLocation,
      ],
    );
  }

  void _useCurrentLocation(BuildContext context) {
    _returnToMapScreen(
      context,
      DragMapData(
        position: (lat: widget.lat, lng: widget.lng),
        formattedAddress: AppLocalizations.of(
          context,
        )!.currentLocationMarkerTitle,
        isCurrentLocation: true,
      ),
    );
  }

  List<TextSpan> _highlightOccurrences(String text, String query) {
    if (query.isEmpty) return [TextSpan(text: text)];

    final matches = query.toLowerCase();
    final lowerText = text.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    var indexOfHighlight = lowerText.indexOf(matches);

    while (indexOfHighlight != -1) {
      if (indexOfHighlight > start) {
        spans.add(TextSpan(text: text.substring(start, indexOfHighlight)));
      }

      spans.add(
        TextSpan(
          text: text.substring(
            indexOfHighlight,
            indexOfHighlight + query.length,
          ),
          style: const TextStyle(
            color: Color(0xFF4285F4),
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      start = indexOfHighlight + query.length;
      indexOfHighlight = lowerText.indexOf(matches, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return spans;
  }
}
