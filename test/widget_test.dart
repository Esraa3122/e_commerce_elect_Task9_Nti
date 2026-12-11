import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'current account replaces the previous cart identity and profile token',
    () async {
      SharedPreferences.setMockInitialValues({
        'esraa': 'old-id',
        'token': 'old-token',
      });
      await Cash.init();
      expect(Cash.requireNationalId(), 'old-id');

      await Cash.saveSession('new-token', 'new-id');
      expect(Cash.requireNationalId(), 'new-id');
      expect(Cash.token, 'new-token');
    },
  );

  test('a signed-out shopper has no cart or favorites identity', () async {
    SharedPreferences.setMockInitialValues({});
    await Cash.init();
    expect(Cash.requireNationalId, throwsStateError);
  });
}
