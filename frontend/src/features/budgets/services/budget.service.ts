import { api, type ApiResponse } from '../../../lib/axios';
import type { Budget, CreateBudgetDto, UpdateBudgetDto } from '../types/budget.types';

export const budgetService = {
  async getBudgets(): Promise<Budget[]> {
    const response = await api.get<ApiResponse<Budget[]>>('/budgets');
    return response.data.data;
  },

  async createBudget(budget: CreateBudgetDto): Promise<Budget> {
    const response = await api.post<ApiResponse<Budget>>('/budgets', budget);
    return response.data.data;
  },

  async updateBudget(id: string, budget: UpdateBudgetDto): Promise<Budget> {
    const response = await api.patch<ApiResponse<Budget>>(`/budgets/${id}`, budget);
    return response.data.data;
  },

  async deleteBudget(id: string): Promise<void> {
    await api.delete<ApiResponse<void>>(`/budgets/${id}`);
  },
};
