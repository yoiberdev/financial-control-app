import { TransactionType } from '../entities/transaction.entity';
export declare class CreateTransactionDto {
    type: TransactionType;
    title: string;
    amount: number;
    category: string;
    date: string;
    isRecurring?: boolean;
    frequency?: string;
    notes?: string;
}
