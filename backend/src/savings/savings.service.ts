import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { SavingGoal } from './entities/saving-goal.entity';
import { CreateSavingGoalDto } from './dto/create-saving-goal.dto';
import { UpdateSavingGoalDto } from './dto/update-saving-goal.dto';

@Injectable()
export class SavingsService {
  constructor(
    @InjectRepository(SavingGoal)
    private savingsRepository: Repository<SavingGoal>,
  ) {}

  create(createSavingGoalDto: CreateSavingGoalDto) {
    const goal = this.savingsRepository.create(createSavingGoalDto);
    return this.savingsRepository.save(goal);
  }

  findAll() {
    return this.savingsRepository.find({ order: { createdAt: 'DESC' } });
  }

  async findOne(id: string) {
    const goal = await this.savingsRepository.findOne({ where: { id } });
    if (!goal) {
      throw new NotFoundException(`Saving goal with ID ${id} not found`);
    }
    return goal;
  }

  async update(id: string, updateSavingGoalDto: UpdateSavingGoalDto) {
    const goal = await this.findOne(id);
    this.savingsRepository.merge(goal, updateSavingGoalDto);
    return this.savingsRepository.save(goal);
  }

  async remove(id: string) {
    const goal = await this.findOne(id);
    return this.savingsRepository.remove(goal);
  }
}
