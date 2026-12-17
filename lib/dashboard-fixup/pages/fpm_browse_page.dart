import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:stsj/booking-service/global/global.dart';
import 'package:stsj/booking-service/label/label_table.dart';
import 'package:stsj/booking-service/popupdialog/kotak_pesan.dart';
import 'package:stsj/booking-service/progressindicator/circle_loading.dart';
import 'package:stsj/booking-service/widget/button/tombol.dart';
import 'package:stsj/booking-service/widget/textfield/customtextfield.dart';
import 'package:stsj/core/cleanArc/dashboard_service/helpers/format.dart';
import 'package:stsj/dashboard-fixup/widgets/fpm_date_field.dart';
import 'package:stsj/dashboard-fixup/widgets/fpm_select_field.dart';
import 'package:stsj/global/theme/app_theme.dart';
import 'package:stsj/global/widget/app_bar.dart';
import 'package:stsj/global/widget/fixup_app_bar_title.dart';
import 'package:stsj/router/router_const.dart';

/// One table column of an [FpmBrowsePage].
class BrowseColumn<T> {
  const BrowseColumn(this.header, this.value, {this.flex = 1, this.cell});

  final String header;
  final String Function(T row) value;

  /// Width relative to the other columns.
  final double flex;

  /// Draws the cell itself, for example as a status badge. Without it the
  /// cell is the plain text of [value].
  final Widget Function(T row)? cell;
}

/// One summary card above the table, counted from the rows on screen.
class BrowseSummary<T> {
  const BrowseSummary(
    this.title,
    this.icon,
    this.count, {
    this.color = AppColors.primaryRed,
    this.background = AppColors.secondaryMaroon,
  });

  final String title;
  final IconData icon;
  final int Function(List<T> rows) count;
  final Color color;
  final Color background;
}

/// A dropdown that narrows the loaded rows to one value of a text field of the
/// row, for example one workshop.
///
/// Its choices are the ones from [loadChoices] plus any value only the loaded
/// rows have. Values match whatever their case or spacing.
class BrowseOption<T> {
  const BrowseOption(this.label, this.value, {this.loadChoices});

  /// Field label, shown above the dropdown.
  final String label;
  final String Function(T row) value;

  /// Every choice that exists, whatever the search returned. Called once when
  /// the page opens. If it fails, the dropdown offers only the values of the
  /// loaded rows.
  final Future<List<String>> Function()? loadChoices;
}

/// A live FPM list in the Booking Service look: a filter card (date range and
/// an optional status), summary cards and a paginated table card.
///
/// The API only filters by date (and status). [searchText] and [option] narrow
/// the rows it returned, right away and without another API call.
class FpmBrowsePage<T> extends StatefulWidget {
  const FpmBrowsePage({
    super.key,
    required this.title,
    required this.columns,
    required this.fetch,
    this.statuses = const [],
    this.summaries = const [],
    this.icon = Icons.list_alt_rounded,
    this.searchText,
    this.searchHint = 'kata kunci',
    this.option,
  });

  final String title;
  final List<BrowseColumn<T>> columns;

  /// Dates are `yyyy-MM-dd`, or '' when not picked. `status` is '' when the
  /// page has no [statuses].
  final Future<List<T>> Function(
      String beginDate, String endDate, String status) fetch;

  /// Choices of the status filter, the first one preselected (also after
  /// RESET). Empty hides it.
  final List<String> statuses;

  /// Cards shown after the always present "Total Data" card.
  final List<BrowseSummary<T>> summaries;

  /// Shown in the app bar's fallback logo and the empty table.
  final IconData icon;

  /// All the text a row is searched by. A row matches when it contains what
  /// was typed, whatever the case. Null hides the search box.
  final String Function(T row)? searchText;

  /// Completes "Masukkan ..." in the search box.
  final String searchHint;

  /// Dropdown filter over the loaded rows. Null hides it.
  final BrowseOption<T>? option;

  @override
  State<FpmBrowsePage<T>> createState() => _FpmBrowsePageState<T>();
}

