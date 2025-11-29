import { Repository } from 'typeorm';
import { CreateBudgetDto } from './dto/create-budget.dto';
import { UpdateBudgetDto } from './dto/update-budget.dto';
import { Budget } from './entities/budget.entity';
export declare class BudgetsService {
    private readonly budgetRepository;
    private readonly logger;
    constructor(budgetRepository: Repository<Budget>);
    create(createBudgetDto: CreateBudgetDto): Promise<Budget>;
    findAll(): Promise<Budget[]>;
    findOne(id: string): Promise<Budget>;
    update(id: string, updateBudgetDto: UpdateBudgetDto): Promise<Budget>;
    remove(id: string): Promise<Budget>;
}
