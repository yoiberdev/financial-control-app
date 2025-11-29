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
Object.defineProperty(exports, "__esModule", { value: true });
exports.SavingsService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const saving_goal_entity_1 = require("./entities/saving-goal.entity");
let SavingsService = class SavingsService {
    savingsRepository;
    constructor(savingsRepository) {
        this.savingsRepository = savingsRepository;
    }
    create(createSavingGoalDto) {
        const goal = this.savingsRepository.create(createSavingGoalDto);
        return this.savingsRepository.save(goal);
    }
    findAll() {
        return this.savingsRepository.find({ order: { createdAt: 'DESC' } });
    }
    async findOne(id) {
        const goal = await this.savingsRepository.findOne({ where: { id } });
        if (!goal) {
            throw new common_1.NotFoundException(`Saving goal with ID ${id} not found`);
        }
        return goal;
    }
    async update(id, updateSavingGoalDto) {
        const goal = await this.findOne(id);
        this.savingsRepository.merge(goal, updateSavingGoalDto);
        return this.savingsRepository.save(goal);
    }
    async remove(id) {
        const goal = await this.findOne(id);
        return this.savingsRepository.remove(goal);
    }
};
exports.SavingsService = SavingsService;
exports.SavingsService = SavingsService = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(saving_goal_entity_1.SavingGoal)),
    __metadata("design:paramtypes", [typeorm_2.Repository])
], SavingsService);
//# sourceMappingURL=savings.service.js.map