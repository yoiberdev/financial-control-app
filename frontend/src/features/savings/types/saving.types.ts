export interface SavingGoal {
  id: string;
  title: string;
  targetAmount: number;
  currentAmount: number;
  deadline?: string;
  color?: string;
  createdAt: string;
  updatedAt: string;
}

export interface CreateSavingGoalDto {
  title: string;
  targetAmount: number;
  currentAmount?: number;
  deadline?: string;
  color?: string;
}

export interface UpdateSavingGoalDto extends Partial<CreateSavingGoalDto> {}
