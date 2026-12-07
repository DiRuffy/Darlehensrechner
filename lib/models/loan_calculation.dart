import 'dart:math' as math;

/// Result of estimating the current German market mortgage interest rate
/// based on fixed-rate period, loan-to-value (Beleihungsauslauf), and
/// household net income (Gesamtes Nettogehalt).
class MarketRateEstimate {
  const MarketRateEstimate({
    required this.totalRate,
    required this.baseRate,
    required this.ltvAdjustment,
    required this.incomeAdjustment,
    required this.ltvPercent,
    required this.fixedYears,
    required this.bonitaetLabel,
  });

  /// Final recommended market interest rate in percent (e.g. 4.05).
  final double totalRate;

  /// Base market rate for 10y or 15y fixed period (Stand Ende 2026).
  final double baseRate;

  /// Interest rate spread based on Beleihungsauslauf (LTV).
  final double ltvAdjustment;

  /// Interest rate spread based on net household income & affordability.
  final double incomeAdjustment;

  /// Loan-to-value ratio in percent (0–100+).
  final double ltvPercent;

  /// Fixed-rate period in years (10 or 15).
  final int fixedYears;

  /// Short German rating label for creditworthiness/income.
  final String bonitaetLabel;
}

/// Complete calculation result for one repayment (Tilgung) column.
class RepaymentScenario {
  const RepaymentScenario({
    required this.repaymentRate,
    required this.interestRate,
    required this.loanAmount,
    required this.fixedYears,
    required this.monthlyBankRate,
    required this.monthlyNetRate,
    required this.monthlyCashflow,
    required this.remainingDebt,
    required this.totalInterestPaid,
    required this.totalPrincipalPaid,
    required this.estimatedTotalYears,
    required this.incomeBurdenPercent,
  });

  /// Initial annual repayment rate in percent (1.0, 1.5, or 2.0).
  final double repaymentRate;

  /// Applied annual nominal interest rate in percent.
  final double interestRate;

  /// Loan amount (Darlehenssumme) in EUR.
  final double loanAmount;

  /// Fixed interest period in years (10 or 15).
  final int fixedYears;

  /// Monthly bank annuity payment (Zins + Tilgung) in EUR.
  final double monthlyBankRate;

  /// Effective monthly net burden (Bankrate + nicht umlegbare Kosten - Miete).
  /// Positive = monthly out-of-pocket payment (Zuzahlung).
  /// Negative = monthly surplus (Überschuss).
  final double monthlyNetRate;

  /// Monthly net cashflow (Miete - Bankrate - nicht umlegbare Kosten).
  final double monthlyCashflow;

  /// Remaining loan balance (Restschuld) after [fixedYears].
  final double remainingDebt;

  /// Total interest paid during [fixedYears].
  final double totalInterestPaid;

  /// Total principal repaid during [fixedYears].
  final double totalPrincipalPaid;

  /// Estimated total years until full repayment at constant interest rate.
  final double estimatedTotalYears;

  /// Monthly net burden as percentage of household net income.
  final double incomeBurdenPercent;

  /// Percentage of original loan already repaid after [fixedYears].
  double get repaidProgress {
    if (loanAmount <= 0) return 1.0;
    return (totalPrincipalPaid / loanAmount).clamp(0.0, 1.0);
  }
}

class LoanCalculatorService {
  /// Market baseline rates in Germany (Stand 12/2026, orientiert an Interhyp / Dr. Klein):
  /// 10 Jahre Sollzinsbindung: ~4,05 % (Spanne ca. 3,96 % – 4,22 %)
  /// 15 Jahre Sollzinsbindung: ~4,22 % (Spanne ca. 4,13 % – 4,35 %)
  static const double baseRate10Years = 4.05;
  static const double baseRate15Years = 4.22;

  /// Calculates the loan amount (Darlehenssumme = Kaufsumme inkl. NK - Eigenkapital).
  static double calculateLoanAmount({
    required double totalPurchasePrice,
    required double equity,
  }) {
    return math.max(0.0, totalPurchasePrice - equity);
  }

