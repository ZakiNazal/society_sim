import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/sim_models.dart';
import '../widgets/control/stability_meter.dart';
import '../widgets/control/knob_card.dart';
import '../widgets/charts/radar_chart.dart';

class ControlPanelScreen extends StatefulWidget {
  const ControlPanelScreen({super.key});

  @override
  State<ControlPanelScreen> createState() => _ControlPanelScreenState();
}

class _ControlPanelScreenState extends State<ControlPanelScreen>
    with TickerProviderStateMixin {
  late List<SimKnob> _knobs;
  bool _overrideActive = false;
  String? _activeKnobId;
  late AnimationController _scanCtrl;
  late Animation<double> _scanAnim;

  // Presets
  final List<Map<String, dynamic>> _presets = [
    {
      'name': 'EQUILIBRIUM',
      'description': 'Balanced baseline state',
      'color': AppTheme.accentGreen,
      'values': <String, double>{
        'tax_rate': 35, 'welfare': 60, 'surveillance': 25,
        'media_control': 40, 'innovation': 70, 'migration': 15,
        'resource_scarcity': 30, 'trust_index': 55,
      },
    },
    {
      'name': 'AUTHORITARIAN',
      'description': 'High control, low freedom',
      'color': AppTheme.accentRed,
      'values': <String, double>{
        'tax_rate': 65, 'welfare': 30, 'surveillance': 95,
        'media_control': 90, 'innovation': 20, 'migration': -80,
        'resource_scarcity': 40, 'trust_index': 15,
      },
    },
    {
      'name': 'LIBERTARIAN',
      'description': 'Minimal state intervention',
      'color': AppTheme.accentBlue,
      'values': <String, double>{
        'tax_rate': 8, 'welfare': 10, 'surveillance': 5,
        'media_control': 5, 'innovation': 95, 'migration': 80,
        'resource_scarcity': 20, 'trust_index': 70,
      },
    },
    {
      'name': 'COLLAPSE',
      'description': 'Critical failure cascade',
      'color': AppTheme.accentAmber,
      'values': <String, double>{
        'tax_rate': 80, 'welfare': 5, 'surveillance': 70,
        'media_control': 60, 'innovation': 10, 'migration': -50,
        'resource_scarcity': 90, 'trust_index': 5,
      },
    },
  ];

  @override
  void initState() {
    super.initState();
    _knobs = List.from(defaultKnobs.map((k) => SimKnob(
          id: k.id,
          label: k.label,
          description: k.description,
          min: k.min,
          max: k.max,
          value: k.value,
          accentColor: k.accentColor,
          unit: k.unit,
        )));

    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _scanAnim = Tween<double>(begin: 0, end: 1).animate(_scanCtrl);
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(Map<String, dynamic> preset) {
    final values = preset['values'] as Map<String, double>;
    setState(() {
      for (final k in _knobs) {
        if (values.containsKey(k.id)) {
          k.value = values[k.id]!;
        }
      }
      _overrideActive = true;
    });
  }

  SimKnob? _findKnob(String id) {
    for (final k in _knobs) {
      if (k.id == id) return k;
    }
    return null;
  }

  double _getSystemStress() {
    final surveillance = _findKnob('surveillance')?.value ?? 50;
    final trust = _findKnob('trust_index')?.value ?? 50;
    final scarcity = _findKnob('resource_scarcity')?.value ?? 50;
    return ((surveillance + (100 - trust) + scarcity) / 300).clamp(0.0, 1.0);
  }

  void _resetToDefaults() {
    setState(() {
      for (int i = 0; i < _knobs.length && i < defaultKnobs.length; i++) {
        _knobs[i].value = defaultKnobs[i].value;
      }
      _overrideActive = false;
      _activeKnobId = null;
    });
  }

  
  @override
  Widget build(BuildContext context) {
    final stress = _getSystemStress();
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _buildTopBar(stress),
          Expanded(
            child: Row(
              children: [
                // Left: presets
                SizedBox(
                  width: 220,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 0, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel('Presets'),
                        const SizedBox(height: 12),
                        ..._presets.map(_buildPresetCard),
                        const SizedBox(height: 20),
                        const SectionLabel('Override Mode'),
                        const SizedBox(height: 10),
                        _buildOverrideToggle(),
                      ],
                    ),
                  ),
                ),
                // Main: knobs grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Simulation Knobs',
                              style: TextStyle(
                                fontFamily: 'SpaceMono',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            if (_overrideActive)
                              _buildActiveOverrideBadge(),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: _resetToDefaults,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.refresh,
                                        size: 12, color: AppTheme.textMuted),
                                    SizedBox(width: 6),
                                    Text(
                                      'RESET',
                                      style: TextStyle(
                                        fontFamily: 'SpaceMono',
                                        fontSize: 9,
                                        color: AppTheme.textMuted,
                                        letterSpacing: 1.2,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          '8 parameters governing societal simulation variables',
                          style: TextStyle(
                            fontFamily: 'SpaceMono',
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: _knobs.length,
                            itemBuilder: (context, i) {
                              final knob = _knobs[i];
                              return GestureDetector(
                                onTap: () => setState(() => _activeKnobId = knob.id),
                                child: KnobCard(
                                  knob: knob,
                                  isActive: _activeKnobId == knob.id,
                                  overrideActive: _overrideActive,
                                  onChanged: (v) =>
                                      setState(() => _knobs[i].value = v),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Right: radar summary
                Container(
                  width: 1,
                  color: AppTheme.border,
                ),
                SizedBox(
                  width: 200,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel('System State'),
                        const SizedBox(height: 16),
                        _buildRadarSummary(),
                        const SizedBox(height: 20),
                        const SectionLabel('Stability Index'),
                        const SizedBox(height: 10),
                        _buildStabilityMeter(stress),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(double stress) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.tune, size: 16, color: AppTheme.accentCyan),
          const SizedBox(width: 8),
          const Text(
            'CONTROL PANEL',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 10,
              letterSpacing: 3,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 24),
          _buildBreadcrumb('Policy Input', false),
          const Icon(Icons.chevron_right, size: 12, color: AppTheme.textMuted),
          _buildBreadcrumb('Control Panel', true),
          const Icon(Icons.chevron_right, size: 12, color: AppTheme.textMuted),
          _buildBreadcrumb('Simulation', false),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(String text, bool active) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'SpaceMono',
        fontSize: 10,
        color: active ? AppTheme.accentCyan : AppTheme.textMuted,
        fontWeight: active ? FontWeight.w700 : FontWeight.normal,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildPresetCard(Map<String, dynamic> preset) {
    final color = preset['color'] as Color;
    return GestureDetector(
      onTap: () => _applyPreset(preset),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preset['name']!,
                    style: TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    preset['description']!,
                    style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 10,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 8, color: AppTheme.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildOverrideToggle() {
    return GestureDetector(
      onTap: () => setState(() => _overrideActive = !_overrideActive),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _overrideActive
              ? AppTheme.accentAmber.withOpacity(0.08)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: _overrideActive
                ? AppTheme.accentAmber.withOpacity(0.4)
                : AppTheme.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _overrideActive ? Icons.lock_open : Icons.lock,
              size: 14,
              color: _overrideActive
                  ? AppTheme.accentAmber
                  : AppTheme.textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              _overrideActive ? 'OVERRIDE ON' : 'OVERRIDE OFF',
              style: TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 10,
                color: _overrideActive
                    ? AppTheme.accentAmber
                    : AppTheme.textMuted,
                letterSpacing: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveOverrideBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentAmber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppTheme.accentAmber.withOpacity(0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              size: 10, color: AppTheme.accentAmber),
          SizedBox(width: 5),
          Text(
            'MANUAL OVERRIDE ACTIVE',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 8,
              color: AppTheme.accentAmber,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildRadarSummary() {
    return RadarChart(knobs: _knobs);
  }

  Widget _buildStabilityMeter(double stress) {
    return StabilityMeter(stress: stress);
  }
}

