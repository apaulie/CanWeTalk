import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../core/validators.dart';
import '../../core/web_timezone.dart';
import '../../services/auth_service.dart';
import '../../services/user_repository.dart';

const _defaultDigestTime = '19:00';

/// First-run profile setup ([isSetup]) and later edits.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.isSetup});

  final bool isSetup;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _timezones = supportedTimezones();
  late String _timezone;
  late String _digestTime;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).value;
    // OAuth providers usually supply a name.
    final metadata = ref.read(authServiceProvider).currentUser?.userMetadata ?? const {};
    _name.text = profile?.displayName ?? (metadata['full_name'] ?? metadata['name'] ?? '') as String;
    _timezone = profile?.timezone ?? detectTimezone();
    if (!_timezones.contains(_timezone)) _timezones.insert(0, _timezone);
    _digestTime = profile?.digestTime ?? _defaultDigestTime;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  TimeOfDay get _digestTimeOfDay {
    final [h, m] = _digestTime.split(':').map(int.parse).toList();
    return TimeOfDay(hour: h, minute: m);
  }

  Future<void> _pickDigestTime() async {
    final picked = await showTimePicker(context: context, initialTime: _digestTimeOfDay);
    if (picked == null) return;
    final value = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (isValidDigestTime(value)) setState(() => _digestTime = value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(userRepositoryProvider);
    final uid = ref.read(currentUidProvider);
    try {
      if (widget.isSetup) {
        // The router moves on once the profile stream emits.
        await repo.createProfile(
          uid: uid,
          displayName: _name.text,
          timezone: _timezone,
          digestTime: _digestTime,
        );
      } else {
        await repo.updateProfile(
          uid: uid,
          displayName: _name.text,
          timezone: _timezone,
          digestTime: _digestTime,
        );
        if (mounted) context.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSetup ? 'Welcome' : 'Edit profile'),
        actions: [
          if (widget.isSetup)
            TextButton(onPressed: () => ref.read(authServiceProvider).signOut(), child: const Text('Sign out')),
        ],
      ),
      body: PageBody(
        children: [
          if (widget.isSetup) ...[
            Text('A few basics before you pair with someone.', style: text.bodyLarge),
            const SizedBox(height: 24),
          ],
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Display name',
                helperText: 'This is what your partners see.',
              ),
              maxLength: maxDisplayNameLength,
              validator: validateDisplayName,
            ),
          ),
          const SizedBox(height: 16),
          DropdownMenu<String>(
            initialSelection: _timezone,
            label: const Text('Timezone'),
            expandedInsets: EdgeInsets.zero,
            enableFilter: true,
            requestFocusOnTap: true,
            menuHeight: 320,
            dropdownMenuEntries: [
              for (final tz in _timezones) DropdownMenuEntry(value: tz, label: tz.replaceAll('_', ' ')),
            ],
            onSelected: (tz) {
              if (tz != null) setState(() => _timezone = tz);
            },
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline),
            title: const Text('Daily mailbox digest'),
            subtitle: const Text('Non-urgent notes from partners arrive together at this time.'),
            trailing: TextButton(
              onPressed: _pickDigestTime,
              child: Text(_digestTimeOfDay.format(context)),
            ),
          ),
          ErrorText(_error),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: BusyLabel(busy: _busy, label: widget.isSetup ? 'Continue' : 'Save'),
          ),
        ],
      ),
    );
  }
}
