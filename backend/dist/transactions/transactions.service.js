"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __param = (this && this.__param) || function (paramIndex, decorator) {
    return function (target, key) { decorator(target, key, paramIndex); }
};
var TransactionsService_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.TransactionsService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const schedule_1 = require("@nestjs/schedule");
const transaction_entity_1 = require("./entities/transaction.entity");
let TransactionsService = TransactionsService_1 = class TransactionsService {
    transactionRepository;
    logger = new common_1.Logger(TransactionsService_1.name);
    constructor(transactionRepository) {
        this.transactionRepository = transactionRepository;
    }
    async create(createTransactionDto) {
        try {
            const transaction = this.transactionRepository.create(createTransactionDto);
            if (transaction.isRecurring && transaction.frequency) {
                transaction.nextOccurrence = this.calculateNextOccurrence(transaction.date, transaction.frequency);
            }
            const savedTransaction = await this.transactionRepository.save(transaction);
            this.logger.log(`Transaction created with ID: ${savedTransaction.id} (type: ${savedTransaction.type})`);
            return savedTransaction;
        }
        catch (error) {
            this.logger.error(`Failed to create transaction: ${error.message}`, error.stack);
            throw error;
        }
    }
    async findAll(type) {
        const where = type ? { type } : {};
        return this.transactionRepository.find({
            where,
            order: { date: 'DESC' },
        });
    }
    async findOne(id) {
        const transaction = await this.transactionRepository.findOneBy({ id });
        if (!transaction) {
            this.logger.warn(`Transaction with ID ${id} not found`);
            throw new common_1.NotFoundException(`Transaction with ID ${id} not found`);
        }
        return transaction;
    }
    async update(id, updateTransactionDto) {
        const transaction = await this.findOne(id);
        this.transactionRepository.merge(transaction, updateTransactionDto);
        if (updateTransactionDto.isRecurring !== undefined || updateTransactionDto.frequency) {
            if (transaction.isRecurring && transaction.frequency) {
                transaction.nextOccurrence = this.calculateNextOccurrence(transaction.date, transaction.frequency);
            }
            else {
                transaction.nextOccurrence = null;
            }
        }
        const updatedTransaction = await this.transactionRepository.save(transaction);
        this.logger.log(`Transaction updated with ID: ${id}`);
        return updatedTransaction;
    }
    async remove(id) {
        const transaction = await this.findOne(id);
        const removedTransaction = await this.transactionRepository.remove(transaction);
        this.logger.log(`Transaction removed with ID: ${id}`);
        return removedTransaction;
    }
    async findAllRecurring(type) {
        const where = { isRecurring: true };
        if (type) {
            where.type = type;
        }
        const transactions = await this.transactionRepository.find({
            where,
            order: { nextOccurrence: 'ASC' },
        });
        let hasUpdates = false;
        for (const transaction of transactions) {
            if (!transaction.nextOccurrence && transaction.frequency) {
                transaction.nextOccurrence = this.calculateNextOccurrence(transaction.date, transaction.frequency);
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
    async stopRecurring(id) {
        const transaction = await this.findOne(id);
        transaction.isRecurring = false;
        transaction.nextOccurrence = null;
        const updatedTransaction = await this.transactionRepository.save(transaction);
        this.logger.log(`Stopped recurrence for transaction ID: ${id}`);
        return updatedTransaction;
    }
    calculateNextOccurrence(dateStr, frequency) {
        const date = new Date(dateStr);
        const now = new Date();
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
    async processRecurringTransactions() {
        this.logger.log('Processing recurring transactions...');
        const today = new Date().toISOString().split('T')[0];
        const dueTransactions = await this.transactionRepository.find({
            where: {
                isRecurring: true,
                nextOccurrence: (0, typeorm_2.LessThanOrEqual)(today),
            },
        });
        for (const transaction of dueTransactions) {
            try {
                const newTransaction = this.transactionRepository.create({
                    type: transaction.type,
                    title: transaction.title,
                    amount: transaction.amount,
                    category: transaction.category,
                    date: transaction.nextOccurrence,
                    isRecurring: false,
                    notes: transaction.notes,
                });
                await this.transactionRepository.save(newTransaction);
                transaction.nextOccurrence = this.calculateNextOccurrence(transaction.nextOccurrence, transaction.frequency);
                await this.transactionRepository.save(transaction);
                this.logger.log(`Processed recurring transaction: ${transaction.id}`);
            }
            catch (error) {
                this.logger.error(`Failed to process recurring transaction ${transaction.id}: ${error.message}`);
            }
        }
        this.logger.log(`Processed ${dueTransactions.length} recurring transactions`);
    }
};
exports.TransactionsService = TransactionsService;
__decorate([
    (0, schedule_1.Cron)(schedule_1.CronExpression.EVERY_DAY_AT_MIDNIGHT),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", Promise)
], TransactionsService.prototype, "processRecurringTransactions", null);
exports.TransactionsService = TransactionsService = TransactionsService_1 = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(transaction_entity_1.Transaction)),
    __metadata("design:paramtypes", [typeorm_2.Repository])
], TransactionsService);
//# sourceMappingURL=transactions.service.js.map