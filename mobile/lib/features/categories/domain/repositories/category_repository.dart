import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/category.dart';

/// Repositorio abstracto para categorías
/// 
/// Define el contrato para operaciones CRUD de categorías.
/// Implementado por CategoryRepositoryImpl en la capa de datos.
abstract class CategoryRepository {
  /// Obtiene todas las categorías
  Future<Either<Failure, List<Category>>> getCategories({
    CategoryType? type,
    bool includeInactive = false,
  });

  /// Obtiene una categoría por su ID
  Future<Either<Failure, Category?>> getCategoryById(String id);

  /// Obtiene una categoría por su nombre
  Future<Either<Failure, Category?>> getCategoryByName(String name);

  /// Crea una nueva categoría
  Future<Either<Failure, Category>> createCategory(Category category);

  /// Actualiza una categoría existente
  Future<Either<Failure, Category>> updateCategory(Category category);

  /// Elimina una categoría (soft delete si tiene transacciones asociadas)
  Future<Either<Failure, void>> deleteCategory(String id);

  /// Obtiene las categorías por defecto del sistema
  Future<Either<Failure, List<Category>>> getDefaultCategories();

  /// Stream reactivo de categorías
  Stream<Either<Failure, List<Category>>> watchCategories({
    CategoryType? type,
  });
}

/// Parámetros para crear una categoría
class CreateCategoryParams {
  final String name;
  final int colorValue;
  final int? iconCodePoint;
  final String? iconFontFamily;
  final CategoryType type;

  const CreateCategoryParams({
    required this.name,
    required this.colorValue,
    this.iconCodePoint,
    this.iconFontFamily,
    this.type = CategoryType.expense,
  });
}

/// Parámetros para actualizar una categoría
class UpdateCategoryParams {
  final String id;
  final String? name;
  final int? colorValue;
  final int? iconCodePoint;
  final String? iconFontFamily;
  final CategoryType? type;
  final bool? isActive;

  const UpdateCategoryParams({
    required this.id,
    this.name,
    this.colorValue,
    this.iconCodePoint,
    this.iconFontFamily,
    this.type,
    this.isActive,
  });
}
