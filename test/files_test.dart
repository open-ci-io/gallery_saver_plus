import 'package:flutter_test/flutter_test.dart';
import 'package:gallery_saver_plus/files.dart';

void main() {
  group('extensionFromContentType', () {
    test('maps common image content types', () {
      expect(extensionFromContentType('image/jpeg'), '.jpg');
      expect(extensionFromContentType('image/png'), '.png');
      expect(extensionFromContentType('image/gif'), '.gif');
      expect(extensionFromContentType('image/webp'), '.webp');
      expect(extensionFromContentType('image/heic'), '.heic');
      expect(extensionFromContentType('image/avif'), '.avif');
      expect(extensionFromContentType('image/tiff'), '.tiff');
      expect(extensionFromContentType('image/heif'), '.heif');
    });

    test('maps common video content types', () {
      expect(extensionFromContentType('video/mp4'), '.mp4');
      expect(extensionFromContentType('video/quicktime'), '.mov');
      expect(extensionFromContentType('video/x-msvideo'), '.avi');
      expect(extensionFromContentType('video/x-ms-wmv'), '.wmv');
      expect(extensionFromContentType('video/3gpp'), '.3gp');
      expect(extensionFromContentType('video/x-matroska'), '.mkv');
      expect(extensionFromContentType('video/x-flv'), '.flv');
    });

    test('ignores charset suffix and case', () {
      expect(extensionFromContentType('image/jpeg; charset=utf-8'), '.jpg');
      expect(extensionFromContentType('IMAGE/PNG'), '.png');
    });

    test('returns null for unknown or missing content type', () {
      expect(extensionFromContentType(null), null);
      expect(extensionFromContentType('application/octet-stream'), null);
      expect(extensionFromContentType('text/html'), null);
    });
  });
}