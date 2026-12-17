import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/auth_provider.dart';
import '../services/auth_service.dart';
import '../services/services.dart';
import '../models/auth_user.dart';
import '../models/models.dart';
import '../services/storage.dart';
import '../utils/utils.dart';
import '../widgets/deputy_profile_card.dart';
import '../widgets/media_picker.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailCtrl;
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  AuthUser? _user;
  DefaultAddress? _defaultAddress;
  bool _useDefaultAddress = true;
  bool _addressBusy = false;
  bool _avatarBusy = false;
  String? _addressMessage;
  bool _addressError = false;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController();
    _firstNameCtrl = TextEditingController();
    _lastNameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _load();
    _loadDeviceAddress();
  }

  Future<void> _loadDeviceAddress() async {
    final saved = await Storage.getDefaultAddress();
    final useSaved = await Storage.useDefaultAddress();
    if (!mounted) return;
    setState(() {
      _defaultAddress = saved;
      _useDefaultAddress = saved == null ? true : useSaved;
      if (saved != null && _addressCtrl.text.trim().isEmpty) {
        _addressCtrl.text = saved.address;
      }
    });
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final service = context.read<AuthService>();
      final user = await service.me();
      _user = user;
      _emailCtrl.text = user.email;
      _firstNameCtrl.text = user.firstName ?? '';
      _lastNameCtrl.text = user.lastName ?? '';
      _phoneCtrl.text = user.phone ?? '';
    } catch (e) {
      setState(() => _error = 'Konnte Profil nicht laden: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickAvatar() async {
    if (_avatarBusy) return;
    PickedFile? file;
    try {
      file = await pickImage();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Profilbild konnte nicht ausgewählt werden: $e';
        _success = null;
      });
      return;
    }
    if (!mounted || file == null) return;

    final auth = context.read<AuthProvider>();
    setState(() {
      _avatarBusy = true;
      _error = null;
      _success = null;
    });
    try {
      final user = await auth.uploadAvatar(file);
      if (!mounted) return;
      setState(() {
        _user = user;
        _success = 'Profilbild gespeichert';
        _avatarBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Profilbild konnte nicht gespeichert werden: $e';
        _avatarBusy = false;
      });
    }
  }

  Future<void> _removeAvatar() async {
    if (_avatarBusy) return;
    final auth = context.read<AuthProvider>();
    setState(() {
      _avatarBusy = true;
      _error = null;
      _success = null;
    });
    try {
      final user = await auth.deleteAvatar();
      if (!mounted) return;
      setState(() {
        _user = user;
        _success = 'Profilbild entfernt';
        _avatarBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Profilbild konnte nicht entfernt werden: $e';
        _avatarBusy = false;
      });
    }
  }

  Future<void> _searchDefaultAddress() async {
    if (_addressBusy) return;
    final query = _addressCtrl.text.trim();
    if (query.length < 3) {
      setState(() {
        _addressMessage = 'Bitte mindestens 3 Zeichen eingeben.';
        _addressError = true;
      });
      return;
    }

    final eventService = context.read<EventService>();
    setState(() {
      _addressBusy = true;
      _addressMessage = 'Adresse wird gesucht …';
      _addressError = false;
    });

    try {
      final results = await eventService.searchAddress(query);
      if (!mounted) return;
      if (results.isEmpty) {
        setState(() {
          _addressBusy = false;
          _addressMessage = 'Keine Adresse gefunden. Bitte Schreibweise prüfen.';
          _addressError = true;
        });
        return;
      }

      var hit = results.first;
      if (results.length > 1) {
        final chosen = await showDialog<GeoSearchResult>(
          context: context,
          builder: (dialogContext) => SimpleDialog(
            title: const Text('Adresse auswählen'),
            children: [
              for (final result in results)
                SimpleDialogOption(
                  onPressed: () => Navigator.of(dialogContext).pop(result),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(result.displayName),
                  ),
                ),
            ],
          ),
        );
        if (!mounted) return;
        if (chosen == null) {
          setState(() {
            _addressBusy = false;
            _addressMessage = 'Adressauswahl abgebrochen.';
            _addressError = false;
          });
          return;
        }
        hit = chosen;
      }

      await Storage.saveDefaultAddress(
        address: hit.displayName,
        latitude: hit.latitude,
        longitude: hit.longitude,
      );
      await Storage.setUseDefaultAddress(true);
      if (!mounted) return;
      setState(() {
        _defaultAddress = DefaultAddress(
          address: hit.displayName,
          latitude: hit.latitude,
          longitude: hit.longitude,
        );
        _useDefaultAddress = true;
        _addressCtrl.text = hit.displayName;
        _addressBusy = false;
        _addressMessage = 'Standardadresse gespeichert.';
        _addressError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _addressBusy = false;
        _addressMessage = 'Adresse konnte nicht ermittelt werden: $e';
        _addressError = true;
      });
    }
  }

  Future<void> _clearDefaultAddress() async {
    if (_addressBusy) return;
    setState(() => _addressBusy = true);
    await Storage.clearDefaultAddress();
    if (!mounted) return;
    setState(() {
      _defaultAddress = null;
      _useDefaultAddress = true;
      _addressCtrl.clear();
      _addressBusy = false;
      _addressMessage = 'Standardadresse gelöscht.';
      _addressError = false;
    });
  }

  Future<void> _toggleUseDefaultAddress(bool value) async {
    setState(() {
      _useDefaultAddress = value;
      _addressMessage = value
          ? 'Standardadresse übersteuert die automatische Positionsbestimmung.'
          : 'Standardadresse dient nur als Fallback.';
      _addressError = false;
    });
    await Storage.setUseDefaultAddress(value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });

    try {
      final service = context.read<AuthProvider>();
      await service.updateProfile(
        firstName: _firstNameCtrl.text.trim().isEmpty ? null : _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim().isEmpty ? null : _lastNameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      setState(() => _success = 'Profil gespeichert');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    await auth.logout();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Widget _buildAvatarSection(BuildContext context) {
    final theme = Theme.of(context);
    final url = context.read<AuthService>().mediaUrl(_user?.avatarPath);
    final fallback = Icon(
      Icons.person_outline,
      size: 48,
      color: theme.colorScheme.onPrimaryContainer,
    );

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primaryContainer,
              ),
              child: ClipOval(
                child: url == null
                    ? Center(child: fallback)
                    : Image.network(
                        url,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(child: fallback),
                      ),
              ),
            ),
            if (_avatarBusy)
              Positioned.fill(
                child: ClipOval(
                  child: ColoredBox(
                    color: Colors.black26,
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _avatarBusy ? null : _pickAvatar,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(_user?.avatarPath == null ? 'Profilbild wählen' : 'Profilbild ändern'),
            ),
            if (_user?.avatarPath != null)
              TextButton.icon(
                onPressed: _avatarBusy ? null : _removeAvatar,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Entfernen'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDefaultAddressCard(BuildContext context) {
    final theme = Theme.of(context);
    final saved = _defaultAddress;
    final status = _addressMessage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.home_work_outlined, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Standardadresse (nur dieses Gerät)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Wird bei Anmeldung und Registrierung erfasst. Als Fallback dient '
              'sie immer, wenn keine aktuelle Position ermittelt werden kann.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              enabled: !_addressBusy,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: 'Adresse suchen',
                hintText: 'Straße, Hausnummer, PLZ Ort',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _addressBusy
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: 'Adresse suchen',
                        onPressed: _searchDefaultAddress,
                        icon: const Icon(Icons.location_searching_outlined),
                      ),
              ),
              onSubmitted: (_) {
                if (!_addressBusy) _searchDefaultAddress();
              },
            ),
            if (status != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _addressError ? Icons.error_outline : Icons.check_circle_outline,
                    size: 16,
                    color: _addressError
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      status,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _addressError
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (saved != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gespeicherte Standardadresse',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(saved.address, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${saved.latitude.toStringAsFixed(5)}, '
                      '${saved.longitude.toStringAsFixed(5)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Automatische Standortermittlung übersteuern'),
                subtitle: Text(
                  _useDefaultAddress
                      ? 'Es wird immer die Standardadresse verwendet.'
                      : 'Standardadresse nur als Fallback verwenden.',
                ),
                value: _useDefaultAddress,
                onChanged: _addressBusy ? null : _toggleUseDefaultAddress,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _addressBusy ? null : _clearDefaultAddress,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Standardadresse löschen'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mein Profil'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onErrorContainer)),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_success != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline, color: Colors.green),
                            const SizedBox(width: 12),
                            Text(_success!, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    // Profilbild / Avatar
                    _buildAvatarSection(context),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(labelText: 'E-Mail', prefixIcon: Icon(Icons.email_outlined)),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Bitte E-Mail eingeben' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _firstNameCtrl,
                      decoration: const InputDecoration(labelText: 'Vorname', prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _lastNameCtrl,
                      decoration: const InputDecoration(labelText: 'Nachname', prefixIcon: Icon(Icons.person_outline)),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Telefon', prefixIcon: Icon(Icons.phone_outlined)),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save),
                      label: const Text('Profil speichern'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Abmelden'),
                    ),
                    const SizedBox(height: 16),
                    _buildDefaultAddressCard(context),
                    const SizedBox(height: 16),
                    // Geolocation-Info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 20),
                                SizedBox(width: 8),
                                Text('Geolocation-Sessions', style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bei der Anmeldung und Registrierung wird die aktuelle '
                              'Position bzw. die Standardadresse dieses Geräts erfasst '
                              'und gespeichert.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const DeputyProfileCard(),
                    const SizedBox(height: 16),
                    const _MyBookingsCard(),
                  ],
                ),
              ),
            ),
    );
  }
}

