part of 'chat_screen.dart';

/// Workflow card/ribbon actions, action execution, completion/price prompts, and
/// post-completion review & accepted-job safety primers — extracted from
/// _ChatScreenState. Holds a back-reference to the host State and mirrors the
/// State members the moved methods use, so the method bodies are unchanged from
/// their original form (behaviour-preserving extraction). Same-library (part of)
/// so private State access is preserved.
class ChatWorkflowController {
  ChatWorkflowController._(this._s);

  final _ChatScreenState _s;

  // State owned solely by the workflow flows (moved out of _ChatScreenState).
  final Set<String> _autoShownReviewWorkflowKeys = <String>{};
  bool _isRatingDialogOpen = false;
  bool _acceptedChatSafetyPrimerShowing = false;
  final Set<String> _acceptedChatSafetyPrimerCheckedKeys = <String>{};

  // Host-State facade (identical names so moved bodies need no edits).
  WidgetRef get ref => _s.ref;
  BuildContext get context => _s.context;
  ChatScreen get widget => _s.widget;
  void setState(VoidCallback fn) => _s.applyState(fn);
  ChatSessionNotifier get _chatSn => _s._chatSn;
  String get _sessionKey => _s._sessionKey;
  String get _viewerUserId => _s._viewerUserId;
  String get _peerUserId => _s._peerUserId;
  String get _peerTitleName => _s._peerTitleName;
  String get _peerFirstName => _s._peerFirstName;

