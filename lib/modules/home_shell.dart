part of './../core/helpers/export_manager/export_manager.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, this.initialIndex = 0});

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
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const <Widget>[
          BodyScreen(),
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
          currentIndex: _currentIndex,
          onTap: (int index) {
            if (index == _currentIndex) {
              return;
            }
            setState(() {
              _currentIndex = index;
            });
          },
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
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.monitor_heart_outlined),
              activeIcon: Icon(Icons.monitor_heart_rounded),
              label: 'Check',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              activeIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }
}
