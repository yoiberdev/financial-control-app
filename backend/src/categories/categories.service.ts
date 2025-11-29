import { Injectable, Logger, NotFoundException, OnModuleInit } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Category } from './entities/category.entity';
import { CreateCategoryDto } from './dto/create-category.dto';
import { UpdateCategoryDto } from './dto/update-category.dto';

@Injectable()
export class CategoriesService implements OnModuleInit {
  private readonly logger = new Logger(CategoriesService.name);

  constructor(
    @InjectRepository(Category)
    private readonly categoryRepository: Repository<Category>,
  ) {}

  async onModuleInit() {
    await this.seedDefaultCategories();
  }

  private async seedDefaultCategories() {
    const count = await this.categoryRepository.count();
    if (count === 0) {
      this.logger.log('Seeding default categories...');
      const defaults = [
        { name: 'Alimentación', color: '#10B981', isDefault: true }, // Emerald
        { name: 'Transporte', color: '#3B82F6', isDefault: true },   // Blue
        { name: 'Vivienda', color: '#8B5CF6', isDefault: true },     // Violet
        { name: 'Entretenimiento', color: '#F59E0B', isDefault: true }, // Amber
        { name: 'Salud', color: '#EF4444', isDefault: true },        // Red
        { name: 'Otros', color: '#64748B', isDefault: true },        // Slate
      ];

      for (const cat of defaults) {
        await this.categoryRepository.save(this.categoryRepository.create(cat));
      }
      this.logger.log('Default categories seeded.');
    }
  }

  async create(createCategoryDto: CreateCategoryDto): Promise<Category> {
    const category = this.categoryRepository.create(createCategoryDto);
    return await this.categoryRepository.save(category);
  }

  async findAll(): Promise<Category[]> {
    return await this.categoryRepository.find({ order: { name: 'ASC' } });
  }

  async findOne(id: string): Promise<Category> {
    const category = await this.categoryRepository.findOneBy({ id });
    if (!category) {
      throw new NotFoundException(`Category with ID ${id} not found`);
    }
    return category;
  }

  async update(id: string, updateCategoryDto: UpdateCategoryDto): Promise<Category> {
    const category = await this.findOne(id);
    this.categoryRepository.merge(category, updateCategoryDto);
    return await this.categoryRepository.save(category);
  }

  async remove(id: string): Promise<void> {
    const category = await this.findOne(id);
    if (category.isDefault) {
      throw new Error('Cannot delete a default category');
    }
    await this.categoryRepository.remove(category);
  }
}
