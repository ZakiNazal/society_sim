import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum InputValidationState { idle, typing, validating, vague, refined, ready }

class GatekeeperScreen extends StatefulWidget {
  final void Function(int tabIndex)? onNavigate;

  const GatekeeperScreen({super.key, this.onNavigate});

  @override
  State<GatekeeperScreen> createState() => _GatekeeperScreenState();
}

class _GatekeeperScreenState extends State<GatekeeperScreen>
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  InputValidationState _state = InputValidationState.idle;
  String _selectedRefinement = '';
  late AnimationController _pulseCtrl;
  late AnimationController _slideCtrl;
  late Animation<double> _pulseAnim;
  late Animation<Offset> _slideAnim;

  final List<Map<String, String>> _refinedOptions = [
    {
      'label': 'Economic Shock Policy',
      'description': 'Simulate sudden 40% tax hike with welfare freeze',
      'tag': 'ECONOMIC',
    },
    {
      'label': 'Authoritarian Crackdown',
      'description': 'Maximize surveillance + media control, minimize trust',
      'tag': 'GOVERNANCE',
    },
    {
      'label': 'Resource Scarcity Crisis',
      'description': 'Deplete resources to 15%, monitor behavioral cascade',
      'tag': 'CRISIS',
    },
    {
      'label': 'Libertarian Experiment',
      'description': 'Remove all state controls, observe emergent order',
      'tag': 'EXPERIMENTAL',
    },
  ];

  final List<Map<String, String>> _recentPolicies = [
    {'text': 'What happens if we cut welfare by half?', 'status': 'VAGUE → REFINED'},
    {'text': 'Simulate authoritarian crackdown in Sector 7', 'status': 'READY'},
    {'text': 'Test high innovation with low trust', 'status': 'READY'},
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _pulseAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));

    _controller.addListener(() {
      if (_controller.text.isNotEmpty && _state == InputValidationState.idle) {
        setState(() => _state = InputValidationState.typing);
      } else if (_controller.text.isEmpty) {
        setState(() => _state = InputValidationState.idle);
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _slideCtrl.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _analyzeInput() {
    if (_controller.text.isEmpty) return;
    setState(() => _state = InputValidationState.validating);

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final isVague = _controller.text.length < 30 ||
          _controller.text.split(' ').length < 5;
      setState(() {
        _state = isVague
            ? InputValidationState.vague
            : InputValidationState.ready;
      });
      _slideCtrl.forward();
    });
  }

  void _selectRefinement(String label) {
    setState(() {
      _selectedRefinement = label;
      _state = InputValidationState.refined;
      _controller.text = label;
    });
  }

  void _goToControlPanel() => widget.onNavigate?.call(1);
  void _goToMacroAnalytics() => widget.onNavigate?.call(2);

  Color get _stateColor {
    switch (_state) {
      case InputValidationState.idle:
        return AppTheme.textMuted;
      case InputValidationState.typing:
        return AppTheme.accentBlue;
      case InputValidationState.validating:
        return AppTheme.accentAmber;
      case InputValidationState.vague:
        return AppTheme.accentAmber;
      case InputValidationState.refined:
      case InputValidationState.ready:
        return AppTheme.accentGreen;
    }
  }

  String get _statusLabel {
    switch (_state) {
      case InputValidationState.idle:
        return 'AWAITING INPUT';
      case InputValidationState.typing:
        return 'COMPOSING';
      case InputValidationState.validating:
        return 'ANALYZING...';
      case InputValidationState.vague:
        return 'POLICY AMBIGUOUS — SELECT REFINEMENT';
      case InputValidationState.refined:
        return 'POLICY REFINED — READY';
      case InputValidationState.ready:
        return 'POLICY VALIDATED';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Row(
        children: [
          // Left panel
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 32),
                    _buildInputBox(),
                    const SizedBox(height: 16),
                    _buildStatusBar(),
                    if (_state == InputValidationState.vague)
                      SlideTransition(
                        position: _slideAnim,
                        child: _buildRefinementOptions(),
                      ),
                    if (_state == InputValidationState.ready ||
                        _state == InputValidationState.refined)
                      SlideTransition(
                        position: _slideAnim,
                        child: _buildReadyPanel(),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Right panel
          Container(
            width: 1,
            color: AppTheme.border,
          ),
          SizedBox(
            width: 280,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionLabel('Policy History'),
                  const SizedBox(height: 16),
                  ..._recentPolicies.map(_buildHistoryItem),
                  const SizedBox(height: 24),
                  const SectionLabel('Input Schema'),
                  const SizedBox(height: 12),
                  _buildSchemaHint(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (context, child) => Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _stateColor.withOpacity(_pulseAnim.value),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _stateColor.withOpacity(0.5 * _pulseAnim.value),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'GATEKEEPER',
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 16,
                  letterSpacing: 4,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.border),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'v2.4.1',
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 14,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Policy Input\nTerminal',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Define the policy scenario to simulate. Vague inputs trigger the refinement engine.',
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 11,
              color: AppTheme.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBox() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _stateColor.withOpacity(0.5),
          width: _state != InputValidationState.idle ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _stateColor.withOpacity(0.06),
            blurRadius: 24,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                const SectionLabel('Policy Directive'),
                const Spacer(),
                Text(
                  '${_controller.text.length}/500',
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            maxLines: 5,
            minLines: 5,
            style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 16,
              color: AppTheme.textPrimary,
              height: 1.6,
            ),
            decoration: const InputDecoration(
              hintText:
                  'Describe the policy scenario...\n\nExample: "Simulate a 12-month austerity period with 30% welfare reduction in Sector 5, tracking unrest escalation thresholds."',
              hintStyle: TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 11,
                color: AppTheme.textMuted,
                height: 1.7,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
          Container(
            height: 1,
            color: AppTheme.border,
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildTagChip('SIMULATION', AppTheme.accentCyan),
                const SizedBox(width: 8),
                _buildTagChip('POLICY', AppTheme.accentBlue),
                const Spacer(),
                _buildAnalyzeButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 8,
          color: color,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    final isLoading = _state == InputValidationState.validating;
    return GestureDetector(
      onTap: isLoading ? null : _analyzeInput,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isLoading
              ? AppTheme.accentAmber.withOpacity(0.15)
              : AppTheme.accentCyan.withOpacity(0.15),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: isLoading
                ? AppTheme.accentAmber.withOpacity(0.4)
                : AppTheme.accentCyan.withOpacity(0.4),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox(
                width: 10,
                height: 10,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppTheme.accentAmber,
                ),
              )
            else
              const Icon(Icons.chevron_right,
                  size: 12, color: AppTheme.accentCyan),
            const SizedBox(width: 6),
            Text(
              isLoading ? 'ANALYZING' : 'ANALYZE',
              style: TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 9,
                color: isLoading ? AppTheme.accentAmber : AppTheme.accentCyan,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _stateColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: _stateColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          DotBadge(color: _stateColor),
          const SizedBox(width: 10),
          Text(
            _statusLabel,
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 10,
              color: _stateColor,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefinementOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Row(
          children: [
            Icon(Icons.auto_fix_high, size: 12, color: AppTheme.accentAmber),
            SizedBox(width: 8),
            SectionLabel('SUGGESTED REFINEMENTS', color: AppTheme.accentAmber),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(_refinedOptions.length, (i) {
          final opt = _refinedOptions[i];
          final isSelected = _selectedRefinement == opt['label'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () => _selectRefinement(opt['label']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.accentGreen.withOpacity(0.08)
                      : AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.accentGreen.withOpacity(0.5)
                        : AppTheme.border,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: AppTheme.accentAmber.withOpacity(0.3)),
                      ),
                      child: Text(
                        opt['tag']!,
                        style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 10,
                          color: AppTheme.accentAmber,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt['label']!,
                            style: TextStyle(
                              fontFamily: 'SpaceMono',
                              fontSize: 15,
                              color: isSelected
                                  ? AppTheme.accentGreen
                                  : AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            opt['description']!,
                            style: const TextStyle(
                              fontFamily: 'SpaceMono',
                              fontSize: 13,
                              color: AppTheme.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          size: 14, color: AppTheme.accentGreen),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildReadyPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.accentGreen.withOpacity(0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.accentGreen.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      size: 14, color: AppTheme.accentGreen),
                  const SizedBox(width: 8),
                  const SectionLabel('POLICY VALIDATED', color: AppTheme.accentGreen),
                  const Spacer(),
                  _buildTagChip('READY TO SIMULATE', AppTheme.accentGreen),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Policy parameters have been validated and queued. Proceed to Control Panel to configure simulation knobs, or run with default parameters.',
                style: TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 10,
                  color: AppTheme.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildActionButton(
                    'CONFIGURE KNOBS',
                    AppTheme.accentCyan,
                    Icons.tune,
                    onTap: _goToControlPanel,
                  ),
                  const SizedBox(width: 10),
                  _buildActionButton(
                    'RUN SIMULATION',
                    AppTheme.accentGreen,
                    Icons.play_arrow,
                    onTap: _goToMacroAnalytics,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    Color color,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 9,
                color: color,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, String> item) {
    final isReady = item['status']!.contains('READY');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['text']!,
            style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 12,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            item['status']!,
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontSize: 10,
              color: isReady ? AppTheme.accentGreen : AppTheme.accentAmber,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchemaHint() {
    final fields = [
      ['policy_type', 'ECONOMIC | GOV | CRISIS'],
      ['duration_months', 'int (1-120)'],
      ['target_sectors', 'List<String>'],
      ['intensity', 'float (0.0-1.0)'],
      ['cascade_tracking', 'bool'],
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: fields.map((f) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f[0],
                  style: const TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: 11,
                    color: AppTheme.accentCyan,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    f[1],
                    style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
