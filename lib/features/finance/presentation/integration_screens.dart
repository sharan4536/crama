import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/crama_card.dart';
import '../../../shared/widgets/editorial.dart';

Future<void> _openHosted(BuildContext context, String value) async {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.userInfo.isNotEmpty ||
      !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'Could not open the secure provider link. Copy it and open it in your browser.',
            ),
          ),
        ),
      );
    }
  }
}

Future<void> createPaymentLink(
  BuildContext context,
  BusinessRepository repo,
  String orderId,
) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _PaymentDialog(repo: repo, orderId: orderId),
);

class _PaymentDialog extends StatefulWidget {
  final BusinessRepository repo;
  final String orderId;
  const _PaymentDialog({required this.repo, required this.orderId});
  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _requestId = newRequestId();
  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _result;
  Future<void> _act(String action) async {
    if (_busy) return;
    if (action == 'cancel') {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.tr('Cancel this payment link?')),
          content: Text(
            ctx.tr(
              'The link will stop accepting new payments. If it was already paid, wait for confirmation before recording another payment.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Keep link')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('Cancel link')),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.repo.businessAction(
        'POST',
        action == 'create' ? 'checkout' : 'checkout/$action',
        {'orderId': widget.orderId, 'requestId': _requestId},
      );
      if (mounted) setState(() => _result = result);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'The provider response could not be confirmed. Retry this same request.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.repo.order(widget.orderId);
    final url = _result?['url'] as String?;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(
          context.tr('Payment link · {orderId}', {'orderId': widget.orderId}),
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr('Order balance: {amount}', {
                    'amount': formatMoney(
                      order?.balanceCents ?? 0,
                      currency: order?.currency ?? 'USD',
                    ),
                  }),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(
                    'While a link is active, manual payment entries and credits are blocked to prevent collecting the same balance twice. Payment is recorded only after server verification.',
                  ),
                ),
                if (_result != null)
                  Text(
                    '${context.tr('Provider status: {status}', {'status': context.tr('${_result!['status']}')})}${_result!['mode'] == 'test' ? ' · ${context.tr('TEST MODE')}' : ''}',
                  ),
                if (url != null) ...[
                  const SizedBox(height: 16),
                  SelectableText(url),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => _openHosted(context, url),
                        child: Text(context.tr('Open secure checkout')),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: url));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr('Payment link copied.'),
                                ),
                              ),
                            );
                          }
                        },
                        child: Text(context.tr('Copy link')),
                      ),
                    ],
                  ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        context.tr(_error!),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                if (_busy) const Center(child: CircularProgressIndicator()),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _busy || (order?.balanceCents ?? 0) <= 0
                          ? null
                          : () => _act('create'),
                      child: Text(context.tr('Create / reuse link')),
                    ),
                    OutlinedButton(
                      onPressed: _busy ? null : () => _act('refresh'),
                      child: Text(context.tr('Refresh status')),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _act('cancel'),
                      child: Text(context.tr('Cancel active link')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(context.tr('Close')),
          ),
        ],
      ),
    );
  }
}

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Map<String, dynamic>? _status;
  bool _started = false, _busy = false;
  String? _error;
  final _requests = <String, String>{};
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final status = await StudioScope.of(
        context,
      ).businessAction('GET', 'integrations');
      if (mounted) setState(() => _status = status);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'Could not load subscription information.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _action(String path, [String? planId]) async {
    if (_busy) return;
    if (path.contains('cancel')) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.tr('Cancel subscription renewal?')),
          content: Text(
            path.endsWith('cancel-checkout')
                ? ctx.tr('This cancels the pending checkout before activation.')
                : ctx.tr(
                    'Renewal will be cancelled with the provider. Active access continues until the provider confirms its end date.',
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Keep subscription')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('Confirm cancellation')),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await StudioScope.of(context)
          .businessAction('POST', path, {
            'planId': planId,
            'requestId': _requests.putIfAbsent(planId ?? path, newRequestId),
          });
      if (!mounted) return;
      if (result['url'] != null) await _openHosted(context, result['url']);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'Could not confirm the provider response.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (mounted && _error == null) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context),
        status = _status,
        subscription = status?['subscription'] as Map? ?? {};
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Studio subscription'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              eyebrow: context.tr('Your studio plan'),
              title: context.tr('Room for your next chapter.'),
              subtitle: context.tr(
                'Provider-backed plans and subscription status.',
              ),
            ),
            const SizedBox(height: 24),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (_error != null) Text(context.tr(_error!)),
            if (_status?['planError'] != null) Text(_status!['planError']),
            OutlinedButton(
              onPressed: _busy ? null : _load,
              child: Text(context.tr('Refresh subscription status')),
            ),
            if (status != null && status['paymentsConfigured'] != true)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  context.tr(
                    'No payment provider is configured yet. Plans and checkout will appear after the studio’s provider credentials, signed webhook and approved plan prices are connected.',
                  ),
                ),
              ),
            if (status?['paymentMode'] == 'test' &&
                status?['paymentsConfigured'] == true)
              Text(
                context.tr('TEST MODE · provider test credentials are in use.'),
              ),
            Text(
              '${context.tr('Status')}: ${context.tr('${subscription['status'] ?? 'Not active'}')}${subscription['planName'] != null ? ' · ${subscription['planName']}' : ''}',
            ),
            if (subscription['cancelScheduled'] == true)
              Text(context.tr('Cancellation is scheduled with the provider.')),
            if (status?['pendingSubscription'] != null)
              Wrap(
                spacing: 8,
                children: [
                  Text(context.tr('A subscription checkout is pending.')),
                  if (status!['pendingSubscription']['url'] != null)
                    TextButton(
                      onPressed: () => _openHosted(
                        context,
                        status['pendingSubscription']['url'],
                      ),
                      child: Text(context.tr('Continue checkout')),
                    ),
                  if (repo.memberRole == 'owner')
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _action('subscription/cancel-checkout'),
                      child: Text(context.tr('Cancel pending checkout')),
                    ),
                ],
              ),
            if (repo.memberRole == 'owner' &&
                status?['paymentsConfigured'] == true) ...[
              for (final plan in status?['plans'] as List? ?? [])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: CramaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan['name'],
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${plan['amountCents'] == null ? context.tr('Provider pricing') : formatMoney(plan['amountCents'], currency: plan['currency'])} / ${plan['intervalCount'] ?? 1} ${plan['interval'] ?? 'period'}',
                        ),
                        if (plan['cycles'] != null)
                          Text(
                            context.tr(
                              '{cycles} billing cycles; cancel renewal from this screen.',
                              {'cycles': '${plan['cycles']}'},
                            ),
                          ),
                        FilledButton(
                          onPressed: _busy || subscription['entitled'] == true
                              ? null
                              : () => _action('subscription', plan['id']),
                          child: Text(context.tr('Open provider checkout')),
                        ),
                      ],
                    ),
                  ),
                ),
              if (subscription['provider'] == 'stripe' &&
                  subscription['customerId'] != null)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _action('subscription/portal'),
                  child: Text(context.tr('Manage billing with provider')),
                ),
              if (subscription['entitled'] == true)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _action('subscription/cancel'),
                  child: Text(context.tr('Cancel renewal')),
                ),
            ],
            const SizedBox(height: 20),
            Text(
              context.tr(
                'Checkout completion alone does not activate a plan. Status changes only after a verified provider response or signed webhook.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AIConsoleScreen extends StatefulWidget {
  const AIConsoleScreen({super.key});
  @override
  State<AIConsoleScreen> createState() => _AIConsoleScreenState();
}

class _AIConsoleScreenState extends State<AIConsoleScreen> {
  final _question = TextEditingController();
  String? _pendingId, _pendingQuestion;
  bool _started = false, _busy = false;
  Map<String, dynamic>? _status;
  String? _error;
  final _messages = <({String question, String answer})>[];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final status = await StudioScope.of(
        context,
      ).businessAction('GET', 'integrations');
      if (mounted) setState(() => _status = status);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load AI configuration.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() async {
    if (_busy ||
        _question.text.trim().isEmpty ||
        _status?['aiConfigured'] != true) {
      return;
    }
    final question = _question.text.trim();
    if (_pendingId == null || _pendingQuestion != question) {
      _pendingId = newRequestId();
      _pendingQuestion = question;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await StudioScope.of(context).businessAction(
        'POST',
        'ai',
        {'requestId': _pendingId, 'question': question},
      );
      if (mounted) {
        setState(() {
          _messages.add((question: question, answer: result['answer']));
          _question.clear();
          _pendingId = null;
          _pendingQuestion = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'AI could not answer. Please try again later.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr('Boutique Copilot'))),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorialHeader(
            eyebrow: context.tr('A second perspective'),
            title: context.tr('Consider your next move.'),
            subtitle: context.tr(
              'Ask for suggestions based on aggregate studio counts.',
            ),
          ),
          const SizedBox(height: 24),
          if (_status != null && _status!['aiConfigured'] != true)
            Text(
              context.tr(
                'Choose an AI provider and configure its server-side API key and model to enable Copilot.',
              ),
            ),
          if (_status?['aiConfigured'] == true)
            Text(
              context.tr(
                'Your question and aggregate customer/order/material counts are sent to {provider}. Customer contact details, measurements and payroll records are not sent automatically. Suggestions cannot change records. Daily studio limit: {limit} requests.',
                {
                  'provider': _status!['aiProvider'],
                  'limit': '${_status!['aiDailyLimit']}',
                },
              ),
            ),
          TextButton(
            onPressed: _busy ? null : _load,
            child: Text(context.tr('Refresh AI availability')),
          ),
          for (final message in _messages)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: CramaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      message.question,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    SelectableText(message.answer),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          TextField(
            controller: _question,
            onChanged: (value) => setState(() {
              if (value.trim() != _pendingQuestion) {
                _pendingId = null;
                _pendingQuestion = null;
              }
            }),
            enabled: !_busy,
            maxLength: 2000,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: context.tr('Ask about your studio'),
            ),
          ),
          if (_error != null) ...[
            Semantics(liveRegion: true, child: Text(context.tr(_error!))),
            Text(
              context.tr(
                'Retrying the same question checks its original request. Start a new attempt only if you want to use another daily request.',
              ),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _pendingId = null;
                      _pendingQuestion = null;
                      _error = null;
                    }),
              child: Text(context.tr('Start a new attempt')),
            ),
          ],
          FilledButton(
            onPressed:
                _busy ||
                    _question.text.trim().isEmpty ||
                    _status?['aiConfigured'] != true
                ? null
                : _send,
            child: Text(
              _busy ? context.tr('Please wait…') : context.tr('Ask Copilot'),
            ),
          ),
        ],
      ),
    ),
  );
}
