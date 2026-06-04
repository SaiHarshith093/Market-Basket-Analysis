import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/association_rule.dart';

class RuleCard extends StatelessWidget {
  final AssociationRule rule;
  final int rank;

  const RuleCard({
    super.key,
    required this.rule,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(AppConstants.primaryColor).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      color: Color(AppConstants.primaryColor),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const Spacer(),
                _buildConfidenceChip(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              rule.description,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildMetricChip(
                  'Support',
                  '${(rule.support * 100).toStringAsFixed(1)}%',
                  const Color(AppConstants.primaryColor),
                ),
                const SizedBox(width: 8),
                _buildMetricChip(
                  'Confidence',
                  '${(rule.confidence * 100).toStringAsFixed(1)}%',
                  const Color(AppConstants.secondaryColor),
                ),
                const SizedBox(width: 8),
                _buildMetricChip(
                  'Lift',
                  rule.lift.toStringAsFixed(2),
                  rule.lift > 1.0 
                      ? const Color(AppConstants.successColor)
                      : const Color(AppConstants.warningColor),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  size: 16,
                  color: rule.lift > 1.0 ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  rule.lift > 1.0 
                      ? 'Positive association'
                      : 'Negative association',
                  style: TextStyle(
                    fontSize: 12,
                    color: rule.lift > 1.0 ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceChip() {
    Color color;
    if (rule.confidence >= 0.8) {
      color = const Color(AppConstants.successColor);
    } else if (rule.confidence >= 0.6) {
      color = const Color(AppConstants.warningColor);
    } else {
      color = const Color(AppConstants.errorColor);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '${(rule.confidence * 100).toInt()}%',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildMetricChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
