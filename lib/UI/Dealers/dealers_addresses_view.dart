import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:latlong2/latlong.dart';
import 'package:pediaPOS/Data/Models/SQLiteModels/pos_tbldealers_model.dart';
import 'package:pediaPOS/core/utils/network/sqlite.dart';

import '../../core/utils/common_use_functions.dart';
import '../../core/utils/constants.dart';
import 'view_models/get_location/get_location_cubit.dart';
import 'view_models/get_location/get_location_state.dart';

class DealersAddressesView extends StatefulWidget {
  const DealersAddressesView({super.key});

  @override
  State<DealersAddressesView> createState() => _DealersAddressesViewState();
}

class _DealersAddressesViewState extends State<DealersAddressesView> {
  var controlerDealerName = TextEditingController();
  var controlerDealerMobile = TextEditingController();

  var controlerDealerAddress = TextEditingController();
  String? selectedDealerLatitude;

  String? selectedDealerLongitude;
  String? selectedDealerName;
  String? selectedDealerAddress;

  @override
  void initState() {
    super.initState();
  }

  Widget buildTableCell(String text, {bool isHeader = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
      alignment: Alignment.center,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontFamily: "alex",
          fontWeight: isHeader ? FontWeight.bold : FontWeight.w300,
          color: isHeader ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xff415769),
        elevation: 10,
        centerTitle: true,
        leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 21,
            )),
        title: const Text(
          " عناوين العملاء",
          style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontFamily: "alex"),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(
            0.0,
          ),
          child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(
                  height: 20,
                ),
                Image.asset(
                  'assets/images/spending.png',
                  width: 55,
                  height: 55,
                ),
                const SizedBox(
                  height: 20,
                ),
                Column(
                  children: [
                    const SizedBox(height: 7),
                    SizedBox(
                      height: 50,
                      child: TypeAheadField<PosTblDealersModel>(
                        hideOnEmpty: true,
                        hideOnSelect: true,
                        hideWithKeyboard: true,
                        hideOnUnfocus: true,
                        controller: controlerDealerName,
                        suggestionsCallback: (pattern) async {
                          if (pattern.length > 1) {
                            var dealer = await SQLiteDbProvider.db
                                .getDealerByName(pattern);
                            print('selected dealer$dealer');
                            return dealer;
                          } else {
                            return [];
                          }
                        },
                        builder: (context, controller, focusNode) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: TextFormField(
                              textDirection: TextDirection.rtl,
                              controller: controller,
                              focusNode: focusNode,
                              autofocus: false,
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 14.5),
                              decoration: InputDecoration(
                                hintText: "اسم العميل ",
                                suffixIcon: Icon(Icons.person_add_alt),
                                hintStyle: TextStyle(
                                    fontSize: 14, color: Colors.black54),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Color(0xff2BA4C8), width: 0.5)),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Color(0xff2BA4C8), width: 0.5)),
                                isCollapsed: true,
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 13, horizontal: 10),
                              ),
                            ),
                          );
                        },
                        itemBuilder: (context, dealer) {
                          final x = dealer;
                          return ListTile(
                            title: Text(
                              "${x.dealerName}  ",
                              style: TextStyle(color: Colors.black),
                            ),
                          );
                        },
                        onSelected: (dealer) async {
                          setState(() {
                            selectedDealerName = dealer.dealerName;
                            selectedDealerLatitude = dealer.latitude;
                            selectedDealerLongitude = dealer.longitude;
                            selectedDealerAddress = dealer.address;
                          });
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            final cubit =
                            BlocProvider.of<GetLocationCubit>(context);
                            if (cubit.mapController.camera != null) {
                              cubit.mapController.move(
                                LatLng(double.parse(selectedDealerLatitude!),
                                    double.parse(selectedDealerLongitude!)),
                                13,
                              );
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                if (selectedDealerName != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    child: Text(
                      'اسم العميل: $selectedDealerName',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                SizedBox(
                  height: 6,
                ),
                if (selectedDealerAddress != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    child: Text(
                      'عنوان العميل: $selectedDealerAddress',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                SizedBox(
                  height: 16,
                ),

                /* Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'latitude: $selectedDealerLatitude',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'latitude: $selectedDealerLongitude',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),*/

                if (selectedDealerLatitude != null ||
                    selectedDealerLatitude != null)
                  (selectedDealerLatitude != '' ||
                      selectedDealerLongitude != '')
                      ? ShowLocationPage(
                    location: LatLng(
                        double.parse(selectedDealerLatitude!),
                        double.parse(selectedDealerLongitude!)),
                  )
                      : SizedBox(),
              ]),
        ),
      ),
    );
  }
}

class ShowLocationPage extends StatelessWidget {
  final LatLng location;

  const ShowLocationPage({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetLocationCubit, GetLocationState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          16,
                        )),
                    height: 400,
                    child: FlutterMap(
                      mapController: BlocProvider
                          .of<GetLocationCubit>(context)
                          .mapController,
                      options: MapOptions(
                        keepAlive: true,
                        minZoom: 9,
                        maxZoom: 20,
                        initialZoom: 13,
                        initialCenter: location,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: AppConst.urlTemplate,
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
                  // Location button
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: GestureDetector(
                      onTap: () {
                        final cubit = context.read<GetLocationCubit>();
                        cubit.mapController.move(location, 13);
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.blue, // Change to desired color
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.navigation_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                  // Zoom buttons
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            final cubit = context.read<GetLocationCubit>();
                            double newZoom =
                                cubit.mapController.camera.zoom + 1;
                            cubit.mapController.move(location, newZoom);
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.blue, // Change to desired color
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            final cubit = context.read<GetLocationCubit>();
                            double newZoom =
                                cubit.mapController.camera.zoom - 1;
                            cubit.mapController.move(location, newZoom);
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.blue, // Change to desired color
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.remove,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
                        latitude: location.latitude,
                        longitude: location.longitude);
                  },
                  child: Text(
                    ' Google map عرض الموقع على',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff2BA4C8)),
                  )),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
