import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:missing_pieces/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('home screen shows Missing Pieces branding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MissingPiecesApp());
    await tester.pump();
    expect(find.text('MISSING PIECES'), findsOneWidget);
    expect(find.text('Every Piece Finds Its Place.'), findsOneWidget);
  });
}
