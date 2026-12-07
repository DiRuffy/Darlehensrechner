import 'package:material_ui/material_ui.dart';

import '../models/loan_calculation.dart';
import '../utils/formatters.dart';
import '../widgets/currency_input_field.dart';
import '../widgets/scenario_comparison_card.dart';

class DarlehensrechnerScreen extends StatefulWidget {
  const DarlehensrechnerScreen({super.key});

  @override
  State<DarlehensrechnerScreen> createState() => _DarlehensrechnerScreenState();
}

class _DarlehensrechnerScreenState extends State<DarlehensrechnerScreen> {
  // Default realistic German values
  double _netMonthlyIncome = 4500;
  double _totalPurchasePrice = 350000;
  double _equity = 70000;
  double _monthlyRentIncome = 1100;
  double _nonAllocatableCosts = 120; // Standardwert 120 €

  int _fixedYears = 10; // 10 oder 15 Jahre
  int _selectedScenarioIndex = 1; // 0 = 1,0%, 1 = 1,5% (Standard), 2 = 2,0%

  bool _isCustomInterestRate = false;
  double _interestRate = 4.01;

  late final TextEditingController _netIncomeCtrl;
  late final TextEditingController _purchasePriceCtrl;
  late final TextEditingController _equityCtrl;
  late final TextEditingController _rentIncomeCtrl;
  late final TextEditingController _nonAllocatableCtrl;
  late final TextEditingController _interestRateCtrl;

  static const List<double> _repaymentRates = [1.0, 1.5, 2.0];
  static const List<String> _scenarioBadges = [
    'Niedrigste Rate',
    'Ausgewogen',
    'Schnellste Tilgung',
  ];

  @override
  void initState() {
    super.initState();
    _netIncomeCtrl = TextEditingController(
      text: GermanFormatters.plainWhole(_netMonthlyIncome),
    );
    _purchasePriceCtrl = TextEditingController(
      text: GermanFormatters.plainWhole(_totalPurchasePrice),
    );
    _equityCtrl = TextEditingController(
      text: GermanFormatters.plainWhole(_equity),
    );
    _rentIncomeCtrl = TextEditingController(
      text: GermanFormatters.plainWhole(_monthlyRentIncome),
    );
    _nonAllocatableCtrl = TextEditingController(
      text: GermanFormatters.plainWhole(_nonAllocatableCosts),
    );

    final initialEstimate = _computeMarketRate();
    _interestRate = initialEstimate.totalRate;
    _interestRateCtrl = TextEditingController(
      text: GermanFormatters.plainDecimal2(_interestRate),
    );
  }

  @override
  void dispose() {
    _netIncomeCtrl.dispose();
    _purchasePriceCtrl.dispose();
    _equityCtrl.dispose();
    _rentIncomeCtrl.dispose();
    _nonAllocatableCtrl.dispose();
    _interestRateCtrl.dispose();
    super.dispose();
  }

  double get _loanAmount => LoanCalculatorService.calculateLoanAmount(
        totalPurchasePrice: _totalPurchasePrice,
        equity: _equity,
      );

  MarketRateEstimate _computeMarketRate() {
    return LoanCalculatorService.estimateMarketInterestRate(
      netMonthlyIncome: _netMonthlyIncome,
      totalPurchasePrice: _totalPurchasePrice,
      loanAmount: _loanAmount,
      fixedYears: _fixedYears,
    );
  }

  void _syncAutoInterestRateIfEnabled() {
    if (!_isCustomInterestRate) {
      final estimate = _computeMarketRate();
      _interestRate = estimate.totalRate;
      _interestRateCtrl.text = GermanFormatters.plainDecimal2(_interestRate);
    }
  }

  void _resetDefaults() {
    setState(() {
      _netMonthlyIncome = 4500;
      _totalPurchasePrice = 350000;
      _equity = 70000;
      _monthlyRentIncome = 1100;
      _nonAllocatableCosts = 120;
      _fixedYears = 10;
      _selectedScenarioIndex = 1;
      _isCustomInterestRate = false;

      _netIncomeCtrl.text = GermanFormatters.plainWhole(_netMonthlyIncome);
      _purchasePriceCtrl.text =
          GermanFormatters.plainWhole(_totalPurchasePrice);
      _equityCtrl.text = GermanFormatters.plainWhole(_equity);
      _rentIncomeCtrl.text = GermanFormatters.plainWhole(_monthlyRentIncome);
      _nonAllocatableCtrl.text =
          GermanFormatters.plainWhole(_nonAllocatableCosts);

      _syncAutoInterestRateIfEnabled();
    });
  }

