import 'package:finance/core/theme/app_colors.dart';
import 'package:finance/features/dashboard/data/models/transaction_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ExpensePieChart extends StatelessWidget {
  final List<TransactionModel> transactions;

  const ExpensePieChart({super.key, required this.transactions});

  @override
  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            "No data to display",
            style: GoogleFonts.inter(
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ),
      );
    }

    final expenseTransactions =
        transactions.where((t) => t.type == TransactionType.expense).toList();

    if (expenseTransactions.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            "No expenses documented yet",
            style: GoogleFonts.inter(
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ),
      );
    }

    // Group by category
    final Map<String, double> categoryTotals = {};
    for (var t in expenseTransactions) {
      categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
    }

    final totalExpense =
        categoryTotals.values.fold(0.0, (sum, val) => sum + val);

    // Sort keys
    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    Color getColor(int index) {
      const colors = [
        Color(0xFF2962FF), // Primary
        Color(0xFF00E676), // Secondary
        Color(0xFFFF6D00), // Tertiary
        Color(0xFFFFD600), // Yellow
        Color(0xFFAA00FF), // Purple
        Color(0xFF00B0FF), // Light Blue
        Color(0xFFFF1744), // Red
      ];
      return colors[index % colors.length];
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: entries
                      .asMap()
                      .map((index, entry) {
                        final isLarge = index == 0;
                        final value = entry.value;
                        final percentage =
                            (value / totalExpense * 100).toStringAsFixed(0);

                        return MapEntry(
                            index,
                            PieChartSectionData(
                              color: getColor(index),
                              value: value,
                              title: '$percentage%',
                              radius: isLarge ? 50 : 40,
                              titleStyle: GoogleFonts.inter(
                                fontSize: isLarge ? 14 : 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ));
                      })
                      .values
                      .toList(),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Total",
                    style: GoogleFonts.inter(
                        fontSize: 12, color: theme.textTheme.bodyMedium?.color),
                  ),
                  Text(
                    "\$${totalExpense.toStringAsFixed(0)}",
                    style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.displayMedium?.color),
                  ),
                ],
              )
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Legend
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final entry = entries[index];
            final color = getColor(index);
            final percentage =
                (entry.value / totalExpense * 100).toStringAsFixed(1);

            return Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entry.key, // Category Name
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w500,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ),
                Text(
                  "$percentage%",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "\$${entry.value.toStringAsFixed(0)}",
                  style: GoogleFonts.inter(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
