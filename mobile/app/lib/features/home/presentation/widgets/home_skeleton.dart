import 'package:material_ui/material_ui.dart';

import 'package:flutter_app/common_components/common_card.dart';
import 'package:flutter_app/common_components/common_skeleton.dart';
import 'package:flutter_app/core/constants/app_size.dart';

/// Budget card placeholder while the first load runs (`Home.tsx`).
class HomeBudgetSkeleton extends StatelessWidget {
  const HomeBudgetSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const CommonSkeleton(
    height: AppSize.height_140,
    radius: AppSize.radius_24,
  );
}

/// Placeholder rows while the first load runs (`Home.tsx`).
class HomeTransactionsSkeleton extends StatelessWidget {
  const HomeTransactionsSkeleton({super.key});

  static const int _rowCount = 4;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CommonCard(
          isNested: true,
          child: Column(
            children: [
              for (var index = 0; index < _rowCount; index++)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSize.padding_8),
                  child: Row(
                    children: [
                      CommonSkeleton(
                        width: AppSize.width_40,
                        height: AppSize.height_40,
                        radius: AppSize.radius_full,
                      ),
                      SizedBox(width: AppSize.space_12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommonSkeleton(
                              width: AppSize.width_128,
                              height: AppSize.height_12,
                            ),
                            SizedBox(height: AppSize.space_8),
                            CommonSkeleton(
                              width: AppSize.width_64,
                              height: AppSize.height_8,
                            ),
                          ],
                        ),
                      ),
                      CommonSkeleton(
                        width: AppSize.width_64,
                        height: AppSize.height_12,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
