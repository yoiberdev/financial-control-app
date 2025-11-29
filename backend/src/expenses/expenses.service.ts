import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, LessThanOrEqual } from 'typeorm';
import { Cron, CronExpression } from '@nestjs/schedule';
import { CreateExpenseDto } from './dto/create-expense.dto';
import { UpdateExpenseDto } from './dto/update-expense.dto';
import { Expense } from './entities/expense.entity';

/**
 * Servicio encargado de la lógica de negocio para los gastos.
 * Implementa métodos CRUD básicos.
 */
@Injectable()
export class ExpensesService {
  private readonly logger = new Logger(ExpensesService.name);

  constructor(
    @InjectRepository(Expense)
    private readonly expenseRepository: Repository<Expense>,
  ) {}

  /**
   * Crea un nuevo registro de gasto.
   * @param createExpenseDto Datos del gasto a crear.
   * @returns El gasto creado.
   */
  async create(createExpenseDto: CreateExpenseDto): Promise<Expense> {
    try {
      const expense = this.expenseRepository.create(createExpenseDto);

      if (expense.isRecurring && expense.frequency) {
        expense.nextOccurrence = this.calculateNextOccurrence(expense.date, expense.frequency);
      }

      const savedExpense = await this.expenseRepository.save(expense);
      this.logger.log(`Expense created with ID: ${savedExpense.id}`);
      return savedExpense;
    } catch (error) {
      this.logger.error(`Failed to create expense: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Obtiene todos los gastos ordenados por fecha descendente.
   * @returns Lista de gastos.
   */
  async findAll(): Promise<Expense[]> {
    return this.expenseRepository.find({ order: { date: 'DESC' } });
  }

  /**
   * Busca un gasto por su ID.
   * @param id ID del gasto.
   * @returns El gasto encontrado.
   * @throws NotFoundException si no existe.
   */
  async findOne(id: string): Promise<Expense> {
    const expense = await this.expenseRepository.findOneBy({ id });
    if (!expense) {
      this.logger.warn(`Expense with ID ${id} not found`);
      throw new NotFoundException(`Expense with ID ${id} not found`);
    }
    return expense;
  }

  /**
   * Actualiza un gasto existente.
   * @param id ID del gasto.
   * @param updateExpenseDto Datos a actualizar.
   * @returns El gasto actualizado.
   */
  async update(id: string, updateExpenseDto: UpdateExpenseDto): Promise<Expense> {
    const expense = await this.findOne(id);
    this.expenseRepository.merge(expense, updateExpenseDto);
    const updatedExpense = await this.expenseRepository.save(expense);
    this.logger.log(`Expense updated with ID: ${id}`);
    return updatedExpense;
  }

  /**
   * Elimina un gasto por su ID.
   * @param id ID del gasto.
   * @returns El gasto eliminado.
   */
  async remove(id: string): Promise<Expense> {
    const expense = await this.findOne(id);
    const removedExpense = await this.expenseRepository.remove(expense);
    this.logger.log(`Expense removed with ID: ${id}`);
    return removedExpense;
  }

  /**
   * Obtiene todos los gastos recurrentes activos.
   * @returns Lista de gastos recurrentes.
   */
  /**
   * Obtiene todos los gastos recurrentes activos.
   * Si alguno no tiene nextOccurrence, lo calcula y actualiza.
   * @returns Lista de gastos recurrentes.
   */
  async findAllRecurring(): Promise<Expense[]> {
    const expenses = await this.expenseRepository.find({
      where: { isRecurring: true },
      order: { nextOccurrence: 'ASC' },
    });

    // Self-healing: Fix missing nextOccurrence
    let hasUpdates = false;
    for (const expense of expenses) {
      if (!expense.nextOccurrence && expense.frequency) {
        expense.nextOccurrence = this.calculateNextOccurrence(expense.date, expense.frequency);
        await this.expenseRepository.save(expense);
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      return this.expenseRepository.find({
        where: { isRecurring: true },
        order: { nextOccurrence: 'ASC' },
      });
    }

    return expenses;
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

  /**
   * Detiene la recurrencia de un gasto.
   * @param id ID del gasto.
   * @returns El gasto actualizado.
   */
  async stopRecurring(id: string): Promise<Expense> {
    const expense = await this.findOne(id);
    expense.isRecurring = false;
    expense.nextOccurrence = null;
    const updatedExpense = await this.expenseRepository.save(expense);
    this.logger.log(`Stopped recurrence for expense ID: ${id}`);
    return updatedExpense;
  }

  @Cron(CronExpression.EVERY_DAY_AT_MIDNIGHT)
  async handleRecurringExpenses() {
    this.logger.log('Checking for recurring expenses...');
    const today = new Date().toISOString().split('T')[0];
    
    const recurringExpenses = await this.expenseRepository.find({
      where: {
        isRecurring: true,
        nextOccurrence: LessThanOrEqual(today),
      },
    });

    for (const expense of recurringExpenses) {
      this.logger.log(`Processing recurring expense: ${expense.title}`);
      
      // Crear nuevo gasto
      const newExpense = this.expenseRepository.create({
        ...expense,
        id: undefined,
        date: today,
        isRecurring: false, // El generado no es recurrente en sí mismo (o sí? depende del diseño, asumiremos que no para evitar bucles infinitos si se copia mal)
        createdAt: undefined,
        updatedAt: undefined,
      });
      await this.expenseRepository.save(newExpense);

      // Actualizar próxima ocurrencia
      if (!expense.nextOccurrence) continue;
      const nextDate = new Date(expense.nextOccurrence);
      switch (expense.frequency) {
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
      
      expense.nextOccurrence = nextDate.toISOString().split('T')[0];
      await this.expenseRepository.save(expense);
    }
  }
}

