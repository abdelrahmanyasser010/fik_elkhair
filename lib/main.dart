import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'features/alkhair/data/demo_alkhair_repository.dart';
import 'features/alkhair/presentation/cubit/alkhair_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    BlocProvider(
      create: (_) => AlkhairCubit(DemoAlkhairRepository())..bootstrap(),
      child: const FeekAlkhairApp(),
    ),
  );
}
