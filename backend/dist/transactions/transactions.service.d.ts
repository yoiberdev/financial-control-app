import { Repository } from 'typeorm';
import { Transaction, TransactionType } from './entities/transaction.entity';
import { CreateTransactionDto } from './dto/create-transaction.dto';
import { UpdateTransactionDto } from './dto/update-transaction.dto';
export declare class TransactionsService {
    private readonly transactionRepository;
    private readonly logger;
    constructor(transactionRepository: Repository<Transaction>);
    create(createTransactionDto: CreateTransactionDto): Promise<Transaction>;
    findAll(type?: TransactionType): Promise<Transaction[]>;
    findOne(id: string): Promise<Transaction>;
    update(id: string, updateTransactionDto: UpdateTransactionDto): Promise<Transaction>;
    remove(id: string): Promise<Transaction>;
    findAllRecurring(type?: TransactionType): Promise<Transaction[]>;
    stopRecurring(id: string): Promise<Transaction>;
    private calculateNextOccurrence;
    processRecurringTransactions(): Promise<void>;
}
