import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/widgets.dart';
import '../../core/errors.dart';
import '../../core/validators.dart';
import '../../core/web_timezone.dart';
import '../../models/user_profile.dart';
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
  final _displayNameController = TextEditingController();
  final _timezoneOptions = supportedTimezones();

  // `late` because both start from the saved profile, which is read through
  // `ref` in initState; `ref` can't be used in a field initializer.
  late String _selectedTimezone;
  late String _digestTime;

  bool _isBusy = false;

  // Null means there is no error to show; ErrorText then shows nothing.
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    final savedProfile = ref.read(profileProvider).value;
    _displayNameController.text = _initialDisplayName(savedProfile);

    _selectedTimezone = savedProfile?.timezone ?? detectTimezone();
    if (!_timezoneOptions.contains(_selectedTimezone)) {
      _timezoneOptions.insert(0, _selectedTimezone);
    }

    _digestTime = savedProfile?.digestTime ?? _defaultDigestTime;
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  String _initialDisplayName(UserProfile? savedProfile) {
    if (savedProfile != null) return savedProfile.displayName;

    // OAuth providers usually supply a name.
    final currentUser = ref.read(authServiceProvider).currentUser;
    final userMetadata = currentUser?.userMetadata ?? const {};
    final nameFromProvider =
        userMetadata['full_name'] ?? userMetadata['name'] ?? '';

    return nameFromProvider as String;
  }

  TimeOfDay get _digestTimeOfDay {
    final [hours, minutes] = _digestTime.split(':').map(int.parse).toList();
    return TimeOfDay(hour: hours, minute: minutes);
  }

  Future<void> _pickDigestTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _digestTimeOfDay,
    );
    if (pickedTime == null) return;

    final digestTime = _formatHoursAndMinutes(pickedTime);
    if (isValidDigestTime(digestTime)) {
      setState(() => _digestTime = digestTime);
    }
  }

  /// "HH:mm", the format the database stores.
  String _formatHoursAndMinutes(TimeOfDay time) {
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');

    return '$hours:$minutes';
  }

  void _selectTimezone(String? timezone) {
    if (timezone != null) {
      setState(() => _selectedTimezone = timezone);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final userRepository = ref.read(userRepositoryProvider);
    final currentUserId = ref.read(currentUidProvider);

    try {
      if (widget.isSetup) {
        // The router moves on once the profile stream emits.
        await userRepository.createProfile(
          uid: currentUserId,
          displayName: _displayNameController.text,
          timezone: _selectedTimezone,
          digestTime: _digestTime,
        );
      } else {
        await userRepository.updateProfile(
          uid: currentUserId,
          displayName: _displayNameController.text,
          timezone: _selectedTimezone,
          digestTime: _digestTime,
        );

        if (mounted) context.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = friendlyError(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final pageTitle = widget.isSetup ? 'Welcome' : 'Edit profile';
    final saveLabel = widget.isSetup ? 'Continue' : 'Save';

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle),
        actions: [
          if (widget.isSetup)
            TextButton(
              onPressed: () => ref.read(authServiceProvider).signOut(),
              child: const Text('Sign out'),
            ),
        ],
      ),
      body: PageBody(
        children: [
          if (widget.isSetup) ...[
            Text(
              'A few basics before you pair with someone.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
          ],
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _displayNameController,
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
            initialSelection: _selectedTimezone,
            label: const Text('Timezone'),
            expandedInsets: EdgeInsets.zero,
            enableFilter: true,
            requestFocusOnTap: true,
            menuHeight: 320,
            dropdownMenuEntries: [
              for (final timezone in _timezoneOptions)
                DropdownMenuEntry(
                  value: timezone,
                  label: timezone.replaceAll('_', ' '),
                ),
            ],
            onSelected: _selectTimezone,
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mail_outline),
            title: const Text('Daily mailbox digest'),
            subtitle: const Text(
              'Non-urgent notes from partners arrive together at this time.',
            ),
            trailing: TextButton(
              onPressed: _pickDigestTime,
              child: Text(_digestTimeOfDay.format(context)),
            ),
          ),
          ErrorText(_errorMessage),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isBusy ? null : _saveProfile,
            child: BusyLabel(busy: _isBusy, label: saveLabel),
          ),
        ],
      ),
    );
  }
}
