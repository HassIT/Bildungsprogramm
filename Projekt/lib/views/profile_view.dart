import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../services/auth_provider.dart';
import '../services/auth_service.dart';
import '../services/locale_provider.dart';
import '../services/services.dart';
import '../models/auth_user.dart';
import '../models/models.dart';
import '../services/storage.dart';
import '../utils/utils.dart';
import '../widgets/deputy_profile_card.dart';
import '../widgets/media_picker.dart';
import '../widgets/language_selector.dart';
import '../l10n/l10n.dart';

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
  Set<String> _understoodLanguages = {'de'};
  String? _languageError;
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
    setState(() {
      _loading = true;
    });
    try {
      final service = context.read<AuthService>();
      final user = await service.me();
      _user = user;
      _emailCtrl.text = user.email;
      _firstNameCtrl.text = user.firstName ?? '';
      _lastNameCtrl.text = user.lastName ?? '';
      _phoneCtrl.text = user.phone ?? '';
      _understoodLanguages = user.verstandeneSprachen.isEmpty
          ? {'de'}
          : user.verstandeneSprachen.toSet();
    } catch (e) {
      setState(() {
      _error = l10n.t_konnte_profil_nicht_laden('${e}');
    });
    } finally {
      setState(() {
      _loading = false;
    });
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
        _error = l10n.t_profilbild_konnte_nicht_ausgewahlt_werden('${e}');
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
        _success = l10n.t_profilbild_gespeichert;
        _avatarBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = l10n.t_profilbild_konnte_nicht_gespeichert_werden('${e}');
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
        _success = l10n.t_profilbild_entfernt;
        _avatarBusy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = l10n.t_profilbild_konnte_nicht_entfernt_werden('${e}');
        _avatarBusy = false;
      });
    }
  }

  Future<void> _searchDefaultAddress() async {
    if (_addressBusy) return;
    final query = _addressCtrl.text.trim();
    if (query.length < 3) {
      setState(() {
        _addressMessage = l10n.t_bitte_mindestens_3_zeichen_eingeben;
        _addressError = true;
      });
      return;
    }

    final eventService = context.read<EventService>();
    setState(() {
      _addressBusy = true;
      _addressMessage = l10n.t_adresse_wird_gesucht;
      _addressError = false;
    });

    try {
      final results = await eventService.searchAddress(query);
      if (!mounted) return;
      if (results.isEmpty) {
        setState(() {
          _addressBusy = false;
          _addressMessage = l10n.t_keine_adresse_gefunden_bitte_schreibweise_prufen;
          _addressError = true;
        });
        return;
      }

      var hit = results.first;
      if (results.length > 1) {
        final chosen = await showDialog<GeoSearchResult>(
          context: context,
          builder: (dialogContext) => SimpleDialog(
            title: Text(l10n.t_adresse_auswahlen),
            children: [
              for (final result in results)
                SimpleDialogOption(
                  onPressed: () => Navigator.of(dialogContext).pop(result),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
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
            _addressMessage = l10n.t_adressauswahl_abgebrochen;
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
        _addressMessage = l10n.t_standardadresse_gespeichert;
        _addressError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _addressBusy = false;
        _addressMessage = l10n.t_adresse_konnte_nicht_ermittelt_werden('${e}');
        _addressError = true;
      });
    }
  }

  Future<void> _clearDefaultAddress() async {
    if (_addressBusy) return;
    setState(() {
      _addressBusy = true;
    });
    await Storage.clearDefaultAddress();
    if (!mounted) return;
    setState(() {
      _defaultAddress = null;
      _useDefaultAddress = true;
      _addressCtrl.clear();
      _addressBusy = false;
      _addressMessage = l10n.t_standardadresse_geloscht;
      _addressError = false;
    });
  }

  Future<void> _toggleUseDefaultAddress(bool value) async {
    setState(() {
      _useDefaultAddress = value;
      _addressMessage = value
          ? l10n.t_standardadresse_ubersteuert_die_automatische_
          : l10n.t_standardadresse_dient_nur_als_fallback;
      _addressError = false;
    });
    await Storage.setUseDefaultAddress(value);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_understoodLanguages.isEmpty) {
      setState(() {
        _languageError = l10n.profile_understoodLanguagesRequired;
        _success = null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _success = null;
      _languageError = null;
    });

    try {
      final service = context.read<AuthProvider>();
      final orderedLanguages = [
        for (final code in ContentLanguageProvider.supportedCodes)
          if (_understoodLanguages.contains(code)) code,
      ];
      await service.updateProfile(
        firstName: _firstNameCtrl.text.trim().isEmpty ? null : _firstNameCtrl.text.trim(),
        lastName: _lastNameCtrl.text.trim().isEmpty ? null : _lastNameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        verstandeneSprachen: orderedLanguages,
      );
      setState(() {
      _success = l10n.t_profil_gespeichert;
    });
    } catch (e) {
      setState(() {
      _error = e.toString();
    });
    } finally {
      setState(() {
      _saving = false;
    });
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
        SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _avatarBusy ? null : _pickAvatar,
              icon: Icon(Icons.photo_camera_outlined),
              label: Text(_user?.avatarPath == null ? l10n.t_profilbild_wahlen : l10n.t_profilbild_andern),
            ),
            if (_user?.avatarPath != null)
              TextButton.icon(
                onPressed: _avatarBusy ? null : _removeAvatar,
                icon: Icon(Icons.delete_outline),
                label: Text(l10n.remove),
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
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.home_work_outlined, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.t_standardadresse_nur_dieses_gerat,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              l10n.t_wird_bei_anmeldung_und_registrierung_erfasst_,
              style: theme.textTheme.bodySmall,
            ),
            SizedBox(height: 12),
            TextField(
              controller: _addressCtrl,
              enabled: !_addressBusy,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l10n.t_adresse_suchen,
                hintText: l10n.t_strasse_hausnummer_plz_ort,
                prefixIcon: Icon(Icons.search),
                suffixIcon: _addressBusy
                    ? Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: l10n.t_adresse_suchen,
                        onPressed: _searchDefaultAddress,
                        icon: Icon(Icons.location_searching_outlined),
                      ),
              ),
              onSubmitted: (_) {
                if (!_addressBusy) _searchDefaultAddress();
              },
            ),
            if (status != null) ...[
              SizedBox(height: 8),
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
                  SizedBox(width: 6),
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
              SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t_gespeicherte_standardadresse,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(saved.address, style: theme.textTheme.bodyMedium),
                    SizedBox(height: 2),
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
              SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.t_automatische_standortermittlung_ubersteuern),
                subtitle: Text(
                  _useDefaultAddress
                      ? l10n.t_es_wird_immer_die_standardadresse_verwendet
                      : l10n.t_standardadresse_nur_als_fallback_verwenden,
                ),
                value: _useDefaultAddress,
                onChanged: _addressBusy ? null : _toggleUseDefaultAddress,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _addressBusy ? null : _clearDefaultAddress,
                  icon: Icon(Icons.delete_outline),
                  label: Text(l10n.t_standardadresse_loschen),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUnderstoodLanguagesCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.language_outlined, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.profile_understoodLanguagesTitle,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              l10n.profile_understoodLanguagesHint,
              style: theme.textTheme.bodySmall,
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in ContentLanguageProvider.supportedCodes)
                  FilterChip(
                    avatar: LanguageFlag(code: code, width: 20),
                    label: Text(
                      LocaleProvider.languageNames[code] ?? code,
                    ),
                    selected: _understoodLanguages.contains(code),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _understoodLanguages.add(code);
                        } else {
                          _understoodLanguages.remove(code);
                        }
                        _languageError = null;
                      });
                    },
                  ),
              ],
            ),
            if (_languageError != null) ...[
              SizedBox(height: 8),
              Text(
                _languageError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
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
        title: Text(l10n.t_mein_profil),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _load,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onErrorContainer)),
                      ),
                      SizedBox(height: 12),
                    ],
                    if (_success != null) ...[
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: Colors.green),
                            SizedBox(width: 12),
                            Text(_success!, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      SizedBox(height: 12),
                    ],
                    // Profilbild / Avatar
                    _buildAvatarSection(context),
                    SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.translate, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  l10n.profile_languageTitle,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              l10n.profile_languageHint,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            SizedBox(height: 12),
                            LanguageSelector(),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    _buildUnderstoodLanguagesCard(context),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: InputDecoration(labelText: l10n.register_emailLabel, prefixIcon: Icon(Icons.email_outlined)),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => (v == null || v.trim().isEmpty) ? l10n.register_emailRequired : null,
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: _firstNameCtrl,
                      decoration: InputDecoration(labelText: l10n.register_firstName, prefixIcon: Icon(Icons.person_outline)),
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: _lastNameCtrl,
                      decoration: InputDecoration(labelText: l10n.register_lastName, prefixIcon: Icon(Icons.person_outline)),
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      decoration: InputDecoration(labelText: l10n.register_phone, prefixIcon: Icon(Icons.phone_outlined)),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Icon(Icons.save),
                      label: Text(l10n.t_profil_speichern),
                    ),
                    SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _logout,
                      icon: Icon(Icons.logout),
                      label: Text(l10n.t_abmelden),
                    ),
                    SizedBox(height: 16),
                    _buildDefaultAddressCard(context),
                    SizedBox(height: 16),
                    // Geolocation-Info
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 20),
                                SizedBox(width: 8),
                                Text(l10n.t_geolocation_sessions, style: TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              l10n.t_bei_der_anmeldung_und_registrierung_wird_die_,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    DeputyProfileCard(),
                    SizedBox(height: 16),
                    _MyBookingsCard(),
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
    setState(() {
      _future = context.read<BookingService>().fetchMine();
    });
  }

  Future<void> _cancel(CourseBooking booking) async {
    try {
      await context.read<BookingService>().cancel(booking.courseId);
      _reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.t_stornierung_fehlgeschlagen('${e}'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_available_outlined, size: 20),
                SizedBox(width: 8),
                Text(l10n.t_meine_buchungen, style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 8),
            FutureBuilder<List<CourseBooking>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return Padding(
                    padding: EdgeInsets.all(8),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Text(l10n.t_buchungen_konnten_nicht_geladen_werden('${snapshot.error}'));
                }
                final bookings = snapshot.data ?? <CourseBooking>[];
                if (bookings.isEmpty) {
                  return Text(l10n.t_du_hast_noch_keinen_kurs_gebucht);
                }
                return Column(
                  children: [
                    for (final booking in bookings)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.school_outlined),
                        title: Text(booking.courseName),
                        subtitle: booking.createdAt == null
                            ? null
                            : Text(l10n.t_gebucht_am('${Fmt.date(booking.createdAt)}')),
                        trailing: IconButton(
                          tooltip: l10n.t_stornieren,
                          icon: Icon(Icons.close),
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
