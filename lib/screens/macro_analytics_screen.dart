import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/sim_models.dart';

class MacroAnalyticsScreen extends StatefulWidget {
  const MacroAnalyticsScreen({super.key});

  @override
  State<MacroAnalyticsScreen> createState() => _MacroAnalyticsScreenState();
}

class _MacroAnalyticsScreenState extends State<MacroAnalyticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  final List<Map<String, dynamic>> _inequalityDeltas = [
    {
      'label': 'Wealth Gini',
      'before': 0.38,
      'after': 0.61,
      'unit': 'coefficient',
    },
    {'label': 'Health Access', 'before': 0.72, 'after': 0.44, 'unit': 'index'},
    {
      'label': 'Education Gap',
      'before': 0.15,
      'after': 0.34,
      'unit': 'std dev',
    },
    {
      'label': 'Mobility Score',
      'before': 0.55,
      'after': 0.29,
      'unit': 'percentile',
    },
    {'label': 'Food Security', 'before': 0.81, 'after': 0.53, 'unit': 'score'},
    {'label': 'Housing Stress', 'before': 0.22, 'after': 0.67, 'unit': 'rate'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildHeatmapTab(),
                  _buildInequalityTab(),
                  _buildSankeyTab(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel('Macro Analytics'),
              SizedBox(height: 4),
              Text(
                'Societal Metrics Dashboard',
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Post-simulation aggregate analysis — Cycle 47',
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildStatBubble('7 Sectors', AppTheme.accentCyan),
          const SizedBox(width: 10),
          _buildStatBubble('1,247 Citizens', AppTheme.accentGreen),
          const SizedBox(width: 10),
          _buildStatBubble('Δ+12mo', AppTheme.accentAmber),
        ],
      ),
    );
  }

  Widget _buildStatBubble(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 9,
          color: color,
          letterSpacing: 0.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        indicatorColor: AppTheme.accentCyan,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: AppTheme.accentCyan,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 10,
          letterSpacing: 1.5,
          color: AppTheme.textMuted,
        ),
        tabs: const [
          Tab(text: 'SENTIMENT HEATMAP'),
          Tab(text: 'INEQUALITY DELTAS'),
          Tab(text: 'BEHAVIOR FLOWS'),
        ],
      ),
    );
  }

  // ── TAB 1: Heatmap ────────────────────────────────────────────────────
  Widget _buildHeatmapTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildHeatmap()),
              const SizedBox(width: 20),
              SizedBox(width: 180, child: _buildHeatmapLegend()),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectorRiskRow(),
        ],
      ),
    );
  }

  Widget _buildHeatmap() {
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SectionLabel('Sector × Metric Matrix'),
              Spacer(),
              SectionLabel('7 × 5 grid', color: AppTheme.textSecondary),
            ],
          ),
          const SizedBox(height: 20),
          // Column headers (metrics)
          Row(
            children: [
              const SizedBox(width: 60),
              ...sentimentMetrics.map((m) => Expanded(
                    child: Text(
                      m.substring(0, 4).toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          // Rows
          ...districts.map((d) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: Text(
                      d,
                      style: const TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 9,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ...sentimentMetrics.map((m) {
                    final val = heatmapData[d]?[m] ?? 0.5;
                    return Expanded(child: _buildHeatCell(d, m, val));
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHeatCell(String district, String metric, double value) {
    Color cellColor;
    if (metric == 'Unrest') {
      // High unrest = red
      cellColor = Color.lerp(
        AppTheme.accentGreen,
        AppTheme.accentRed,
        value,
      )!;
    } else {
      // High loyalty/productivity = green
      cellColor = Color.lerp(
        AppTheme.accentRed,
        AppTheme.accentGreen,
        value,
      )!;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      height: 36,
      decoration: BoxDecoration(
        color: cellColor.withOpacity(0.15 + value * 0.25),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: cellColor.withOpacity(0.3)),
      ),
      child: Center(
        child: Text(
          (value * 100).toInt().toString(),
          style: TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 10,
            color: cellColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildHeatmapLegend() {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Scale'),
          const SizedBox(height: 12),
          Container(
            height: 120,
            width: 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.accentGreen, AppTheme.accentAmber, AppTheme.accentRed],
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Text('100 — Optimal',
              style: TextStyle(fontFamily: 'SpaceMono', fontSize: 10, color: AppTheme.accentGreen)),
          const SizedBox(height: 30),
          const Text('50 — Neutral',
              style: TextStyle(fontFamily: 'SpaceMono', fontSize: 10, color: AppTheme.accentAmber)),
          const SizedBox(height: 24),
          const Text('0 — Critical',
              style: TextStyle(fontFamily: 'SpaceMono', fontSize: 10, color: AppTheme.accentRed)),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border),
          const SizedBox(height: 8),
          const Text(
            'Hover cells to drill into sector-level data',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 8,
              color: AppTheme.textMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectorRiskRow() {
    return Row(
      children: districts.map((d) {
        final data = heatmapData[d]!;
        final unrest = data['Unrest']!;
        final loyalty = data['Loyalty']!;
        final risk = (unrest * 0.6 + (1 - loyalty) * 0.4);
        Color riskColor;
        String riskLabel;
        if (risk > 0.65) {
          riskColor = AppTheme.accentRed;
          riskLabel = 'CRITICAL';
        } else if (risk > 0.35) {
          riskColor = AppTheme.accentAmber;
          riskLabel = 'WATCH';
        } else {
          riskColor = AppTheme.accentGreen;
          riskLabel = 'STABLE';
        }

        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: riskColor.withOpacity(0.06),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: riskColor.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Text(d,
                    style: const TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  riskLabel,
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 8,
                    color: riskColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── TAB 2: Inequality Deltas ──────────────────────────────────────────
  Widget _buildInequalityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: _buildDeltaChart(),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInequalitySummary(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeltaChart() {
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Before → After Simulation'),
          const SizedBox(height: 4),
          const Text(
            'Inequality Delta Metrics',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          ..._inequalityDeltas.map((delta) => _buildDeltaRow(delta)),
        ],
      ),
    );
  }

  Widget _buildDeltaRow(Map<String, dynamic> delta) {
    final before = delta['before'] as double;
    final after = delta['after'] as double;
    final isDegradation = after > before && delta['label'] != 'Wealth Gini'
        ? false
        : after > before;
    final changeAmt = (after - before).abs();
    final changeColor = isDegradation ? AppTheme.accentRed : AppTheme.accentGreen;
    final changeSign = isDegradation ? '+' : '-';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  delta['label']!,
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$changeSign${(changeAmt * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 11,
                  color: changeColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: changeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  isDegradation ? '↑ WORSE' : '↓ BETTER',
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 7,
                    color: changeColor,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Dual bar
          LayoutBuilder(builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Stack(
              children: [
                Container(
                  height: 8,
                  width: w,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // Before bar
                Container(
                  height: 8,
                  width: w * before,
                  decoration: BoxDecoration(
                    color: AppTheme.accentBlue.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // After bar overlay
                Container(
                  height: 8,
                  width: w * after,
                  decoration: BoxDecoration(
                    color: changeColor.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 4),
          Row(
            children: [
              Row(children: [
                Container(
                  width: 8,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppTheme.accentBlue.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Before: ${(before * 100).toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 8,
                    color: AppTheme.textMuted,
                  ),
                ),
              ]),
              const SizedBox(width: 16),
              Row(children: [
                Container(
                  width: 8,
                  height: 3,
                  decoration: BoxDecoration(
                    color: changeColor.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'After: ${(after * 100).toStringAsFixed(0)}',
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 8,
                    color: changeColor,
                  ),
                ),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInequalitySummary() {
    final degradedCount = _inequalityDeltas
        .where((d) => (d['after'] as double) > (d['before'] as double))
        .length;
    return GlassPanel(
      glowColor: AppTheme.accentRed,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Summary'),
          const SizedBox(height: 16),
          _buildSummaryMetric(
              '$degradedCount/${_inequalityDeltas.length}', 'metrics degraded',
              AppTheme.accentRed),
          const SizedBox(height: 12),
          _buildSummaryMetric('HIGH', 'overall inequality pressure',
              AppTheme.accentAmber),
          const SizedBox(height: 12),
          _buildSummaryMetric('SECTOR-7', 'worst affected zone',
              AppTheme.accentRed),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accentRed.withOpacity(0.06),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: AppTheme.accentRed.withOpacity(0.2)),
            ),
            child: const Text(
              'Simulation indicates severe inequality escalation. Policy reversal or intervention recommended within 3 cycles.',
              style: TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 9,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric(String value, String label, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 9,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  // ── TAB 3: Sankey / Behavior Flows ────────────────────────────────────
  Widget _buildSankeyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('Behavioral Shift Flows'),
                const SizedBox(height: 4),
                const Text(
                  'Population Behavior Transitions',
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sankey diagram — 12-month simulation period',
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: SizedBox(
                    height: 320,
                    width: 600,
                    child: CustomPaint(
                      size: const Size(600, 320),
                      painter: _SankeyPainter(behaviorFlows),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildFlowLegend()),
              const SizedBox(width: 16),
              Expanded(child: _buildFlowStats()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlowLegend() {
    final nodes = {
      'Compliant': AppTheme.accentGreen,
      'Stressed': AppTheme.accentAmber,
      'Resistant': AppTheme.accentRed,
      'Productive': AppTheme.accentBlue,
      'Apathetic': AppTheme.textMuted,
      'Organized': AppTheme.accentPurple,
      'Withdrawn': AppTheme.textMuted,
    };
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Node Legend'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.start,
            children: nodes.entries.map((e) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: e.value,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    e.key,
                    style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 8,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowStats() {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Flow Summary'),
          const SizedBox(height: 12),
          ...behaviorFlows.map((f) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 3,
                    height: 20,
                    color: f.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${f.from} → ${f.to}',
                      style: const TextStyle(
                        fontFamily: 'SpaceMono',
                        fontSize: 9,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(f.value * 100).toInt()}%',
                    style: TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 10,
                      color: f.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// Sankey painter
class _SankeyPainter extends CustomPainter {
  final List<SankeyFlow> flows;
  _SankeyPainter(this.flows);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final leftNodes = ['Compliant', 'Stressed'];
    final midNodes = ['Resistant', 'Apathetic'];
    final rightNodes = ['Productive', 'Organized', 'Withdrawn'];
    const nodeH = 40.0;
    final colW = w / 3;

    // Place nodes
    Map<String, Rect> nodeRects = {};
    void placeNodes(List<String> names, double cx) {
      final totalH = names.length * nodeH + (names.length - 1) * 20.0;
      double y = (h - totalH) / 2;
      for (final n in names) {
        nodeRects[n] = Rect.fromLTWH(cx - 40, y, 80, nodeH);
        y += nodeH + 20;
      }
    }

    placeNodes(leftNodes, colW * 0.3);
    placeNodes(midNodes, colW * 1.0);
    placeNodes(rightNodes, colW * 1.7);

    // Draw flows as bezier paths
    for (final flow in flows) {
      final srcRect = nodeRects[flow.from];
      final dstRect = nodeRects[flow.to];
      if (srcRect == null || dstRect == null) continue;

      final thickness = (flow.value * 30).clamp(2.0, 30.0);
      final srcY = srcRect.center.dy;
      final dstY = dstRect.center.dy;
      final srcX = srcRect.right;
      final dstX = dstRect.left;
      final midX = (srcX + dstX) / 2;

      final path = Path()
        ..moveTo(srcX, srcY - thickness / 2)
        ..cubicTo(midX, srcY - thickness / 2, midX, dstY - thickness / 2, dstX, dstY - thickness / 2)
        ..lineTo(dstX, dstY + thickness / 2)
        ..cubicTo(midX, dstY + thickness / 2, midX, srcY + thickness / 2, srcX, srcY + thickness / 2)
        ..close();

      canvas.drawPath(
        path,
        Paint()..color = flow.color.withOpacity(0.2),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = flow.color.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5,
      );
    }

    // Draw node rectangles
    nodeRects.forEach((name, rect) {
      final flowColor = flows.firstWhere(
        (f) => f.from == name || f.to == name,
        orElse: () => SankeyFlow(
            from: '', to: '', value: 0, color: AppTheme.textMuted),
      ).color;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()..color = flowColor.withOpacity(0.15),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..color = flowColor.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

      // Label
      final tp = TextPainter(
        text: TextSpan(
          text: name,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 9,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          rect.center.dx - tp.width / 2,
          rect.center.dy - tp.height / 2,
        ),
      );
    });
  }

  @override
  bool shouldRepaint(_SankeyPainter old) => false;
}
