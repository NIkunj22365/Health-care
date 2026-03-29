import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';

class CalorieSummaryHeader extends StatelessWidget {
  const CalorieSummaryHeader({
    super.key,
    required this.goal,
    required this.consumed,
    required this.remaining,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  final int goal;
  final double consumed;
  final double remaining;
  final double protein;
  final double carbs;
  final double fats;

  @override
  Widget build(BuildContext context) {
    final progress = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: AppColors.divider,
                        color: AppColors.primary,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          consumed.round().toString(),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontSize: 26),
                        ),
                        Text(
                          'of $goal',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row(
                      context,
                      Icons.local_fire_department_outlined,
                      'Consumed',
                      '${consumed.round()} kcal',
                    ),
                    const SizedBox(height: 8),
                    _row(
                      context,
                      Icons.flag_outlined,
                      'Remaining',
                      '${remaining.round()} kcal',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _chip('P ${protein.round()}g', AppColors.protein),
                        _chip('C ${carbs.round()}g', AppColors.carbs),
                        _chip('F ${fats.round()}g', AppColors.fats),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String val) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const Spacer(),
        Text(
          val,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }

  Widget _chip(String text, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: c.withValues(alpha: 0.95),
        ),
      ),
    );
  }
}
