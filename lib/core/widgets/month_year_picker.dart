import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class MonthYearPicker {
  static Future<String?> show(
    BuildContext context, {
    String? initialIsoDate, // "yyyy-MM"
  }) async {
    DateTime initialDate = DateTime.now();
    if (initialIsoDate != null && initialIsoDate.isNotEmpty) {
      try {
        final parts = initialIsoDate.split('-');
        if (parts.length == 2) {
          initialDate = DateTime(int.parse(parts[0]), int.parse(parts[1]));
        }
      } catch (_) {}
    }

    int selectedYear = initialDate.year;
    int selectedMonth = initialDate.month;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final currentYear = DateTime.now().year;
            final years = List<int>.generate(50, (i) => currentYear - i);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select Month & Year 📅',
                        style: AppTypography.titleLarge(isDark: isDark),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Month Selector
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Month',
                              style: AppTypography.caption(isDark: isDark),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                ),
                              ),
                              child: DropdownButton<int>(
                                value: selectedMonth,
                                isExpanded: true,
                                underline: const SizedBox(),
                                items: List.generate(12, (index) {
                                  final monthNum = index + 1;
                                  final monthName = DateFormat('MMMM').format(DateTime(2024, monthNum));
                                  return DropdownMenuItem(
                                    value: monthNum,
                                    child: Text(
                                      monthName,
                                      style: AppTypography.bodyLarge(isDark: isDark),
                                    ),
                                  );
                                }),
                                onChanged: (val) {
                                  if (val != null) setState(() => selectedMonth = val);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Year Selector
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Year',
                              style: AppTypography.caption(isDark: isDark),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                ),
                              ),
                              child: DropdownButton<int>(
                                value: selectedYear,
                                isExpanded: true,
                                underline: const SizedBox(),
                                items: years.map((y) {
                                  return DropdownMenuItem(
                                    value: y,
                                    child: Text(
                                      '$y',
                                      style: AppTypography.bodyLarge(isDark: isDark),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => selectedYear = val);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        final mStr = selectedMonth.toString().padLeft(2, '0');
                        final isoDate = '$selectedYear-$mStr';
                        Navigator.pop(context, isoDate);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondaryGold,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Set Date',
                        style: AppTypography.buttonText(color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    return result;
  }
}
