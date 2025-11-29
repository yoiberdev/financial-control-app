import { IncomesService } from './incomes.service';
import { CreateIncomeDto } from './dto/create-income.dto';
import { UpdateIncomeDto } from './dto/update-income.dto';
export declare class IncomesController {
    private readonly incomesService;
    constructor(incomesService: IncomesService);
    create(createIncomeDto: CreateIncomeDto): Promise<import("./entities/income.entity").Income>;
    findAll(): Promise<import("./entities/income.entity").Income[]>;
    findAllRecurring(): Promise<import("./entities/income.entity").Income[]>;
    stopRecurring(id: string): Promise<import("./entities/income.entity").Income>;
    findOne(id: string): Promise<import("./entities/income.entity").Income | null>;
    update(id: string, updateIncomeDto: UpdateIncomeDto): Promise<import("typeorm").UpdateResult>;
    remove(id: string): Promise<import("typeorm").DeleteResult>;
}
