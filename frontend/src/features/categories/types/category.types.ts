export interface Category {
  id: string;
  name: string;
  color: string;
  isDefault: boolean;
}

export interface CreateCategoryDto {
  name: string;
  color: string;
}

export interface UpdateCategoryDto extends Partial<CreateCategoryDto> {}
