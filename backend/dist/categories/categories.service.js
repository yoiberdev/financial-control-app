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
var CategoriesService_1;
Object.defineProperty(exports, "__esModule", { value: true });
exports.CategoriesService = void 0;
const common_1 = require("@nestjs/common");
const typeorm_1 = require("@nestjs/typeorm");
const typeorm_2 = require("typeorm");
const category_entity_1 = require("./entities/category.entity");
let CategoriesService = CategoriesService_1 = class CategoriesService {
    categoryRepository;
    logger = new common_1.Logger(CategoriesService_1.name);
    constructor(categoryRepository) {
        this.categoryRepository = categoryRepository;
    }
    async onModuleInit() {
        await this.seedDefaultCategories();
    }
    async seedDefaultCategories() {
        const count = await this.categoryRepository.count();
        if (count === 0) {
            this.logger.log('Seeding default categories...');
            const defaults = [
                { name: 'Alimentación', color: '#10B981', isDefault: true },
                { name: 'Transporte', color: '#3B82F6', isDefault: true },
                { name: 'Vivienda', color: '#8B5CF6', isDefault: true },
                { name: 'Entretenimiento', color: '#F59E0B', isDefault: true },
                { name: 'Salud', color: '#EF4444', isDefault: true },
                { name: 'Otros', color: '#64748B', isDefault: true },
            ];
            for (const cat of defaults) {
                await this.categoryRepository.save(this.categoryRepository.create(cat));
            }
            this.logger.log('Default categories seeded.');
        }
    }
    async create(createCategoryDto) {
        const category = this.categoryRepository.create(createCategoryDto);
        return await this.categoryRepository.save(category);
    }
    async findAll() {
        return await this.categoryRepository.find({ order: { name: 'ASC' } });
    }
    async findOne(id) {
        const category = await this.categoryRepository.findOneBy({ id });
        if (!category) {
            throw new common_1.NotFoundException(`Category with ID ${id} not found`);
        }
        return category;
    }
    async update(id, updateCategoryDto) {
        const category = await this.findOne(id);
        this.categoryRepository.merge(category, updateCategoryDto);
        return await this.categoryRepository.save(category);
    }
    async remove(id) {
        const category = await this.findOne(id);
        if (category.isDefault) {
            throw new Error('Cannot delete a default category');
        }
        await this.categoryRepository.remove(category);
    }
};
exports.CategoriesService = CategoriesService;
exports.CategoriesService = CategoriesService = CategoriesService_1 = __decorate([
    (0, common_1.Injectable)(),
    __param(0, (0, typeorm_1.InjectRepository)(category_entity_1.Category)),
    __metadata("design:paramtypes", [typeorm_2.Repository])
], CategoriesService);
//# sourceMappingURL=categories.service.js.map