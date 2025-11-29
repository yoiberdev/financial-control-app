export interface Budget {
  id: string;
  category: string;
  amount: number;
  period: 'MONTHLY' | 'YEARLY';
  createdAt: string;
  updatedAt: string;
}

export interface CreateBudgetDto {
  category: string;
  amount: number;
  period?: 'MONTHLY' | 'YEARLY';
}

export interface UpdateBudgetDto extends Partial<CreateBudgetDto> {}
