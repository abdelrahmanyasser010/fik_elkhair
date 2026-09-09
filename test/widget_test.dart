import 'package:fi_alkhair/app.dart';
import 'package:fi_alkhair/features/alkhair/data/mock_alkhair_repository.dart';
import 'package:fi_alkhair/features/alkhair/presentation/cubit/alkhair_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Fi Alkhair app starts', (tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AlkhairCubit(MockAlkhairRepository())..bootstrap(),
        child: const FiAlkhairApp(),
      ),
    );
    expect(find.text('فيك الخير'), findsOneWidget);
  });
}
