import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/extensions/extensions.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../domain/entities/transaction.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/transaction_filter_chips.dart';
import '../widgets/quick_add_sheet.dart';

/// Pantalla principal de transacciones (Flujo)
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final summaryAsync = ref.watch(filteredTransactionSummaryProvider);
    final filter = ref.watch(transactionFilterProvider);

    // Listener para feedback de operaciones CRUD
    ref.listen<TransactionState>(transactionNotifierProvider, (prev, next) {
      if (!mounted) return;
      if (next.errorMessage != null && next.errorMessage != prev?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.error,
          ),
        );
        ref.read(transactionNotifierProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: _showSearch,
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: _showDatePicker,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider);
          ref.invalidate(filteredTransactionSummaryProvider);
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // 1. Summary Header
            SliverToBoxAdapter(
              child: summaryAsync.when(
                data: (result) => result.fold(
                  (failure) => const SizedBox.shrink(),
                  (summary) => _TransactionSummaryHeader(summary: summary),
                ),
                loading: () => const _SummaryHeaderSkeleton(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),

            // 2. Filter chips (pinned)
            SliverPersistentHeader(
              pinned: true,
              delegate: _FilterChipsDelegate(
                child: TransactionFilterChips(
                  filter: filter,
                  onFilterChanged: (newFilter) {
                    ref.read(transactionFilterProvider.notifier).state = newFilter;
                  },
                ),
              ),
            ),

            // 3. Transaction list (data/loading/error/empty)
            ...transactionsAsync.when(
              data: (result) => result.fold(
                (failure) => <Widget>[
                  SliverFillRemaining(
                    child: _ErrorWidget(
                      message: failure.displayMessage,
                      onRetry: () => ref.invalidate(transactionsProvider),
                    ),
                  ),
                ],
                (transactions) => transactions.isEmpty
                    ? <Widget>[
                        SliverFillRemaining(
                          child: _EmptyState(onCreateFirst: _showQuickAdd),
                        ),
                      ]
                    : _buildDateGroupedSlivers(transactions),
              ),
              loading: () => <Widget>[
                const SliverFillRemaining(child: _LoadingState()),
              ],
              error: (error, _) => <Widget>[
                SliverFillRemaining(
                  child: _ErrorWidget(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(transactionsProvider),
                  ),
                ),
              ],
            ),

            // 4. Bottom padding para FAB
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
        onPressed: _showQuickAdd,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo Movimiento'),
      ),
    );
  }

  // ───────────────────── Slivers agrupados por fecha ─────────────────────

  List<Widget> _buildDateGroupedSlivers(List<Transaction> transactions) {
    final grouped = _groupByDate(transactions);
    final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    final List<Widget> slivers = [];

    for (final date in dates) {
      final dayTransactions = grouped[date]!;
      final totalAmount = _calculateDayTotal(dayTransactions);

      // Date header
      slivers.add(SliverToBoxAdapter(
        child: TransactionDateHeader(date: date, totalAmount: totalAmount),
      ));

      // Transaction items for this date
      slivers.add(SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => SwipeableTransactionItem(
            transaction: dayTransactions[index],
            onTap: () => _showTransactionDetail(dayTransactions[index]),
            onDelete: () => _deleteTransaction(dayTransactions[index].id),
            onEdit: () => _editTransaction(dayTransactions[index]),
          ),
          childCount: dayTransactions.length,
        ),
      ));
    }

    return slivers;
  }

  Map<DateTime, List<Transaction>> _groupByDate(List<Transaction> transactions) {
    final Map<DateTime, List<Transaction>> grouped = {};

    for (final transaction in transactions) {
      final date = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );

      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(transaction);
    }

    return grouped;
  }

  double _calculateDayTotal(List<Transaction> transactions) {
    return transactions.fold(0.0, (sum, t) => sum + t.signedAmount);
  }

  // ───────────────────── Actions ─────────────────────

  void _showQuickAdd() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QuickAddSheet(),
    );
  }

  void _showSearch() {
    // TODO: Implementar búsqueda
  }

  void _showDatePicker() async {
    final filter = ref.read(transactionFilterProvider);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: filter.startDate != null && filter.endDate != null
          ? DateTimeRange(start: filter.startDate!, end: filter.endDate!)
          : null,
    );

    if (picked != null) {
      ref.read(transactionFilterProvider.notifier).state = filter.copyWith(
        startDate: picked.start,
        endDate: picked.end,
      );
    }
  }

  void _deleteTransaction(String id) async {
    final success = await ref.read(transactionNotifierProvider.notifier).delete(id);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transacción eliminada'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _editTransaction(Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickAddSheet(transaction: transaction),
    );
  }

  void _showTransactionDetail(Transaction transaction) {
    // TODO: Navegar a pantalla de detalle
  }
}

// ═══════════════════════════════════════════════════════════════════
// Summary Header
// ═══════════════════════════════════════════════════════════════════

class _TransactionSummaryHeader extends StatelessWidget {
  final TransactionSummary summary;

  const _TransactionSummaryHeader({required this.summary});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final balanceColor = summary.balance >= 0 ? AppTheme.success : AppTheme.error;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          // Hero row: Balance + indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Balance del Periodo',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      summary.balance.toSignedCurrency(),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: balanceColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  summary.balance >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: balanceColor,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Sub-metrics row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SummaryMetric(
                label: 'Ingresos',
                value: summary.totalIncome.toCurrency(),
                color: AppTheme.success,
              ),
              _SummaryMetric(
                label: 'Gastos',
                value: summary.totalExpense.toCurrency(),
                color: AppTheme.error,
              ),
              _SummaryMetric(
                label: 'Movimientos',
                value: '${summary.transactionCount}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _SummaryMetric({
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color ?? colors.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SummaryHeaderSkeleton extends StatelessWidget {
  const _SummaryHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: ShimmerBox(width: double.infinity, height: 140, borderRadius: 20),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// Filter chips pinned delegate
// ═══════════════════════════════════════════════════════════════════

class _FilterChipsDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _FilterChipsDelegate({required this.child});

  @override
  double get maxExtent => 100;

  @override
  double get minExtent => 100;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _FilterChipsDelegate oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════════════
// States: Empty, Loading, Error
// ═══════════════════════════════════════════════════════════════════

/// Estado vacío
class _EmptyState extends StatelessWidget {
  final VoidCallback? onCreateFirst;

  const _EmptyState({this.onCreateFirst});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_rounded,
              size: 80,
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Sin movimientos aún',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Registra tu primer gasto o ingreso\npara comenzar a ver tu flujo',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            if (onCreateFirst != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onCreateFirst,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Registrar movimiento'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Estado de carga con shimmer animado
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ShimmerGroup(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) => _SkeletonItem(colors: colors),
      ),
    );
  }
}

/// Skeleton item con shimmer animado (card style)
class _SkeletonItem extends StatelessWidget {
  final ColorScheme colors;

  const _SkeletonItem({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: const Row(
        children: [
          ShimmerPlaceholder(width: 44, height: 44, borderRadius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerPlaceholder(width: 150, height: 16),
                SizedBox(height: 6),
                ShimmerPlaceholder(width: 80, height: 12),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShimmerPlaceholder(width: 70, height: 20),
              SizedBox(height: 4),
              ShimmerPlaceholder(width: 50, height: 12),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget de error
class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppTheme.error.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              'No pudimos cargar tus datos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
