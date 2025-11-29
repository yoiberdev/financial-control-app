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
var IncomesService_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.IncomesService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const schedule_1 = require("@nestjs/schedule");
const income_entity_1 = require("./entities/income.entity");
let IncomesService = IncomesService_1 = class IncomesService {
    incomesRepository;
    logger = new common_1.Logger(IncomesService_1.name);
    constructor(incomesRepository) {
        this.incomesRepository = incomesRepository;
    }
    create(createIncomeDto) {
        const income = this.incomesRepository.create(createIncomeDto);
        if (income.isRecurring && income.frequency) {
            income.nextOccurrence = this.calculateNextOccurrence(income.date, income.frequency);
        }
        return this.incomesRepository.save(income);
    }
    findAll() {
        return this.incomesRepository.find({ order: { date: 'DESC' } });
    }
    findOne(id) {
        return this.incomesRepository.findOneBy({ id });
    }
    update(id, updateIncomeDto) {
        return this.incomesRepository.update(id, updateIncomeDto);
    }
    remove(id) {
        return this.incomesRepository.delete(id);
    }
    async findAllRecurring() {
        const incomes = await this.incomesRepository.find({
            where: { isRecurring: true },
            order: { nextOccurrence: 'ASC' },
        });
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
    async stopRecurring(id) {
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
    async handleRecurringIncomes() {
        this.logger.log('Checking for recurring incomes...');
        const today = new Date().toISOString().split('T')[0];
        const recurringIncomes = await this.incomesRepository.find({
            where: { isRecurring: true, nextOccurrence: today },
        });
        for (const income of recurringIncomes) {
            this.logger.log(`Processing recurring income: ${income.title}`);
            await this.incomesRepository.save({
                title: income.title,
                amount: income.amount,
                source: income.source,
                date: today,
                isRecurring: false,
            });
            const nextDate = new Date(income.nextOccurrence);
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
            await this.incomesRepository.update(income.id, {
                nextOccurrence: nextDate.toISOString().split('T')[0],
            });
        }
    }
};
exports.IncomesService = IncomesService;
__decorate([
    (0, schedule_1.Cron)(schedule_1.CronExpression.EVERY_DAY_AT_MIDNIGHT),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", Promise)
], IncomesService.prototype, "handleRecurringIncomes", null);
exports.IncomesService = IncomesService = IncomesService_1 = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(income_entity_1.Income)),
    __metadata("design:paramtypes", [typeorm_2.Repository])
], IncomesService);
//# sourceMappingURL=incomes.service.js.map