class _MyBookingsCard extends StatefulWidget {
  const _MyBookingsCard();

  @override
  State<_MyBookingsCard> createState() => _MyBookingsCardState();
}

class _MyBookingsCardState extends State<_MyBookingsCard> {
  late Future<List<CourseBooking>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<BookingService>().fetchMine();
  }

  void _reload() {
    setState(() => _future = context.read<BookingService>().fetchMine());
  }

  Future<void> _cancel(CourseBooking booking) async {
    try {
      await context.read<BookingService>().cancel(booking.courseId);
      _reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Stornierung fehlgeschlagen: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.event_available_outlined, size: 20),
                SizedBox(width: 8),
                Text('Meine Buchungen', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<CourseBooking>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Text('Buchungen konnten nicht geladen werden: ${snapshot.error}');
                }
                final bookings = snapshot.data ?? const <CourseBooking>[];
                if (bookings.isEmpty) {
                  return const Text('Du hast noch keinen Kurs gebucht.');
                }
                return Column(
                  children: [
                    for (final booking in bookings)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.school_outlined),
                        title: Text(booking.courseName),
                        subtitle: booking.createdAt == null
                            ? null
                            : Text('Gebucht am ${Fmt.date(booking.createdAt)}'),
                        trailing: IconButton(
                          tooltip: 'Stornieren',
                          icon: const Icon(Icons.close),
                          onPressed: () => _cancel(booking),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
