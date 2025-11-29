import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { SavingsService } from './savings.service';
import { CreateSavingGoalDto } from './dto/create-saving-goal.dto';
import { UpdateSavingGoalDto } from './dto/update-saving-goal.dto';

@Controller('savings')
export class SavingsController {
  constructor(private readonly savingsService: SavingsService) {}

  @Post()
  create(@Body() createSavingGoalDto: CreateSavingGoalDto) {
    return this.savingsService.create(createSavingGoalDto);
  }

  @Get()
  findAll() {
    return this.savingsService.findAll();
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.savingsService.findOne(id);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() updateSavingGoalDto: UpdateSavingGoalDto) {
    return this.savingsService.update(id, updateSavingGoalDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.savingsService.remove(id);
  }
}
