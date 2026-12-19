import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';
import '../models/models.dart';
import '../services/auth_provider.dart';
import '../services/content_language_provider.dart';
import '../services/locale_provider.dart';
import '../services/services.dart';
import '../widgets/file_opener.dart';
import '../widgets/widgets.dart';
import '../utils/video_language.dart';

T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T item) test) {
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}

/// Schuljahre: Inhalte (Dokumente, Videos, Tests) je Schuljahr und Fach.
class SchoolYearsView extends StatefulWidget {
  const SchoolYearsView({super.key});

  @override
  State<SchoolYearsView> createState() => _SchoolYearsViewState();
}

bool _canManageSchoolYears(BuildContext context) {
  final role = context.select<AuthProvider, String>(
    (provider) => provider.user?.role ?? '',
  );
  return role == 'admin' || role == 'lehrer' || role == 'organisator';
}

class _SchoolYearsViewState extends State<SchoolYearsView> {
  List<SchoolYear> _years = [];
  List<SchoolSubject> _subjects = [];
  SchoolYear? _selectedYear;
  int? _filterTreeId;
  String? _filterType;
  List<SchoolYearItem> _items = [];
  bool _loadingMeta = true;
  bool _loadingItems = false;
  String? _error;
  int _itemsRequest = 0;
  ContentLanguageProvider? _contentLanguage;

  String get _languageCode =>
      _contentLanguage?.languageCode ?? ContentLanguageProvider.defaultCode;

  @override
  void initState() {
    super.initState();
    _contentLanguage =
        context.read<ContentLanguageProvider>()..addListener(_onLanguageChanged);
    _loadMeta();
  }

  @override
  void dispose() {
    _contentLanguage?.removeListener(_onLanguageChanged);
    super.dispose();
  }

  List<SchoolYear> _yearsForLanguage(String languageCode) {
    return _years
        .where((year) => videoMatchesLanguage(year.sprache, languageCode))
        .toList(growable: false);
  }

  SchoolYear? _pickYearForLanguage(
    List<SchoolYear> visibleYears, {
    String? previousId,
  }) {
    return _firstWhereOrNull(
          visibleYears,
          (year) => year.id == previousId,
        ) ??
        _firstWhereOrNull(visibleYears, (year) => year.active) ??
        (visibleYears.isNotEmpty ? visibleYears.first : null);
  }

