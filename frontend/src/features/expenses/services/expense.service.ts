import { api, type ApiResponse } from '../../../lib/axios';
import type { Expense, CreateExpenseDto, UpdateExpenseDto } from '../types/expense.types';

export const expenseService = {
  async getExpenses(): Promise<Expense[]> {
    const response = await api.get<ApiResponse<Expense[]>>('/expenses');
    return response.data.data;
  },

  async createExpense(expense: CreateExpenseDto): Promise<Expense> {
    const response = await api.post<ApiResponse<Expense>>('/expenses', expense);
    return response.data.data;
  },

  async updateExpense(id: string, expense: UpdateExpenseDto): Promise<Expense> {
    const response = await api.patch<ApiResponse<Expense>>(`/expenses/${id}`, expense);
    return response.data.data;
  },

  async deleteExpense(id: string): Promise<void> {
    await api.delete<ApiResponse<void>>(`/expenses/${id}`);
  },

  async getRecurringExpenses(): Promise<Expense[]> {
    const response = await api.get<ApiResponse<Expense[]>>('/expenses/recurring');
    return response.data.data;
  },

  async stopRecurringExpense(id: string): Promise<Expense> {
    const response = await api.patch<ApiResponse<Expense>>(`/expenses/${id}/stop-recurring`);
    return response.data.data;
  },
};
