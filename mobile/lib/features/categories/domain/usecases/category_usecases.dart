import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

/// Obtiene todas las categorías
class GetCategories {
  final CategoryRepository _repository;

  GetCategories(this._repository);

  Future<Either<Failure, List<Category>>> call({
    CategoryType? type,
    bool includeInactive = false,
  }) {
    return _repository.getCategories(
      type: type,
      includeInactive: includeInactive,
    );
  }
}

/// Obtiene una categoría por ID
class GetCategoryById {
  final CategoryRepository _repository;

  GetCategoryById(this._repository);

  Future<Either<Failure, Category?>> call(String id) {
    return _repository.getCategoryById(id);
  }
}

/// Crea una nueva categoría
class CreateCategory {
  final CategoryRepository _repository;

  CreateCategory(this._repository);

  Future<Either<Failure, Category>> call(Category category) {
    return _repository.createCategory(category);
  }
}

/// Actualiza una categoría existente
class UpdateCategory {
  final CategoryRepository _repository;

  UpdateCategory(this._repository);

  Future<Either<Failure, Category>> call(Category category) {
    return _repository.updateCategory(category);
  }
}

/// Elimina una categoría
class DeleteCategory {
  final CategoryRepository _repository;

  DeleteCategory(this._repository);

  Future<Either<Failure, void>> call(String id) {
    return _repository.deleteCategory(id);
  }
}

/// Observa cambios en las categorías
class WatchCategories {
  final CategoryRepository _repository;

  WatchCategories(this._repository);

  Stream<Either<Failure, List<Category>>> call({CategoryType? type}) {
    return _repository.watchCategories(type: type);
  }
}
