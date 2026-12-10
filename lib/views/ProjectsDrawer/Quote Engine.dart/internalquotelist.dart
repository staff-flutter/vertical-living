import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/quote/internalquoteapis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internal_quote_detail_dage.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/internalqoutemodels.dart';

/// Lightweight model for project dropdown entries.
/// Built defensively since the exact getProjects() response shape
/// wasn't confirmed — checks a couple of common key fallbacks.
class ProjectOption {
  final String id;
  final String name;

  const ProjectOption({required this.id, required this.name});

  factory ProjectOption.fromJson(Map<String, dynamic> j) {
    final id = j['_id'] ?? j['id'] ?? '';
    final name =
        j['projectName'] ?? j['name'] ?? j['title'] ?? 'Unnamed Project';
    return ProjectOption(id: id.toString(), name: name.toString());
  }
}

/// Internal Quote List Screen — mirrors the React list page (Image 1)
class InternalQuoteListScreen extends StatefulWidget {
  final String organizationId;

  const InternalQuoteListScreen({super.key, required this.organizationId});

  @override
  State<InternalQuoteListScreen> createState() =>
      _InternalQuoteListScreenState();
}

class _InternalQuoteListScreenState extends State<InternalQuoteListScreen> {
  List<QuoteSummary> _quotes = [];
  List<QuoteSummary> _filtered = [];
  bool _loading = true;
  String? _error;

  // Real project list for the Project filter — loaded via ApiService,
  // same source used by the Create sheet, instead of deriving from quotes.
  List<ProjectOption> _projectFilterOptions = [];
  bool _loadingProjectFilter = true;

  final _searchCtrl = TextEditingController();
  String _selectedType = 'All Type';
  String _selectedProject = 'All Projects';

  final _rupee = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _load();
    _loadProjectFilterOptions();
    _searchCtrl.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await InternalQuoteGenerateService.getQuotes(
      organizationId: widget.organizationId,
    );
    if (!mounted) return;
    if (res.success && res.data != null) {
      final list = (res.data!['data'] as List? ?? [])
          .map((e) => QuoteSummary.fromJson(e))
          .toList();
      setState(() {
        _quotes = list;
        _loading = false;
      });
      _applyFilters();
    } else {
      setState(() {
        _error = res.message;
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _quotes.where((quote) {
        final matchSearch =
            q.isEmpty ||
            quote.mainQuoteName.toLowerCase().contains(q) ||
            quote.quoteNo.toLowerCase().contains(q);
        final matchType =
            _selectedType == 'All Type' ||
            quote.quoteType == _selectedType.toLowerCase();
        final matchProject =
            _selectedProject == 'All Projects' ||
            quote.projectName == _selectedProject;
        return matchSearch && matchType && matchProject;
      }).toList();
    });
  }

