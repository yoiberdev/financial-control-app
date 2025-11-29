import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SavingsService } from './savings.service';
import { SavingsController } from './savings.controller';
import { SavingGoal } from './entities/saving-goal.entity';

@Module({
  imports: [TypeOrmModule.forFeature([SavingGoal])],
  controllers: [SavingsController],
  providers: [SavingsService],
})
export class SavingsModule {}
