export interface Expense {
  id: string;
  title: string;
  amount: number;
  category: string;
  date: string;
  createdAt: string;
  updatedAt: string;
}

export interface CreateExpenseDto {
  title: string;
  amount: number;
  category: string;
  date: string;
}

export interface UpdateExpenseDto extends Partial<CreateExpenseDto> {}
