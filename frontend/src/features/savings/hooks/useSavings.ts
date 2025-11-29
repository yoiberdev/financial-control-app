import { useState, useEffect, useCallback } from 'react';
import type { SavingGoal, CreateSavingGoalDto, UpdateSavingGoalDto } from '../types/saving.types';
import { savingService } from '../services/saving.service';

export const useSavings = () => {
  const [savings, setSavings] = useState<SavingGoal[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchSavings = useCallback(async () => {
    try {
      setLoading(true);
      const data = await savingService.getAll();
      setSavings(data);
      setError(null);
    } catch (err) {
      setError('Error al cargar las metas de ahorro');
      console.error(err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchSavings();
  }, [fetchSavings]);

  const addSavingGoal = async (data: CreateSavingGoalDto) => {
    try {
      const newGoal = await savingService.create(data);
      setSavings(prev => [newGoal, ...prev]);
      return newGoal;
    } catch (err) {
      setError('Error al crear la meta de ahorro');
      throw err;
    }
  };

  const updateSavingGoal = async (id: string, data: UpdateSavingGoalDto) => {
    try {
      const updatedGoal = await savingService.update(id, data);
      setSavings(prev => prev.map(goal => (goal.id === id ? updatedGoal : goal)));
      return updatedGoal;
    } catch (err) {
      setError('Error al actualizar la meta de ahorro');
      throw err;
    }
  };

  const removeSavingGoal = async (id: string) => {
    try {
      await savingService.delete(id);
      setSavings(prev => prev.filter(goal => goal.id !== id));
    } catch (err) {
      setError('Error al eliminar la meta de ahorro');
      throw err;
    }
  };

  return {
    savings,
    loading,
    error,
    addSavingGoal,
    updateSavingGoal,
    removeSavingGoal,
    refreshSavings: fetchSavings,
  };
};
