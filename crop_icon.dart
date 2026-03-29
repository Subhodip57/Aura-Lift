import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/app_icon.png');
  if (!file.existsSync()) {
    print("app_icon.png does not exist");
    return;
  }
  
  final originalBytes = file.readAsBytesSync();
  final original = img.decodeImage(originalBytes);
  if (original == null) {
    print("Could not load image.");
    return;
  }
  
  // Crop central square
  int cropSize = original.width > original.height ? original.height : original.width;
  int xStart = (original.width - cropSize) ~/ 2;
  int yStart = (original.height - cropSize) ~/ 2;
  
  img.Image cropped = img.copyCrop(original, x: xStart, y: yStart, width: cropSize, height: cropSize);
  
  // Find non-white/transparent bounding box inside the square
  int minX = cropSize, minY = cropSize, maxX = 0, maxY = 0;
  bool found = false;
  
  for (int j = 0; j < cropSize; j++) {
    for (int i = 0; i < cropSize; i++) {
        final p = cropped.getPixel(i, j);
        // alpha > 10, not pure white: RGB < 252. The Grey background is #E9ECF1 (RGB around 233, 236, 241)
        if (p.a > 10 && (p.r < 252 || p.g < 252 || p.b < 252)) {
            if (i < minX) minX = i;
            if (i > maxX) maxX = i;
            if (j < minY) minY = j;
            if (j > maxY) maxY = j;
            found = true;
        }
    }
  }

  if (!found) {
     print("Image is entirely white or empty. Cropping mathematically to center.");
     // Fallback: scale down slightly to remove outer edges mathematically just in case
     int fw = (cropSize * 0.75).toInt();
     int fh = fw;
     int fx = (cropSize - fw) ~/ 2;
     int fy = (cropSize - fh) ~/ 2;
     final fallbackCrop = img.copyCrop(cropped, x: fx, y: fy, width: fw, height: fh);
     File('assets/app_icon.png').writeAsBytesSync(img.encodePng(fallbackCrop));
     return;
  }
  
  int w = maxX - minX;
  int h = maxY - minY;
  
  int finalSize = w > h ? w : h;
  // Intentionally add 5% padding so it breathes inside the icon mask
  int padding = (finalSize * 0.05).toInt();
  finalSize += padding * 2;
  
  int cx = minX + w ~/ 2;
  int cy = minY + h ~/ 2;
  
  int fx = (cx - finalSize ~/ 2).clamp(0, cropSize - finalSize);
  int fy = (cy - finalSize ~/ 2).clamp(0, cropSize - finalSize);
  
  // clamp it accurately to not go out of bounds
  if (fx + finalSize > cropSize) {
     finalSize = cropSize - fx;
  }
  if (fy + finalSize > cropSize) {
     finalSize = cropSize - fy;
  }

  final finalCropped = img.copyCrop(cropped, x: fx, y: fy, width: finalSize, height: finalSize);
  File('assets/app_icon.png').writeAsBytesSync(img.encodePng(finalCropped));
  print("Cropped successfully to bounding box: size $finalSize x $finalSize!");
}
