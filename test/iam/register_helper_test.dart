import 'package:flutter_test/flutter_test.dart';
import 'package:cargasafe/iam/presentation/screens/register/register_helper.dart';

void main() {
  test('mapSegmentToRole -> Shipping Company -> OPERATOR', () {
    expect(mapSegmentToRole('Shipping Company'), 'OPERATOR');
  });

  test('mapSegmentToRole -> Driver -> DRIVER', () {
    expect(mapSegmentToRole('Driver'), 'DRIVER');
  });

  test('mapSegmentToRole -> Client -> CLIENT', () {
    expect(mapSegmentToRole('Client'), 'CLIENT');
  });
}
