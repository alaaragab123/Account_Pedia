import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/services.dart' show rootBundle;
import 'package:permission_handler/permission_handler.dart';

class BluetoothPrinter {
  static const int chunkSize = 509;
  /// Requests Bluetooth permissions for Android 12+.
  Future<void> requestPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location
    ].request();
  }

  /// Main function to print an image to a Bluetooth printer.
  Future<void> printImage(String imagePath) async {
    // Ensure Bluetooth permissions
    await requestPermissions();

    // Scan and find Bluetooth devices
    List<BluetoothDevice> devices = await _scanAndFindDevices();

    if (devices.isNotEmpty) {
      BluetoothDevice device = devices.first;

      // Connect to the selected Bluetooth device
      await device.connect();

      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      print(device.isConnected);
      try {
        // Discover services and characteristics
        List<BluetoothService> services = await device.discoverServices();

        // Find a writable characteristic
        BluetoothCharacteristic? writeCharacteristic;
        for (BluetoothService service in services) {
          for (BluetoothCharacteristic characteristic in service.characteristics) {
            if (characteristic.properties.write) {
              writeCharacteristic = characteristic;
              break;
            }
          }
          if (writeCharacteristic != null) break;
        }

        if (writeCharacteristic == null) {
          print("No writable characteristic found.");
          return;
        }

        // Load and process the image from file path
        Uint8List imageData = await File(imagePath).readAsBytes();
        final img.Image? image = img.decodeImage(imageData);
        if (image == null) {
          print("Error: Could not decode image.");
          return;
        }

        // Resize the image and convert to black & white
        final img.Image resizedImage = img.copyResize(image, width: 200);
        final img.Image bwImage = img.grayscale(resizedImage);

        // Convert the black & white image to raw bytes
        Uint8List rawBytes = _imageToBytes(bwImage);

        // Write data to the Bluetooth characteristic in chunks
        await _writeInChunks(writeCharacteristic, rawBytes);
        print("Image sent to printer successfully.");
      } catch (e) {
        print("Error while printing image: $e");
      } finally {
        // Disconnect after printing
        await device.disconnect();
      }
    } else {
      print("No Bluetooth printer found.");
    }
  }
  /// Writes data to the characteristic in chunks to avoid exceeding BLE's max packet size.
  Future<void> _writeInChunks(BluetoothCharacteristic characteristic, Uint8List data) async {
    int offset = 0;
    while (offset < data.length) {
      int end = (offset + chunkSize < data.length) ? offset + chunkSize : data.length;
      // Write each chunk with response
      await characteristic.write(data.sublist(offset, end));
      offset = end;
    }
  }


  /// Helper function to convert an image to a format the printer can understand.
  Uint8List _imageToBytes(img.Image image) {
    final int width = image.width;
    final int height = image.height;
    List<int> bytes = [];

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final pixel = image.getPixel(x, y);
        final brightness = (pixel.r + pixel.g + pixel.b) ~/ 3;
        bytes.add(brightness < 128 ? 0 : 1); // Black and white pixel
      }
    }

    return Uint8List.fromList(bytes);
  }

  /// Helper function to scan for Bluetooth devices.
  Future<List<BluetoothDevice>> _scanAndFindDevices() async {
    List<BluetoothDevice> foundDevices = [];

    FlutterBluePlus.startScan(timeout: Duration(seconds: 5));
    FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult result in results) {
        if (!foundDevices.contains(result.device)) {
          foundDevices.add(result.device);
        }
      }
    });

    await Future.delayed(Duration(seconds: 5));
    FlutterBluePlus.stopScan();

    return foundDevices;
  }
}
