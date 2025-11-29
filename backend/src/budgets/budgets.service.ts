import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CreateBudgetDto } from './dto/create-budget.dto';
import { UpdateBudgetDto } from './dto/update-budget.dto';
import { Budget } from './entities/budget.entity';

@Injectable()
export class BudgetsService {
  private readonly logger = new Logger(BudgetsService.name);

  constructor(
    @InjectRepository(Budget)
    private readonly budgetRepository: Repository<Budget>,
  ) {}

  async create(createBudgetDto: CreateBudgetDto): Promise<Budget> {
    const budget = this.budgetRepository.create(createBudgetDto);
    const savedBudget = await this.budgetRepository.save(budget);
    this.logger.log(`Budget created for category: ${savedBudget.category}`);
    return savedBudget;
  }

  async findAll(): Promise<Budget[]> {
    return this.budgetRepository.find();
  }

  async findOne(id: string): Promise<Budget> {
    const budget = await this.budgetRepository.findOneBy({ id });
    if (!budget) {
      throw new NotFoundException(`Budget with ID ${id} not found`);
    }
    return budget;
  }

  async update(id: string, updateBudgetDto: UpdateBudgetDto): Promise<Budget> {
    const budget = await this.findOne(id);
    this.budgetRepository.merge(budget, updateBudgetDto);
    return this.budgetRepository.save(budget);
  }

  async remove(id: string): Promise<Budget> {
    const budget = await this.findOne(id);
    return this.budgetRepository.remove(budget);
  }
}
