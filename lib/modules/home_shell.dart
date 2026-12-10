part of './../core/helpers/export_manager/export_manager.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  static final ValueNotifier<int> tabNotifier = ValueNotifier<int>(0);

  static void selectTab(int index) {
    tabNotifier.value = index.clamp(0, 2);
  }

  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BodyCubit>(
      create: (BuildContext context) => BodyCubit(),
      child: _HomeShellView(initialIndex: initialIndex),
    );
  }
}

class _HomeShellView extends StatefulWidget {
  const _HomeShellView({required this.initialIndex});

  final int initialIndex;

  @override
  State<_HomeShellView> createState() => _HomeShellViewState();
}

class _HomeShellViewState extends State<_HomeShellView> {
  @override
  void initState() {
    super.initState();
    HomeShell.selectTab(widget.initialIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(maybeShowPrivacyPrompt(context));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LanguageScope(
      builder: (BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: HomeShell.tabNotifier,
        builder: (BuildContext context, int currentIndex, Widget? child) {
          return Scaffold(
            body: IndexedStack(
              index: currentIndex,
              children: const <Widget>[
                BodyScreen(),
                WaterScreen(),
                HistoryScreen(),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: ColorManager.surfaceSubtleColor,
                border: Border(
                  top: BorderSide(color: ColorManager.cardBorderColor),
                ),
              ),
              child: BottomNavigationBar(
                currentIndex: currentIndex,
                onTap: HomeShell.selectTab,
                backgroundColor: ColorManager.surfaceSubtleColor,
                selectedItemColor: ColorManager.limeColor,
                unselectedItemColor: ColorManager.mutedColor,
                selectedLabelStyle: AppTextStyles.caption(
                  context,
                  color: ColorManager.limeColor,
                ).copyWith(fontWeight: FontWeight.w700),
                unselectedLabelStyle: AppTextStyles.caption(context),
                type: BottomNavigationBarType.fixed,
                elevation: 0,
                items: <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.monitor_heart_outlined),
                    activeIcon: const Icon(Icons.monitor_heart_rounded),
                    label: context.strings.checkTab,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.water_drop_outlined),
                    activeIcon: const Icon(Icons.water_drop_rounded),
                    label: context.strings.waterTab,
                  ),
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.history_rounded),
                    activeIcon: const Icon(Icons.history_rounded),
                    label: context.strings.historyTab,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
