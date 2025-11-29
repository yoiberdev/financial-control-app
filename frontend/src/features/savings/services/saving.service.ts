import { api, type ApiResponse } from '../../../lib/axios';
import type { SavingGoal, CreateSavingGoalDto, UpdateSavingGoalDto } from '../types/saving.types';

export const savingService = {
  getAll: async (): Promise<SavingGoal[]> => {
    const response = await api.get<ApiResponse<SavingGoal[]>>('/savings');
    return response.data.data;
  },

  create: async (data: CreateSavingGoalDto): Promise<SavingGoal> => {
    const response = await api.post<ApiResponse<SavingGoal>>('/savings', data);
    return response.data.data;
  },

  update: async (id: string, data: UpdateSavingGoalDto): Promise<SavingGoal> => {
    const response = await api.patch<ApiResponse<SavingGoal>>(`/savings/${id}`, data);
    return response.data.data;
  },

  delete: async (id: string): Promise<void> => {
    await api.delete(`/savings/${id}`);
  },
};
