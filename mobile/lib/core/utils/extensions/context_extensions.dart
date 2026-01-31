import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../router/routes.dart';

/// Extensiones para BuildContext
extension ContextX on BuildContext {
  // ═══════════════════════════════════════════════════════════════════
  // THEME
  // ═══════════════════════════════════════════════════════════════════

  /// ThemeData actual
  ThemeData get theme => Theme.of(this);

  /// ColorScheme actual
  ColorScheme get colorScheme => theme.colorScheme;

  /// TextTheme actual
  TextTheme get textTheme => theme.textTheme;

  /// Es tema oscuro?
  bool get isDarkMode => theme.brightness == Brightness.dark;

  // ═══════════════════════════════════════════════════════════════════
  // MEDIA QUERY
  // ═══════════════════════════════════════════════════════════════════

  /// MediaQueryData
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Tamaño de pantalla
  Size get screenSize => mediaQuery.size;

  /// Ancho de pantalla
  double get screenWidth => screenSize.width;

  /// Alto de pantalla
  double get screenHeight => screenSize.height;

  /// Padding seguro (notch, etc)
  EdgeInsets get safePadding => mediaQuery.padding;

  /// Es pantalla pequeña (< 360)
  bool get isSmallScreen => screenWidth < 360;

  /// Es tablet (> 600)
  bool get isTablet => screenWidth > 600;

  // ═══════════════════════════════════════════════════════════════════
  // NAVIGATION
  // ═══════════════════════════════════════════════════════════════════

  /// Navegar a transacción
  void goToTransaction(String id) {
    push(Routes.transactionDetailPath(id));
  }

  /// Navegar a meta
  void goToGoal(String id) {
    push(Routes.goalDetailPath(id));
  }

  /// Abrir quick add
  void openQuickAdd() {
    push(Routes.quickAdd);
  }

  /// Abrir proyecciones
  void openProjections() {
    push(Routes.projections);
  }

  /// Abrir presupuestos
  void openBudgets() {
    push(Routes.budgets);
  }

  /// Abrir categorías
  void openCategories() {
    push(Routes.categories);
  }

  /// Abrir recurrentes
  void openRecurring() {
    push(Routes.recurring);
  }

  // ═══════════════════════════════════════════════════════════════════
  // SNACKBARS
  // ═══════════════════════════════════════════════════════════════════

  /// Mostrar snackbar de éxito
  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  /// Mostrar snackbar de error
  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  /// Mostrar snackbar informativo
  void showInfoSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // DIALOGS
  // ═══════════════════════════════════════════════════════════════════

  /// Mostrar diálogo de confirmación
  Future<bool> showConfirmDialog({
    required String title,
    required String message,
    String confirmText = 'Confirmar',
    String cancelText = 'Cancelar',
    bool isDestructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: this,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDestructive
                ? TextButton.styleFrom(foregroundColor: Colors.red)
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Mostrar bottom sheet
  Future<T?> showAppBottomSheet<T>({
    required Widget child,
    bool isDismissible = true,
    bool enableDrag = true,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: this,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: child,
      ),
    );
  }
}
