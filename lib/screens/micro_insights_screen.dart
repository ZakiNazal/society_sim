import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';
import '../models/sim_models.dart';

class MicroInsightsScreen extends StatefulWidget {
  const MicroInsightsScreen({super.key});

  @override
  State<MicroInsightsScreen> createState() => _MicroInsightsScreenState();
}

class _MicroInsightsScreenState extends State<MicroInsightsScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _showMonologue = true;
  late AnimationController _glitchCtrl;
  late Animation<double> _glitchAnim;
  bool _jsonPanelCollapsed = false;
  final TextEditingController _searchController = TextEditingController();
  List<Citizen> _filteredCitizens = [];
  String _activeFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    _filteredCitizens = List.from(mockCitizens);
    _searchController.addListener(_onSearchChanged);
    _glitchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _glitchAnim = Tween<double>(begin: 0, end: 1).animate(_glitchCtrl);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _glitchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _applyFilter();
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase();
    List<Citizen> baseList = mockCitizens;

    // Apply anomaly flag filter
    if (_activeFilter != 'ALL') {
      baseList = baseList.where((c) => c.anomalyFlag == _activeFilter).toList();
    }

    // Apply search filter
    if (query.isNotEmpty) {
      baseList = baseList.where((c) =>
          c.name.toLowerCase().contains(query) ||
          c.id.toLowerCase().contains(query) ||
          c.archetype.toLowerCase().contains(query) ||
          c.district.toLowerCase().contains(query)).toList();
    }

    setState(() {
      _filteredCitizens = baseList;
      _selectedIndex = 0;
    });
  }

  Citizen get _selected {
    if (_filteredCitizens.isEmpty) {
      return mockCitizens.first;
    }
    final safeIndex = _selectedIndex.clamp(0, _filteredCitizens.length - 1);
    return _filteredCitizens[safeIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: Row(
              children: [
                // Citizens list
                SizedBox(
                  width: 260,
                  child: _buildCitizenList(),
                ),
                Container(width: 1, color: AppTheme.border),
                // Main detail
                Expanded(
                  child: _buildDetailPanel(),
                ),
                Container(width: 1, color: AppTheme.border),
                // JSON output
                SizedBox(
                  width: 300,
                  child: _buildJsonPanel(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.accentRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.radar, size: 10, color: AppTheme.accentRed),
                SizedBox(width: 5),
                Text(
                  'ANOMALY HUNTER',
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 8,
                    letterSpacing: 2,
                    color: AppTheme.accentRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Micro Citizen Insights',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const Spacer(),
          _buildFilterChip('ALL', _activeFilter == 'ALL'),
          _buildFilterChip('CRITICAL', _activeFilter == 'CRITICAL'),
          _buildFilterChip('WATCH', _activeFilter == 'WATCH'),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentCyan.withOpacity(0.08),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.accentCyan.withOpacity(0.3)),
            ),
            child: const Text(
              '3 FLAGGED',
              style: TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 9,
                color: AppTheme.accentCyan,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool active) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
          _applyFilter();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppTheme.accentCyan.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: active ? AppTheme.accentCyan.withOpacity(0.4) : AppTheme.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 8,
            color: active ? AppTheme.accentCyan : AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildCitizenList() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Citizens'),
              const SizedBox(height: 10),
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppTheme.border),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 11,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Search citizens...',
                    hintStyle: TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                    prefixIcon: Icon(Icons.search, size: 14, color: AppTheme.textMuted),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _filteredCitizens.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'No citizens match your search.',
                      style: TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 11,
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _filteredCitizens.length,
                  itemBuilder: (context, i) => _buildCitizenListItem(i),
                ),
        ),
      ],
    );
  }

  Widget _buildCitizenListItem(int index) {
    final c = _filteredCitizens[index];
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        _glitchCtrl.forward(from: 0);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? c.flagColor.withOpacity(0.08)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected
                ? c.flagColor.withOpacity(0.4)
                : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  c.id,
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: c.flagColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    c.anomalyFlag,
                    style: TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 7,
                      color: c.flagColor,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              c.name,
              style: const TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${c.archetype} · ${c.district}',
              style: const TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 10,
                color: AppTheme.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            // Mini metrics row
            Row(
              children: [
                _buildMiniMetric('STR', c.stressLevel, AppTheme.accentRed),
                const SizedBox(width: 8),
                _buildMiniMetric('LOY', c.loyaltyScore, AppTheme.accentGreen),
                const SizedBox(width: 8),
                _buildMiniMetric('WLT', c.wealthScore, AppTheme.accentBlue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniMetric(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 8,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          width: 40,
          height: 3,
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(1.5),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailPanel() {
    final c = _selected;
    return AnimatedBuilder(
      animation: _glitchAnim,
      builder: (context, child) {
        return Opacity(
          opacity: 0.7 + 0.3 * (1 - _glitchAnim.value),
          child: child,
        );
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCitizenHeader(c),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildMetricGrid(c)),
                const SizedBox(width: 16),
                SizedBox(width: 160, child: _buildThreatGauge(c)),
              ],
            ),
            const SizedBox(height: 20),
            _buildMonologuePanel(c),
            const SizedBox(height: 16),
            _buildBehaviorVector(c),
          ],
        ),
      ),
    );
  }

  Widget _buildCitizenHeader(Citizen c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.flagColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.flagColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: c.flagColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: c.flagColor.withOpacity(0.4)),
            ),
            child: Center(
              child: Text(
                c.name.substring(0, 2).toUpperCase(),
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: c.flagColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      c.name,
                      style: const TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.flagColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: c.flagColor.withOpacity(0.4)),
                      ),
                      child: Text(
                        c.archetype,
                        style: TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 8,
                          color: c.flagColor,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${c.id} · Age ${c.age} · ${c.district}',
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              DotBadge(color: c.flagColor),
              const SizedBox(height: 4),
              Text(
                c.anomalyFlag,
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 10,
                  color: c.flagColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricGrid(Citizen c) {
    final metrics = [
      {'label': 'Stress Level', 'value': c.stressLevel, 'color': AppTheme.accentRed},
      {'label': 'Loyalty Score', 'value': c.loyaltyScore, 'color': AppTheme.accentGreen},
      {'label': 'Wealth Index', 'value': c.wealthScore, 'color': AppTheme.accentBlue},
    ];
    return Column(
      children: metrics.map((m) {
        final val = m['value'] as double;
        final color = m['color'] as Color;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    m['label'] as String,
                    style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${(val * 100).toInt()}',
                    style: TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 4,
                  backgroundColor: AppTheme.border,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildThreatGauge(Citizen c) {
    final threatScore = c.jsonOutput['threat_score'] as double;
    return GlassPanel(
      padding: const EdgeInsets.all(12),
      glowColor: c.flagColor,
      child: Column(
        children: [
          const SectionLabel('Threat Score'),
          const SizedBox(height: 12),
          SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: _ThreatGaugePainter(threatScore, c.flagColor),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(threatScore * 100).toInt()}',
                      style: TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: c.flagColor,
                      ),
                    ),
                    const Text(
                      'of 100',
                      style: TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 7,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Predicted: ${c.jsonOutput['predicted_action']}',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 9,
              color: c.flagColor,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            '${c.jsonOutput['network_connections']} connections',
            style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 8,
              color: AppTheme.textMuted,
            ),
          ),
          if (c.jsonOutput['intervention_recommended'] == true) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.accentRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
              ),
              child: const Text(
                'INTERVENTION\nRECOMMENDED',
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 7,
                  color: AppTheme.accentRed,
                  letterSpacing: 0.5,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMonologuePanel(Citizen c) {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      glowColor: AppTheme.accentPurple,
      borderColor: AppTheme.accentPurple.withOpacity(0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology, size: 12, color: AppTheme.accentPurple),
              const SizedBox(width: 8),
              const SectionLabel('Internal Monologue', color: AppTheme.accentPurple),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showMonologue = !_showMonologue),
                child: Text(
                  _showMonologue ? '▲ COLLAPSE' : '▼ EXPAND',
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 8,
                    color: AppTheme.textMuted,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          if (_showMonologue) ...[
            const SizedBox(height: 14),
            ...List.generate(c.internalMonologue.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${i + 1}.',
                      style: const TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 2,
                      height: 40,
                      color: AppTheme.accentPurple.withOpacity(0.3),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '"${c.internalMonologue[i]}"',
                        style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 11,
                          color: AppTheme.textPrimary,
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildBehaviorVector(Citizen c) {
    final vec = c.jsonOutput['behavior_vector'] as List;
    final labels = ['Stress', 'Loyalty', 'Risk', 'Comply'];
    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Behavior Vector'),
          const SizedBox(height: 12),
          Row(
            children: List.generate(4, (i) {
              final val = vec[i] as double;
              final colors = [
                AppTheme.accentRed,
                AppTheme.accentGreen,
                AppTheme.accentAmber,
                AppTheme.accentBlue,
              ];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Text(
                        val.toStringAsFixed(2),
                        style: TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors[i],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: val,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors[i].withOpacity(0.6),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        labels[i],
                        style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 7,
                          color: AppTheme.textMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildJsonPanel() {
    final c = _selected;
    return Container(
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              children: [
                const Icon(Icons.data_object, size: 12, color: AppTheme.accentCyan),
                const SizedBox(width: 8),
                const SectionLabel('JSON Output'),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() {
                    _jsonPanelCollapsed = !_jsonPanelCollapsed;
                  }),
                  child: Text(
                    _jsonPanelCollapsed ? '▼ EXPAND' : '▲ COLLAPSE',
                    style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 10,
                      color: AppTheme.textMuted,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!_jsonPanelCollapsed)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: _buildJsonTree(c.jsonOutput, 0),
              ),
            )
          else
            const SizedBox(height: 100),
          // Bottom: flagged keywords
          if (!_jsonPanelCollapsed && (c.jsonOutput['flagged_keywords'] as List).isNotEmpty)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppTheme.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SectionLabel('Flagged Keywords', color: AppTheme.accentRed),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: (c.jsonOutput['flagged_keywords'] as List)
                        .map((kw) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.accentRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: AppTheme.accentRed.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                kw.toString(),
                                style: const TextStyle(
                                  fontFamily: 'SpaceMono',
                                  fontSize: 10,
                                  color: AppTheme.accentRed,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildJsonTree(dynamic value, int depth) {
    if (value is Map) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('{',
              style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 10,
                  color: AppTheme.textMuted)),
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: value.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '"${e.key}": ',
                        style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 10,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                      Expanded(child: _buildJsonValue(e.value, depth + 1)),
                      const Text(
                        ',',
                        style: TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 10,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const Text('}',
              style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 10,
                  color: AppTheme.textMuted)),
        ],
      );
    }
    return _buildJsonValue(value, depth);
  }

  Widget _buildJsonValue(dynamic value, int depth) {
    if (value is String) {
      return Text(
        '"$value"',
        style: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 10,
          color: AppTheme.accentGreen,
        ),
        softWrap: true,
      );
    } else if (value is bool) {
      return Text(
        value.toString(),
        style: TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 10,
          color: value ? AppTheme.accentGreen : AppTheme.accentRed,
          fontWeight: FontWeight.w700,
        ),
        softWrap: true,
      );
    } else if (value is num) {
      return Text(
        value.toString(),
        style: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 10,
          color: AppTheme.accentAmber,
        ),
        softWrap: true,
      );
    } else if (value is List) {
      return Text(
        '[${value.map((v) => v is String ? '"$v"' : v.toString()).join(', ')}]',
        style: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 10,
          color: AppTheme.accentPurple,
        ),
        softWrap: true,
      );
    }
    return Text(
      value.toString(),
      style: const TextStyle(
        fontFamily: 'SpaceMono',
        fontSize: 10,
        color: AppTheme.textPrimary,
      ),
      softWrap: true,
    );
  }
}

class _ThreatGaugePainter extends CustomPainter {
  final double value;
  final Color color;
  _ThreatGaugePainter(this.value, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    // Background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = AppTheme.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    // Value arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * value,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ThreatGaugePainter old) => old.value != value;
}
