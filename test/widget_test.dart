import 'package:feek_alkhair/app.dart';
import 'package:feek_alkhair/features/alkhair/data/demo_alkhair_repository.dart';
import 'package:feek_alkhair/features/alkhair/presentation/cubit/alkhair_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Feek Alkhair app starts', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AlkhairCubit(DemoAlkhairRepository())..bootstrap(),
        child: const FeekAlkhairApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('تخطي'), findsOneWidget);
  });
}
