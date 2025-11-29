export declare class Expense {
    id: string;
    title: string;
    amount: number;
    category: string;
    date: string;
    isRecurring: boolean;
    frequency: string;
    nextOccurrence: string | null;
    createdAt: Date;
    updatedAt: Date;
}
