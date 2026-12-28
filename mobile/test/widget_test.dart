import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:welearn_app/main.dart';
import 'package:welearn_app/state/app_state.dart';

void main() {
  testWidgets('WeLearnApp renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const WeLearnApp(),
      ),
    );
    expect(find.text('WeLearn'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
