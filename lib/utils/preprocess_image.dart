import 'dart:io';
// import 'dart:typed_data';
import 'package:image/image.dart' as img;

Future<List<List<List<double>>>> preprocessImage(
  File imageFile, {
  int targetHeight = 224,
  int targetWidth = 224,
}) async {
  final bytes = await imageFile.readAsBytes();

  img.Image? image = img.decodeImage(bytes);
  if (image == null) {
    throw Exception('File gambar tidak valid atau tidak didukung');
  }
  // Resize ke 225x225
  img.Image resized = img.copyResize(image, height: targetHeight, width: targetWidth);

  // Normalisasi ke 0-1
  final input = List.generate(
    targetHeight,
    (y) => List.generate(
      targetWidth,
      (x) {
        final pixel = resized.getPixel(x, y);
        return [
          img.getRed(pixel) / 255.0,
          img.getGreen(pixel) / 255.0,
          img.getBlue(pixel) / 255.0,
        ];
      },
    ),
  );

  return input;
}
