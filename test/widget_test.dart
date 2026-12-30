import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agritwin_ai_demo/main.dart';
import 'package:agritwin_ai_demo/demo_state.dart';
import 'package:agritwin_ai_demo/features.dart';

void main() {
  testWidgets('sample farm onboarding opens dashboard', (tester) async {
    final s=DemoState(persistent:false);
    await tester.pumpWidget(AgriTwinApp(state:s));
    expect(find.text('Explore sample farm'), findsOneWidget);
    await tester.tap(find.text('Explore sample farm'));
    await tester.pumpAndSettle();
    expect(s.onboarded, isTrue);
    expect(find.text('Namaste, Ravi'), findsOneWidget);
  });

  test('the complete sample flow books income and expense only once', () {
    final s=DemoState(persistent:false)..start();
    expect(s.totalExpense,32200);
    s.savePlan('Paddy',60000);
    s.placeOrder(2400);
    for(int i=0;i<8;i++) {s.advanceOrder();}
    expect(s.totalExpense,34600);
    s.book(true);
    for(int i=0;i<8;i++) {s.advanceBooking();}
    expect(s.totalExpense,36600);
    s.acceptHarvest(0,42);
    for(int i=0;i<8;i++) {s.advanceHarvest();}
    expect(s.totalIncome,99960);
    expect(s.totalExpense,38400);
    s.listResidue(1.8);
    for(int i=0;i<8;i++) {s.advanceResidue();}
    expect(s.totalIncome,103920);
    expect(s.totalExpense,39570);
    expect(s.profit,64350);
    s.closeSeason();
    expect(s.seasonClosed,isTrue);
    s.manualEntry('Not allowed',100,'expense');
    expect(s.profit,64350);
    s.nextSeason();
    expect(s.previousProfit,64350);
    expect(s.entries,isEmpty);
  });

  test('residue listing is blocked until harvest pickup', () {
    final s=DemoState(persistent:false)..start();
    s.listResidue(2);
    expect(s.residueStatus,0);
    s.closeSeason();
    expect(s.seasonClosed,isFalse);
  });

  test('currency formatting uses Indian digit grouping', () {
    expect(rupees(1234567),'₹12,34,567');
    expect(rupees(-1300),'₹-1,300');
  });

  test('offline changes increment local pending count', () {
    final s=DemoState(persistent:false)..start();
    s.offline=true;
    s.savePlan('Paddy',60000);
    expect(s.pending,1);
  });

  testWidgets('assistant escalates distress keywords to Tele-MANAS 14416 and 112', (tester) async {
    final s=DemoState(persistent:false)..start();
    await tester.pumpWidget(MaterialApp(home:FeatureScreen(state:s,route:'assistant')));
    await tester.enterText(find.byType(TextField), 'I feel like self-harm');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tele-MANAS 14416'), findsOneWidget);
    expect(find.textContaining('112'), findsOneWidget);
  });

  testWidgets('trust score shows explainable breakdown after completed delivery', (tester) async {
    final s=DemoState(persistent:false)..start();
    s.placeOrder(2400);
    for (int i=0; i<5; i++) { s.advanceOrder(); }
    s.rated=true;
    await tester.pumpWidget(MaterialApp(home:FeatureScreen(state:s,route:'trust')));
    expect(find.text('Sample score: 90 / 100'), findsOneWidget);
  });

  testWidgets('toggling Telugu translates home screen pills, hero and journey rows', (tester) async {
    final s=DemoState(persistent:false)..start();
    await tester.pumpWidget(AgriTwinApp(state:s));
    expect(find.text('Prototype data'), findsOneWidget);
    expect(find.text('Local demo'), findsOneWidget);
    s.telugu=true;
    s.update();
    await tester.pumpAndSettle();
    expect(find.text('నమూనా డేటా'), findsOneWidget);
    expect(find.text('లోకల్ డెమో'), findsOneWidget);
    expect(find.text('2.0 ఎకరాలు  •  వరి'), findsOneWidget);
    expect(find.text('0/5 దశలు పూర్తయ్యాయి'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ప్రణాళిక'), 200);
    expect(find.text('ప్రణాళిక'), findsOneWidget);
  });
}
