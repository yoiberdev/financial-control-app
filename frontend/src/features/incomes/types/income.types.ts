export interface Income {
  id: string;
  title: string;
  amount: number;
  source: string;
  date: string;
  isRecurring: boolean;
  frequency?: 'DAILY' | 'WEEKLY' | 'MONTHLY' | 'YEARLY';
  nextOccurrence?: string;
  createdAt: string;
  updatedAt: string;
}

export interface CreateIncomeDto {
  title: string;
  amount: number;
  source: string;
  date: string;
  isRecurring?: boolean;
  frequency?: 'DAILY' | 'WEEKLY' | 'MONTHLY' | 'YEARLY';
}

export interface UpdateIncomeDto extends Partial<CreateIncomeDto> {}
