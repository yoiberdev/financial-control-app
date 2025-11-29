import { api, type ApiResponse } from '../../../lib/axios';
import type { Income, CreateIncomeDto, UpdateIncomeDto } from '../types/income.types';

export const incomeService = {
  async getIncomes(): Promise<Income[]> {
    const response = await api.get<ApiResponse<Income[]>>('/incomes');
    return response.data.data;
  },

  async createIncome(income: CreateIncomeDto): Promise<Income> {
    const response = await api.post<ApiResponse<Income>>('/incomes', income);
    return response.data.data;
  },

  async updateIncome(id: string, income: UpdateIncomeDto): Promise<Income> {
    const response = await api.patch<ApiResponse<Income>>(`/incomes/${id}`, income);
    return response.data.data;
  },

  async deleteIncome(id: string): Promise<void> {
    await api.delete<ApiResponse<void>>(`/incomes/${id}`);
  },

  async getRecurringIncomes(): Promise<Income[]> {
    const response = await api.get<ApiResponse<Income[]>>('/incomes/recurring');
    return response.data.data;
  },

  async stopRecurringIncome(id: string): Promise<Income> {
    const response = await api.patch<ApiResponse<Income>>(`/incomes/${id}/stop-recurring`);
    return response.data.data;
  },
};