  bool _isWorkflowActionLocked(String workflowInstanceId) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return false;
    return ref
        .read(workflowActionLocksProvider(_sessionKey))
        .contains(workflowId);
  }

  void _setWorkflowActionLocked(String workflowInstanceId, bool locked) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return;
    _chatSn.setWorkflowActionLocked(workflowId, locked);
  }

  // Server-side ribbon items are guaranteed: gig-service always builds a card
  // (so the ribbon is never nil), enqueueWorkflowProjectionTx rejects nil viewer
  // views, and chat-service rejects an empty ribbon_item on upsert. This is NOT
  // a workaround for a missing-ribbon server gap — it only supplies the initial
  // frame for the details dialog in the brief window before the
  // ConversationWorkflowView loads (the dialog swaps to the live server ribbon
  // once available) and keeps the dialog openable offline. Keep it.
  gigv1.WorkflowRibbonItem _fallbackRibbonItemFromCard(
    gigv1.WorkflowCard card,
  ) {
    final actions = card.actions.toList(growable: false);
    final primaryAction = actions.isNotEmpty ? actions.first : null;
    final secondaryActions = actions.length > 1
        ? actions.sublist(1)
        : const <gigv1.WorkflowAction>[];
    return gigv1.WorkflowRibbonItem(
      workflowInstanceId: card.workflowInstanceId,
      gigId: card.gigId,
      quoteId: card.quoteId,
      conversationId: card.conversationId,
      viewerRole: card.viewerRole,
      workflowState: card.workflowState,
      version: card.version,
      title: card.gigTitle.isNotEmpty ? card.gigTitle : card.title,
      description: card.body,
      truncatedDescription: card.body,
      stateLabel: card.stateLabel,
      price: card.price,
      currency: card.currency,
      mediaUrl: card.mediaUrl,
      contentId: card.contentId,
      primaryAction: primaryAction,
      secondaryActions: secondaryActions,
      requiresAttention: card.requiresAttention,
      isTerminal: card.isTerminal,
    );
  }

  Future<void> _showGigDetailsDialog([
    gigv1.WorkflowRibbonItem? ribbonItem,
  ]) async {
    final item = ribbonItem;
    if (item == null) return;
    final workflowId = item.workflowInstanceId.trim();
    if (workflowId.isEmpty) return;
    unawaited(
      _refreshWorkflowViewFromSnapshot(
        workflowId,
        fallbackGigId: item.gigId,
        invalidateGigProviders: false,
      ),
    );
    await showDialog(
      context: context,
      builder: (_) => WorkflowDetailsDialog(
        sessionKey: _sessionKey,
        workflowInstanceId: workflowId,
        fallbackItem: item,
        peerFirstName: _peerFirstName,
        onActionPressed: (currentItem, action) {
          _handleWorkflowRibbonAction(currentItem, action);
        },
        onOpenGig: item.gigId.trim().isEmpty
            ? null
            : (currentItem) {
                final gigId = currentItem.gigId.trim().isNotEmpty
                    ? currentItem.gigId
                    : item.gigId;
                if (gigId.trim().isNotEmpty) {
                  context.push(AppRoutes.gigDetailWith(gigId));
                }
              },
      ),
    );
  }

  void _showGigDetailsDialogForCard(gigv1.WorkflowCard card) {
    final view = _s._workflowViewFor(card.workflowInstanceId);
    final item = view?.hasRibbonItem() == true
        ? view!.ribbonItem
        : _fallbackRibbonItemFromCard(card);
    unawaited(_showGigDetailsDialog(item));
  }

  Future<void> _handleWorkflowRibbonAction(
    gigv1.WorkflowRibbonItem item,
    gigv1.WorkflowAction action,
  ) async {
    if (action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PAY_ADVANCE) {
      await _handlePayAdvanceRoundTrip(
        workflowInstanceId: item.workflowInstanceId,
        gigId: item.gigId,
        quoteId: item.quoteId,
        expectedVersion: item.version.toInt(),
        priceMinor: item.price.toInt(),
        advanceMinor: item.advanceAmount.toInt(),
        currency: item.currency,
      );
      return;
    }
    final isPriceDecision =
        action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_PRICE;
    final amountForAction = isPriceDecision && item.proposedPrice.toInt() > 0
        ? item.proposedPrice.toInt()
        : item.price.toInt();
    await _executeWorkflowAction(
      workflowInstanceId: item.workflowInstanceId,
      gigId: item.gigId,
      quoteId: item.quoteId,
      expectedVersion: item.version.toInt(),
      action: action,
      amountLabel: amountForAction > 0
          ? workflowPriceLabel(amountForAction, item.currency)
          : '',
      currency: item.currency,
    );
  }

  Future<void> _handleWorkflowCardAction(
    gigv1.WorkflowCard card,
    gigv1.WorkflowAction action,
  ) async {
    if (action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PAY_ADVANCE) {
      await _handlePayAdvanceRoundTrip(
        workflowInstanceId: card.workflowInstanceId,
        gigId: card.gigId,
        quoteId: card.quoteId,
        expectedVersion: card.version.toInt(),
        priceMinor: card.price.toInt(),
        advanceMinor: card.advanceAmount.toInt(),
        currency: card.currency,
      );
      return;
    }
    final isPriceDecision =
        action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_PRICE;
    final amountForAction = isPriceDecision && card.proposedPrice.toInt() > 0
        ? card.proposedPrice.toInt()
        : card.price.toInt();
    await _executeWorkflowAction(
      workflowInstanceId: card.workflowInstanceId,
      gigId: card.gigId,
      quoteId: card.quoteId,
      expectedVersion: card.version.toInt(),
      action: action,
      amountLabel: amountForAction > 0
          ? workflowPriceLabel(amountForAction, card.currency)
          : '',
      currency: card.currency,
    );
  }

  Future<void> _executeWorkflowAction({
    required String workflowInstanceId,
    required String gigId,
    required String quoteId,
    required int expectedVersion,
    required gigv1.WorkflowAction action,
    String amountLabel = '',
    String currency = '',
  }) async {
    if (workflowInstanceId.trim().isEmpty || gigId.trim().isEmpty) {
      if (_s.mounted) {
        AppSnackbar.show(context, message: context.l10n.gigContextUnavailable);
      }
      return;
    }
    if (_isWorkflowActionLocked(workflowInstanceId)) {
      return;
    }

    var completionOtp = '';
    var proposedPrice = 0;
    var completionProofUrls = const <String>[];
    var disputeReason = '';
    switch (action.actionType) {
      case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW:
        await _showRatingDialog(gigId);
        return;
      case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_OPEN_GIG:
        if (_s.mounted) {
          context.push(AppRoutes.gigDetailWith(gigId));
        }
        return;
      case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PROPOSE_PRICE:
        final minorUnits = await _promptProposedPrice(currency);
        if (minorUnits == null || minorUnits <= 0 || !_s.mounted) return;
        proposedPrice = minorUnits;
        break;
      case gigv1
          .GigWorkflowActionType
          .GIG_WORKFLOW_ACTION_TYPE_REQUEST_COMPLETION:
        // The pro enters the client's completion code (proof of on-site
        // presence) and optionally attaches work-proof photos.
        final result = await showFinishGigSheet(
          context,
          peerFirstName: _peerFirstName,
        );
        if (result == null || !_s.mounted) return;
        completionOtp = result.completionCode;
        completionProofUrls = result.proofUrls;
        break;
      case gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RAISE_DISPUTE:
        // Either participant flags a problem; the reason is carried as evidence
        // for staff resolution. Escrow stays held until staff decides.
        final reason = await _promptDisputeReason();
        if (reason == null || reason.trim().isEmpty || !_s.mounted) return;
        disputeReason = reason.trim();
        break;
      // ACCEPT_COMPLETION no longer records an online/cash method: completing the
      // gig releases the held escrow to the pro server-side. It falls through to
      // the requiresConfirmation pay-confirm below.
      default:
        break;
    }

    if (action.requiresConfirmation) {
      final confirmed = await _confirmWorkflowAction(
        action,
        amountLabel: amountLabel,
      );
      if (confirmed != true) return;
    }

    final response = await _submitWorkflowActionRequest(
      workflowInstanceId: workflowInstanceId,
      gigId: gigId,
      quoteId: quoteId,
      expectedVersion: expectedVersion,
      actionType: action.actionType,
      reason: disputeReason,
      completionOtp: completionOtp,
      completionProofUrls: completionProofUrls,
      proposedPrice: proposedPrice,
    );
    if (!_s.mounted || response == null) return;

    final l10n = _s.context.l10n;
    final successMessage = switch (action.actionType) {
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_HIRE =>
        l10n.workflowSnackbarHired(_peerFirstName),
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REJECT =>
        l10n.workflowSnackbarQuoteDeclined,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REQUEST_START =>
        l10n.workflowSnackbarStartRequested,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_APPROVE_START =>
        l10n.workflowSnackbarStarted,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REQUEST_COMPLETION =>
        l10n.workflowSnackbarFinishRequested(_peerFirstName),
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION =>
        l10n.workflowHeadlineCompleted,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REPORT_NOT_PAID =>
        l10n.workflowSnackbarNotPaidReported,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PROPOSE_PRICE =>
        l10n.workflowSnackbarPriceProposed,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_PRICE =>
        l10n.workflowSnackbarPriceAccepted,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_DECLINE_PRICE =>
        l10n.workflowSnackbarPriceDeclined,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_CANCEL_PRICE =>
        l10n.workflowSnackbarPriceCancelled,
      gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RAISE_DISPUTE =>
        l10n.workflowSnackbarDisputeRaised,
      _ =>
        action.label.trim().isEmpty
            ? l10n.workflowSnackbarUpdated
            : action.label,
    };
    AppSnackbar.show(_s.context, message: successMessage);
  }

  Future<bool?> _confirmWorkflowAction(
    gigv1.WorkflowAction action, {
    String amountLabel = '',
  }) {
    final l10n = _s.context.l10n;
    final isPayAction =
        action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_COMPLETION;
    final isNotPaidAction =
        action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_REPORT_NOT_PAID;
    final trimmedAmount = amountLabel.trim();
    var title = isPayAction && trimmedAmount.isNotEmpty
        ? l10n.workflowPayConfirmTitle(trimmedAmount)
        : (action.confirmationTitle.trim().isEmpty
              ? action.label
              : action.confirmationTitle);
    var body = isPayAction && trimmedAmount.isNotEmpty
        ? l10n.workflowPayConfirmBody(trimmedAmount, _peerFirstName)
        : (action.confirmationBody.trim().isEmpty
              ? l10n.confirmContinueMessage
              : action.confirmationBody);
    if (isNotPaidAction) {
      title = l10n.workflowNotPaidConfirmTitle;
      body = l10n.workflowNotPaidConfirmBody(_peerFirstName);
    }
    if (action.actionType ==
            gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_ACCEPT_PRICE &&
        trimmedAmount.isNotEmpty) {
      title = l10n.workflowActionAcceptPrice;
      body = l10n.workflowAcceptPriceConfirmBody(trimmedAmount);
    }

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              workflowActionLabel(l10n, action, amountLabel: amountLabel),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _applyWorkflowActionSuccess({
    required String workflowInstanceId,
    required gigv1.ExecuteWorkflowActionResponse response,
  }) async {
    final resolvedGigId = response.gig.id.trim().isNotEmpty
        ? response.gig.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.gigId
              : '');
    final resolvedQuoteId = response.quote.id.trim().isNotEmpty
        ? response.quote.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.quoteId
              : '');
    if (resolvedGigId.isNotEmpty) {
      await _invalidateWorkflowViews(
        resolvedGigId,
        response.gig.id.trim().isNotEmpty ? response.gig : null,
      );
    }
    _chatSn.mergeWorkflowViewFromSnapshot(
      workflowInstanceId: workflowInstanceId,
      snapshot: response.snapshot,
      conversationId: response.conversationId,
      gigId: resolvedGigId,
      quoteId: resolvedQuoteId,
    );
  }

  Future<void> _refreshWorkflowViewFromSnapshot(
    String workflowInstanceId, {
    String? fallbackGigId,
    bool invalidateGigProviders = true,
  }) async {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return;

    final result = await ref
        .read(gigRepositoryProvider)
        .getWorkflowSnapshot(workflowId);
    if (!_s.mounted) return;
    if (!result.isSuccess || result.data == null) {
      await _chatSn.refreshWorkflowViews();
      return;
    }

    final response = result.data!;
    final resolvedGigId = response.gig.id.trim().isNotEmpty
        ? response.gig.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.gigId
              : (fallbackGigId ?? ''));
    final resolvedQuoteId = response.quote.id.trim().isNotEmpty
        ? response.quote.id
        : (response.snapshot.hasRibbonItem()
              ? response.snapshot.ribbonItem.quoteId
              : '');
    _chatSn.mergeWorkflowViewFromSnapshot(
      workflowInstanceId: workflowId,
      snapshot: response.snapshot,
      conversationId: response.conversationId,
      gigId: resolvedGigId,
      quoteId: resolvedQuoteId,
    );
    if (invalidateGigProviders && resolvedGigId.isNotEmpty) {
      await _invalidateWorkflowViews(
        resolvedGigId,
        response.gig.id.trim().isNotEmpty ? response.gig : null,
      );
    }
  }

  Future<gigv1.ExecuteWorkflowActionResponse?> _submitWorkflowActionRequest({
    required String workflowInstanceId,
    required String gigId,
    required String quoteId,
    required int expectedVersion,
    required gigv1.GigWorkflowActionType actionType,
    String reason = '',
    String completionOtp = '',
    List<String> completionProofUrls = const [],
    int proposedPrice = 0,
    String idempotencyKey = '',
    String paymentIntentId = '',
    String checkoutReturnToken = '',
    // When false, the caller owns the per-workflow action lock across a
    // multi-leg flow (e.g. the PAY_ADVANCE create→checkout→confirm round-trip)
    // and this method must not acquire/release it.
    bool manageLock = true,
  }) async {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty || gigId.trim().isEmpty) {
      return null;
    }
    if (manageLock) {
      if (_isWorkflowActionLocked(workflowId)) {
        return null;
      }
      _setWorkflowActionLocked(workflowId, true);
    }
    try {
      final result = await ref
          .read(gigRepositoryProvider)
          .executeWorkflowAction(
            workflowInstanceId: workflowId,
            gigId: gigId,
            quoteId: quoteId.trim().isEmpty ? null : quoteId,
            actionType: actionType,
            expectedVersion: expectedVersion,
            reason: reason,
            reopenGig: false,
            completionOtp: completionOtp,
            completionProofUrls: completionProofUrls,
            proposedPrice: proposedPrice,
            idempotencyKey: idempotencyKey,
            paymentIntentId: paymentIntentId,
            checkoutReturnToken: checkoutReturnToken,
          );
      if (!_s.mounted) return null;

      if (!result.isSuccess || result.data == null) {
        final rawError = result.error ?? '';
        final errorMessage = _localizedWorkflowActionError(
          actionType,
          rawError,
        );
        if (_shouldRefreshWorkflowContext(rawError)) {
          await _refreshWorkflowViewFromSnapshot(
            workflowId,
            fallbackGigId: gigId,
          );
        }
        if (_s.mounted) {
          AppSnackbar.show(_s.context, message: errorMessage);
        }
        return null;
      }

      final response = result.data!;
      await _applyWorkflowActionSuccess(
        workflowInstanceId: workflowId,
        response: response,
      );
      final convergence = await _chatSn.waitForWorkflowViewConvergence(
        workflowInstanceId: workflowId,
        previousVersion: expectedVersion,
      );
      if (!_s.mounted) return response;
      if (!convergence.converged) {
        await _refreshWorkflowViewFromSnapshot(
          workflowId,
          fallbackGigId: gigId,
          invalidateGigProviders: false,
        );
      }
      return response;
    } finally {
      if (manageLock && _s.mounted) {
        _setWorkflowActionLocked(workflowId, false);
      }
    }
  }

  /// PAY_ADVANCE round-trip (client-only): review the escrow breakdown, then run
  /// the two-leg flow with the workflow lock held throughout —
  ///   1. create the advance intent (returns the hosted-checkout handle),
  ///   2. open the simulated hosted checkout,
  ///   3. confirm with the returned token (captures the hold).
  /// The workflow transitions to awaiting_pro_start only when EscrowHeld arrives
  /// via the server saga — neither leg transitions synchronously.
  Future<void> _handlePayAdvanceRoundTrip({
    required String workflowInstanceId,
    required String gigId,
    required String quoteId,
    required int expectedVersion,
    required int priceMinor,
    required int advanceMinor,
    required String currency,
  }) async {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty || gigId.trim().isEmpty) {
      if (_s.mounted) {
        AppSnackbar.show(context, message: context.l10n.gigContextUnavailable);
      }
      return;
    }
    if (_isWorkflowActionLocked(workflowId)) return;

    final l10n = context.l10n;
    final totalMinor = advanceMinor > 0 ? advanceMinor : priceMinor;
    final feeMinor = (advanceMinor > priceMinor && priceMinor > 0)
        ? advanceMinor - priceMinor
        : 0;
    final serviceLabel = priceMinor > 0
        ? workflowPriceLabel(priceMinor, currency)
        : '';
    final totalLabel = totalMinor > 0
        ? workflowPriceLabel(totalMinor, currency)
        : '';

    final proceed = await showEscrowBookingSheet(
      context,
      serviceLabel: serviceLabel,
      feeLabel: feeMinor > 0 ? workflowPriceLabel(feeMinor, currency) : '',
      totalLabel: totalLabel,
      peerFirstName: _peerFirstName,
    );
    if (proceed != true || !_s.mounted) return;

    _setWorkflowActionLocked(workflowId, true);
    try {
      // Leg 1: create the advance intent. Idempotency key is stable per workflow
      // so a retried create returns the same hosted-checkout handle.
      final create = await _submitWorkflowActionRequest(
        workflowInstanceId: workflowId,
        gigId: gigId,
        quoteId: quoteId,
        expectedVersion: expectedVersion,
        actionType:
            gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PAY_ADVANCE,
        idempotencyKey: '$workflowId:pay-advance:create',
        manageLock: false,
      );
      if (create == null || !_s.mounted) return;

      final checkoutHandle = create.checkoutHandle;
      final paymentIntentId = create.paymentIntentId;
      final nextVersion = create.snapshot.hasRibbonItem()
          ? create.snapshot.ribbonItem.version.toInt()
          : expectedVersion + 1;

      // Leg 2: simulated hosted checkout (no card/UPI fields touch the app).
      final returnToken = await showMockHostedCheckoutSheet(
        _s.context,
        totalLabel: totalLabel,
        checkoutHandle: checkoutHandle,
        peerFirstName: _peerFirstName,
      );
      if (returnToken == null || returnToken.isEmpty || !_s.mounted) {
        // Checkout abandoned — the advance stays unpaid; the client can retry.
        if (_s.mounted) {
          AppSnackbar.show(_s.context, message: l10n.escrowCheckoutCancelled);
        }
        return;
      }

      // Leg 3: confirm the advance (captures the hold). EscrowHeld ->
      // awaiting_pro_start arrives via the server saga.
      final confirm = await _submitWorkflowActionRequest(
        workflowInstanceId: workflowId,
        gigId: gigId,
        quoteId: quoteId,
        expectedVersion: nextVersion,
        actionType:
            gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_PAY_ADVANCE,
        paymentIntentId: paymentIntentId,
        checkoutReturnToken: returnToken,
        idempotencyKey: '$workflowId:pay-advance:confirm',
        manageLock: false,
      );
      if (confirm == null || !_s.mounted) return;
      AppSnackbar.show(
        _s.context,
        message: l10n.escrowAdvancePaid(_peerFirstName),
      );
    } finally {
      if (_s.mounted) {
        _setWorkflowActionLocked(workflowId, false);
      }
    }
  }

  /// Prompts the disputing participant for a short reason (carried as evidence).
  Future<String?> _promptDisputeReason() async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.workflowDisputeTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.workflowDisputeHint(_peerFirstName),
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.workflowDisputeFieldHint,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.notNow),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(l10n.workflowDisputeSubmit),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _invalidateWorkflowViews(String gigId, [gigv1.Gig? gig]) async {
    await invalidateQuotesCacheForCurrentViewer(ref, gigId: gigId);
    ref.invalidate(gigDetailProvider(gigId));
    ref.invalidate(gigQuotesProvider(gigId));
    ref.invalidate(myQuotesProvider);
    ref.invalidate(quoteQuotaProvider);

    final updatedGig = gig;
    if (updatedGig != null) {
      if (updatedGig.clientId.isNotEmpty) {
        ref.invalidate(userGigPostedVideosListProvider(updatedGig.clientId));
      }
      if (updatedGig.hiredUserId.isNotEmpty) {
        ref.invalidate(userGigDoneVideosListProvider(updatedGig.hiredUserId));
      }
    }
  }

  /// Prompts for a new price in whole currency units; returns minor units.
  Future<int?> _promptProposedPrice(String currency) async {
    final l10n = _s.context.l10n;
    final controller = TextEditingController();
    try {
      final wholeUnits = await showDialog<int>(
        context: _s.context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.workflowProposePriceTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.workflowProposePriceHint(_peerFirstName),
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.notNow),
            ),
            FilledButton(
              onPressed: () => Navigator.of(
                dialogContext,
              ).pop(int.tryParse(controller.text.trim())),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
      if (wholeUnits == null || wholeUnits <= 0) return null;
      return wholeUnitsToMinorUnits(wholeUnits, currency: currency);
    } finally {
      controller.dispose();
    }
  }

  /// Maps backend completion-code errors to localized copy; other errors are
  /// shown as-is. Sentinels match pkg/errutil in vihi-gig-service.
  String _localizedWorkflowActionError(
    gigv1.GigWorkflowActionType actionType,
    String? rawError,
  ) {
    final raw = (rawError ?? '').trim();
    if (actionType ==
        gigv1
            .GigWorkflowActionType
            .GIG_WORKFLOW_ACTION_TYPE_REQUEST_COMPLETION) {
      final lower = raw.toLowerCase();
      if (lower.contains('try again') ||
          lower.contains('too many') ||
          lower.contains('cooldown')) {
        return context.l10n.workflowFinishCodeCooldown;
      }
      if (lower.contains('completion code') ||
          lower.contains('code is incorrect')) {
        return context.l10n.workflowFinishCodeError(_peerFirstName);
      }
    }
    return raw.isEmpty ? context.l10n.chatSafetyActionError : raw;
  }

  bool _shouldRefreshWorkflowContext(String errorMessage) {
    final normalized = errorMessage.toLowerCase();
    return normalized.contains('workflow state changed') ||
        normalized.contains('invalid workflow transition') ||
        normalized.contains('not found');
  }

  void _maybeAutoPromptForCompletedReview(
    ChatSessionState previous,
    ChatSessionState next,
  ) {
    if (_isRatingDialogOpen ||
        next.messages.length <= previous.messages.length) {
      return;
    }

    final appendedMessages = next.messages.skip(previous.messages.length);
    for (final message in appendedMessages) {
      final candidate = reviewAutoPromptCandidateForMessage(
        message: message,
        workflowViews: next.workflowViews,
      );
      if (candidate == null ||
          _autoShownReviewWorkflowKeys.contains(candidate.workflowKey)) {
        continue;
      }

      _autoShownReviewWorkflowKeys.add(candidate.workflowKey);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_s.mounted) {
          return;
        }
        unawaited(_showRatingDialog(candidate.gigId));
      });
      return;
    }
  }

  void _maybeAutoPromptForUnreadCompletedReview(ChatSessionState session) {
    if (_isRatingDialogOpen) {
      return;
    }

    final candidate = reviewAutoPromptCandidateForUnreadMessages(
      messages: session.messages,
      workflowViews: session.workflowViews,
    );
    if (candidate == null ||
        _autoShownReviewWorkflowKeys.contains(candidate.workflowKey)) {
      return;
    }

    _autoShownReviewWorkflowKeys.add(candidate.workflowKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_s.mounted) {
        return;
      }
      unawaited(_showRatingDialog(candidate.gigId));
    });
  }

  void _maybeShowAcceptedJobSafetyPrimer(ChatSessionState session) {
    if (_acceptedChatSafetyPrimerShowing || !session.workflowViewsLoaded) {
      return;
    }
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }

    chatpb.ConversationWorkflowView? candidate;
    for (final view in session.activeWorkflowViews) {
      if (_isAcceptedJobPrimerEligible(view)) {
        candidate = view;
        break;
      }
    }
    if (candidate == null) return;

    final role = _viewerRoleForSafetyPrimer(candidate);
    if (role == null) return;

    final viewerUserId = _viewerUserId;
    final workflowKey = candidate.workflowInstanceId.trim().isEmpty
        ? candidate.gigId.trim()
        : candidate.workflowInstanceId.trim();
    final checkedKey = '$viewerUserId:${role.value}:$workflowKey';
    if (!_acceptedChatSafetyPrimerCheckedKeys.add(checkedKey)) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_s.mounted) return;
      unawaited(
        _showAcceptedJobSafetyPrimerIfNeeded(
          viewerUserId: viewerUserId,
          role: role,
        ),
      );
    });
  }

  bool _isAcceptedJobPrimerEligible(chatpb.ConversationWorkflowView view) {
    if (!view.hasRibbonItem()) return false;
    return switch (view.ribbonItem.workflowState) {
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS ||
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED => true,
      _ => false,
    };
  }

  gigv1.GigWorkflowViewerRole? _viewerRoleForSafetyPrimer(
    chatpb.ConversationWorkflowView view,
  ) {
    final ribbonRole = view.hasRibbonItem()
        ? view.ribbonItem.viewerRole
        : gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_UNSPECIFIED;
    final detailRole = view.hasDetailCard()
        ? view.detailCard.viewerRole
        : gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_UNSPECIFIED;
    final role =
        ribbonRole !=
            gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_UNSPECIFIED
        ? ribbonRole
        : detailRole;
    return switch (role) {
      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT ||
      gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_PRO => role,
      _ => null,
    };
  }

  Future<void> _showAcceptedJobSafetyPrimerIfNeeded({
    required String viewerUserId,
    required gigv1.GigWorkflowViewerRole role,
  }) async {
    if (_acceptedChatSafetyPrimerShowing || !_s.mounted) return;

    final store = ref.read(acceptedChatSafetyPrimerStoreProvider);
    final bool hasSeen;
    try {
      hasSeen = await store.hasSeen(viewerUserId: viewerUserId, role: role);
    } catch (_) {
      return;
    }
    if (!_s.mounted || hasSeen) return;

    _acceptedChatSafetyPrimerShowing = true;
    try {
      await showAcceptedChatSafetyPrimerSheet(
        _s.context,
        isClient:
            role == gigv1.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_CLIENT,
      );
      try {
        await store.markSeen(viewerUserId: viewerUserId, role: role);
      } catch (_) {
        // Best-effort local education should never disrupt an active chat.
      }
    } finally {
      _acceptedChatSafetyPrimerShowing = false;
    }
  }

  Future<void> _showRatingDialog([String? gigId]) async {
    if (_isRatingDialogOpen) {
      return;
    }
    _isRatingDialogOpen = true;
    try {
      final jid = gigId ?? widget.args.gigId;
      if (jid == null || jid.isEmpty) {
        if (_s.mounted) {
          ScaffoldMessenger.of(_s.context).showSnackBar(
            SnackBar(content: Text(context.l10n.noGigContextForRating)),
          );
        }
        return;
      }

      final existingReviewResult = await ref
          .read(reviewsRepositoryProvider)
          .getMyReviewForGig(jid);
      if (!_s.mounted) {
        return;
      }
      final existingReview = existingReviewResult.isSuccess
          ? existingReviewResult.data
          : null;
      if (!existingReviewResult.isSuccess) {
        ScaffoldMessenger.of(_s.context).showSnackBar(
          SnackBar(
            content: Text(
              existingReviewResult.error ??
                  'Could not load your previous review. You can still submit a new one.',
            ),
          ),
        );
      }
      final submittedReview = await showDialog<Review>(
        context: _s.context,
        builder: (context) => ReviewComposerDialog(
          proName: _peerTitleName,
          gigId: jid,
          ratedUserId: existingReview?.ratedUserId.trim().isNotEmpty == true
              ? existingReview!.ratedUserId
              : _peerUserId,
          existingReview: existingReview,
        ),
      );
      if (submittedReview == null || !_s.mounted) {
        return;
      }

      final ratedUserId = submittedReview.ratedUserId.trim().isNotEmpty
          ? submittedReview.ratedUserId.trim()
          : _peerUserId.trim();
      await invalidateReviewData(ref, ratedUserId: ratedUserId, gigId: jid);
      await _invalidateWorkflowViews(jid);
      await _chatSn.refreshWorkflowViews();
      if (!_s.mounted) {
        return;
      }
      ScaffoldMessenger.of(_s.context).showSnackBar(
        SnackBar(
          content: Text(
            existingReview == null
                ? 'Thanks for your feedback!'
                : 'Review updated successfully',
          ),
        ),
      );
    } finally {
      _isRatingDialogOpen = false;
    }
  }

  void _showScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => ScheduleDialog(
        onScheduleSet: (date, time) {
          final dateStr = DateFormat('MMM d').format(date);
          final timeStr = time.format(context);
          _s._sendMessage(
            'Schedule Request',
            type: MessageType.schedule,
            data: {'date': dateStr, 'time': timeStr},
          );
        },
      ),
    );
  }

  void _showAcceptOfferDialog() {
    showDialog(
      context: context,
      builder: (context) => GigOfferDialog(
        gigTitle: 'Sink Repair Gig',
        budget: '₹1000',
        onAccept: () async {
          Navigator.pop(context); // Close offer dialog

          final confirmed = await context.push<bool>(
            AppRoutes.confirmHiring,
            extra: {'proName': _peerFirstName, 'isProvider': true},
          );

          if (confirmed == true && _s.mounted) {
            _s._scheduleScrollToBottom();
          }
        },
        onDecline: () {
          Navigator.pop(context);
        },
      ),
    );
  }

}
