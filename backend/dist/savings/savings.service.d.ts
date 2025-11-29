import { Repository } from 'typeorm';
import { SavingGoal } from './entities/saving-goal.entity';
import { CreateSavingGoalDto } from './dto/create-saving-goal.dto';
import { UpdateSavingGoalDto } from './dto/update-saving-goal.dto';
export declare class SavingsService {
    private savingsRepository;
    constructor(savingsRepository: Repository<SavingGoal>);
    create(createSavingGoalDto: CreateSavingGoalDto): Promise<SavingGoal>;
    findAll(): Promise<SavingGoal[]>;
    findOne(id: string): Promise<SavingGoal>;
    update(id: string, updateSavingGoalDto: UpdateSavingGoalDto): Promise<SavingGoal>;
    remove(id: string): Promise<SavingGoal>;
}
