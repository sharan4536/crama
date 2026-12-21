import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/data/business_models.dart';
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
        const SnackBar(
          content: Text(
            'Could not open the secure provider link. Copy it and open it in your browser.',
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
          title: const Text('Cancel this payment link?'),
          content: const Text(
            'The link will stop accepting new payments. If it was already paid, wait for confirmation before recording another payment.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep link'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cancel link'),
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
        title: Text('Payment link · ${widget.orderId}'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Order balance: ${formatMoney(order?.balanceCents ?? 0, currency: order?.currency ?? 'USD')}',
                ),
                const SizedBox(height: 12),
                const Text(
                  'While a link is active, manual payment entries and credits are blocked to prevent collecting the same balance twice. Payment is recorded only after server verification.',
                ),
                if (_result != null)
                  Text(
                    'Provider status: ${_result!['status']}${_result!['mode'] == 'test' ? ' · TEST MODE' : ''}',
                  ),
                if (url != null) ...[
                  const SizedBox(height: 16),
                  SelectableText(url),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => _openHosted(context, url),
                        child: const Text('Open secure checkout'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: url));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Payment link copied.'),
                              ),
                            );
                          }
                        },
                        child: const Text('Copy link'),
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
                        _error!,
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
                      child: const Text('Create / reuse link'),
                    ),
                    OutlinedButton(
                      onPressed: _busy ? null : () => _act('refresh'),
                      child: const Text('Refresh status'),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _act('cancel'),
                      child: const Text('Cancel active link'),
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
            child: const Text('Close'),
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
          title: const Text('Cancel subscription renewal?'),
          content: Text(
            path.endsWith('cancel-checkout')
                ? 'This cancels the pending checkout before activation.'
                : 'Renewal will be cancelled with the provider. Active access continues until the provider confirms its end date.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep subscription'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm cancellation'),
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
      appBar: AppBar(title: const Text('Studio subscription')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const EditorialHeader(
              eyebrow: 'Your studio plan',
              title: 'Room for your next chapter.',
              subtitle: 'Provider-backed plans and subscription status.',
            ),
            const SizedBox(height: 24),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (_error != null) Text(_error!),
            if (_status?['planError'] != null) Text(_status!['planError']),
            OutlinedButton(
              onPressed: _busy ? null : _load,
              child: const Text('Refresh subscription status'),
            ),
            if (status != null && status['paymentsConfigured'] != true)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No payment provider is configured yet. Plans and checkout will appear after the studio’s provider credentials, signed webhook and approved plan prices are connected.',
                ),
              ),
            if (status?['paymentMode'] == 'test' &&
                status?['paymentsConfigured'] == true)
              const Text('TEST MODE · provider test credentials are in use.'),
            Text(
              'Status: ${subscription['status'] ?? 'Not active'}${subscription['planName'] != null ? ' · ${subscription['planName']}' : ''}',
            ),
            if (subscription['cancelScheduled'] == true)
              const Text('Cancellation is scheduled with the provider.'),
            if (status?['pendingSubscription'] != null)
              Wrap(
                spacing: 8,
                children: [
                  const Text('A subscription checkout is pending.'),
                  if (status!['pendingSubscription']['url'] != null)
                    TextButton(
                      onPressed: () => _openHosted(
                        context,
                        status['pendingSubscription']['url'],
                      ),
                      child: const Text('Continue checkout'),
                    ),
                  if (repo.memberRole == 'owner')
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _action('subscription/cancel-checkout'),
                      child: const Text('Cancel pending checkout'),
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
                          '${plan['amountCents'] == null ? 'Provider pricing' : formatMoney(plan['amountCents'], currency: plan['currency'])} / ${plan['intervalCount'] ?? 1} ${plan['interval'] ?? 'period'}',
                        ),
                        if (plan['cycles'] != null)
                          Text(
                            '${plan['cycles']} billing cycles; cancel renewal from this screen.',
                          ),
                        FilledButton(
                          onPressed: _busy || subscription['entitled'] == true
                              ? null
                              : () => _action('subscription', plan['id']),
                          child: const Text('Open provider checkout'),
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
                  child: const Text('Manage billing with provider'),
                ),
              if (subscription['entitled'] == true)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _action('subscription/cancel'),
                  child: const Text('Cancel renewal'),
                ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Checkout completion alone does not activate a plan. Status changes only after a verified provider response or signed webhook.',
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
    appBar: AppBar(title: const Text('Boutique Copilot')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EditorialHeader(
            eyebrow: 'A second perspective',
            title: 'Consider your next move.',
            subtitle: 'Ask for suggestions based on aggregate studio counts.',
          ),
          const SizedBox(height: 24),
          if (_status != null && _status!['aiConfigured'] != true)
            const Text(
              'Choose an AI provider and configure its server-side API key and model to enable Copilot.',
            ),
          if (_status?['aiConfigured'] == true)
            Text(
              'Your question and aggregate customer/order/material counts are sent to ${_status!['aiProvider']}. Customer contact details, measurements and payroll records are not sent automatically. Suggestions cannot change records. Daily studio limit: ${_status!['aiDailyLimit']} requests.',
            ),
          TextButton(
            onPressed: _busy ? null : _load,
            child: const Text('Refresh AI availability'),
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
            decoration: const InputDecoration(
              labelText: 'Ask about your studio',
            ),
          ),
          if (_error != null) ...[
            Semantics(liveRegion: true, child: Text(_error!)),
            const Text(
              'Retrying the same question checks its original request. Start a new attempt only if you want to use another daily request.',
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _pendingId = null;
                      _pendingQuestion = null;
                      _error = null;
                    }),
              child: const Text('Start a new attempt'),
            ),
          ],
          FilledButton(
            onPressed:
                _busy ||
                    _question.text.trim().isEmpty ||
                    _status?['aiConfigured'] != true
                ? null
                : _send,
            child: Text(_busy ? 'Please wait…' : 'Ask Copilot'),
          ),
        ],
      ),
    ),
  );
}
