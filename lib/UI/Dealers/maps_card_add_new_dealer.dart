import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:pediaPOS/core/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

import 'view_models/get_location/get_location_cubit.dart';
import 'view_models/get_location/get_location_state.dart';


class OSMdata {
  final String displayname;
  final double lat;
  final double lon;

  OSMdata({
    required this.displayname,
    required this.lat,
    required this.lon,
  });
}

class MapsCardAddNewAddress extends StatefulWidget {
  const MapsCardAddNewAddress({super.key});

  @override
  State<MapsCardAddNewAddress> createState() => _MapsCardAddNewAddressState();
}

class _MapsCardAddNewAddressState extends State<MapsCardAddNewAddress> {
  final TextEditingController _searchController = TextEditingController();
  final MapController mapController = MapController();
  final FocusNode _focusNode = FocusNode();
  List<OSMdata> _options = <OSMdata>[];
  var client = http.Client();
  Timer? _debounce;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetLocationCubit, GetLocationState>(
      builder: (context, state) {
        final cubit = context.read<GetLocationCubit>();
        return Column(
          children: [
            TextFormField(
                controller: _searchController,
                focusNode: _focusNode,
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: "ابحث عن العنوان",
                  /*hintStyle: AppStyles.textBody12.copyWith(
                    color: AppColors.luckyGrey,
                    fontWeight: FontWeight.w400,
                  ),*/
                  hintStyle: TextStyle(fontSize: 14, color: Colors.black54),
                  suffixIcon: Icon(
                    Icons.search,
                    color: Colors.black54,
                    size: 20,
                  ),
                  enabledBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                  focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xff2BA4C8), width: 0.5)),
                  isCollapsed: true,
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 13, horizontal: 10),
                ),
                onChanged: (String value) {
                  if (_debounce?.isActive ?? false) {
                    _debounce?.cancel();
                  }

                  _debounce =
                      Timer(const Duration(milliseconds: 100), () async {
                    if (kDebugMode) {
                      print(value);
                    }
                    var client = http.Client();
                    try {
                      String url =
                          'https://nominatim.openstreetmap.org/search?q=$value&format=json&polygon_geojson=1&addressdetails=1';
                      if (kDebugMode) {
                        print(url);
                      }
                      var response = await client.get(Uri.parse(url));
                      // var response = await client.post(Uri.parse(url));
                      var decodedResponse =
                          jsonDecode(utf8.decode(response.bodyBytes))
                              as List<dynamic>;
                      if (kDebugMode) {
                        print(decodedResponse);
                      }
                      _options = decodedResponse
                          .map(
                            (e) => OSMdata(
                              displayname: e['display_name'],
                              lat: double.parse(e['lat']),
                              lon: double.parse(e['lon']),
                            ),
                          )
                          .toList();
                      setState(() {});
                    } finally {
                      client.close();
                    }
                    setState(() {});
                  });
                }),
            StatefulBuilder(
              builder: ((context, setState) {
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _options.length > 3 ? 3 : _options.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(_options[index].displayname),
                      // subtitle: Text(
                      //     '${_options[index].lat},${_options[index].lon}'),
                      onTap: () {
                        cubit.onMapTap(LatLng(
                          _options[index].lat,
                          _options[index].lon,
                        ));
                        cubit.mapController.move(
                          LatLng(
                            _options[index].lat,
                            _options[index].lon,
                          ),
                          13,
                        );
                        _focusNode.unfocus();
                        _options.clear();
                        setState(() {});
                      },
                    );
                  },
                );
              }),
            ),
            SizedBox(
              height: 12,
            ),
            SizedBox(
              height: 200,
              child: Stack(
                children: [
                  BlocBuilder<GetLocationCubit, GetLocationState>(
                    builder: (context, state) {
                      final cubit = context.read<GetLocationCubit>();
                      return Stack(
                        children: [
                          FlutterMap(
                            mapController: cubit.mapController,
                            options: MapOptions(
                              keepAlive: true,
                              initialCenter: cubit.selectedLocation,
                              minZoom: 9,
                              maxZoom: 20,
                              initialZoom: 13,
                              onTap: (tapPosition, latLng) {
                                cubit.onMapTap(latLng);
                              },

                            ),
                            children: [
                              TileLayer(
                                urlTemplate: AppConst.urlTemplate,
                                subdomains: const ['a', 'b', 'c'],
                              ),
                              if (state is GetLocationSuccess)
                                MarkerLayer(markers: state.markers),
                            ],
                          ),


                        ],
                      );
                    },
                  ),

                  // Location button
                  Positioned(
                    right: 5,
                    bottom: 5,
                    child: IconButton(
                      onPressed: () {
                        final cubit = context.read<GetLocationCubit>();
                        cubit.mapController.move(cubit.selectedLocation, 13);
                      },
                      icon: const Icon(
                        CupertinoIcons.location_circle_fill,
                        color: Colors.grey,
                        size: 45,
                      ),
                    ),
                  ),

                  // Zoom buttons
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Column(
                      children: [
                        FloatingActionButton.small(
                          heroTag: "zoom_in",
                          onPressed: () {
                            final cubit = context.read<GetLocationCubit>();
                            double newZoom = cubit.mapController.camera.zoom + 1;
                            cubit.mapController.move(cubit.selectedLocation, newZoom);
                          },
                          child: const Icon(Icons.add),
                        ),
                        const SizedBox(height: 10),
                        FloatingActionButton.small(
                          heroTag: "zoom_out",
                          onPressed: () {
                            final cubit = context.read<GetLocationCubit>();
                            double newZoom = cubit.mapController.camera.zoom - 1;
                            cubit.mapController.move(cubit.selectedLocation, newZoom);
                          },
                          child: const Icon(Icons.remove),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                state is GetLocationSuccess ? state.locationInfo : '',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                state is GetLocationSuccess ? state.location.latitude.toString() :'',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                state is GetLocationSuccess ? state.location.longitude.toString() :'',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ShowLocationPage(
                              location: cubit.selectedLocation,
                            )),
                  );
                },
                icon: Icon(Icons.place)),
            SizedBox(
              height: 12,
            ),
          ],
        );
      },
    );
  }
}

class ShowLocationPage extends StatelessWidget {
  final LatLng location;

  const ShowLocationPage({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("العنوان المحدد")),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                minZoom: 9,
                maxZoom: 20,
                initialZoom: 13,
                initialCenter: location, // Set initial location
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  subdomains: const ['a', 'b', 'c'],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: location,
                      width: 40,
                      height: 40,
                      child: const Icon(Icons.location_pin,
                          color: Colors.red, size: 40),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              "Lat: ${location.latitude}, Lon: ${location.longitude}",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
              onPressed: () {
                openMapWithUrl(
                    latitude: location.latitude, longitude: location.longitude);
              },
              child: Text(' Google map عرض الموقع على')),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

Future<void> openMapWithUrl({
  required double latitude,
  required double longitude,
}) async {

  final geoUrl = "geo:$latitude,$longitude?q=$latitude,$longitude";

      await launchUrl(Uri.parse(geoUrl), mode: LaunchMode.externalApplication);


}

