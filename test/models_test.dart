import 'package:darzi_nearby/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Email', () {
    test('accepts a valid address and trims spaces', () {
      final email = Email('  ali@example.com ');
      expect(email.value, 'ali@example.com');
      expect(email.isValid, isNull);
    });

    test('rejects empty and malformed addresses', () {
      expect(Email('').isValid, 'Please enter email');
      expect(Email('ali@').isValid, 'Invalid Email Format');
    });
  });

  group('Password', () {
    test('accepts any password of 6 or more characters', () {
      expect(Password('12345678').isValid, isNull);
      expect(Password('abc123').isValid, isNull);
    });

    test('rejects empty and short passwords', () {
      expect(Password('').isValid, 'Please enter password');
      expect(Password('abc').isValid, contains('at least 6 characters'));
    });
  });

  group('PhoneNo', () {
    test('validates Pakistani mobile numbers', () {
      expect(PhoneNo('03001234567').isValid, isNull);
      expect(PhoneNo('').isValid, 'Please enter phone no');
      expect(PhoneNo('abc').isValid, 'Invalid Phone Number Format');
    });

    test('converts to WhatsApp format', () {
      final phone = PhoneNo('0300-1234567');
      expect(phone.isValidWhatsAppNumber, isTrue);
      expect(phone.toWhatsAppFormat, '+923001234567');
    });
  });

  group('Fullname', () {
    test('only allows letters and spaces', () {
      expect(Fullname('Ahmed Tailors').isValid, isNull);
      expect(Fullname('Ahmed123').isValid, 'Invalid Name Format');
    });
  });

  group('Cordinates', () {
    test('distance to itself is zero', () {
      final c = Cordinates.latLng(31.5204, 74.3587);
      expect(c.distanceTo(c), 0);
    });

    test('computes a realistic distance in metres', () {
      // Liberty Market to Gulberg Main Boulevard, Lahore: roughly 1.5 km.
      final a = Cordinates.latLng(31.5102, 74.3441);
      final b = Cordinates.latLng(31.5225, 74.3500);
      final d = a.distanceTo(b);
      expect(d, greaterThan(1000));
      expect(d, lessThan(2000));
    });

    test('parses JSON and string values', () {
      final c = Cordinates.fromJson({'lat': '31.5', 'lon': 74.3});
      expect(c.lat, 31.5);
      expect(c.lon, 74.3);
      expect(c.isInLahore, isTrue);
    });

    test('equal coordinates have equal hash codes', () {
      final a = Cordinates.latLng(31.5, 74.3);
      final b = Cordinates.latLng(31.5, 74.3);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('ServiceInfo', () {
    test('round-trips through JSON', () {
      final service = ServiceInfo(
        serviceName: 'Shalwar Kameez',
        description: 'Gents stitching',
        serviceImageUrl: 'https://example.com/a.jpg',
      );
      final copy = ServiceInfo.fromJson(service.toJson);
      expect(copy, service);
    });
  });
}
