import 'dart:convert';

import 'package:bluetooth_print/bluetooth_print_model.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;


extension StringToImageConverter on String {
  Future<LineText> textToImage(
      {required int width,
      required int height,
      int align = LineText.ALIGN_CENTER,
      TextDirection textDirection = TextDirection.ltr,
      int linefead = 1,
      double fontSize = 30}) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final textStyle = TextStyle(
          color: Colors.black,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          fontFamily: 'FF Shamel Sans One',
          decorationThickness: 10,
          background: Paint()..color = Colors.white);

      final textSpan = TextSpan(
        text: this,
        style: textStyle,
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: textDirection,
      );

      textPainter.layout(
        minWidth: 0,
        maxWidth: 100,
      );

      final paint = Paint()..color = Colors.white;
      canvas.drawRect(
          Rect.fromLTWH(0, 0, textPainter.width, textPainter.height), paint);

      textPainter.paint(canvas, const Offset(0, 0));

      final picture = recorder.endRecording();
      final image = await picture.toImage(
        textPainter.width.toInt(),
        textPainter.height.toInt(),
      );

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final arabicImage = byteData!.buffer.asUint8List();

      String base64Image = base64Encode(arabicImage);
      return LineText(
          type: LineText.TYPE_IMAGE,
          content: base64Image,
          align: align,
          width: width,
          height: height,
          linefeed: linefead);
    } on Exception catch (e) {
      throw Exception(e);
    }
  }
}