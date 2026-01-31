import 'package:flutter/material.dart';

import 'shimmer_box.dart';

/// Skeleton para una tarjeta de transacción
class TransactionItemSkeleton extends StatelessWidget {
  const TransactionItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Icono de categoría
          const ShimmerPlaceholder(
            width: 40,
            height: 40,
            borderRadius: 20,
          ),
          const SizedBox(width: 12),
          // Contenido
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerPlaceholder(
                  width: 120,
                  height: 14,
                  borderRadius: 4,
                ),
                const SizedBox(height: 6),
                ShimmerPlaceholder(
                  width: 80,
                  height: 12,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
          // Monto
          const ShimmerPlaceholder(
            width: 70,
            height: 16,
            borderRadius: 4,
          ),
        ],
      ),
    );
  }
}

/// Skeleton para una lista de transacciones
class TransactionListSkeleton extends StatelessWidget {
  final int itemCount;

  const TransactionListSkeleton({super.key, this.itemCount = 5});

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: itemCount,
        itemBuilder: (context, index) => const TransactionItemSkeleton(),
      ),
    );
  }
}

/// Skeleton para tarjetas de resumen del dashboard
class SummaryCardSkeleton extends StatelessWidget {
  const SummaryCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerPlaceholder(
            width: 60,
            height: 12,
            borderRadius: 4,
          ),
          const SizedBox(height: 8),
          const ShimmerPlaceholder(
            width: 100,
            height: 24,
            borderRadius: 4,
          ),
          const SizedBox(height: 12),
          ShimmerPlaceholder(
            width: 80,
            height: 10,
            borderRadius: 4,
          ),
        ],
      ),
    );
  }
}

/// Skeleton para el balance hero del home
class BalanceHeroSkeleton extends StatelessWidget {
  const BalanceHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          ShimmerPlaceholder(
            width: 100,
            height: 14,
            borderRadius: 4,
          ),
          SizedBox(height: 12),
          ShimmerPlaceholder(
            width: 160,
            height: 36,
            borderRadius: 8,
          ),
          SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  ShimmerPlaceholder(width: 60, height: 12, borderRadius: 4),
                  SizedBox(height: 4),
                  ShimmerPlaceholder(width: 80, height: 20, borderRadius: 4),
                ],
              ),
              Column(
                children: [
                  ShimmerPlaceholder(width: 60, height: 12, borderRadius: 4),
                  SizedBox(height: 4),
                  ShimmerPlaceholder(width: 80, height: 20, borderRadius: 4),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton para una tarjeta de meta/ahorro
class GoalCardSkeleton extends StatelessWidget {
  const GoalCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerPlaceholder(
                width: 40,
                height: 40,
                borderRadius: 8,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ShimmerPlaceholder(
                      width: 120,
                      height: 16,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 6),
                    ShimmerPlaceholder(
                      width: 80,
                      height: 12,
                      borderRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const ShimmerPlaceholder(
            width: double.infinity,
            height: 8,
            borderRadius: 4,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const ShimmerPlaceholder(width: 60, height: 12, borderRadius: 4),
              ShimmerPlaceholder(width: 40, height: 12, borderRadius: 4),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton para una lista de metas
class GoalListSkeleton extends StatelessWidget {
  final int itemCount;

  const GoalListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: itemCount,
        itemBuilder: (context, index) => const GoalCardSkeleton(),
      ),
    );
  }
}

/// Skeleton para una tarjeta de presupuesto
class BudgetCardSkeleton extends StatelessWidget {
  const BudgetCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const ShimmerPlaceholder(width: 100, height: 16, borderRadius: 4),
              ShimmerPlaceholder(width: 60, height: 16, borderRadius: 4),
            ],
          ),
          const SizedBox(height: 12),
          const ShimmerPlaceholder(
            width: double.infinity,
            height: 12,
            borderRadius: 6,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const ShimmerPlaceholder(width: 80, height: 12, borderRadius: 4),
              ShimmerPlaceholder(width: 80, height: 12, borderRadius: 4),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skeleton para la lista de presupuestos
class BudgetListSkeleton extends StatelessWidget {
  final int itemCount;

  const BudgetListSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: itemCount,
        itemBuilder: (context, index) => const BudgetCardSkeleton(),
      ),
    );
  }
}

/// Skeleton para el dashboard completo del home
class HomeDashboardSkeleton extends StatelessWidget {
  const HomeDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerGroup(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Hero
            const BalanceHeroSkeleton(),
            const SizedBox(height: 24),
            
            // Summary Cards
            const Row(
              children: [
                Expanded(child: SummaryCardSkeleton()),
                SizedBox(width: 12),
                Expanded(child: SummaryCardSkeleton()),
              ],
            ),
            const SizedBox(height: 24),
            
            // Recent Transactions Header
            const ShimmerPlaceholder(width: 150, height: 18, borderRadius: 4),
            const SizedBox(height: 12),
            
            // Transaction List
            ...List.generate(
              4,
              (index) => const TransactionItemSkeleton(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton genérico para tarjetas
class CardSkeleton extends StatelessWidget {
  final double height;
  
  const CardSkeleton({super.key, this.height = 100});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const ShimmerPlaceholder(
        width: double.infinity,
        height: double.infinity,
        borderRadius: 12,
      ),
    );
  }
}
