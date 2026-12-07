
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:resid_saz/constants/model/receipt.dart';

class ReceiptGenerator {
  static String _persianDigits(String value) {
    const digits = '۰۱۲۳۴۵۶۷۸۹';

    return value.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => digits[int.parse(match.group(0)!)],
    );
  }

  static String _maskedCard(String card) {
    if (card.length < 16) return '';

    return '${card.substring(0, 4)} '
        '${card.substring(4, 6)}** **** '
        '${card.substring(12)}';
  }

  static String _formatAmount(String value) {
    final number = int.tryParse(value.replaceAll(',', ''));
    if (number == null) return value;

    final formatted = number.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return _persianDigits(formatted);
  }

  static Future<Uint8List> generate(Receipt receipt) async {
    final asset = await rootBundle.load(
      'resid_saz_api/images/receipt.png',
    );

    final codec = await ui.instantiateImageCodec(
      asset.buffer.asUint8List(),
    );

    final frame = await codec.getNextFrame();
    final background = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    const width = 702.0;
    const height = 1280.0;

    canvas.drawImage(
      background,
      Offset.zero,
      Paint(),
    );

    final data = receipt.toJson();

    void drawText(
      String value,
      double y,
      double size, {
      FontWeight weight = FontWeight.w400,
      Color color = const Color(0xFF292A2C),
      bool centered = false,
    }) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: 'IranYekan',
            fontSize: size,
            fontWeight: weight,
            color: color,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: centered ? TextAlign.center : TextAlign.left,
      );

      painter.layout(maxWidth: width);

      painter.paint(
        canvas,
        Offset(
          centered ? (width - painter.width) / 2 : 30,
          y,
        ),
      );
    }

    // Watermark
    drawText(
      'نمونه - صرفاً جهت آزمایش',
      35,
      36,
      weight: FontWeight.w800,
      color: const Color(0xFFD32F2F),
      centered: true,
    );

    // Receiver
    drawText(
      receipt.receiver,
      210,
      28,
      weight: FontWeight.w700,
      color: const Color(0xFF283130),
      centered: true,
    );

    // Receiver card
    drawText(
      _persianDigits(receipt.receiverCard),
      245,
      26,
      weight: FontWeight.w500,
      color: const Color(0xFF7F9797),
      centered: true,
    );

    // Amount
    drawText(
      '${_formatAmount(receipt.amount)} ریال',
      300,
      52,
      weight: FontWeight.w700,
      color: const Color(0xFF283130),
      centered: true,
    );

    // Date and time
    final dateTime = '${data['time']} ${data['date']}';

    drawText(
      _persianDigits(dateTime),
      582,
      30,
    );

    // Sender
    drawText(
      receipt.sender,
      672,
      30,
    );

    // Transfer type
    drawText(
      'کارت به کارت',
      762,
      30,
    );

    // Sender card
    drawText(
      _maskedCard(_persianDigits(receipt.senderCard)),
      852,
      30,
    );

    // Reference number
    drawText(
      _persianDigits(receipt.code),
      942,
      30,
    );

    final picture = recorder.endRecording();

    final image = await picture.toImage(
      width.toInt(),
      height.toInt(),
    );

    final byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    final result = byteData!.buffer.asUint8List();

    background.dispose();
    image.dispose();
    picture.dispose();
    codec.dispose();

    return result;
  }
}
