import { useState, useEffect, useCallback } from 'react';
import { categoryService } from '../services/category.service';
import type { Category, CreateCategoryDto, UpdateCategoryDto } from '../types/category.types';

export const useCategories = () => {
  const [categories, setCategories] = useState<Category[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchCategories = useCallback(async () => {
    try {
      setLoading(true);
      const data = await categoryService.getAll();
      setCategories(data);
      setError(null);
    } catch (err) {
      setError('Error al cargar las categorías');
      console.error(err);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchCategories();
  }, [fetchCategories]);

  const addCategory = async (data: CreateCategoryDto) => {
    try {
      const newCategory = await categoryService.create(data);
      setCategories((prev) => [...prev, newCategory]);
      return newCategory;
    } catch (err) {
      setError('Error al crear la categoría');
      throw err;
    }
  };

  const updateCategory = async (id: string, data: UpdateCategoryDto) => {
    try {
      const updatedCategory = await categoryService.update(id, data);
      setCategories((prev) =>
        prev.map((cat) => (cat.id === id ? updatedCategory : cat))
      );
      return updatedCategory;
    } catch (err) {
      setError('Error al actualizar la categoría');
      throw err;
    }
  };

  const removeCategory = async (id: string) => {
    try {
      await categoryService.delete(id);
      setCategories((prev) => prev.filter((cat) => cat.id !== id));
    } catch (err) {
      setError('Error al eliminar la categoría');
      throw err;
    }
  };

  return {
    categories,
    loading,
    error,
    addCategory,
    updateCategory,
    removeCategory,
    refreshCategories: fetchCategories,
  };
};