class _FpmBrowsePageState<T> extends State<FpmBrowsePage<T>> {
  static const int _rowsPerPage = 15;
  static const double _numberColumnWidth = 56;
  static const double _minColumnWidth = 130;

  // Widths of the short filter fields. They stay short on wide cards, and the
  // search box takes the rest of the row.
  static const double _optionFieldWidth = 250;
  static const double _statusFieldWidth = 170;
  static const double _dateRangeWidth = 340;
  static const double _fieldGap = 16;
  static const double _minSearchWidth = 260;

  /// Below this card width every field gets a row of its own.
  static const double _narrowFilterWidth = 560;

  /// Below this width the two dates no longer fit side by side.
  static const double _stackDatesWidth = 320;

  /// First choice of the [FpmBrowsePage.option] dropdown: no narrowing.
  static const String _allOptions = 'SEMUA';

  /// Space above and below the page content.
  static const double _pageVerticalPadding = 18;

  /// What the table card adds around its title row and body: the divider under
  /// the title (1) and the card border (1 + 1).
  static const double _cardChromeHeight = 3;

  String beginDate = '';
  String endDate = '';
  late String status = _defaultStatus;
  int page = 0;
  bool loading = false;

  /// What the last API call returned.
  List<T> loaded = [];

  /// [loaded] narrowed by the search box and the dropdown; what is on screen.
  List<T> rows = [];

  String searchQuery = '';
  String optionValue = _allOptions;

  /// What [BrowseOption.loadChoices] returned.
  List<String> masterChoices = const [];

  /// Choices of the dropdown: [masterChoices] and the values of [loaded].
  List<String> optionChoices = const [_allOptions];

  // The table card is at least as tall as what is left of the screen below
  // the filter and the summary, so there is no empty strip under it. Those two
  // heights are measured after each layout; until then the card is as tall as
  // its content.
  final GlobalKey _aboveKey = GlobalKey();
  final GlobalKey _cardTitleKey = GlobalKey();
  double? _aboveHeight;
  double? _cardTitleHeight;
  bool _measureScheduled = false;

  @override
  void initState() {
    super.initState();
    _loadMasterChoices();
  }

  void _scheduleMeasure() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;

      final above = _aboveKey.currentContext?.size?.height;
      final title = _cardTitleKey.currentContext?.size?.height;
      if (above == null || title == null) return;

      final unchanged = _aboveHeight != null &&
          _cardTitleHeight != null &&
          (above - _aboveHeight!).abs() < 0.5 &&
          (title - _cardTitleHeight!).abs() < 0.5;
      if (unchanged) return;

