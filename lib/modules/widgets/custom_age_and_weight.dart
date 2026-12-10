part of './../../core/helpers/export_manager/export_manager.dart';

class CustomAgeAndWeightWidget extends StatelessWidget {
  const CustomAgeAndWeightWidget({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ChangeAgeAndWeightWidget(
            title: context.strings.age,
            value: '${cubit.state.age}',
            unit: context.strings.yearsUnit,
            onIncrement: cubit.incrementAge,
            onDecrement: cubit.decrementAge,
          ),
        ),
        SizedBox(width: AppSpacing.md.w),
        Expanded(
          child: ChangeAgeAndWeightWidget(
            title: context.strings.weight,
            value: AppUnitsFormatter.weightValue(
              cubit.state.weight,
              cubit.state.units,
            ),
            unit: AppUnitsFormatter.weightUnit(cubit.state.units),
            onIncrement: cubit.incrementWeight,
            onDecrement: cubit.decrementWeight,
          ),
        ),
      ],
    );
  }
}
