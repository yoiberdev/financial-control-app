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
var ExpensesService_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.ExpensesService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const schedule_1 = require("@nestjs/schedule");
const expense_entity_1 = require("./entities/expense.entity");
let ExpensesService = ExpensesService_1 = class ExpensesService {
    expenseRepository;
    logger = new common_1.Logger(ExpensesService_1.name);
    constructor(expenseRepository) {
        this.expenseRepository = expenseRepository;
    }
    async create(createExpenseDto) {
        try {
            const expense = this.expenseRepository.create(createExpenseDto);
            if (expense.isRecurring && expense.frequency) {
                expense.nextOccurrence = this.calculateNextOccurrence(expense.date, expense.frequency);
            }
            const savedExpense = await this.expenseRepository.save(expense);
            this.logger.log(`Expense created with ID: ${savedExpense.id}`);
            return savedExpense;
        }
        catch (error) {
            this.logger.error(`Failed to create expense: ${error.message}`, error.stack);
            throw error;
        }
    }
    async findAll() {
        return this.expenseRepository.find({ order: { date: 'DESC' } });
    }
    async findOne(id) {
        const expense = await this.expenseRepository.findOneBy({ id });
        if (!expense) {
            this.logger.warn(`Expense with ID ${id} not found`);
            throw new common_1.NotFoundException(`Expense with ID ${id} not found`);
        }
        return expense;
    }
    async update(id, updateExpenseDto) {
        const expense = await this.findOne(id);
        this.expenseRepository.merge(expense, updateExpenseDto);
        const updatedExpense = await this.expenseRepository.save(expense);
        this.logger.log(`Expense updated with ID: ${id}`);
        return updatedExpense;
    }
    async remove(id) {
        const expense = await this.findOne(id);
        const removedExpense = await this.expenseRepository.remove(expense);
        this.logger.log(`Expense removed with ID: ${id}`);
        return removedExpense;
    }
    async findAllRecurring() {
        const expenses = await this.expenseRepository.find({
            where: { isRecurring: true },
            order: { nextOccurrence: 'ASC' },
        });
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
    calculateNextOccurrence(dateStr, frequency) {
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
    async stopRecurring(id) {
        const expense = await this.findOne(id);
        expense.isRecurring = false;
        expense.nextOccurrence = null;
        const updatedExpense = await this.expenseRepository.save(expense);
        this.logger.log(`Stopped recurrence for expense ID: ${id}`);
        return updatedExpense;
    }
    async handleRecurringExpenses() {
        this.logger.log('Checking for recurring expenses...');
        const today = new Date().toISOString().split('T')[0];
        const recurringExpenses = await this.expenseRepository.find({
            where: {
                isRecurring: true,
                nextOccurrence: (0, typeorm_2.LessThanOrEqual)(today),
            },
        });
        for (const expense of recurringExpenses) {
            this.logger.log(`Processing recurring expense: ${expense.title}`);
            const newExpense = this.expenseRepository.create({
                ...expense,
                id: undefined,
                date: today,
                isRecurring: false,
                createdAt: undefined,
                updatedAt: undefined,
            });
            await this.expenseRepository.save(newExpense);
            if (!expense.nextOccurrence)
                continue;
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
};
exports.ExpensesService = ExpensesService;
__decorate([
    (0, schedule_1.Cron)(schedule_1.CronExpression.EVERY_DAY_AT_MIDNIGHT),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", Promise)
], ExpensesService.prototype, "handleRecurringExpenses", null);
exports.ExpensesService = ExpensesService = ExpensesService_1 = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(expense_entity_1.Expense)),
    __metadata("design:paramtypes", [typeorm_2.Repository])
], ExpensesService);
//# sourceMappingURL=expenses.service.js.map