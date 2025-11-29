import { Repository } from 'typeorm';
import { CreateExpenseDto } from './dto/create-expense.dto';
import { UpdateExpenseDto } from './dto/update-expense.dto';
import { Expense } from './entities/expense.entity';
export declare class ExpensesService {
    private readonly expenseRepository;
    private readonly logger;
    constructor(expenseRepository: Repository<Expense>);
    create(createExpenseDto: CreateExpenseDto): Promise<Expense>;
    findAll(): Promise<Expense[]>;
    findOne(id: string): Promise<Expense>;
    update(id: string, updateExpenseDto: UpdateExpenseDto): Promise<Expense>;
    remove(id: string): Promise<Expense>;
    findAllRecurring(): Promise<Expense[]>;
    private calculateNextOccurrence;
    stopRecurring(id: string): Promise<Expense>;
    handleRecurringExpenses(): Promise<void>;
}
