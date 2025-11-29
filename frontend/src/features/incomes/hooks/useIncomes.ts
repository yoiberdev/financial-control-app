import { useState, useEffect, useCallback } from 'react';
import { incomeService } from '../services/income.service';
import type { Income, CreateIncomeDto } from '../types/income.types';

export const useIncomes = () => {
  const [incomes, setIncomes] = useState<Income[]>([]);
  const [recurringIncomes, setRecurringIncomes] = useState<Income[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchIncomes = useCallback(async () => {
    try {
      setLoading(true);
      const [incomesData, recurringData] = await Promise.all([
        incomeService.getIncomes(),
        incomeService.getRecurringIncomes(),
      ]);
      setIncomes(incomesData);
      setRecurringIncomes(recurringData);
      setError(null);
    } catch (err) {
      setError('Error al cargar los ingresos.');
      console.error(err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchIncomes();
  }, [fetchIncomes]);

  const addIncome = async (incomeData: CreateIncomeDto) => {
    try {
      const newIncome = await incomeService.createIncome(incomeData);
      setIncomes((prev) => [newIncome, ...prev]);
      if (incomeData.isRecurring) {
        const recurringData = await incomeService.getRecurringIncomes();
        setRecurringIncomes(recurringData);
      }
      return true;
    } catch (err) {
      console.error(err);
      return false;
    }
  };

  const removeIncome = async (id: string) => {
    try {
      await incomeService.deleteIncome(id);
      setIncomes((prev) => prev.filter((i) => i.id !== id));
      return true;
    } catch (err) {
      console.error(err);
      return false;
    }
  };

  return {
    incomes,
    recurringIncomes,
    loading,
    error,
    addIncome,
    removeIncome,
    refreshIncomes: fetchIncomes,
    getRecurringIncomes: incomeService.getRecurringIncomes,
    stopRecurrence: async (id: string) => {
      try {
        await incomeService.stopRecurringIncome(id);
        await fetchIncomes();
        return true;
      } catch (err) {
        console.error(err);
        return false;
      }
    },
  };
};
