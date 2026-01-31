/// Barrel file principal para el módulo de goals (metas de ahorro)
library;

// Domain
export 'domain/entities/goal.dart';
export 'domain/repositories/goal_repository.dart';
export 'domain/usecases/usecases.dart';

// Data
export 'data/models/goal_dto.dart';
export 'data/models/goal_hive_model.dart';
export 'data/datasources/goal_local_datasource.dart';
export 'data/datasources/goal_remote_datasource.dart';
export 'data/repositories/goal_repository_impl.dart';

// Presentation
export 'presentation/providers/goals_provider.dart';
export 'presentation/screens/goals_screen.dart';
export 'presentation/screens/create_goal_sheet.dart';
export 'presentation/widgets/goal_card.dart';
export 'presentation/widgets/goal_progress_bar.dart';
export 'presentation/widgets/deposit_sheet.dart';
