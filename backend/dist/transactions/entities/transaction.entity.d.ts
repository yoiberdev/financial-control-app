export declare enum TransactionType {
    EXPENSE = "expense",
    INCOME = "income"
}
export declare class Transaction {
    id: string;
    type: TransactionType;
    title: string;
    amount: number;
    category: string;
    date: string;
    isRecurring: boolean;
    frequency: string;
    nextOccurrence: string | null;
    notes: string;
    createdAt: Date;
    updatedAt: Date;
}
