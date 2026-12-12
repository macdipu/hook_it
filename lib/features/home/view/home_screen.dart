import 'package:material_ui/material_ui.dart';

/// Home screen. Play, Shop and Settings buttons arrive with their routes (M5).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(
            'Hook It',
            key: const Key('home_title'),
            style: Theme.of(context).textTheme.displayMedium,
          ),
        ),
      ),
    );
  }
}
