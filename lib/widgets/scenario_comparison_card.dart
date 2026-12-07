import 'package:material_ui/material_ui.dart';

import '../models/loan_calculation.dart';
import '../utils/formatters.dart';

class ScenarioComparisonCard extends StatelessWidget {
  const ScenarioComparisonCard({
    super.key,
    required this.scenario,
    required this.badgeLabel,
    required this.isSelected,
    required this.onTap,
  });

  final RepaymentScenario scenario;
  final String badgeLabel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSurplus = scenario.monthlyNetRate <= 0;
    final netRateAbs = scenario.monthlyNetRate.abs();

    final borderColor =
        isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0);
    final headerBg =
        isSelected ? const Color(0xFF2563EB) : const Color(0xFFF8FAFC);
    final headerTextColor =
        isSelected ? Colors.white : const Color(0xFF0F172A);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFF2563EB).withValues(alpha: 0.12)
                    : const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: isSelected ? 20 : 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: headerBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${GermanFormatters.percent1(scenario.repaymentRate)} Tilgung',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: headerTextColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Annuität: ${GermanFormatters.percent2(scenario.interestRate + scenario.repaymentRate)} p.a.',
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.85)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Netto-Rate Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSurplus
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSurplus
                              ? const Color(0xFFA7F3D0)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isSurplus
                                    ? 'Monatliches Plus (Cashflow)'
                                    : 'Monatlich draufzahlen (Cashflow)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSurplus
                                      ? const Color(0xFF047857)
                                      : const Color(0xFFB91C1C),
                                ),
                              ),
                              Icon(
                                isSurplus
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                size: 16,
                                color: isSurplus
                                    ? const Color(0xFF059669)
                                    : const Color(0xFFDC2626),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${isSurplus ? '+' : '− '}${GermanFormatters.euroExact(netRateAbs)}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: isSurplus
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFB91C1C),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isSurplus
                                ? 'Positiver Cashflow nach allen Kosten'
                                : 'Zuzahlung nach Miete & nicht uml. Kosten',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Bankrate
                    _MetricRow(
                      label: 'Monatliche Bankrate',
                      value: GermanFormatters.euroExact(
                        scenario.monthlyBankRate,
                      ),
                      boldValue: true,
                    ),

                    const Divider(height: 24, color: Color(0xFFE2E8F0)),

                    // Restschuld nach 10 oder 15 Jahren
                    Text(
                      'Restschuld nach ${scenario.fixedYears} Jahren',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      GermanFormatters.euroWhole(scenario.remainingDebt),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E3A8A),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Repayment progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: scenario.repaidProgress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF2563EB),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${GermanFormatters.percent1(scenario.repaidProgress * 100)} des Darlehens getilgt',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),

                    const Divider(height: 24, color: Color(0xFFE2E8F0)),

                    // Details
                    _MetricRow(
                      label: 'Getilgt (${scenario.fixedYears} J.)',
                      value: GermanFormatters.euroWhole(
                        scenario.totalPrincipalPaid,
                      ),
                      valueColor: const Color(0xFF059669),
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'Gezahlte Zinsen (${scenario.fixedYears} J.)',
                      value: GermanFormatters.euroWhole(
                        scenario.totalInterestPaid,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'Anteil am Nettogehalt',
                      value: scenario.monthlyNetRate <= 0
                          ? '0,0 % (Überschuss)'
                          : GermanFormatters.percent1(
                              scenario.incomeBurdenPercent,
                            ),
                      valueColor: scenario.incomeBurdenPercent > 35
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF0F172A),
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'Geschätzte Gesamtlaufzeit',
                      value: scenario.loanAmount <= 0
                          ? '0 Jahre'
                          : 'ca. ${scenario.estimatedTotalYears.toStringAsFixed(1).replaceAll('.', ',')} Jahre',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.boldValue = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool boldValue;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF475569),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: boldValue ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
