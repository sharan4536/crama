import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/data/business_repository.dart';
import '../../../core/l10n/crama_l10n.dart';
import '../../../shared/widgets/operation_form.dart';

class TeamAccessScreen extends StatefulWidget {
  const TeamAccessScreen({super.key});
  @override
  State<TeamAccessScreen> createState() => _TeamAccessScreenState();
}

class _TeamAccessScreenState extends State<TeamAccessScreen> {
  List<Map<String, dynamic>> _members = [];
  bool _busy = false, _started = false;
  String? _error;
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
      final result = await StudioScope.of(
        context,
      ).businessAction('GET', 'team-members');
      if (mounted) {
        setState(
          () => _members = (result['members'] as List? ?? [])
              .map((v) => Map<String, dynamic>.from(v))
              .toList(),
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is BusinessException
              ? error.message
              : 'Could not load studio access.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _invite(BusinessRepository repo) async {
    final random = Random.secure();
    final token = base64UrlEncode(
      List.generate(32, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
    // Keep one token for the whole form, including retries.
    await showOperationForm(
      context,
      title: 'Invite a studio member',
      help:
          'Staff can work with customers, orders and stock information. Managers can also see salaries, payroll and expenses. The invited person must sign in with the verified email below. No email is sent automatically.',
      fields: const [
        OperationField(
          'email',
          'Invited email',
          required: true,
          maxLength: 254,
        ),
        OperationField(
          'role',
          'Access level',
          value: 'staff',
          choices: {
            'staff': 'Staff',
            'manager': 'Manager · includes finance and salary access',
          },
        ),
      ],
      save: (v) async {
        final result = await repo.businessAction('POST', 'team-invitations', {
          ...v,
          'token': token,
        });
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(ctx.tr('Invitation ready')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctx.tr(
                      'Share this code with {email}. They can choose “Join invited studio” after verifying their email.',
                      {'email': result['email']},
                    ),
                  ),
                  const SizedBox(height: 16),
                  SelectableText(result['code']),
                  const SizedBox(height: 12),
                  Text(
                    ctx.tr('Expires: {date}', {'date': result['expiresAt']}),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: result['code']));
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text(ctx.tr('Invitation code copied.')),
                      ),
                    );
                  }
                },
                child: Text(ctx.tr('Copy code')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.tr('Done')),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = StudioScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Workspace access'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(
                'Workspace access is separate from employee/payroll records. Only the studio owner can invite, change roles or revoke access.',
              ),
            ),
            const SizedBox(height: 20),
            if (repo.memberRole == 'owner')
              Wrap(
                spacing: 12,
                children: [
                  FilledButton(
                    onPressed: () => _invite(repo),
                    child: Text(context.tr('Invite member')),
                  ),
                  OutlinedButton(
                    onPressed: () => showOperationForm(
                      context,
                      title: 'Revoke an unused invitation',
                      fields: const [
                        OperationField(
                          'code',
                          'Invitation code',
                          required: true,
                          maxLength: 200,
                        ),
                      ],
                      save: (v) async {
                        final parts = v['code']!.split('.');
                        if (parts.length != 2) {
                          throw const BusinessException(
                            'Enter the complete invitation code.',
                          );
                        }
                        await repo.businessAction('PATCH', 'team-invitations', {
                          'token': parts.last,
                        });
                      },
                    ),
                    child: Text(context.tr('Revoke invitation')),
                  ),
                ],
              ),
            if (_busy) const Center(child: CircularProgressIndicator()),
            if (_error != null) Text(context.tr(_error!)),
            TextButton(
              onPressed: _busy ? null : _load,
              child: Text(context.tr('Refresh members')),
            ),
            for (final member in _members)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  (member['email'] as String).isEmpty
                      ? context.tr('Studio owner')
                      : member['email'],
                ),
                subtitle: Text(context.tr('${member['role']}')),
                trailing:
                    member['role'] == 'owner' || repo.memberRole != 'owner'
                    ? null
                    : TextButton(
                        onPressed: () async {
                          final saved = await showOperationForm(
                            context,
                            title: 'Change studio access',
                            help:
                                'Revoking access stops new requests. Managers can read team salaries and finance records.',
                            fields: [
                              OperationField(
                                'role',
                                'Access',
                                value: member['role'],
                                choices: const {
                                  'staff': 'Staff',
                                  'manager': 'Manager',
                                  'revoke': 'Revoke access',
                                },
                              ),
                            ],
                            save: (v) async {
                              await repo.businessAction(
                                'PATCH',
                                'team-members/${member['id']}',
                                v,
                              );
                            },
                          );
                          if (saved == true) _load();
                        },
                        child: Text(context.tr('Manage')),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> joinStudioForm(
  BuildContext context,
  BusinessRepository repo,
) async {
  final saved = await showOperationForm(
    context,
    title: 'Join invited studio',
    fields: const [
      OperationField('code', 'Invitation code', required: true, maxLength: 200),
    ],
    save: (v) async {
      await repo.businessAction('POST', 'join', v);
    },
  );
  if (saved == true) repo.onSwitchWorkspace?.call();
}
