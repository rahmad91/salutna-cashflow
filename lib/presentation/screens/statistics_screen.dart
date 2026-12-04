import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:proyekakhir_app/core/theme/app_theme.dart';
import 'package:proyekakhir_app/core/utils/currency_formatter.dart';
import 'package:proyekakhir_app/core/utils/responsive.dart';
import 'package:proyekakhir_app/data/repositories/transaction_repository.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_bloc.dart';
import 'package:proyekakhir_app/presentation/blocs/transaction/transaction_state.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = TransactionRepository();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Statistik & Analisis'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: BlocBuilder<TransactionBloc, TransactionState>(
          builder: (context, state) {
            if (state is TransactionLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is TransactionError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is! TransactionLoaded) {
              return const Center(child: Text('Belum ada data statistik'));
            }

            final monthlyStats = state.monthlyStats;
            final categoryStats = repository.calculateCategoryBreakdown(
              state.transactions,
              state.categories,
              type: 'expense',
            );

            final isDesktop = Responsive.isDesktop(context);
            final income = state.totalIncome;
            final expense = state.totalExpense;
            final net = state.totalBalance;
            final savingsRate =
                income > 0 ? (((income - expense) / income) * 100) : 0.0;

            return SingleChildScrollView(
              child: ResponsiveContainer(
                padding: Responsive.pagePadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // KPI Summary Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 720 ? 4 : 2;
                        const spacing = 12.0;
                        final itemWidth =
                            (constraints.maxWidth - (spacing * (cols - 1))) /
                                cols;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            _KpiCard(
                              width: itemWidth,
                              label: 'Total Pemasukan',
                              value: CurrencyFormatter.formatCompact(income),
                              color: AppTheme.income,
                              icon: Icons.trending_up_rounded,
                            ),
                            _KpiCard(
                              width: itemWidth,
                              label: 'Total Pengeluaran',
                              value: CurrencyFormatter.formatCompact(expense),
                              color: AppTheme.expense,
                              icon: Icons.trending_down_rounded,
                            ),
                            _KpiCard(
                              width: itemWidth,
                              label: 'Arus Kas Bersih',
                              value: CurrencyFormatter.formatCompact(net),
                              color: net >= 0
                                  ? AppTheme.primary
                                  : AppTheme.expense,
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                            _KpiCard(
                              width: itemWidth,
                              label: 'Rasio Tabungan',
                              value: '${savingsRate.toStringAsFixed(1)}%',
                              color: AppTheme.accent,
                              icon: Icons.savings_outlined,
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    if (state.transactions.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Center(
                          child: Text(
                            'Tambahkan transaksi untuk melihat grafik analisis.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _MonthlyBarChartCard(
                                monthlyStats: monthlyStats),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 5,
                            child: _CategoryDonutCard(
                                categoryStats: categoryStats),
                          ),
                        ],
                      )
                    else ...[
                      _MonthlyBarChartCard(monthlyStats: monthlyStats),
                      const SizedBox(height: 20),
                      _CategoryDonutCard(categoryStats: categoryStats),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final double width;
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _KpiCard({
    required this.width,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyBarChartCard extends StatelessWidget {
  final List<MonthlyStat> monthlyStats;

  const _MonthlyBarChartCard({required this.monthlyStats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Arus Kas Bulanan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Perbandingan pemasukan dan pengeluaran per bulan',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 280,
            child: SfCartesianChart(
              plotAreaBorderWidth: 0,
              legend: const Legend(
                isVisible: true,
                position: LegendPosition.bottom,
              ),
              tooltipBehavior: TooltipBehavior(enable: true),
              primaryXAxis: const CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
              ),
              primaryYAxis: NumericAxis(
                numberFormat: NumberFormat.compact(locale: 'id_ID'),
                axisLine: const AxisLine(width: 0),
              ),
              series: <CartesianSeries<MonthlyStat, String>>[
                ColumnSeries<MonthlyStat, String>(
                  name: 'Pemasukan',
                  dataSource: monthlyStats,
                  xValueMapper: (s, _) => s.month,
                  yValueMapper: (s, _) => s.income,
                  color: AppTheme.income,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                ),
                ColumnSeries<MonthlyStat, String>(
                  name: 'Pengeluaran',
                  dataSource: monthlyStats,
                  xValueMapper: (s, _) => s.month,
                  yValueMapper: (s, _) => s.expense,
                  color: AppTheme.expense,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDonutCard extends StatelessWidget {
  final List<CategoryStat> categoryStats;

  const _CategoryDonutCard({required this.categoryStats});

  static const List<Color> _palette = [
    Color(0xFF0F766E),
    Color(0xFFF59E0B),
    Color(0xFFF43F5E),
    Color(0xFF0284C7),
    Color(0xFF8B5CF6),
    Color(0xFF10B981),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Distribusi Pengeluaran',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Proporsi pengeluaran berdasarkan kategori',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          if (categoryStats.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'Belum ada data pengeluaran',
                  style: TextStyle(color: AppTheme.textMuted),
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 220,
              child: SfCircularChart(
                tooltipBehavior: TooltipBehavior(enable: true),
                series: <CircularSeries<CategoryStat, String>>[
                  DoughnutSeries<CategoryStat, String>(
                    dataSource: categoryStats,
                    xValueMapper: (c, _) => c.categoryName,
                    yValueMapper: (c, _) => c.total,
                    pointColorMapper: (_, i) => _palette[i % _palette.length],
                    innerRadius: '62%',
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      labelPosition: ChartDataLabelPosition.outside,
                    ),
                    dataLabelMapper: (c, _) =>
                        '${c.percentage.toStringAsFixed(0)}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...categoryStats.asMap().entries.map((entry) {
              final i = entry.key;
              final stat = entry.value;
              final color = _palette[i % _palette.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            stat.categoryName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(stat.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: (stat.percentage / 100).clamp(0.0, 1.0),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: AppTheme.surfaceVariant,
                      color: color,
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
}