  void _onLanguageChanged() {
    if (!mounted) return;
    final visibleYears = _yearsForLanguage(_languageCode);
    final selected = _pickYearForLanguage(
      visibleYears,
      previousId: _selectedYear?.id,
    );
    setState(() {
      _selectedYear = selected;
    });
    _loadItems();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _loadingMeta = true;
      _error = null;
    });
    try {
      final service = context.read<SchoolYearService>();
      final results = await Future.wait([
        service.fetchSchoolYears(),
        service.fetchSubjects(),
      ]);
      if (!mounted) return;
      final years = results[0] as List<SchoolYear>;
      final subjects = results[1] as List<SchoolSubject>;
      final visibleYears = years
          .where((year) => videoMatchesLanguage(year.sprache, _languageCode))
          .toList(growable: false);
      final selected = _pickYearForLanguage(
        visibleYears,
        previousId: _selectedYear?.id,
      );
      setState(() {
        _years = years;
        _subjects = subjects;
        _selectedYear = selected;
        _loadingMeta = false;
        if (_filterTreeId != null &&
            !subjects.any((subject) => subject.id == _filterTreeId)) {
          _filterTreeId = null;
        }
      });
      await _loadItems();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingMeta = false;
        _error = context.l10n.schoolYears_loadYearsError('${e.toString()}');
      });
    }
  }

  Future<void> _loadItems() async {
    final year = _selectedYear;
    final request = ++_itemsRequest;
    if (year == null) {
      setState(() {
        _items = [];
        _loadingItems = false;
      });
      return;
    }
    setState(() {
      _loadingItems = true;
    });
    try {
      final items = await context.read<SchoolYearService>().fetchItems(
            year.id,
            treeId: _filterTreeId,
            contentType: _filterType,
          );
      if (!mounted || request != _itemsRequest) return;
      setState(() {
        _items = items;
        _loadingItems = false;
      });
    } catch (e) {
      if (!mounted || request != _itemsRequest) return;
      setState(() {
        _loadingItems = false;
        _error = context.l10n.schoolYears_loadItemsError('${e.toString()}');
      });
    }
  }

  Future<void> _reload() async {
    await _loadMeta();
  }

  Future<void> _createYear() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _YearEditorDialog(initialLanguage: _languageCode),
    );
    if (saved == true && mounted) {
      await _loadMeta();
    }
  }

  Future<void> _editYear(SchoolYear year) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _YearEditorDialog(initial: year),
    );
    if (saved == true && mounted) {
      await _loadMeta();
    }
  }

  Future<void> _deleteYear(SchoolYear year) async {
    final ok = await confirmDelete(
      context,
      context.l10n.schoolYears_deleteYearLabel('${year.name}'),
    );
    if (!ok || !mounted) return;
    try {
      await context.read<SchoolYearService>().deleteSchoolYear(year.id);
      if (!mounted) return;
      if (_selectedYear?.id == year.id) _selectedYear = null;
      await _loadMeta();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.schoolYears_deleteFailed('${e.toString()}')),
        ),
      );
    }
  }

  Future<void> _createItem() async {
    final year = _selectedYear;
    if (year == null) return;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ItemEditorDialog(
        schoolYearId: year.id,
        subjects: _subjects,
        initialTreeId: _filterTreeId,
        initialType: _filterType,
      ),
    );
    if (saved == true && mounted) {
      await _loadItems();
      await _refreshYearCounts();
    }
  }

  Future<void> _editItem(SchoolYearItem item) async {
    final year = _selectedYear;
    if (year == null) return;
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ItemEditorDialog(
        schoolYearId: year.id,
        subjects: _subjects,
        initial: item,
      ),
    );
    if (saved == true && mounted) await _loadItems();
  }

  Future<void> _refreshYearCounts() async {
    try {
      final years = await context.read<SchoolYearService>().fetchSchoolYears();
      if (!mounted) return;
      setState(() {
        _years = years;
        for (final year in years) {
          if (year.id == _selectedYear?.id) _selectedYear = year;
        }
      });
    } catch (_) {
      // Zählwerte sind nur kosmetisch.
    }
  }

  Future<void> _deleteItem(SchoolYearItem item) async {
    final year = _selectedYear;
    if (year == null) return;
    final ok = await confirmDelete(context, item.title);
    if (!ok || !mounted) return;
    try {
      await context.read<SchoolYearService>().deleteItem(year.id, item.id);
      if (!mounted) return;
      await _loadItems();
      await _refreshYearCounts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.schoolYears_deleteFailed('${e.toString()}')),
        ),
      );
    }
  }

  Future<void> _openPreview(SchoolYearItem item) async {
    final year = _selectedYear;
    if (year == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _ItemPreviewDialog(
        schoolYearId: year.id,
        item: item,
      ),
    );
  }

  Future<void> _openVideo(SchoolYearItem item) async {
    final year = _selectedYear;
    if (year == null) return;
    final service = context.read<SchoolYearService>();
    final url = item.hasFile
        ? service.mediaUrl(item.filePath)
        : item.videoUrl;
    if (url == null || url.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                if (item.hasFile)
                  InlineVideoPlayer(url: url)
                else
                  SelectableText(
                    context.l10n.schoolYears_videoLinkHint('${url}'),
                  ),
                if (!item.hasFile) ...[
                  SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () => openMediaFile(url),
                      icon: Icon(Icons.open_in_new),
                      label: Text(context.l10n.schoolYears_openVideo),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startQuiz(SchoolYearItem item) async {
    final year = _selectedYear;
    if (year == null) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _QuizDialog(schoolYearId: year.id, item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canManage = _canManageSchoolYears(context);
    final theme = Theme.of(context);
    final languageCode = _languageCode;
    final visibleYears = _yearsForLanguage(languageCode);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.schoolYears_title),
        actions: [
          const ContentLanguageSelector(compact: true),
          IconButton(
            tooltip: l.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: canManage && _selectedYear != null
          ? FloatingActionButton.extended(
              onPressed: _createItem,
              icon: Icon(Icons.add),
              label: Text(l.schoolYears_addContent),
            )
          : null,
      body: _loadingMeta
          ? Center(child: CircularProgressIndicator())
          : _error != null && _years.isEmpty
              ? ErrorView(error: _error, onRetry: _reload)
              : _years.isEmpty
                  ? EmptyState(
                      icon: Icons.calendar_month_outlined,
                      title: l.schoolYears_emptyTitle,
                      message: canManage
                          ? l.schoolYears_emptyMessageManage
                          : l.schoolYears_emptyMessageReadOnly,
                      action: canManage
                          ? FilledButton.icon(
                              onPressed: _createYear,
                              icon: Icon(Icons.add),
                              label: Text(l.schoolYears_createYear),
                            )
                          : null,
                    )
                  : visibleYears.isEmpty
                      ? EmptyState(
                          icon: Icons.calendar_month_outlined,
                          title: l.schoolYears_noYearsInLanguageTitle,
                          message: l.schoolYears_noYearsInLanguageMessage,
                          action: canManage
                              ? FilledButton.icon(
                                  onPressed: _createYear,
                                  icon: Icon(Icons.add),
                                  label: Text(l.schoolYears_createYear),
                                )
                              : null,
                        )
                      : Column(
                          children: [
                            _buildYearBar(theme, canManage, visibleYears),
                            _buildFilterBar(theme),
                            if (_error != null)
                              Padding(
                                padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                                child: EditorErrorBox(message: _error!),
                              ),
                            Expanded(
                              child: _buildItems(theme, canManage),
                            ),
                          ],
                        ),
    );
  }

  Widget _buildYearBar(
    ThemeData theme,
    bool canManage,
    List<SchoolYear> visibleYears,
  ) {
    final l = context.l10n;
    final selected = _selectedYear;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              key: ValueKey('year-${selected?.id}'),
              initialValue: selected?.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l.schoolYears_yearLabel,
                prefixIcon: Icon(Icons.calendar_month_outlined),
              ),
              items: [
                for (final year in visibleYears)
                  DropdownMenuItem(
                    value: year.id,
                    child: Row(
                      children: [
                        LanguageFlag(code: year.sprache),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            year.dateRangeLabel.isEmpty
                                ? year.name
                                : '${year.name} (${year.dateRangeLabel})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (id) {
                final year = _firstWhereOrNull(
                  visibleYears,
                  (entry) => entry.id == id,
                );
                if (year == null) return;
                setState(() {
      _selectedYear = year;
    });
                _loadItems();
              },
            ),
          ),
          if (canManage) ...[
            IconButton(
              tooltip: l.schoolYears_editYear,
              onPressed: selected == null ? null : () => _editYear(selected),
              icon: Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: l.schoolYears_deleteYear,
              onPressed: selected == null ? null : () => _deleteYear(selected),
              icon: Icon(Icons.delete_outline),
            ),
          ] else
            SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildFilterBar(ThemeData theme) {
    final l = context.l10n;
    final types = <(String?, String, IconData)>[
      (null, l.schoolYears_filterAll, Icons.apps_outlined),
      ('dokument', l.schoolYears_filterDocuments, Icons.description_outlined),
      ('video', l.schoolYears_filterVideos, Icons.play_circle_outline),
      ('test', l.schoolYears_filterTests, Icons.quiz_outlined),
      ('sonstiges', l.schoolYears_filterOther, Icons.category_outlined),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<int?>(
            key: ValueKey('subject-$_filterTreeId'),
            initialValue: _filterTreeId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l.schoolYears_subjectLabel,
              prefixIcon: Icon(Icons.account_tree_outlined),
            ),
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text(l.schoolYears_allSubjects),
              ),
              for (final subject in _subjects)
                DropdownMenuItem<int?>(
                  value: subject.id,
                  child: Text(
                    subject.parentTitle == null
                        ? subject.titel
                        : '${subject.titel} · ${subject.parentTitle}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              setState(() {
      _filterTreeId = value;
    });
              _loadItems();
            },
          ),
          SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: types.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final entry = types[index];
                return ChoiceChip(
                  avatar: Icon(entry.$3, size: 18),
                  label: Text(entry.$2),
                  selected: _filterType == entry.$1,
                  onSelected: (_) {
                    setState(() {
      _filterType = entry.$1;
    });
                    _loadItems();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItems(ThemeData theme, bool canManage) {
    final l = context.l10n;
    if (_loadingItems) {
      return Center(child: CircularProgressIndicator());
    }
    if (_selectedYear == null) {
      return EmptyState(
        icon: Icons.calendar_month_outlined,
        title: l.schoolYears_noYearSelectedTitle,
        message: l.schoolYears_noYearSelectedMessage,
      );
    }
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.folder_open_outlined,
        title: l.schoolYears_emptyItemsTitle,
        message: _filterTreeId != null || _filterType != null
            ? l.schoolYears_emptyItemsFiltered
            : canManage
                ? l.schoolYears_emptyItemsManage
                : l.schoolYears_emptyItemsReadOnly,
        action: canManage
            ? FilledButton.icon(
                onPressed: _createItem,
                icon: Icon(Icons.add),
                label: Text(l.schoolYears_addContent),
              )
            : null,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return _ItemCard(
          item: item,
          canManage: canManage,
          onPreview: item.hasFile && !item.isVideo ? () => _openPreview(item) : null,
          onVideo: item.isVideo ? () => _openVideo(item) : null,
          onQuiz: item.hasQuiz ? () => _startQuiz(item) : null,
          onEdit: canManage ? () => _editItem(item) : null,
          onDelete: canManage ? () => _deleteItem(item) : null,
        );
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.canManage,
    this.onPreview,
    this.onVideo,
    this.onQuiz,
    this.onEdit,
    this.onDelete,
  });

  final SchoolYearItem item;
  final bool canManage;
  final VoidCallback? onPreview;
  final VoidCallback? onVideo;
  final VoidCallback? onQuiz;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  IconData get _icon {
    switch (item.contentType) {
      case 'video':
        return Icons.play_circle_outline;
      case 'test':
        return Icons.quiz_outlined;
      case 'dokument':
        return Icons.description_outlined;
      case 'sonstiges':
        return Icons.category_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  String _typeLabel(AppLocalizations l) {
    switch (item.contentType) {
      case 'video':
        return l.schoolYears_typeVideo;
      case 'test':
        return l.schoolYears_typeTest;
      case 'dokument':
        return l.schoolYears_typeDocument;
      case 'sonstiges':
        return l.schoolYears_typeOther;
      default:
        return item.contentType;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: theme.colorScheme.onSecondaryContainer),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          InfoChip(icon: Icons.label_outline, label: _typeLabel(l)),
                          if (item.treeTitle != null)
                            InfoChip(
                              icon: Icons.account_tree_outlined,
                              label: item.treeTitle!,
                            ),
                          if (item.formattedSize.isNotEmpty)
                            InfoChip(
                              icon: Icons.sd_storage_outlined,
                              label: item.formattedSize,
                            ),
                          if (item.hasQuiz)
                            InfoChip(
                              icon: Icons.quiz_outlined,
                              label: l.schoolYears_questionCount('${item.quizQuestionCount}'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (canManage)
                  PopupMenuButton<String>(
                    tooltip: l.schoolYears_actions,
                    onSelected: (value) {
                      if (value == 'edit') onEdit?.call();
                      if (value == 'delete') onDelete?.call();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 8),
                            Text(l.edit),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 20),
                            SizedBox(width: 8),
                            Text(l.delete),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (item.description != null && item.description!.trim().isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(52, 8, 8, 0),
                child: Text(
                  item.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.only(left: 44),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (onVideo != null)
                    FilledButton.tonalIcon(
                      onPressed: onVideo,
                      icon: Icon(Icons.play_arrow, size: 18),
                      label: Text(l.schoolYears_watchVideo),
                    ),
                  if (onPreview != null)
                    FilledButton.tonalIcon(
                      onPressed: onPreview,
                      icon: Icon(Icons.visibility_outlined, size: 18),
                      label: Text(l.schoolYears_open),
                    ),
                  if (item.isVideo && item.videoUrl != null && !item.hasFile)
                    OutlinedButton.icon(
                      onPressed: () => openMediaFile(item.videoUrl!),
                      icon: Icon(Icons.open_in_new, size: 18),
                      label: Text(l.schoolYears_openLink),
                    ),
                  if (onQuiz != null)
                    FilledButton.icon(
                      onPressed: onQuiz,
                      icon: Icon(Icons.quiz_outlined, size: 18),
                      label: Text(l.schoolYears_startQuiz),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YearEditorDialog extends StatefulWidget {
  const _YearEditorDialog({this.initial, this.initialLanguage});

  final SchoolYear? initial;
  final String? initialLanguage;

  @override
  State<_YearEditorDialog> createState() => _YearEditorDialogState();
}

class _YearEditorDialogState extends State<_YearEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _start;
  late final TextEditingController _end;
  late String _sprache;
  bool _active = false;
  bool _saving = false;
  String? _error;

  static String _iso(DateTime? value) {
    if (value == null) return '';
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _name = TextEditingController(text: initial?.name ?? '');
    _start = TextEditingController(text: _iso(initial?.startDate));
    _end = TextEditingController(text: _iso(initial?.endDate));
    _sprache = initial?.sprache ??
        widget.initialLanguage ??
        ContentLanguageProvider.defaultCode;
    _active = initial?.active ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  String? _validateDate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) {
      return context.l10n.schoolYears_dateFormatError;
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final service = context.read<SchoolYearService>();
      final start = _start.text.trim();
      final end = _end.text.trim();
      final initial = widget.initial;
      if (initial == null) {
        await service.createSchoolYear(
          name: _name.text.trim(),
          sprache: _sprache,
          startDate: start.isEmpty ? null : start,
          endDate: end.isEmpty ? null : end,
          active: _active,
        );
      } else {
        await service.updateSchoolYear(initial.id, {
          'name': _name.text.trim(),
          'sprache': _sprache,
          'startDate': start.isEmpty ? null : start,
          'endDate': end.isEmpty ? null : end,
          'active': _active,
        });
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = context.l10n.schoolYears_saveFailed('${e.toString()}');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EditorDialogShell(
      title: widget.initial == null
          ? l.schoolYears_createYearTitle
          : l.schoolYears_editYearTitle,
      formKey: _formKey,
      saving: _saving,
      error: _error,
      onSave: _save,
      children: [
        TextFormField(
          controller: _name,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l.schoolYears_nameLabel,
            hintText: l.schoolYears_nameHint,
          ),
          validator: (value) => value == null || value.trim().isEmpty
              ? l.schoolYears_nameRequired
              : null,
        ),
        SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey('year-editor-language-$_sprache'),
          initialValue: _sprache,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l.schoolYears_languageLabel,
            prefixIcon: Icon(Icons.translate),
          ),
          items: [
            for (final code in ContentLanguageProvider.supportedCodes)
              DropdownMenuItem<String>(
                value: code,
                child: Row(
                  children: [
                    LanguageFlag(code: code),
                    SizedBox(width: 8),
                    Text(LocaleProvider.languageNames[code] ?? code),
                  ],
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) setState(() {
      _sprache = value;
    });
          },
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _start,
                decoration: InputDecoration(
                  labelText: l.schoolYears_startOptional,
                  hintText: l.schoolYears_dateHint,
                ),
                validator: _validateDate,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _end,
                decoration: InputDecoration(
                  labelText: l.schoolYears_endOptional,
                  hintText: l.schoolYears_dateHint,
                ),
                validator: _validateDate,
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.schoolYears_activeYear),
          value: _active,
          onChanged: (value) => setState(() => _active = value),
        ),
      ],
    );
  }
}

class _QuizOptionDraft {
  _QuizOptionDraft({String text = '', this.correct = false})
      : controller = TextEditingController(text: text);

  final TextEditingController controller;
  bool correct;
}

class _QuizQuestionDraft {
  _QuizQuestionDraft({String prompt = '', String explanation = ''})
      : prompt = TextEditingController(text: prompt),
        explanation = TextEditingController(text: explanation);

  final TextEditingController prompt;
  final TextEditingController explanation;
  final List<_QuizOptionDraft> options = [
    _QuizOptionDraft(correct: true),
    _QuizOptionDraft(),
  ];

  void dispose() {
    prompt.dispose();
    explanation.dispose();
    for (final option in options) {
      option.controller.dispose();
    }
  }
}

class _ItemEditorDialog extends StatefulWidget {
  const _ItemEditorDialog({
    required this.schoolYearId,
    required this.subjects,
    this.initial,
    this.initialTreeId,
    this.initialType,
  });

  final String schoolYearId;
  final List<SchoolSubject> subjects;
  final SchoolYearItem? initial;
  final int? initialTreeId;
  final String? initialType;

  @override
  State<_ItemEditorDialog> createState() => _ItemEditorDialogState();
}

class _ItemEditorDialogState extends State<_ItemEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _videoUrl;
  late String _contentType;
  int? _treeId;
  PickedFile? _pickedFile;
  bool _removeExistingFile = false;
  bool _saving = false;
  bool _loadingQuiz = false;
  String? _error;
  List<_QuizQuestionDraft> _quiz = [];
  String? _existingFileName;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title ?? '');
    _description = TextEditingController(text: initial?.description ?? '');
    _videoUrl = TextEditingController(text: initial?.videoUrl ?? '');
    _contentType = initial?.contentType ??
        (widget.initialType != null && widget.initialType!.isNotEmpty
            ? widget.initialType!
            : 'dokument');
    _treeId = initial?.treeId ?? widget.initialTreeId;
    _existingFileName = initial?.fileName;
    if (initial != null && initial.hasQuiz) _loadQuiz(initial);
  }

  Future<void> _loadQuiz(SchoolYearItem item) async {
    setState(() {
      _loadingQuiz = true;
    });
    try {
      final service = context.read<SchoolYearService>();
      final full = await service.fetchItem(widget.schoolYearId, item.id);
      final raw = <dynamic>[];
      // Die Detailantwort enthält die Quizfragen inklusive Lösungen.
      // Sie werden über die Service-Methode als JSON nachgeladen.
      final loaded = await _loadQuizDrafts(item.id);
      raw.addAll(loaded);
      if (!mounted) return;
      final drafts = <_QuizQuestionDraft>[];
      for (final entry in raw) {
        final map = entry as Map<String, dynamic>;
        final draft = _QuizQuestionDraft(
          prompt: map['prompt']?.toString() ?? '',
          explanation: map['explanation']?.toString() ?? '',
        );
        final options = map['options'];
        if (options is List && options.isNotEmpty) {
          draft.options.clear();
          for (final option in options) {
            final optionMap = option as Map<String, dynamic>;
            draft.options.add(_QuizOptionDraft(
              text: optionMap['text']?.toString() ?? '',
              correct: optionMap['correct'] == true,
            ));
          }
        }
        drafts.add(draft);
      }
      setState(() {
        _quiz = drafts;
        _loadingQuiz = false;
        _existingFileName = full.fileName;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
      _loadingQuiz = false;
    });
    }
  }

  Future<List<dynamic>> _loadQuizDrafts(String itemId) async {
    final service = context.read<SchoolYearService>();
    return service.fetchQuizDraftsForEditing(widget.schoolYearId, itemId);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _videoUrl.dispose();
    for (final question in _quiz) {
      question.dispose();
    }
    super.dispose();
  }

  bool get _hasExistingFile =>
      widget.initial?.hasFile == true && !_removeExistingFile;

  bool get _hasFile => _pickedFile != null || _hasExistingFile;

  List<Map<String, dynamic>> _quizPayload() {
    final payload = <Map<String, dynamic>>[];
    for (final question in _quiz) {
      final prompt = question.prompt.text.trim();
      final options = <Map<String, dynamic>>[];
      for (final option in question.options) {
        final text = option.controller.text.trim();
        if (text.isEmpty) continue;
        options.add({'text': text, 'correct': option.correct});
      }
      if (prompt.isEmpty && options.isEmpty) continue;
      payload.add({
        'prompt': prompt,
        'explanation': question.explanation.text.trim(),
        'options': options,
      });
    }
    return payload;
  }

  Future<void> _pickFile() async {
    try {
      final file = _contentType == 'video'
          ? await pickVideo()
          : _firstWhereOrNull(await pickDocuments(), (_) => true);
      if (file == null || !mounted) return;
      setState(() {
        _pickedFile = file;
        _removeExistingFile = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = context.l10n.schoolYears_pickFileFailed('${e.toString()}'),
      );
    }
  }

  void _addQuestion() {
    setState(() {
      _quiz.add(_QuizQuestionDraft());
    });
  }

  void _removeQuestion(int index) {
    setState(() {
      _quiz.removeAt(index).dispose();
    });
  }

  void _addOption(_QuizQuestionDraft question) {
    setState(() => question.options.add(_QuizOptionDraft()));
  }

  void _removeOption(_QuizQuestionDraft question, int index) {
    if (question.options.length <= 2) return;
    setState(() {
      question.options.removeAt(index).controller.dispose();
    });
  }

  void _selectCorrect(_QuizQuestionDraft question, int index) {
    setState(() {
      for (var i = 0; i < question.options.length; i += 1) {
        question.options[i].correct = i == index;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_treeId == null) {
      setState(() {
      _error = l10n.r_bitte_ein_fach_auswahlen;
    });
      return;
    }
    final quizPayload = _contentType == 'test' ? _quizPayload() : <Map<String, dynamic>>[];
    if (_contentType == 'dokument' && !_hasFile) {
      setState(() {
      _error = l10n.r_fur_ein_dokument_wird_eine_datei_benotigt;
    });
      return;
    }
    if (_contentType == 'video' &&
        !_hasFile &&
        _pickedFile == null &&
        _videoUrl.text.trim().isEmpty) {
      setState(() {
      _error = l10n.r_fur_ein_video_wird_eine_datei_oder_eine_video;
    });
      return;
    }
    if (_contentType == 'test' && !_hasFile && quizPayload.isEmpty) {
      setState(() {
      _error = l10n.r_ein_test_benotigt_eine_testdatei_quizfragen_oder_beides;
    });
      return;
    }
    for (final question in quizPayload) {
      final options = question['options'] as List;
      if ((question['prompt'] as String).isEmpty) {
        setState(() {
      _error = l10n.r_jede_quizfrage_benotigt_einen_text;
    });
        return;
      }
      if (options.length < 2 || !options.any((option) => option['correct'] == true)) {
        setState(() => _error =
            l10n.r_jede_quizfrage_benotigt_mindestens_zwei_antwo);
        return;
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final service = context.read<SchoolYearService>();
      final initial = widget.initial;
      if (initial == null) {
        await service.createItem(
          widget.schoolYearId,
          contentType: _contentType,
          treeId: _treeId!,
          title: _title.text.trim(),
          description: _description.text.trim(),
          videoUrl: _videoUrl.text.trim(),
          quiz: quizPayload,
          file: _pickedFile,
        );
      } else {
        var updated = await service.updateItem(
          widget.schoolYearId,
          initial.id,
          {
            'contentType': _contentType,
            'treeId': _treeId,
            'title': _title.text.trim(),
            'description': _description.text.trim(),
            'videoUrl': _contentType == 'video' && _videoUrl.text.trim().isNotEmpty
                ? _videoUrl.text.trim()
                : null,
            if (_contentType == 'test') 'quiz': quizPayload,
          },
        );
        if (_pickedFile != null) {
          updated = await service.uploadItemFile(
            widget.schoolYearId,
            initial.id,
            _pickedFile!,
            contentType: _contentType,
          );
        } else if (_removeExistingFile && initial.hasFile) {
          updated = await service.removeItemFile(widget.schoolYearId, initial.id);
        }
        // Ergebnis wird von der Ansicht neu geladen.
        assert(updated.id.isNotEmpty);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.t_speichern_fehlgeschlagen('${e}');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.initial == null ? l10n.schoolYears_addContent : l10n.r_inhalt_bearbeiten,
                  style: theme.textTheme.titleLarge,
                ),
                SizedBox(height: 16),
                if (_error != null) ...[
                  EditorErrorBox(message: _error!),
                  SizedBox(height: 12),
                ],
                DropdownButtonFormField<String>(
                  initialValue: _contentType,
                  decoration: InputDecoration(labelText: l10n.r_art_des_inhalts),
                  items: [
                    DropdownMenuItem(value: 'dokument', child: Text(l10n.schoolYears_typeDocument)),
                    DropdownMenuItem(value: 'video', child: Text(l10n.schoolYears_typeVideo)),
                    DropdownMenuItem(value: 'test', child: Text(l10n.schoolYears_typeTest)),
                    DropdownMenuItem(value: 'sonstiges', child: Text(l10n.schoolYears_filterOther)),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _contentType = value;
                      if (value == 'video') _pickedFile = null;
                    });
                  },
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey('editor-subject-$_treeId'),
                  initialValue: _treeId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.schoolYears_subjectLabel),
                  items: [
                    for (final subject in widget.subjects)
                      DropdownMenuItem(
                        value: subject.id,
                        child: Text(
                          subject.parentTitle == null
                              ? subject.titel
                              : '${subject.titel} · ${subject.parentTitle}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _treeId = value),
                  validator: (value) => value == null ? l10n.r_bitte_ein_fach_auswahlen : null,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _title,
                  decoration: InputDecoration(labelText: l10n.t_titel_2),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? l10n.r_titel_ist_erforderlich : null,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.t_beschreibung_optional),
                ),
                SizedBox(height: 12),
                if (_contentType == 'video') ...[
                  TextFormField(
                    controller: _videoUrl,
                    decoration: InputDecoration(
                      labelText: l10n.r_video_url_optional,
                      hintText: 'https://…',
                      prefixIcon: Icon(Icons.link_outlined),
                    ),
                  ),
                  SizedBox(height: 12),
                ],
                _buildFileSection(theme),
                if (_contentType == 'test') ...[
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.r_quizfragen_optional_mit_testdatei_kombinierbar,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addQuestion,
                        icon: Icon(Icons.add),
                        label: Text(l10n.r_frage),
                      ),
                    ],
                  ),
                  if (_loadingQuiz)
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_quiz.isEmpty)
                    Text(
                      l10n.r_noch_keine_quizfragen_ein_test_kann_nur_als_d,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    for (var q = 0; q < _quiz.length; q += 1)
                      _buildQuestionEditor(theme, q, _quiz[q]),
                ],
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      child: Text(l10n.cancel),
                    ),
                    SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _saving || _loadingQuiz ? null : _save,
                      icon: _saving
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.save),
                      label: Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileSection(ThemeData theme) {
    final label = _contentType == 'video'
        ? l10n.r_videodatei
        : (_contentType == 'test' ? l10n.r_testdatei : l10n.r_datei);
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          SizedBox(height: 6),
          if (_pickedFile != null)
            Text(
              l10n.r_ausgewahlt_kb('${_pickedFile!.name}', '${(_pickedFile!.bytes.length / 1024).toStringAsFixed(0)}'),
              style: theme.textTheme.bodySmall,
            )
          else if (_hasExistingFile)
            Text(
              l10n.schoolYears_fileAvailable(
                _existingFileName ?? l10n.schoolYears_fileFallback,
              ),
              style: theme.textTheme.bodySmall,
            )
          else
            Text(
              _contentType == 'video'
                  ? l10n.r_keine_datei_ausgewahlt_alternativ_video_url_angeben
                  : l10n.r_keine_datei_ausgewahlt,
              style: theme.textTheme.bodySmall,
            ),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: Icon(Icons.upload_file_outlined, size: 18),
                label: Text(_pickedFile == null || _hasExistingFile ? l10n.r_datei_wahlen : l10n.r_datei_andern),
              ),
              if (_pickedFile != null)
                TextButton(
                  onPressed: () => setState(() => _pickedFile = null),
                  child: Text(l10n.r_auswahl_verwerfen),
                ),
              if (widget.initial?.hasFile == true && !_removeExistingFile)
                TextButton(
                  onPressed: () => setState(() {
                    _removeExistingFile = true;
                    _pickedFile = null;
                  }),
                  child: Text(l10n.r_vorhandene_datei_entfernen),
                ),
              if (_removeExistingFile)
                TextButton(
                  onPressed: () => setState(() {
                    _removeExistingFile = false;
                    _existingFileName = widget.initial?.fileName;
                  }),
                  child: Text(l10n.r_entfernen_ruckgangig),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionEditor(ThemeData theme, int index, _QuizQuestionDraft question) {
    return Card(
      margin: EdgeInsets.only(top: 10),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.r_frage_2('${index + 1}'),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: l10n.r_frage_entfernen,
                  onPressed: () => _removeQuestion(index),
                  icon: Icon(Icons.delete_outline),
                ),
              ],
            ),
            TextField(
              controller: question.prompt,
              decoration: InputDecoration(labelText: l10n.r_frage),
            ),
            SizedBox(height: 8),
            TextField(
              controller: question.explanation,
              decoration: InputDecoration(
                labelText: l10n.r_erklarung_optional,
              ),
            ),
            SizedBox(height: 8),
            for (var o = 0; o < question.options.length; o += 1)
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.r_als_richtige_antwort_markieren,
                    onPressed: () => _selectCorrect(question, o),
                    icon: Icon(
                      question.options[o].correct
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: question.options[o].correct
                          ? Colors.green.shade700
                          : theme.colorScheme.outline,
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: question.options[o].controller,
                      decoration: InputDecoration(
                        labelText:
                            '${l10n.schoolYears_answerLabel('${o + 1}')}'
                            '${question.options[o].correct ? l10n.schoolYears_answerCorrectSuffix : ''}',
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.r_antwort_entfernen,
                    onPressed: question.options.length <= 2
                        ? null
                        : () => _removeOption(question, o),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                ],
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: question.options.length >= 8
                    ? null
                    : () => _addOption(question),
                icon: Icon(Icons.add),
                label: Text(l10n.r_antwort_hinzufugen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemPreviewDialog extends StatefulWidget {
  const _ItemPreviewDialog({required this.schoolYearId, required this.item});

  final String schoolYearId;
  final SchoolYearItem item;

  @override
  State<_ItemPreviewDialog> createState() => _ItemPreviewDialogState();
}

class _ItemPreviewDialogState extends State<_ItemPreviewDialog> {
  late Future<DocumentPreview> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<DocumentPreview> _load() => context
      .read<SchoolYearService>()
      .fetchItemPreview(widget.schoolYearId, widget.item.id);

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = widget.item;
    final downloadUrl =
        context.read<SchoolYearService>().mediaUrl(item.filePath);
    final size = MediaQuery.of(context).size;
    return Dialog(
      insetPadding: EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: size.width > 900 ? 760 : size.width * 0.96,
          maxHeight: size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 8, 8),
              child: Row(
                children: [
                  Icon(Icons.description_outlined),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(height: 1),
            Expanded(
              child: FutureBuilder<DocumentPreview>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text(l10n.documentPreview_preparing),
                        ],
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.documentPreview_loadError('${snapshot.error}')),
                            SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _retry,
                              icon: Icon(Icons.refresh),
                              label: Text(l10n.retry),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final preview = snapshot.data!;
                  if (preview.isText) {
                    return SingleChildScrollView(
                      padding: EdgeInsets.all(20),
                      child: SelectableText(
                        (preview.text ?? '').trim().isEmpty
                            ? l10n.documentPreview_noText
                            : preview.text!,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    );
                  }
                  if (preview.isPaged && preview.pages.isNotEmpty) {
                    return ListView.separated(
                      padding: EdgeInsets.all(16),
                      itemCount: preview.pages.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final page = preview.pages[index];
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(page.url, fit: BoxFit.contain),
                        );
                      },
                    );
                  }
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        preview.text ??
                            l10n.r_fur_diese_datei_ist_keine_vorschau_verfugbar_,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),
            ),
            Divider(height: 1),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (item.fileName != null) item.fileName!,
                        if (item.formattedSize.isNotEmpty) item.formattedSize,
                      ].join(' · '),
                      style: theme.textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (downloadUrl != null)
                    FilledButton.icon(
                      onPressed: () => openMediaFile(downloadUrl, fileName: item.fileName),
                      icon: Icon(Icons.download, size: 18),
                      label: Text(l10n.documentPreview_download),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizDialog extends StatefulWidget {
  const _QuizDialog({required this.schoolYearId, required this.item});

  final String schoolYearId;
  final SchoolYearItem item;

  @override
  State<_QuizDialog> createState() => _QuizDialogState();
}

class _QuizDialogState extends State<_QuizDialog> {
  late Future<List<SchoolQuizQuestion>> _future;
  final Map<int, int> _answers = {};
  SchoolQuizAttemptResult? _result;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<SchoolQuizQuestion>> _load() =>
      context.read<SchoolYearService>().fetchQuiz(widget.schoolYearId, widget.item.id);

  void _restart() {
    setState(() {
      _answers.clear();
      _result = null;
      _error = null;
      _future = _load();
    });
  }

  Future<void> _submit(int total) async {
    if (_answers.length < total) {
      setState(() {
      _error = l10n.r_bitte_alle_fragen_beantworten;
    });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final result = await context.read<SchoolYearService>().attemptQuiz(
            widget.schoolYearId,
            widget.item.id,
            _answers,
          );
      if (!mounted) return;
      setState(() {
        _result = result;
        _submitting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = l10n.r_quiz_konnte_nicht_ausgewertet_werden('${e}');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    return Dialog(
      insetPadding: EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 680,
          maxHeight: size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 8, 8),
              child: Row(
                children: [
                  Icon(Icons.quiz_outlined),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.item.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(height: 1),
            Flexible(
              child: FutureBuilder<List<SchoolQuizQuestion>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(l10n.r_quiz_konnte_nicht_geladen_werden('${snapshot.error}')),
                    );
                  }
                  final questions = snapshot.data!;
                  if (_result != null) return _buildResult(theme, _result!, questions);
                  return ListView(
                    padding: EdgeInsets.all(16),
                    children: [
                      if (_error != null)
                        Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: EditorErrorBox(message: _error!),
                        ),
                      for (var q = 0; q < questions.length; q += 1) ...[
                        Text(
                          l10n.r_frage_3('${q + 1}', '${questions[q].prompt}'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 6),
                        for (final option in questions[q].options)
                          Card(
                            margin: EdgeInsets.only(bottom: 6),
                            child: ListTile(
                              dense: true,
                              leading: Icon(
                                _answers[questions[q].id] == option.id
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: _answers[questions[q].id] == option.id
                                    ? theme.colorScheme.primary
                                    : null,
                              ),
                              title: Text(option.text),
                              onTap: () => setState(() {
                                _answers[questions[q].id] = option.id;
                                _error = null;
                              }),
                            ),
                          ),
                        SizedBox(height: 10),
                      ],
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _submitting ? null : () => _submit(questions.length),
                          icon: _submitting
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(Icons.check),
                          label: Text(l10n.r_quiz_abgeben),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(
    ThemeData theme,
    SchoolQuizAttemptResult result,
    List<SchoolQuizQuestion> questions,
  ) {
    String optionText(SchoolQuizQuestion question, int? optionId) {
      for (final option in question.options) {
        if (option.id == optionId) return option.text;
      }
      return '–';
    }

    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  result.correctCount == result.total
                      ? Icons.emoji_events
                      : Icons.school_outlined,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                SizedBox(height: 8),
                Text(
                  l10n.r_von_richtig('${result.correctCount}', '${result.total}', '${result.scorePercent}'),
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 10),
                LinearProgressIndicator(
                  value: result.total == 0 ? 0 : result.correctCount / result.total,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 8),
        for (final item in result.results)
          Builder(
            builder: (context) {
              final question = _firstWhereOrNull(questions, (q) => q.id == item.questionId);
              return Card(
                margin: EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            item.correct ? Icons.check_circle : Icons.cancel,
                            color: item.correct
                                ? Colors.green.shade700
                                : theme.colorScheme.error,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.prompt,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      if (question != null)
                        Text(
                          item.correct
                              ? l10n.r_richtig('${optionText(question, item.selectedOptionId)}')
                              : l10n.challenge_historyWrong('${optionText(question, item.selectedOptionId)}', '${optionText(question, item.correctOptionId)}'),
                          style: theme.textTheme.bodyMedium,
                        ),
                      if (item.explanation != null && item.explanation!.trim().isNotEmpty) ...[
                        SizedBox(height: 6),
                        Text(
                          item.explanation!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: _restart,
              icon: Icon(Icons.replay),
              label: Text(l10n.r_nochmal),
            ),
            SizedBox(width: 8),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      ],
    );
  }
}