  Future<void> _loadProjectFilterOptions() async {
    setState(() => _loadingProjectFilter = true);
    final res = await ApiService().getProjects(widget.organizationId);
    debugPrint('FILTER getProjects success=${res.success} data=${res.data}');
    if (!mounted) return;
    if (res.success) {
      try {
        final raw = res.data ?? [];
        final parsed = raw
            .map((e) => ProjectOption.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        setState(() {
          _projectFilterOptions = parsed;
          _loadingProjectFilter = false;
        });
        debugPrint(
          'FILTER parsed ${_projectFilterOptions.length} projects: '
          '${_projectFilterOptions.map((p) => p.name).toList()}',
        );
      } catch (e, st) {
        debugPrint('FILTER parse error: $e\n$st');
        setState(() => _loadingProjectFilter = false);
      }
    } else {
      debugPrint('FILTER getProjects failed: ${res.message}');
      setState(() => _loadingProjectFilter = false);
    }
  }

  List<String> get _projectOptions {
    return ['All Projects', ..._projectFilterOptions.map((p) => p.name)];
  }

  Future<void> _deleteQuote(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Quote',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'This action cannot be undone. Are you sure?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final res = await InternalQuoteGenerateService.deleteQuote(id: id);
    if (!mounted) return;
    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Quote deleted',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: Colors.red,
        ),
      );
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.message ?? 'Delete failed',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  Future<void> _copyQuote(String id) async {
    final res = await InternalQuoteGenerateService.copyQuote(id: id);
    if (!mounted) return;
    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Quote copied successfully',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
          backgroundColor: AppColors.accentBlue,
        ),
      );
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.message ?? 'Copy failed',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  void _showCreateModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateQuoteBottomSheet(
        organizationId: widget.organizationId,
        onCreated: (id) {
          _load();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuoteDetailScreen(
                organizationId: widget.organizationId,
                quoteId: id,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildAppBar()],
        body: Column(
          children: [
            _buildFilters(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateModal,
        backgroundColor: AppColors.accentBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Create',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() => SliverAppBar(
    floating: true,
    snap: true,
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    centerTitle: false,
    title: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.description_outlined,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Internal Quote Entry',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ],
    ),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: AppColors.bgItem),
    ),
  );

  Widget _buildFilters() {
    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          // Search
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search Quote No, Quote Name...',
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textMuted,
                size: 20,
              ),
              filled: true,
              fillColor: AppColors.bgItem,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          // Type + Project row
          Row(
            children: [
              Expanded(
                child: _DropdownFilter(
                  label: 'Type',
                  value: _selectedType,
                  options: const ['All Type', 'basic', 'sqft_rate', 'advanced'],
                  onChanged: (v) {
                    _selectedType = v;
                    _applyFilters();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DropdownFilter(
                  label: 'Project',
                  value: _selectedProject,
                  options: _projectOptions,
                  onChanged: (v) {
                    _selectedProject = v;
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _load,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentBlue,
              ),
              child: const Text(
                'Retry',
                style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.inbox_outlined,
                color: AppColors.accentBlue,
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No quotes found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap Create to start a new quote',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.accentBlue,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: _filtered.length,
        itemBuilder: (_, i) => _QuoteCard(
          quote: _filtered[i],
          rupee: _rupee,
          onView: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuoteDetailScreen(
                organizationId: widget.organizationId,
                quoteId: _filtered[i].id,
              ),
            ),
          ).then((_) => _load()),
          onCopy: () => _copyQuote(_filtered[i].id),
          onDelete: () => _deleteQuote(_filtered[i].id),
        ),
      ),
    );
  }
}

// ── Quote type chip helper ──────────────────────────
class _QuoteTypeMeta {
  final String label;
  final Color color;
  final Color bg;
  const _QuoteTypeMeta(this.label, this.color, this.bg);
}

_QuoteTypeMeta _quoteTypeMeta(String type) {
  switch (type) {
    case 'sqft_rate':
      return const _QuoteTypeMeta(
        'Sqft Rate',
        AppColors.textPrimary,
        AppColors.bgItem,
      );
    case 'advanced':
      return const _QuoteTypeMeta(
        'Advanced',
        AppColors.textPrimary,
        AppColors.bgCard,
      );
    default:
      return const _QuoteTypeMeta(
        'Basic',
        AppColors.textPrimary,
        AppColors.bgItem,
      );
  }
}

// ── Quote Card ─────────────────────────────────────
class _QuoteCard extends StatelessWidget {
  final QuoteSummary quote;
  final NumberFormat rupee;
  final VoidCallback onView;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const _QuoteCard({
    required this.quote,
    required this.rupee,
    required this.onView,
    required this.onCopy,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final meta = _quoteTypeMeta(quote.quoteType);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bgItem),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onView,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: name + type chip
              Row(
                children: [
                  Expanded(
                    child: Text(
                      quote.mainQuoteName,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: meta.bg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      meta.label,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: meta.color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Project
              Row(
                children: [
                  const Icon(
                    Icons.folder_outlined,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    quote.projectName.isNotEmpty ? quote.projectName : '—',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textSecond,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Quote No + date
              Row(
                children: [
                  const Icon(Icons.tag, size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    quote.quoteNo,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(quote.createdAt),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (quote.grandTotal > 0) ...[
                const SizedBox(height: 8),
                Text(
                  rupee.format(quote.grandTotal),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              // Actions
              Row(
                children: [
                  _ActionButton(
                    icon: Icons.copy_outlined,
                    label: 'Copy',
                    iconColor: AppColors.accentBlue,
                    textColor: AppColors.textPrimary,
                    bgColor: AppColors.bgItem,
                    onTap: onCopy,
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    icon: Icons.visibility_outlined,
                    label: 'View',
                    iconColor: AppColors.accentBlue,
                    textColor: AppColors.textPrimary,
                    bgColor: AppColors.bgItem,
                    onTap: onView,
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    icon: Icons.delete_outline,
                    label: 'Delete',
                    iconColor: Colors.white,
                    textColor: Colors.white,
                    bgColor: Colors.red,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('d-M-yyyy • hh:mm a').format(dt);
    } catch (_) {
      return raw;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Dropdown Filter ────────────────────────────────
class _DropdownFilter extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _DropdownFilter({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(value) ? value : options.first,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textMuted,
            size: 18,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

// ── Create Quote Bottom Sheet ──────────────────────
class _CreateQuoteBottomSheet extends StatefulWidget {
  final String organizationId;
  final void Function(String id) onCreated;

  const _CreateQuoteBottomSheet({
    required this.organizationId,
    required this.onCreated,
  });

  @override
  State<_CreateQuoteBottomSheet> createState() =>
      _CreateQuoteBottomSheetState();
}

class _CreateQuoteBottomSheetState extends State<_CreateQuoteBottomSheet> {
  final _nameCtrl = TextEditingController();
  String _quoteType = 'basic';
  String _quoteCategory = 'residential';
  String? _selectedProjectId;
  bool _loading = false;
  bool _loadingProjects = true;
  String? _projectsError;

  List<ProjectOption> _projects = [];

  static const List<Map<String, String>> _quoteTypes = [
    {'value': 'basic', 'label': 'Basic'},
    {'value': 'sqft_rate', 'label': 'Sqft Rate'},
    {'value': 'advanced', 'label': 'Advanced'},
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() {
      _loadingProjects = true;
      _projectsError = null;
    });
    final res = await ApiService().getProjects(widget.organizationId);
    if (!mounted) return;
    if (res.success) {
      final raw = res.data ?? [];
      final list = raw
          .map((e) => ProjectOption.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _projects = list;
        _loadingProjects = false;
      });
    } else {
      setState(() {
        _projectsError = res.message ?? 'Failed to load projects';
        _loadingProjects = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a quote name',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }
    if (_selectedProjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a project',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }
    setState(() => _loading = true);
    final res = await InternalQuoteGenerateService.createMainQuote(
      organizationId: widget.organizationId,
      projectId: _selectedProjectId!,
      mainQuoteName: _nameCtrl.text.trim(),
      quoteCategory: _quoteCategory,
      quoteType: _quoteType,
    );
    setState(() => _loading = false);
    if (!mounted) return;
    if (res.success && res.data != null) {
      final id = res.data!['quote']?['_id'] ?? res.data!['_id'] ?? '';
      Navigator.pop(context);
      widget.onCreated(id);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.message ?? 'Failed to create quote',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Header row
          Row(
            children: [
              const Icon(
                Icons.edit_note,
                color: AppColors.accentBlue,
                size: 22,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Create New Quote',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Quote Type
          const _SectionLabel(label: 'QUOTE TYPE'),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: _quoteTypes.map((t) {
                final active = _quoteType == t['value'];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _quoteType = t['value']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.gradient : null,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Center(
                        child: Text(
                          t['label']!,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: active ? Colors.white : AppColors.textSecond,
                            fontWeight: active
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Quote Name
          const _SectionLabel(label: 'QUOTE NAME'),
          const SizedBox(height: 6),
          TextField(
            controller: _nameCtrl,
            decoration: _inputDecoration('e.g. Phase 1 Glasswork'),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          // Category
          const _SectionLabel(label: 'CATEGORY'),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.bgItem),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _quoteCategory,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'residential',
                    child: Text(
                      'residential',
                      style: TextStyle(fontFamily: 'Poppins'),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'commercial',
                    child: Text(
                      'commercial',
                      style: TextStyle(fontFamily: 'Poppins'),
                    ),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _quoteCategory = v);
                },
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Project — now backed by real getProjects API
          const _SectionLabel(label: 'PROJECT'),
          const SizedBox(height: 6),
          _buildProjectField(),
        ],
      ),
    );
  }

  Widget _buildProjectField() {
    if (_loadingProjects) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.accentBlue,
          ),
        ),
      );
    }

    if (_projectsError != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _projectsError!,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: Colors.red,
                ),
              ),
            ),
            TextButton(
              onPressed: _loadProjects,
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_projects.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'No projects found for this organization',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.bgItem),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedProjectId,
          isExpanded: true,
          hint: const Text(
            'Select Project...',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
              fontSize: 14,
            ),
          ),
          items: _projects
              .map(
                (p) => DropdownMenuItem(
                  value: p.id,
                  child: Text(
                    p.name,
                    style: const TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedProjectId = v),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textMuted,
      fontSize: 14,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.bgItem),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.bgItem),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppColors.textMuted,
      letterSpacing: 1.0,
    ),
  );
}
