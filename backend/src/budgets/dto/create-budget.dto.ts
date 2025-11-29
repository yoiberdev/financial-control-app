import { IsString, IsNumber, IsNotEmpty, IsOptional, IsEnum } from 'class-validator';

export class CreateBudgetDto {
  @IsString()
  @IsNotEmpty()
  category: string;

  @IsNumber()
  @IsNotEmpty()
  amount: number;

  @IsOptional()
  @IsString()
  period?: string;
}
