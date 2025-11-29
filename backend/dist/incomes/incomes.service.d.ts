import { Repository } from 'typeorm';
import { Income } from './entities/income.entity';
import { CreateIncomeDto } from './dto/create-income.dto';
import { UpdateIncomeDto } from './dto/update-income.dto';
export declare class IncomesService {
    private incomesRepository;
    private readonly logger;
    constructor(incomesRepository: Repository<Income>);
    create(createIncomeDto: CreateIncomeDto): Promise<Income>;
    findAll(): Promise<Income[]>;
    findOne(id: string): Promise<Income | null>;
    update(id: string, updateIncomeDto: UpdateIncomeDto): Promise<import("typeorm").UpdateResult>;
    remove(id: string): Promise<import("typeorm").DeleteResult>;
    findAllRecurring(): Promise<Income[]>;
    stopRecurring(id: string): Promise<Income>;
    private calculateNextOccurrence;
    handleRecurringIncomes(): Promise<void>;
}
