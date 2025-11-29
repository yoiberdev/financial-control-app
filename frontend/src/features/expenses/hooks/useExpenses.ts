import { useState, useEffect, useCallback } from 'react';
import { expenseService } from '../services/expense.service';
import type { Expense, CreateExpenseDto } from '../types/expense.types';

export const useExpenses = () => {
  const [expenses, setExpenses] = useState<Expense[]>([]);
  const [recurringExpenses, setRecurringExpenses] = useState<Expense[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchExpenses = useCallback(async () => {
    try {
      setLoading(true);
      const [expensesData, recurringData] = await Promise.all([
        expenseService.getExpenses(),
        expenseService.getRecurringExpenses(),
      ]);
      setExpenses(expensesData);
      setRecurringExpenses(recurringData);
      setError(null);
    } catch (err) {
      setError('Error al cargar los gastos. Asegúrate de que el backend esté funcionando.');
      console.error(err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchExpenses();
  }, [fetchExpenses]);

  const addExpense = async (expenseData: CreateExpenseDto) => {
    try {
      const newExpense = await expenseService.createExpense(expenseData);
      setExpenses((prev) => [newExpense, ...prev]);
      // Si es recurrente, recargar la lista de recurrentes
      if (expenseData.isRecurring) {
        const recurringData = await expenseService.getRecurringExpenses();
        setRecurringExpenses(recurringData);
      }
      return true;
    } catch (err) {
      console.error(err);
      return false;
    }
  };

  const removeExpense = async (id: string) => {
    try {
      await expenseService.deleteExpense(id);
      setExpenses((prev) => prev.filter((e) => e.id !== id));
      return true;
    } catch (err) {
      console.error(err);
      return false;
    }
  };

  const totalExpenses = expenses.reduce((sum, expense) => sum + Number(expense.amount), 0);

  return {
    expenses,
    recurringExpenses,
    loading,
    error,
    totalExpenses,
    addExpense,
    removeExpense,
    refreshExpenses: fetchExpenses,
    getRecurringExpenses: expenseService.getRecurringExpenses,
    stopRecurrence: async (id: string) => {
      try {
        await expenseService.stopRecurringExpense(id);
        await fetchExpenses(); // Recargar ambas listas
        return true;
      } catch (err) {
        console.error(err);
        return false;
      }
    },
  };
};