  /// Estimates a realistic German market interest rate based on:
  /// - Fixed period (10 or 15 years)
  /// - Loan-to-value ratio (Beleihungsauslauf)
  /// - Total monthly net income (Gesamtes Nettogehalt)
  static MarketRateEstimate estimateMarketInterestRate({
    required double netMonthlyIncome,
    required double totalPurchasePrice,
    required double loanAmount,
    required int fixedYears,
  }) {
    final baseRate = fixedYears >= 15 ? baseRate15Years : baseRate10Years;

    final ltvPercent = totalPurchasePrice > 0
        ? (loanAmount / totalPurchasePrice) * 100.0
        : 0.0;

    // Beleihungsauslauf (LTV) adjustment
    double ltvAdj;
    if (loanAmount <= 0) {
      ltvAdj = 0.0;
    } else if (ltvPercent <= 60.0) {
      ltvAdj = -0.18;
    } else if (ltvPercent <= 80.0) {
      ltvAdj = 0.00;
    } else if (ltvPercent <= 90.0) {
      ltvAdj = 0.16;
    } else {
      ltvAdj = 0.34;
    }

    // Nettogehalt / Bonität adjustment
    double incomeAdj;
    String bonitaetLabel;
    if (netMonthlyIncome >= 6500) {
      incomeAdj = -0.12;
      bonitaetLabel = 'Sehr gute Bonität';
    } else if (netMonthlyIncome >= 4500) {
      incomeAdj = -0.04;
      bonitaetLabel = 'Gute Bonität';
    } else if (netMonthlyIncome >= 3000) {
      incomeAdj = 0.06;
      bonitaetLabel = 'Solide Bonität';
    } else if (netMonthlyIncome >= 2000) {
      incomeAdj = 0.18;
      bonitaetLabel = 'Erhöhter Risikoaufschlag';
    } else {
      incomeAdj = 0.30;
      bonitaetLabel = 'Hoher Risikoaufschlag';
    }

    // Additional check if estimated bank rate (at 1.5% repayment) exceeds 40% of net income
    if (netMonthlyIncome > 0 && loanAmount > 0) {
      final roughMonthlyRate =
          loanAmount * (baseRate + 1.5) / 100.0 / 12.0;
      if (roughMonthlyRate / netMonthlyIncome > 0.45) {
        incomeAdj += 0.10;
      }
    }

    // Round to nearest 0.01% and clamp within plausible market bounds
    final rawTotal = (baseRate + ltvAdj + incomeAdj).clamp(2.50, 7.50);
    final roundedTotal = (rawTotal * 100).round() / 100.0;

    return MarketRateEstimate(
      totalRate: roundedTotal,
      baseRate: baseRate,
      ltvAdjustment: ltvAdj,
      incomeAdjustment: incomeAdj,
      ltvPercent: ltvPercent,
      fixedYears: fixedYears,
      bonitaetLabel: bonitaetLabel,
    );
  }

  /// Calculates an exact German annuity loan scenario (Annuitätendarlehen)
  /// with monthly interest & principal recalculation.
  static RepaymentScenario calculateScenario({
    required double loanAmount,
    required double interestRate,
    required double repaymentRate,
    required int fixedYears,
    required double monthlyRentIncome,
    required double nonAllocatableCosts,
    required double netMonthlyIncome,
  }) {
    if (loanAmount <= 0) {
      final netRate = nonAllocatableCosts - monthlyRentIncome;
      return RepaymentScenario(
        repaymentRate: repaymentRate,
        interestRate: interestRate,
        loanAmount: 0,
        fixedYears: fixedYears,
        monthlyBankRate: 0,
        monthlyNetRate: netRate,
        monthlyCashflow: -netRate,
        remainingDebt: 0,
        totalInterestPaid: 0,
        totalPrincipalPaid: 0,
        estimatedTotalYears: 0,
        incomeBurdenPercent: netMonthlyIncome > 0
            ? (math.max(0.0, netRate) / netMonthlyIncome) * 100.0
            : 0.0,
      );
    }

    final annualAnnuityPercent = interestRate + repaymentRate;
    final monthlyBankRate = loanAmount * (annualAnnuityPercent / 100.0) / 12.0;
    final monthlyInterestRate = (interestRate / 100.0) / 12.0;
    final months = fixedYears * 12;

    double remainingDebt = loanAmount;
    double totalInterestPaid = 0.0;
    double totalPrincipalPaid = 0.0;

    for (int m = 0; m < months; m++) {
      if (remainingDebt <= 0.005) {
        remainingDebt = 0.0;
        break;
      }
      final interestForMonth = remainingDebt * monthlyInterestRate;
      double principalForMonth = monthlyBankRate - interestForMonth;
      if (principalForMonth < 0) {
        principalForMonth = 0;
      }
      if (principalForMonth > remainingDebt) {
        principalForMonth = remainingDebt;
      }
      remainingDebt -= principalForMonth;
      totalInterestPaid += interestForMonth;
      totalPrincipalPaid += principalForMonth;
    }

    if (remainingDebt < 0.01) {
      remainingDebt = 0.0;
    }

    // Estimate total duration until full payoff (if interest stayed constant)
    double estimatedTotalYears = 0.0;
    if (repaymentRate > 0) {
      if (interestRate <= 0) {
        estimatedTotalYears = 100.0 / repaymentRate;
      } else {
        final monthlyRepaymentCheck = monthlyBankRate - loanAmount * monthlyInterestRate;
        if (monthlyRepaymentCheck > 0) {
          final numerator = math.log(
            monthlyBankRate / (monthlyBankRate - loanAmount * monthlyInterestRate),
          );
          final denominator = math.log(1.0 + monthlyInterestRate);
          estimatedTotalYears = (numerator / denominator) / 12.0;
        }
      }
    }

    final monthlyNetRate =
        monthlyBankRate + nonAllocatableCosts - monthlyRentIncome;
    final monthlyCashflow = -monthlyNetRate;
    final incomeBurdenPercent = netMonthlyIncome > 0
        ? (monthlyNetRate / netMonthlyIncome) * 100.0
        : 0.0;

    return RepaymentScenario(
      repaymentRate: repaymentRate,
      interestRate: interestRate,
      loanAmount: loanAmount,
      fixedYears: fixedYears,
      monthlyBankRate: monthlyBankRate,
      monthlyNetRate: monthlyNetRate,
      monthlyCashflow: monthlyCashflow,
      remainingDebt: remainingDebt,
      totalInterestPaid: totalInterestPaid,
      totalPrincipalPaid: totalPrincipalPaid,
      estimatedTotalYears: estimatedTotalYears,
      incomeBurdenPercent: incomeBurdenPercent,
    );
  }
}
