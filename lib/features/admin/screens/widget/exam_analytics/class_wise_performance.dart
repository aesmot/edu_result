import 'package:material_ui/material_ui.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/constant/app_spacing.dart';

/// Displays class-wise examination performance using vertical column bars.
class ClassWisePerformance extends StatelessWidget {
  final List<ClassPerformanceData> classes;

  const ClassWisePerformance({
    super.key,
    required this.classes,
  });

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) {
      return const _EmptyPerformanceState();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Class-wise Pass Rate',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Vertical Bar Chart Area
          SizedBox(
            height: 125,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Y-axis percentage labels (100% -> 0%)
                const _YAxisLabels(),
                const SizedBox(width: 8),

                // Bars + gridlines + X-axis labels
                Expanded(
                  child: _ChartPlotArea(classes: classes),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Holds the calculated result statistics for one class.
class ClassPerformanceData {
  final String className;
  final int totalStudents;
  final int passedStudents;

  const ClassPerformanceData({
    required this.className,
    required this.totalStudents,
    required this.passedStudents,
  });

  double get passRate {
    if (totalStudents <= 0) return 0;

    return (passedStudents / totalStudents * 100).clamp(0.0, 100.0);
  }

  /// Extracts short label like "1", "2" ... "10" from "Class 1", "Class 10", etc.
  String get shortLabel {
    final match = RegExp(r'\d+').firstMatch(className);
    if (match != null) {
      return match.group(0)!;
    }
    return className;
  }
}

/// Renders vertical percentage labels on the left axis.
class _YAxisLabels extends StatelessWidget {
  const _YAxisLabels();

  @override
  Widget build(BuildContext context) {
    const labels = ['100%', '75%', '50%', '25%', '0%'];

    return Padding(
      // Matches top percentage text space and bottom X-axis label space
      padding: const EdgeInsets.only(top: 14, bottom: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: labels
            .map(
              (text) => Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        )
            .toList(),
      ),
    );
  }
}

/// Renders horizontal gridlines, vertical bars, top percentages, and class labels.
class _ChartPlotArea extends StatelessWidget {
  final List<ClassPerformanceData> classes;

  const _ChartPlotArea({required this.classes});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double topLabelHeight = 18;
        const double bottomAxisHeight = 22;
        final double plotHeight =
        (constraints.maxHeight - topLabelHeight - bottomAxisHeight)
            .clamp(60.0, double.infinity);
        /////
        final double barWidth = constraints.maxWidth < 400 ? 12 : 26;

        return Column(
          children: [
            SizedBox(
              height: topLabelHeight + plotHeight,
              child: Stack(
                children: [
                  // Subtle horizontal gridlines across the plot height
                  Positioned(
                    top: topLabelHeight,
                    left: 0,
                    right: 0,
                    height: plotHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(5, (index) {
                        final bool isBaseLine = index == 4;
                        return Container(
                          height: 1,
                          width: double.infinity,
                          color: isBaseLine
                              ? AppColors.border
                              : AppColors.border.withValues(alpha: 0.45),
                        );
                      }),
                    ),
                  ),

                  // Vertical bars with percentage label above each bar
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: classes.map((item) {
                        final double rate = item.passRate;
                        final double fraction = (rate / 100).clamp(0.0, 1.0);
                        final double barHeight =
                        (plotHeight * fraction).clamp(4.0, plotHeight);

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${rate.round()}%',
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  height: barHeight,
                                  width: barWidth,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        AppColors.primary,
                                        AppColors.gradientEnd,
                                      ],
                                    ),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            // X-axis class numbers (1 to 10)
            SizedBox(
              height: bottomAxisHeight,
              child: Row(
                children: classes.map((item) {
                  return Expanded(
                    child: Text(
                      constraints.maxWidth < 400
                          ? ''
                          : 'Class ${item.shortLabel}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Displays a message when no class performance data is available.
class _EmptyPerformanceState extends StatelessWidget {
  const _EmptyPerformanceState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: Text(
          'No class performance data available.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}