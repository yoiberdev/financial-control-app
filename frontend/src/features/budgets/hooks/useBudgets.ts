import { useState, useEffect, useCallback } from 'react';
import { budgetService } from '../services/budget.service';
import type { Budget, CreateBudgetDto } from '../types/budget.types';

export const useBudgets = () => {
  const [budgets, setBudgets] = useState<Budget[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchBudgets = useCallback(async () => {
    try {
      setLoading(true);
      const data = await budgetService.getBudgets();
      setBudgets(data);
      setError(null);
    } catch (err) {
      setError('Error al cargar los presupuestos.');
      console.error(err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchBudgets();
  }, [fetchBudgets]);

  const addBudget = async (budgetData: CreateBudgetDto) => {
    try {
      const newBudget = await budgetService.createBudget(budgetData);
      setBudgets((prev) => [...prev, newBudget]);
      return true;
    } catch (err) {
      console.error(err);
      return false;
    }
  };

  const removeBudget = async (id: string) => {
    try {
      await budgetService.deleteBudget(id);
      setBudgets((prev) => prev.filter((b) => b.id !== id));
      return true;
    } catch (err) {
      console.error(err);
      return false;
    }
  };

  return {
    budgets,
    loading,
    error,
    addBudget,
    removeBudget,
    refreshBudgets: fetchBudgets,
  };
};
