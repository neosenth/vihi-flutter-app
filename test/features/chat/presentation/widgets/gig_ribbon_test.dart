import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/chat/presentation/widgets/gig_ribbon.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('whole ribbon tap opens details for the current workflow', (
    tester,
  ) async {
    gigv1.WorkflowRibbonItem? opened;
    await tester.pumpWidget(
      _harness(
        GigRibbon(
          items: [
            gigv1.WorkflowRibbonItem(
              workflowInstanceId: 'wf-1',
              title: 'MacBook repair',
              stateLabel: 'Awaiting worker start',
            ),
          ],
          onViewDetails: (item) => opened = item,
        ),
      ),
    );

    await tester.tap(find.text('Tap for gig details and actions'));
    await tester.pump();

    expect(opened?.workflowInstanceId, 'wf-1');
  });

  testWidgets('supports horizontal paging between workflows', (tester) async {
    var currentIndex = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return _harness(
            GigRibbon(
              items: [
                gigv1.WorkflowRibbonItem(
                  workflowInstanceId: 'wf-1',
                  title: 'MacBook repair',
                  stateLabel: 'Awaiting worker start',
                ),
                gigv1.WorkflowRibbonItem(
                  workflowInstanceId: 'wf-2',
                  title: 'Home cleaning',
                  stateLabel: 'In progress',
                ),
              ],
              currentIndex: currentIndex,
              onIndexChanged: (index) => setState(() => currentIndex = index),
              onViewDetails: (_) {},
            ),
          );
        },
      ),
    );

    expect(find.text('MacBook repair'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-1000, 0), 1200);
    await tester.pumpAndSettle();

    expect(find.text('Home cleaning'), findsOneWidget);
    expect(currentIndex, 1);
  });

  testWidgets('does not overflow on small-screen layouts', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640)),
        child: _harness(
          SizedBox(
            width: 320,
            child: GigRibbon(
              items: [
                gigv1.WorkflowRibbonItem(
                  workflowInstanceId: 'wf-1',
                  title: 'MacBook Performance Troubleshooting and Optimization',
                  stateLabel: 'Awaiting worker start',
                  price: Int64(100),
                  currency: 'INR',
                ),
              ],
              onViewDetails: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
