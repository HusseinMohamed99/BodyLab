part of './../../core/helpers/export_manager/export_manager.dart';

class CustomGenderWidget extends StatelessWidget {
  const CustomGenderWidget({super.key, required this.cubit});

  final BodyCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SelectGenderWidget(
            isSelected: cubit.state.isMale,
            image: Assets.imagesMale,
            title: context.strings.male,
            onTap: () => cubit.changeGender(true),
          ),
        ),
        SizedBox(width: AppSpacing.md.w),
        Expanded(
          child: SelectGenderWidget(
            isSelected: !cubit.state.isMale,
            image: Assets.imagesFemale,
            title: context.strings.female,
            onTap: () => cubit.changeGender(false),
          ),
        ),
      ],
    );
  }
}