  @override
  Widget build(BuildContext context) {
    final marketEstimate = _computeMarketRate();
    final effectiveRate =
        _isCustomInterestRate ? _interestRate : marketEstimate.totalRate;

    final scenarios = _repaymentRates
        .map(
          (rate) => LoanCalculatorService.calculateScenario(
            loanAmount: _loanAmount,
            interestRate: effectiveRate,
            repaymentRate: rate,
            fixedYears: _fixedYears,
            monthlyRentIncome: _monthlyRentIncome,
            nonAllocatableCosts: _nonAllocatableCosts,
            netMonthlyIncome: _netMonthlyIncome,
          ),
        )
        .toList();

    final selectedScenario = scenarios[_selectedScenarioIndex];
    final equityRatio = _totalPurchasePrice > 0
        ? ((_equity / _totalPurchasePrice) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeader(context),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 860;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Oben: Gesamtes Nettogehalt & Markt-Zinssatz
                          _buildIncomeAndInterestSection(
                            isWide: isWide,
                            marketEstimate: marketEstimate,
                            effectiveRate: effectiveRate,
                          ),
                          const SizedBox(height: 20),

                          // 2. Kaufsumme inkl. Nebenkosten, Eigenkapital -> Darlehenssumme
                          _buildPurchaseAndLoanSection(
                            isWide: isWide,
                            ltvPercent: marketEstimate.ltvPercent,
                            equityRatio: equityRatio,
                          ),
                          const SizedBox(height: 20),

                          // 3. Netto-Rate Banner (unten drunter)
                          _buildNetRateHeroBanner(
                            isWide: isWide,
                            scenario: selectedScenario,
                          ),
                          const SizedBox(height: 20),

                          // 4. Mieteinnahmen & Nicht umlegbare Kosten (Standard 120 €)
                          _buildRentAndCostsSection(isWide: isWide),
                          const SizedBox(height: 28),

                          // 5. 3-Spalten Tilgungsvergleich (1%, 1,5%, 2%) & Restschuld 10/15 J.
                          _buildComparisonHeader(isWide: isWide),
                          const SizedBox(height: 16),
                          _buildThreeColumnComparison(
                            isWide: isWide,
                            scenarios: scenarios,
                          ),
                          const SizedBox(height: 36),

                          // Footer Hinweis
                          _buildFooterNote(),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.calculate_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Darlehensrechner',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Immobilienfinanzierung · Tilgungsvergleich · Aktuelle Marktzinsen',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: _resetDefaults,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Zurücksetzen'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeAndInterestSection({
    required bool isWide,
    required MarketRateEstimate marketEstimate,
    required double effectiveRate,
  }) {
    final incomeField = CurrencyInputField(
      label: 'Gesamtes Nettogehalt (monatlich)',
      helperText:
          'Haushaltsnettoeinkommen – fließt direkt in die Berechnung des marktüblichen Zinssatzes ein',
      controller: _netIncomeCtrl,
      prefixIcon: Icons.payments_outlined,
      highlightBorder: true,
      onChanged: (val) {
        setState(() {
          _netMonthlyIncome = GermanFormatters.parseNumber(val);
          _syncAutoInterestRateIfEnabled();
        });
      },
      onFormatOnBlur: () {
        _netIncomeCtrl.text = GermanFormatters.plainWhole(_netMonthlyIncome);
      },
    );

    final interestControls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Sollzinssatz (p.a.)',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            if (_isCustomInterestRate)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _isCustomInterestRate = false;
                    _syncAutoInterestRateIfEnabled();
                  });
                },
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.auto_fix_high_rounded, size: 15),
                label: Text(
                  'Marktzins übernehmen (${GermanFormatters.percent2(marketEstimate.totalRate)})',
                  style: const TextStyle(fontSize: 12),
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Auto-Marktzins aktiv',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 120,
              child: TextField(
                controller: _interestRateCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  suffixText: '%',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                ),
                onChanged: (val) {
                  final parsed = GermanFormatters.parseNumber(val);
                  if (parsed > 0 && parsed <= 15) {
                    setState(() {
                      _isCustomInterestRate = true;
                      _interestRate = parsed;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 5,
                  activeTrackColor: const Color(0xFF2563EB),
                  inactiveTrackColor: const Color(0xFFE2E8F0),
                  thumbColor: const Color(0xFF2563EB),
                ),
                child: Slider(
                  value: effectiveRate.clamp(1.0, 8.0),
                  min: 1.0,
                  max: 8.0,
                  divisions: 140, // 0.05 % Schritte
                  label: GermanFormatters.percent2(effectiveRate),
                  onChanged: (val) {
                    final rounded = (val * 20).round() / 20.0;
                    setState(() {
                      _isCustomInterestRate = true;
                      _interestRate = rounded;
                      _interestRateCtrl.text =
                          GermanFormatters.plainDecimal2(rounded);
                    });
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _InfoChip(
              label:
                  'Marktbasis (${_fixedYears}J): ${GermanFormatters.percent2(marketEstimate.baseRate)}',
            ),
            _InfoChip(
              label:
                  'Beleihung (${GermanFormatters.percent1(marketEstimate.ltvPercent)}): ${GermanFormatters.signedPercent2(marketEstimate.ltvAdjustment)}',
            ),
            _InfoChip(
              label:
                  '${marketEstimate.bonitaetLabel}: ${GermanFormatters.signedPercent2(marketEstimate.incomeAdjustment)}',
            ),
          ],
        ),
      ],
    );

    return _SectionCard(
      title: '1. Einkommen & Marktzinssatz',
      icon: Icons.account_balance_rounded,
      trailing: _buildFixedYearsToggle(),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: incomeField),
                const SizedBox(width: 28),
                Expanded(flex: 6, child: interestControls),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                incomeField,
                const SizedBox(height: 20),
                interestControls,
              ],
            ),
    );
  }

  Widget _buildFixedYearsToggle() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TogglePill(
            label: '10 Jahre',
            selected: _fixedYears == 10,
            onTap: () {
              setState(() {
                _fixedYears = 10;
                _syncAutoInterestRateIfEnabled();
              });
            },
          ),
          _TogglePill(
            label: '15 Jahre',
            selected: _fixedYears == 15,
            onTap: () {
              setState(() {
                _fixedYears = 15;
                _syncAutoInterestRateIfEnabled();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseAndLoanSection({
    required bool isWide,
    required double ltvPercent,
    required double equityRatio,
  }) {
    final purchaseField = CurrencyInputField(
      label: 'Gesamte Kaufsumme inkl. Nebenkosten',
      helperText: 'Kaufpreis + Grunderwerbsteuer, Notar, Grundbuch & Makler',
      controller: _purchasePriceCtrl,
      prefixIcon: Icons.home_work_outlined,
      onChanged: (val) {
        setState(() {
          _totalPurchasePrice = GermanFormatters.parseNumber(val);
          _syncAutoInterestRateIfEnabled();
        });
      },
      onFormatOnBlur: () {
        _purchasePriceCtrl.text =
            GermanFormatters.plainWhole(_totalPurchasePrice);
      },
    );

    final equityField = CurrencyInputField(
      label: 'Eigenkapital',
      helperText: 'Eingebrachtes Kapital (${GermanFormatters.percent1(equityRatio)} der Kaufsumme)',
      controller: _equityCtrl,
      prefixIcon: Icons.savings_outlined,
      onChanged: (val) {
        setState(() {
          _equity = GermanFormatters.parseNumber(val);
          _syncAutoInterestRateIfEnabled();
        });
      },
      onFormatOnBlur: () {
        _equityCtrl.text = GermanFormatters.plainWhole(_equity);
      },
    );

    final loanSummaryBox = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: Color(0xFF1D4ED8),
              ),
              SizedBox(width: 6),
              Text(
                'Automatische Darlehenssumme',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            GermanFormatters.euroWhole(_loanAmount),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Beleihungsauslauf: ${GermanFormatters.percent1(ltvPercent)} · Zinsbindung: $_fixedYears Jahre',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );

    return _SectionCard(
      title: '2. Kaufsumme, Eigenkapital & Darlehenssumme',
      icon: Icons.real_estate_agent_outlined,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: purchaseField),
                const SizedBox(width: 20),
                Expanded(flex: 4, child: equityField),
                const SizedBox(width: 20),
                Expanded(flex: 4, child: loanSummaryBox),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                purchaseField,
                const SizedBox(height: 16),
                equityField,
                const SizedBox(height: 18),
                loanSummaryBox,
              ],
            ),
    );
  }

  Widget _buildNetRateHeroBanner({
    required bool isWide,
    required RepaymentScenario scenario,
  }) {
    final isSurplus = scenario.monthlyNetRate <= 0;
    final netAbs = scenario.monthlyNetRate.abs();

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isSurplus ? const Color(0xFF064E3B) : const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _buildNetRateMainInfo(scenario, isSurplus, netAbs),
                ),
                const SizedBox(width: 24),
                Container(
                  width: 1,
                  height: 74,
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 6,
                  child: _buildNetRateBreakdown(scenario),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNetRateMainInfo(scenario, isSurplus, netAbs),
                Divider(
                  height: 28,
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                _buildNetRateBreakdown(scenario),
              ],
            ),
    );
  }

  Widget _buildNetRateMainInfo(
    RepaymentScenario scenario,
    bool isSurplus,
    double netAbs,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              isSurplus
                  ? 'Monatliches Plus (Cashflow)'
                  : 'Monatlich draufzahlen (Cashflow)',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFCBD5E1),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'bei ${GermanFormatters.percent1(scenario.repaymentRate)} Tilgung',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${isSurplus ? '+' : '− '}${GermanFormatters.euroExact(netAbs)} / Monat',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: isSurplus ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5),
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isSurplus
              ? 'Die Mieteinnahmen decken Bankrate und nicht umlegbare Kosten vollständig.'
              : 'Entspricht ${GermanFormatters.percent1(scenario.incomeBurdenPercent)} Ihres monatlichen Nettogehalts.',
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildNetRateBreakdown(RepaymentScenario scenario) {
    return Wrap(
      spacing: 20,
      runSpacing: 12,
      children: [
        _DarkMiniStat(
          label: 'Bankrate (Zins + Tilgung)',
          value: GermanFormatters.euroExact(scenario.monthlyBankRate),
        ),
        _DarkMiniStat(
          label: '+ Nicht umlegb. Kosten',
          value: GermanFormatters.euroExact(_nonAllocatableCosts),
        ),
        _DarkMiniStat(
          label: '− Mieteinnahmen',
          value: GermanFormatters.euroExact(_monthlyRentIncome),
          valueColor: const Color(0xFF6EE7B7),
        ),
        _DarkMiniStat(
          label: 'Restschuld (${scenario.fixedYears} J.)',
          value: GermanFormatters.euroWhole(scenario.remainingDebt),
          valueColor: const Color(0xFF93C5FD),
        ),
      ],
    );
  }

  Widget _buildRentAndCostsSection({required bool isWide}) {
    final rentField = CurrencyInputField(
      label: 'Mieteinnahmen (monatliche Kaltmiete)',
      helperText: 'Bei Eigennutzung einfach 0 € eintragen',
      controller: _rentIncomeCtrl,
      prefixIcon: Icons.key_outlined,
      onChanged: (val) {
        setState(() {
          _monthlyRentIncome = GermanFormatters.parseNumber(val);
        });
      },
      onFormatOnBlur: () {
        _rentIncomeCtrl.text = GermanFormatters.plainWhole(_monthlyRentIncome);
      },
    );

    final costsField = CurrencyInputField(
      label: 'Nicht umlegbare Kosten (monatlich)',
      helperText:
          'z.B. Hausverwaltung, Instandhaltungsrücklage, Kontoführung (Standard: 120 €)',
      controller: _nonAllocatableCtrl,
      prefixIcon: Icons.build_circle_outlined,
      onChanged: (val) {
        setState(() {
          _nonAllocatableCosts = GermanFormatters.parseNumber(val);
        });
      },
      onFormatOnBlur: () {
        _nonAllocatableCtrl.text =
            GermanFormatters.plainWhole(_nonAllocatableCosts);
      },
    );

    return _SectionCard(
      title: '3. Mieteinnahmen & Nicht umlegbare Kosten',
      icon: Icons.receipt_long_outlined,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: rentField),
                const SizedBox(width: 24),
                Expanded(child: costsField),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                rentField,
                const SizedBox(height: 16),
                costsField,
              ],
            ),
    );
  }

  Widget _buildComparisonHeader({required bool isWide}) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tilgungsvergleich (1 % · 1,5 % · 2 %)',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              'Klicken Sie auf eine Spalte, um den Cashflow oben hervorzuheben · Restschuld nach $_fixedYears Jahren',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        _buildFixedYearsToggle(),
      ],
    );
  }

  Widget _buildThreeColumnComparison({
    required bool isWide,
    required List<RepaymentScenario> scenarios,
  }) {
    final cards = List.generate(scenarios.length, (index) {
      return ScenarioComparisonCard(
        scenario: scenarios[index],
        badgeLabel: _scenarioBadges[index],
        isSelected: _selectedScenarioIndex == index,
        onTap: () {
          setState(() {
            _selectedScenarioIndex = index;
          });
        },
      );
    });

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 18),
          Expanded(child: cards[1]),
          const SizedBox(width: 18),
          Expanded(child: cards[2]),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[0],
        const SizedBox(height: 16),
        cards[1],
        const SizedBox(height: 16),
        cards[2],
      ],
    );
  }

  Widget _buildFooterNote() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Text(
        'Hinweis: Die berechneten Zinssätze orientieren sich an aktuellen marktüblichen Richtwerten für Baufinanzierungen in Deutschland (10 bzw. 15 Jahre Sollzinsbindung) und dienen als unverbindliche Orientierung. Individuelle Bankkonditionen können abweichen.',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: const Color(0xFF2563EB)),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              ?trailing,
            ],
          ),
          const Divider(height: 26, color: Color(0xFFE2E8F0)),
          child,
        ],
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF475569),
        ),
      ),
    );
  }
}

class _DarkMiniStat extends StatelessWidget {
  const _DarkMiniStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}
