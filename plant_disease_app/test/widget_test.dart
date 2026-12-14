
import 'package:flutter_test/flutter_test.dart';
import 'package:plant_disease_app/main.dart';

void main() {
  testWidgets('PlantCare AI app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const PlantDiseaseApp());

    expect(find.text('PlantCare AI'), findsOneWidget);
  });
}
