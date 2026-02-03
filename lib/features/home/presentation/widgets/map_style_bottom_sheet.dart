part of '../view/map_view.dart';

class _MapStyleBottomSheet extends StatefulWidget {
  const _MapStyleBottomSheet();

  @override
  State<_MapStyleBottomSheet> createState() => _MapStyleBottomSheetState();
}

class _MapStyleBottomSheetState extends State<_MapStyleBottomSheet> {
  late MapMode _checkMapMode;
  late bool _checkTraffic;
  late bool _checkTransport;

  @override
  void initState() {
    super.initState();
    final state = context.read<SettingsBloc>().state;
    _checkMapMode = state.mapMode;
    _checkTraffic = state.showTraffic;
    _checkTransport = state.showTransport;
  }

  @override
  Widget build(BuildContext context) {
    // Note: We don't watch for bloc changes here to preserve the "cancelable" nature of the sheet.
    // If we watched, external updates would overwrite the user's pending selection.

    final styleOptions = <({String title, MapMode mode})>[
      (title: AppLocalizations.of(context)!.styleDefault, mode: .none),
      (title: AppLocalizations.of(context)!.styleNight, mode: .night),
      (
        title: AppLocalizations.of(context)!.styleNightBlue,
        mode: .nightBlue,
      ),
      (title: AppLocalizations.of(context)!.styleUber, mode: .uber),
      (
        title: AppLocalizations.of(context)!.stylePersonal,
        mode: .personal,
      ),
    ];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .8,
      child: Padding(
        padding: const .fromLTRB(24, 0, 24, 24),
        child: Column(
          spacing: 24,
          children: <Widget>[
            Column(
              crossAxisAlignment: .start,
              children: <Widget>[
                Row(
                  spacing: 12,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.mapStyleTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: .bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                Text(
                  AppLocalizations.of(context)!.mapStyleSubtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: <Widget>[
                  SliverGrid.count(
                    crossAxisCount: 2,
                    childAspectRatio: .85,
                    children: <Widget>[
                      for (final item in styleOptions)
                        _MapStyleCard(
                          title: item.title,
                          imagePath: item.mode.imagePath,
                          mode: item.mode,
                          isSelected: _checkMapMode == item.mode,
                          onTap: () =>
                              setState(() => _checkMapMode = item.mode),
                        ),
                    ],
                  ),
                  const SliverToBoxAdapter(
                    child: Divider(color: Colors.white54),
                  ),
                  SliverToBoxAdapter(
                    child: _MapOptionsSection(
                      showTraffic: _checkTraffic,
                      showTransport: _checkTransport,
                      onTrafficChanged: (val) =>
                          setState(() => _checkTraffic = val),
                      onTransportChanged: (val) =>
                          setState(() => _checkTransport = val),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(
                (_checkMapMode, _checkTraffic, _checkTransport),
              ),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const .fromHeight(48),
                padding: const .symmetric(vertical: 12),
                backgroundColor: const Color(0xFF4285F4),
                shape: RoundedRectangleBorder(borderRadius: .circular(12)),
              ),
              child: Text(
                AppLocalizations.of(context)!.applyChanges,
                style: const TextStyle(fontSize: 16, fontWeight: .w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapStyleCard extends StatelessWidget {
  const _MapStyleCard({
    required this.title,
    required this.imagePath,
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String imagePath;
  final MapMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        color: const Color(0xFF2C2C2C),
        clipBehavior: .antiAliasWithSaveLayer,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(12),
          side: isSelected
              ? const BorderSide(color: Color(0xFF4285F4), width: 2)
              : .none,
        ),
        child: Column(
          spacing: 10,
          crossAxisAlignment: .stretch,
          children: <Widget>[
            Expanded(
              child: Stack(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: .circular(10),
                    ),
                    child: SizedBox.square(
                      dimension: .infinity,
                      child: Image.asset(imagePath, fit: .cover),
                    ),
                  ),
                  if (isSelected)
                    const Align(
                      alignment: .topRight,
                      child: Padding(
                        padding: .all(10),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: .circle,
                            color: Colors.white,
                          ),
                          child: Icon(
                            Icons.check_circle,
                            color: Color(0xFF4285F4),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const .fromLTRB(12, 0, 12, 12),
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: .w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapOptionsSection extends StatelessWidget {
  const _MapOptionsSection({
    required this.showTraffic,
    required this.showTransport,
    required this.onTrafficChanged,
    required this.onTransportChanged,
  });

  final bool showTraffic;
  final bool showTransport;
  final ValueChanged<bool> onTrafficChanged;
  final ValueChanged<bool> onTransportChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final item in [OptionSection.traffic, OptionSection.transport])
          Row(
            spacing: 12,
            children: <Widget>[
              Icon(
                switch (item) {
                  .traffic => Icons.traffic,
                  .transport => Icons.directions_bus,
                },
                color: Colors.white70,
              ),
              Expanded(
                child: Text(
                  switch (item) {
                    .traffic => AppLocalizations.of(context)!.trafficOption,
                    .transport => AppLocalizations.of(
                      context,
                    )!.publicTransportOption,
                  },
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              Switch(
                value: switch (item) {
                  .traffic => showTraffic,
                  .transport => showTransport,
                },
                onChanged: (value) => switch (item) {
                  .traffic => onTrafficChanged(value),
                  .transport => onTransportChanged(value),
                },
                activeThumbColor: const Color(0xFF4285F4),
                activeTrackColor: const Color(0xFF4285F4).withValues(alpha: .5),
              ),
            ],
          ),
      ],
    );
  }
}