      setState(() {
        _aboveHeight = above;
        _cardTitleHeight = title;
      });
    });
  }

  /// Height the table card body needs to reach the bottom of a screen
  /// [viewportHeight] tall. Zero until the other parts are measured.
  double _bodyMinHeight(double viewportHeight) {
    final above = _aboveHeight;
    final title = _cardTitleHeight;
    if (above == null || title == null) return 0;

    return math.max(
      0,
      viewportHeight -
          _pageVerticalPadding * 2 -
          above -
          title -
          _cardChromeHeight,
    );
  }

  Future<void> _loadMasterChoices() async {
    final load = widget.option?.loadChoices;
    if (load == null) return;

    try {
      final choices = await load();
      if (!mounted) return;
      setState(() {
        masterChoices = choices;
        optionChoices = _optionChoicesOf(loaded);
      });
    } catch (_) {
      // The dropdown then offers only the values of the loaded rows.
    }
  }

  /// Whether the rows on screen come from a search, as opposed to a fresh or
  /// reset page. An empty result then reads "not found" instead of "search".
  bool searched = false;

  /// The dates of the search on screen, which later edits must not change.
  String searchedBeginDate = '';
  String searchedEndDate = '';

  String get _defaultStatus =>
      widget.statuses.isEmpty ? '' : widget.statuses.first;

  void setBeginDate(String value) => setState(() => beginDate = value);
  void setEndDate(String value) => setState(() => endDate = value);
  void setStatus(String value) => setState(() => status = value);

  void setSearchQuery(String value) {
    setState(() {
      searchQuery = value;
      _refilter();
    });
  }

  void setOptionValue(String value) {
    setState(() {
      optionValue = value;
      _refilter();
    });
  }

  /// Narrows [loaded] to [rows] and goes back to the first page. Call it
  /// inside `setState`.
  void _refilter() {
    final query = searchQuery.trim().toUpperCase();
    final searchText = widget.searchText;
    final option = widget.option;

    final wanted = _optionKey(optionValue);

    rows = [
      for (final row in loaded)
        if ((query.isEmpty ||
                searchText == null ||
                searchText(row).toUpperCase().contains(query)) &&
            (option == null ||
                optionValue == _allOptions ||
                _optionKey(option.value(row)) == wanted))
          row,
    ];
    page = 0;
  }

  /// Dropdown values are the same when they differ only by case or spacing.
  static String _optionKey(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ').toUpperCase();

  /// The dropdown choices: [masterChoices], then the values only [data] has,
  /// sorted. The first spelling of a value wins, so the master list's does.
  List<String> _optionChoicesOf(List<T> data) {
    final option = widget.option;
    if (option == null) return const [_allOptions];

    final byKey = <String, String>{};
    for (final value in [...masterChoices, ...data.map(option.value)]) {
      final key = _optionKey(value);
      if (key.isNotEmpty) {
        byKey.putIfAbsent(
            key, () => value.trim().replaceAll(RegExp(r'\s+'), ' '));
      }
    }

    final keys = byKey.keys.toList()..sort();
    return [_allOptions, for (final key in keys) byKey[key]!];
  }

  void reset() {
    if (loading) return;

    setState(() {
      beginDate = '';
      endDate = '';
      status = _defaultStatus;
      searchQuery = '';
      optionValue = _allOptions;
      loaded = [];
      optionChoices = _optionChoicesOf(loaded);
      rows = [];
      page = 0;
      searched = false;
    });
  }

  Future<void> find() async {
    if (loading) return;
    setState(() => loading = true);

    var result = <T>[];
    String? failure;
    try {
      result = await widget.fetch(beginDate, endDate, status);
    } catch (e) {
      failure = e.toString();
    }
    if (!mounted) return;

    setState(() {
      loaded = result;
      optionChoices = _optionChoicesOf(result);
      // The workshop picked before may not be in the new result.
      if (!optionChoices.contains(optionValue)) optionValue = _allOptions;
      _refilter();
      loading = false;
      searched = failure == null;
      searchedBeginDate = beginDate;
      searchedEndDate = endDate;
    });

    if (failure != null) {
      GlobalFunction.tampilkanDialog(context, KotakPesan('WARNING', failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: CustomAppBar(
          goBack: RoutesConstant.menu,
          title: FixUpAppBarTitle(title: widget.title, icon: widget.icon),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _scheduleMeasure();

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 14 : 24,
              vertical: _pageVerticalPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Opening or closing the filter card changes the room left
                // for the table, so its size is watched.
                NotificationListener<SizeChangedLayoutNotification>(
                  onNotification: (_) {
                    _scheduleMeasure();
                    return true;
                  },
                  child: SizeChangedLayoutNotifier(
                    child: Column(
                      key: _aboveKey,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildFilterCard(isCompact),
                        const SizedBox(height: 16),
                        _buildSummary(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                _buildTableCard(
                    isCompact, _bodyMinHeight(constraints.maxHeight)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Filter card ────────────────────────────────────────────────────────────

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: AppColors.mutedSurface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );

  Widget _buildFieldLabel(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryRed),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The two dates with 's/d' between them, one above the other when [stack].
  Widget _buildDateRange({required bool stack}) {
    final begin = FpmDateField(
      value: beginDate,
      onChanged: setBeginDate,
      hint: 'Tanggal awal',
      enabled: !loading,
    );
    final end = FpmDateField(
      value: endDate,
      onChanged: setEndDate,
      hint: 'Tanggal akhir',
      enabled: !loading,
    );

    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          begin,
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text(
              's/d',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          end,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: begin),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            's/d',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(child: end),
      ],
    );
  }

  Widget _buildActionButtons({
    required double height,
    required double resetWidth,
    required double findWidth,
    bool tiny = false,
    bool fill = false,
  }) {
    final resetButton = Tombol(
      'RESET',
      reset,
      isTiny: tiny,
      isOutlined: true,
      disable: loading,
      tinggi: height,
      lebar: resetWidth,
    );
    final findButton = Tombol(
      'CARI DATA',
      find,
      isTiny: tiny,
      disable: loading,
      tinggi: height,
      lebar: findWidth,
    );

    return Row(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (fill) Expanded(child: resetButton) else resetButton,
        SizedBox(width: fill ? 12 : 10),
        if (fill) Expanded(child: findButton) else findButton,
      ],
    );
  }

  /// A filter input under its label, [width] wide, or as wide as the space it
  /// is given.
  Widget _buildLabeledField(
    String label,
    IconData icon,
    Widget input, {
    double? width,
  }) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_buildFieldLabel(label, icon), input],
      ),
    );
  }

  /// The filter fields for a card [width] wide.
  ///
  /// Wide: one row, where the search box takes what the short fixed-width
  /// fields leave. Medium: the search box on its own row, the short fields in
  /// a row below. Narrow: one field per row, as wide as the card.
  Widget _buildFilterFields(double width) {
    final option = widget.option;
    final hasStatus = widget.statuses.isNotEmpty;
    final hasSearch = widget.searchText != null;

    Widget search() => _buildLabeledField(
          'PENCARIAN',
          Icons.search_rounded,
          CustomTextField(
            setSearchQuery,
            searchQuery,
            double.infinity,
            hint: widget.searchHint,
          ),
        );
    Widget workshop(double? width) => _buildLabeledField(
          option!.label,
          Icons.storefront_outlined,
          FpmSelectField(
            options: optionChoices,
            value: optionValue,
            onChanged: setOptionValue,
            enabled: !loading,
          ),
          width: width,
        );
    Widget statusField(double? width) => _buildLabeledField(
          'STATUS',
          Icons.flag_outlined,
          FpmSelectField(
            options: widget.statuses,
            value: status,
            onChanged: setStatus,
            enabled: !loading,
          ),
          width: width,
        );
    Widget dates(double? width, {required bool stack}) => _buildLabeledField(
          'RENTANG TANGGAL',
          Icons.date_range_rounded,
          _buildDateRange(stack: stack),
          width: width,
        );

    if (width < _narrowFilterWidth) {
      final fields = [
        if (hasSearch) search(),
        if (option != null) workshop(null),
        if (hasStatus) statusField(null),
        dates(null, stack: width < _stackDatesWidth),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            fields[i],
          ],
        ],
      );
    }

    final compactFields = [
      if (option != null) workshop(_optionFieldWidth),
      if (hasStatus) statusField(_statusFieldWidth),
      dates(_dateRangeWidth, stack: false),
    ];
    if (!hasSearch) {
      return Wrap(
        spacing: _fieldGap,
        runSpacing: 14,
        children: compactFields,
      );
    }

    final compactWidth = (option != null ? _optionFieldWidth : 0.0) +
        (hasStatus ? _statusFieldWidth : 0.0) +
        _dateRangeWidth +
        _fieldGap * (compactFields.length - 1);

    if (width >= _minSearchWidth + _fieldGap + compactWidth) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: search()),
          for (final field in compactFields) ...[
            const SizedBox(width: _fieldGap),
            field,
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        search(),
        const SizedBox(height: 14),
        Wrap(spacing: _fieldGap, runSpacing: 14, children: compactFields),
      ],
    );
  }

  Widget _buildFilterCard(bool isCompact) {
    return Container(
      decoration: _cardDecoration,
      clipBehavior: Clip.antiAlias,
      // The tile paints its splash on the nearest Material, which would
      // otherwise sit under the card's background color.
      child: Material(
        type: MaterialType.transparency,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            tilePadding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 20,
              vertical: 4,
            ),
            childrenPadding: EdgeInsets.fromLTRB(
              isCompact ? 16 : 20,
              4,
              isCompact ? 16 : 20,
              20,
            ),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.secondaryMaroon,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 18,
                color: AppColors.primaryRed,
              ),
            ),
            title: const Text(
              'Filter Pencarian',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            trailing: isCompact
                ? null
                : _buildActionButtons(
                    height: 38,
                    resetWidth: 90,
                    findWidth: 110,
                    tiny: true,
                  ),
            children: [
              const Divider(color: AppColors.border, height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked = constraints.maxWidth < 760;
                  final option = widget.option;
                  final hasLocalFilter =
                      widget.searchText != null || option != null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFilterFields(constraints.maxWidth),
                      // The search box and dropdown narrow the loaded rows, so
                      // they apply at once; the dates need CARI DATA.
                      if (hasLocalFilter) ...[
                        const SizedBox(height: 10),
                        Text(
                          option == null
                              ? '*Pencarian langsung menyaring data yang '
                                  'sudah dimuat, tanpa menekan CARI DATA.'
                              : '*Pencarian dan filter '
                                  '${option.label.toLowerCase()} langsung '
                                  'menyaring data yang sudah dimuat, tanpa '
                                  'menekan CARI DATA.',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                      if (isCompact) ...[
                        const SizedBox(height: 16),
                        stacked
                            ? _buildActionButtons(
                                height: 42,
                                resetWidth: 0,
                                findWidth: 0,
                                fill: true,
                              )
                            : _buildActionButtons(
                                height: 40,
                                resetWidth: 100,
                                findWidth: 120,
                              ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Summary cards ──────────────────────────────────────────────────────────

  Widget _buildSummaryItem(String title, int count, BrowseSummary<T> style) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.mutedSurface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Icon(style.icon, color: style.color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: style.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final cards = <Widget>[
      _buildSummaryItem(
        'Total Data',
        rows.length,
        BrowseSummary<T>(
          'Total Data',
          Icons.list_alt_rounded,
          (rows) => rows.length,
        ),
      ),
      for (final summary in widget.summaries)
        _buildSummaryItem(summary.title, summary.count(rows), summary),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // One row on wide screens, two cards per row otherwise.
        final perRow =
            constraints.maxWidth >= 820 ? math.min(cards.length, 4) : 2;
        final gap = constraints.maxWidth >= 820 ? 12.0 : 10.0;

        return Column(
          children: [
            for (var start = 0; start < cards.length; start += perRow)
              Padding(
                padding: EdgeInsets.only(top: start == 0 ? 0 : gap),
                child: Row(
                  children: [
                    for (var i = start; i < start + perRow; i++) ...[
                      if (i > start) SizedBox(width: gap),
                      Expanded(
                        child: i < cards.length ? cards[i] : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  // ── Table card ─────────────────────────────────────────────────────────────

  String _formatSearchedPeriod() {
    if (searchedBeginDate.isEmpty && searchedEndDate.isEmpty) {
      return 'Semua Tanggal';
    }
    if (searchedEndDate.isEmpty) {
      return 'Mulai ${Format.tanggalFormat(searchedBeginDate)}';
    }
    if (searchedBeginDate.isEmpty) {
      return 'Sampai ${Format.tanggalFormat(searchedEndDate)}';
    }
    return '${Format.tanggalFormat(searchedBeginDate)} s/d '
        '${Format.tanggalFormat(searchedEndDate)}';
  }

  Widget _buildPager() {
    final first = rows.isEmpty ? 0 : page * _rowsPerPage + 1;
    final last = math.min((page + 1) * _rowsPerPage, rows.length);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: page > 0 ? () => setState(() => page -= 1) : null,
          color: AppColors.primaryRed,
          disabledColor: AppColors.textDisabled,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text(
          '$first - $last dari ${rows.length}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        IconButton(
          onPressed:
              last < rows.length ? () => setState(() => page += 1) : null,
          color: AppColors.primaryRed,
          disabledColor: AppColors.textDisabled,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  /// [bodyMinHeight] keeps the card down to the bottom of the screen when it has
  /// few or no rows.
  Widget _buildTableCard(bool isCompact, double bodyMinHeight) {
    return Container(
      key: const ValueKey('fpm-table-card'),
      decoration: _cardDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            key: _cardTitleKey,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 20,
              vertical: 14,
            ),
            child: Column(
              // Stretched, so the Wrap has the full width to space out in.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 4,
                          height: 18,
                          decoration: BoxDecoration(
                            color: AppColors.primaryRed,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Daftar ${widget.title}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryMaroon,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            rows.length == loaded.length
                                ? '${rows.length} Data'
                                : '${rows.length} dari ${loaded.length} Data',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (rows.isNotEmpty) _buildPager(),
                  ],
                ),
                if (rows.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Periode: ${_formatSearchedPeriod()}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: bodyMinHeight),
            child: loading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 56),
                      child: CircleLoading(),
                    ),
                  )
                : rows.isEmpty
                    ? Center(child: _buildEmptyState())
                    : Align(
                        alignment: Alignment.topCenter,
                        child: _buildTable(),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    // The API returned rows, but the search box or dropdown hides all of them.
    final filteredOut = loaded.isNotEmpty;

    final title = filteredOut
        ? 'Tidak Ada Data yang Cocok'
        : searched
            ? 'Data Tidak Ditemukan'
            : 'Belum Ada Data yang Ditampilkan';
    final detail = filteredOut
        ? 'Tidak ada dari ${loaded.length} data yang cocok dengan pencarian '
            'atau filter. Ubah atau kosongkan pencarian di atas.'
        : searched
            ? 'Tidak ada data pada filter yang dipilih. Ubah filter di atas, '
                'lalu klik tombol "CARI DATA".'
            : 'Silakan pilih filter di atas, lalu klik tombol "CARI DATA".';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.secondaryMaroon,
              shape: BoxShape.circle,
            ),
            child: Icon(widget.icon, size: 30, color: AppColors.primaryRed),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    final firstNumber = page * _rowsPerPage + 1;
    final visibleRows =
        rows.skip(page * _rowsPerPage).take(_rowsPerPage).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = math.max(
          constraints.maxWidth,
          _numberColumnWidth + widget.columns.length * _minColumnWidth,
        );

        return SingleChildScrollView(
          // A new key per page starts each page at the left edge.
          key: ValueKey(page),
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: SelectionArea(
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                columnWidths: {
                  0: const FixedColumnWidth(_numberColumnWidth),
                  for (var i = 0; i < widget.columns.length; i++)
                    i + 1: FlexColumnWidth(widget.columns[i].flex),
                },
                border: const TableBorder(
                  horizontalInside:
                      BorderSide(color: AppColors.border, width: 1.0),
                ),
                children: [
                  TableRow(
                    decoration:
                        const BoxDecoration(color: AppColors.primaryRed),
                    children: [
                      const LabelTable('NO', Alignment.center, 0,
                          isAlign: true),
                      for (final column in widget.columns)
                        LabelTable(column.header, Alignment.centerLeft, 0),
                    ],
                  ),
                  for (var i = 0; i < visibleRows.length; i++)
                    TableRow(
                      decoration: BoxDecoration(
                        color: i.isEven
                            ? AppColors.mutedSurface
                            : AppColors.primaryBackground,
                      ),
                      children: [
                        LabelTable('${firstNumber + i}', Alignment.center, 1,
                            isAlign: true),
                        for (final column in widget.columns)
                          _buildCell(column, visibleRows[i]),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCell(BrowseColumn<T> column, T row) {
    if (column.cell != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: column.cell!(row),
        ),
      );
    }

    final text = column.value(row);
    return LabelTable(text.isEmpty ? '-' : text, Alignment.centerLeft, 1);
  }
}
