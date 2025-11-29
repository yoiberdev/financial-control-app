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
exports.SavingsController = void 0;
const common_1 = require("@nestjs/common");
const savings_service_1 = require("./savings.service");
const create_saving_goal_dto_1 = require("./dto/create-saving-goal.dto");
const update_saving_goal_dto_1 = require("./dto/update-saving-goal.dto");
let SavingsController = class SavingsController {
    savingsService;
    constructor(savingsService) {
        this.savingsService = savingsService;
    }
    create(createSavingGoalDto) {
        return this.savingsService.create(createSavingGoalDto);
    }
    findAll() {
        return this.savingsService.findAll();
    }
    findOne(id) {
        return this.savingsService.findOne(id);
    }
    update(id, updateSavingGoalDto) {
        return this.savingsService.update(id, updateSavingGoalDto);
    }
    remove(id) {
        return this.savingsService.remove(id);
    }
};
exports.SavingsController = SavingsController;
__decorate([
    (0, common_1.Post)(),
    __param(0, (0, common_1.Body)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [create_saving_goal_dto_1.CreateSavingGoalDto]),
    __metadata("design:returntype", void 0)
], SavingsController.prototype, "create", null);
__decorate([
    (0, common_1.Get)(),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", []),
    __metadata("design:returntype", void 0)
], SavingsController.prototype, "findAll", null);
__decorate([
    (0, common_1.Get)(':id'),
    __param(0, (0, common_1.Param)('id')),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [String]),
    __metadata("design:returntype", void 0)
], SavingsController.prototype, "findOne", null);
__decorate([
    (0, common_1.Patch)(':id'),
    __param(0, (0, common_1.Param)('id')),
    __param(1, (0, common_1.Body)()),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [String, update_saving_goal_dto_1.UpdateSavingGoalDto]),
    __metadata("design:returntype", void 0)
], SavingsController.prototype, "update", null);
__decorate([
    (0, common_1.Delete)(':id'),
    __param(0, (0, common_1.Param)('id')),
    __metadata("design:type", Function),
    __metadata("design:paramtypes", [String]),
    __metadata("design:returntype", void 0)
], SavingsController.prototype, "remove", null);
exports.SavingsController = SavingsController = __decorate([
    (0, common_1.Controller)('savings'),
    __metadata("design:paramtypes", [savings_service_1.SavingsService])
], SavingsController);
//# sourceMappingURL=savings.controller.js.map