import 'package:url_launcher/url_launcher.dart';

Future<void> openMapWithUrl({
  required double latitude,
  required double longitude,
}) async {
  final geoUrl = "geo:$latitude,$longitude?q=$latitude,$longitude";

  await launchUrl(Uri.parse(geoUrl), mode: LaunchMode.externalApplication);
}
