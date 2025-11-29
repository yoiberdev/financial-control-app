import { SavingsService } from './savings.service';
import { CreateSavingGoalDto } from './dto/create-saving-goal.dto';
import { UpdateSavingGoalDto } from './dto/update-saving-goal.dto';
export declare class SavingsController {
    private readonly savingsService;
    constructor(savingsService: SavingsService);
    create(createSavingGoalDto: CreateSavingGoalDto): Promise<import("./entities/saving-goal.entity").SavingGoal>;
    findAll(): Promise<import("./entities/saving-goal.entity").SavingGoal[]>;
    findOne(id: string): Promise<import("./entities/saving-goal.entity").SavingGoal>;
    update(id: string, updateSavingGoalDto: UpdateSavingGoalDto): Promise<import("./entities/saving-goal.entity").SavingGoal>;
    remove(id: string): Promise<import("./entities/saving-goal.entity").SavingGoal>;
}
