import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/gig_ribbon.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

Widget _harness(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('whole ribbon tap opens details for the current workflow', (
    tester,
  ) async {
    gigv1.WorkflowRibbonItem? opened;
    await tester.pumpWidget(
      _harness(
        GigRibbon(
          peerFirstName: 'Aman',
          items: [
            gigv1.WorkflowRibbonItem(
              workflowInstanceId: 'wf-1',
              title: 'MacBook repair',
              viewerRole:
                  gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
              workflowState: gigv1
                  .GigWorkflowState
                  .GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL,
            ),
          ],
          onViewDetails: (item) => opened = item,
          onActionPressed: (_, _) {},
        ),
      ),
    );

    expect(find.text('Start requested'), findsOneWidget);

    await tester.tap(find.text('Start requested'));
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
              peerFirstName: 'Aman',
              items: [
                gigv1.WorkflowRibbonItem(
                  workflowInstanceId: 'wf-1',
                  title: 'MacBook repair',
                  viewerRole:
                      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO,
                  workflowState: gigv1
                      .GigWorkflowState
                      .GIG_WORKFLOW_STATE_AWAITING_PRO_START,
                ),
                gigv1.WorkflowRibbonItem(
                  workflowInstanceId: 'wf-2',
                  title: 'Home cleaning',
                  viewerRole:
                      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO,
                  workflowState:
                      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS,
                ),
              ],
              currentIndex: currentIndex,
              onIndexChanged: (index) => setState(() => currentIndex = index),
              onViewDetails: (_) {},
              onActionPressed: (_, _) {},
            ),
          );
        },
      ),
    );

    expect(find.text('Hire confirmed'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-1000, 0), 1200);
    await tester.pumpAndSettle();

    expect(find.text('Work in progress'), findsOneWidget);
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
              peerFirstName: 'Aman',
              items: [
                gigv1.WorkflowRibbonItem(
                  workflowInstanceId: 'wf-1',
                  title: 'MacBook Performance Troubleshooting and Optimization',
                  viewerRole: gigv1
                      .GigWorkflowViewerRole
                      .GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
                  workflowState: gigv1
                      .GigWorkflowState
                      .GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
                  price: Int64(100),
                  currency: 'INR',
                ),
              ],
              onViewDetails: (_) {},
              onActionPressed: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GigRibbon), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
