import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:redmine_app/main.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: RedmineApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Redmine Task Manager'), findsOneWidget);
  });
}
