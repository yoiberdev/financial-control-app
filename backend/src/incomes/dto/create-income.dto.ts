import { IsString, IsNumber, IsNotEmpty, IsDateString, IsBoolean, IsOptional, IsEnum } from 'class-validator';

export class CreateIncomeDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsNumber()
  @IsNotEmpty()
  amount: number;

  @IsString()
  @IsNotEmpty()
  source: string;

  @IsDateString()
  @IsNotEmpty()
  date: string;

  @IsBoolean()
  @IsOptional()
  isRecurring?: boolean;

  @IsEnum(['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'])
  @IsOptional()
  frequency?: string;
}
