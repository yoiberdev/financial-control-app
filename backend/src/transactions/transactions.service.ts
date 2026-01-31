import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, LessThanOrEqual } from 'typeorm';
import { Cron, CronExpression } from '@nestjs/schedule';
import { Transaction, TransactionType } from './entities/transaction.entity';
import { CreateTransactionDto } from './dto/create-transaction.dto';
import { UpdateTransactionDto } from './dto/update-transaction.dto';

/**
 * Servicio unificado para gestión de transacciones (gastos e ingresos).
 */
@Injectable()
export class TransactionsService {
  private readonly logger = new Logger(TransactionsService.name);

  constructor(
    @InjectRepository(Transaction)
    private readonly transactionRepository: Repository<Transaction>,
  ) {}

  /**
   * Crea una nueva transacción.
   * @param createTransactionDto Datos de la transacción.
   * @returns La transacción creada.
   */
  async create(createTransactionDto: CreateTransactionDto): Promise<Transaction> {
    try {
      const transaction = this.transactionRepository.create(createTransactionDto);

      if (transaction.isRecurring && transaction.frequency) {
        transaction.nextOccurrence = this.calculateNextOccurrence(
          transaction.date,
          transaction.frequency,
        );
      }

      const savedTransaction = await this.transactionRepository.save(transaction);
      this.logger.log(
        `Transaction created with ID: ${savedTransaction.id} (type: ${savedTransaction.type})`,
      );
      return savedTransaction;
    } catch (error) {
      this.logger.error(`Failed to create transaction: ${error.message}`, error.stack);
      throw error;
    }
  }

  /**
   * Obtiene todas las transacciones ordenadas por fecha descendente.
   * @param type Opcional: filtrar por tipo (expense/income).
   * @returns Lista de transacciones.
   */
  async findAll(type?: TransactionType): Promise<Transaction[]> {
    const where = type ? { type } : {};
    return this.transactionRepository.find({
      where,
      order: { date: 'DESC' },
    });
  }

  /**
   * Busca una transacción por su ID.
   * @param id ID de la transacción.
   * @returns La transacción encontrada.
   * @throws NotFoundException si no existe.
   */
  async findOne(id: string): Promise<Transaction> {
    const transaction = await this.transactionRepository.findOneBy({ id });
    if (!transaction) {
      this.logger.warn(`Transaction with ID ${id} not found`);
      throw new NotFoundException(`Transaction with ID ${id} not found`);
    }
    return transaction;
  }

  /**
   * Actualiza una transacción existente.
   * @param id ID de la transacción.
   * @param updateTransactionDto Datos a actualizar.
   * @returns La transacción actualizada.
   */
  async update(id: string, updateTransactionDto: UpdateTransactionDto): Promise<Transaction> {
    const transaction = await this.findOne(id);
    this.transactionRepository.merge(transaction, updateTransactionDto);

    // Recalcular nextOccurrence si cambia la recurrencia
    if (updateTransactionDto.isRecurring !== undefined || updateTransactionDto.frequency) {
      if (transaction.isRecurring && transaction.frequency) {
        transaction.nextOccurrence = this.calculateNextOccurrence(
          transaction.date,
          transaction.frequency,
        );
      } else {
        transaction.nextOccurrence = null;
      }
    }

    const updatedTransaction = await this.transactionRepository.save(transaction);
    this.logger.log(`Transaction updated with ID: ${id}`);
    return updatedTransaction;
  }

  /**
   * Elimina una transacción por su ID.
   * @param id ID de la transacción.
   * @returns La transacción eliminada.
   */
  async remove(id: string): Promise<Transaction> {
    const transaction = await this.findOne(id);
    const removedTransaction = await this.transactionRepository.remove(transaction);
    this.logger.log(`Transaction removed with ID: ${id}`);
    return removedTransaction;
  }

  /**
   * Obtiene todas las transacciones recurrentes activas.
   * @param type Opcional: filtrar por tipo.
   * @returns Lista de transacciones recurrentes.
   */
  async findAllRecurring(type?: TransactionType): Promise<Transaction[]> {
    const where: any = { isRecurring: true };
    if (type) {
      where.type = type;
    }

    const transactions = await this.transactionRepository.find({
      where,
      order: { nextOccurrence: 'ASC' },
    });

    // Self-healing: Fix missing nextOccurrence
    let hasUpdates = false;
    for (const transaction of transactions) {
      if (!transaction.nextOccurrence && transaction.frequency) {
        transaction.nextOccurrence = this.calculateNextOccurrence(
          transaction.date,
          transaction.frequency,
        );
        await this.transactionRepository.save(transaction);
        hasUpdates = true;
      }
    }

    if (hasUpdates) {
      return this.transactionRepository.find({
        where,
        order: { nextOccurrence: 'ASC' },
      });
    }

    return transactions;
  }

  /**
   * Detiene la recurrencia de una transacción.
   * @param id ID de la transacción.
   * @returns La transacción actualizada.
   */
  async stopRecurring(id: string): Promise<Transaction> {
    const transaction = await this.findOne(id);
    transaction.isRecurring = false;
    transaction.nextOccurrence = null;
    const updatedTransaction = await this.transactionRepository.save(transaction);
    this.logger.log(`Stopped recurrence for transaction ID: ${id}`);
    return updatedTransaction;
  }

  /**
   * Calcula la próxima ocurrencia basada en frecuencia.
   */
  private calculateNextOccurrence(dateStr: string, frequency: string): string {
    const date = new Date(dateStr);
    const now = new Date();

    // Avanzar hasta que la fecha sea futura
    while (date <= now) {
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
        default:
          date.setMonth(date.getMonth() + 1);
      }
    }

    return date.toISOString().split('T')[0];
  }

  /**
   * Cron job para procesar transacciones recurrentes automáticamente.
   * Se ejecuta todos los días a medianoche.
   */
  @Cron(CronExpression.EVERY_DAY_AT_MIDNIGHT)
  async processRecurringTransactions(): Promise<void> {
    this.logger.log('Processing recurring transactions...');

    const today = new Date().toISOString().split('T')[0];
    const dueTransactions = await this.transactionRepository.find({
      where: {
        isRecurring: true,
        nextOccurrence: LessThanOrEqual(today),
      },
    });

    for (const transaction of dueTransactions) {
      try {
        // Crear nueva instancia de la transacción
        const newTransaction = this.transactionRepository.create({
          type: transaction.type,
          title: transaction.title,
          amount: transaction.amount,
          category: transaction.category,
          date: transaction.nextOccurrence!,
          isRecurring: false, // La copia no es recurrente
          notes: transaction.notes,
        });
        await this.transactionRepository.save(newTransaction);

        // Actualizar nextOccurrence de la transacción original
        transaction.nextOccurrence = this.calculateNextOccurrence(
          transaction.nextOccurrence!,
          transaction.frequency,
        );
        await this.transactionRepository.save(transaction);

        this.logger.log(`Processed recurring transaction: ${transaction.id}`);
      } catch (error) {
        this.logger.error(
          `Failed to process recurring transaction ${transaction.id}: ${error.message}`,
        );
      }
    }

    this.logger.log(`Processed ${dueTransactions.length} recurring transactions`);
  }
}
