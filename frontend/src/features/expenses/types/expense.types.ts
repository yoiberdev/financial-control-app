export interface Expense {
  id: string;
  title: string;
  amount: number;
  category: string;
  date: string;
  isRecurring?: boolean;
  frequency?: string;
  nextOccurrence?: string;
  createdAt: string;
  updatedAt: string;
}

export interface CreateExpenseDto {
  title: string;
  amount: number;
  category: string;
  date: string;
  isRecurring?: boolean;
  frequency?: string;
}

export interface UpdateExpenseDto extends Partial<CreateExpenseDto> {}
