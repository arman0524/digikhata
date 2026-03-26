class DashboardSummary {
  final double totalBalance;
  final double toReceive;
  final double toPay;
  final int totalCustomers;
  final double balanceChangePercent;
  final double receiveChangePercent;
  final double payChangePercent;
  final double customerChangePercent;

  DashboardSummary({
    required this.totalBalance,
    required this.toReceive,
    required this.toPay,
    required this.totalCustomers,
    required this.balanceChangePercent,
    required this.receiveChangePercent,
    required this.payChangePercent,
    required this.customerChangePercent,
  });
}
