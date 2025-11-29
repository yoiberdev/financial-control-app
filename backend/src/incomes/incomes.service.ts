import { Injectable, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Cron, CronExpression } from '@nestjs/schedule';
import { Income } from './entities/income.entity';
import { CreateIncomeDto } from './dto/create-income.dto';
import { UpdateIncomeDto } from './dto/update-income.dto';

@Injectable()
export class IncomesService {
  private readonly logger = new Logger(IncomesService.name);

  constructor(
    @InjectRepository(Income)
    private incomesRepository: Repository<Income>,
  ) {}

  create(createIncomeDto: CreateIncomeDto) {
    const income = this.incomesRepository.create(createIncomeDto);

    if (income.isRecurring && income.frequency) {
      income.nextOccurrence = this.calculateNextOccurrence(income.date, income.frequency);
    }

    return this.incomesRepository.save(income);
  }

  findAll() {
    return this.incomesRepository.find({ order: { date: 'DESC' } });
  }

  findOne(id: string) {
    return this.incomesRepository.findOneBy({ id });
  }

  update(id: string, updateIncomeDto: UpdateIncomeDto) {
    return this.incomesRepository.update(id, updateIncomeDto);
  }

  remove(id: string) {
    return this.incomesRepository.delete(id);
  }

  /**
   * Obtiene todos los ingresos recurrentes activos.
   * Si alguno no tiene nextOccurrence, lo calcula y actualiza.
   * @returns Lista de ingresos recurrentes.
   */
  async findAllRecurring(): Promise<Income[]> {
    const incomes = await this.incomesRepository.find({
      where: { isRecurring: true },
      order: { nextOccurrence: 'ASC' },
    });

    // Self-healing: Fix missing nextOccurrence
    let hasUpdates = false;
    for (const income of incomes) {
      if (!income.nextOccurrence && income.frequency) {
        income.nextOccurrence = this.calculateNextOccurrence(income.date, income.frequency);
        await this.incomesRepository.save(income);
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      return this.incomesRepository.find({
        where: { isRecurring: true },
        order: { nextOccurrence: 'ASC' },
      });
    }

    return incomes;
  }

  /**
   * Detiene la recurrencia de un ingreso.
   * @param id ID del ingreso.
   * @returns El ingreso actualizado.
   */
  async stopRecurring(id: string): Promise<Income> {
    const income = await this.findOne(id);
    if (!income) {
      throw new Error(`Income with ID ${id} not found`);
    }
    income.isRecurring = false;
    income.nextOccurrence = null;
    const updatedIncome = await this.incomesRepository.save(income);
    this.logger.log(`Stopped recurrence for income ID: ${id}`);
    return updatedIncome;
  }

  private calculateNextOccurrence(dateStr: string, frequency: string): string {
    const date = new Date(dateStr);
    switch (frequency) {
      case 'DAILY':
        date.setDate(date.getDate() + 1);
        break;
      case 'WEEKLY':
        date.setDate(date.getDate() + 7);
        break;
      case 'MONTHLY':
        date.setMonth(date.getMonth() + 1);
        break;
      case 'YEARLY':
        date.setFullYear(date.getFullYear() + 1);
        break;
    }
    return date.toISOString().split('T')[0];
  }

  @Cron(CronExpression.EVERY_DAY_AT_MIDNIGHT)
  async handleRecurringIncomes() {
    this.logger.log('Checking for recurring incomes...');
    const today = new Date().toISOString().split('T')[0];

    const recurringIncomes = await this.incomesRepository.find({
      where: { isRecurring: true, nextOccurrence: today },
    });

    for (const income of recurringIncomes) {
      this.logger.log(`Processing recurring income: ${income.title}`);

      // Crear la nueva instancia del ingreso
      await this.incomesRepository.save({
        title: income.title,
        amount: income.amount,
        source: income.source,
        date: today,
        isRecurring: false, // La instancia generada no es recurrente en sí misma
      });

      // Calcular la próxima ocurrencia
      const nextDate = new Date(income.nextOccurrence!);
      switch (income.frequency) {
        case 'DAILY':
          nextDate.setDate(nextDate.getDate() + 1);
          break;
        case 'WEEKLY':
          nextDate.setDate(nextDate.getDate() + 7);
          break;
        case 'MONTHLY':
          nextDate.setMonth(nextDate.getMonth() + 1);
          break;
        case 'YEARLY':
          nextDate.setFullYear(nextDate.getFullYear() + 1);
          break;
      }

      // Actualizar la fecha de próxima ocurrencia en el ingreso original
      await this.incomesRepository.update(income.id, {
        nextOccurrence: nextDate.toISOString().split('T')[0],
      });
    }
  }
}
