import React, { useState } from "react";
import { Plus, DollarSign, Tag } from "lucide-react";
import type { CreateBudgetDto } from "../types/budget.types";
import { useCategories } from "../../categories/hooks/useCategories";

interface BudgetFormProps {
  onSubmit: (budget: CreateBudgetDto) => void;
}

export const BudgetForm: React.FC<BudgetFormProps> = ({ onSubmit }) => {
  const { categories } = useCategories();
  const [formData, setFormData] = useState<CreateBudgetDto>({
    category: "",
    amount: 0,
    period: "MONTHLY",
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSubmit(formData);
    setFormData({
      category: "",
      amount: 0,
      period: "MONTHLY",
    });
  };

  return (
    <form
      onSubmit={handleSubmit}
      className="bg-white dark:bg-slate-800 p-6 rounded-xl border border-slate-200 dark:border-slate-700 shadow-sm mb-8"
    >
      <h2 className="text-lg font-semibold mb-6 text-slate-900 dark:text-white flex items-center gap-2">
        Nuevo Presupuesto
      </h2>

      <div className="grid grid-cols-1 gap-4">
        <div className="space-y-1">
          <label className="text-sm font-medium text-slate-500 dark:text-slate-400 flex items-center gap-1">
            <Tag className="w-4 h-4" /> Categoría
          </label>
          <select
            required
            value={formData.category}
            onChange={(e) =>
              setFormData({ ...formData, category: e.target.value })
            }
            className="w-full px-4 py-2 rounded-lg bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 focus:ring-2 focus:ring-indigo-500 outline-none transition-all"
          >
            <option value="">Seleccionar categoría</option>
            {categories.map((cat) => (
              <option key={cat.id} value={cat.name}>
                {cat.name}
              </option>
            ))}
          </select>
        </div>

        <div className="space-y-1">
          <label className="text-sm font-medium text-slate-500 dark:text-slate-400 flex items-center gap-1">
            <DollarSign className="w-4 h-4" /> Límite
          </label>
          <input
            type="number"
            required
            min="0"
            step="0.01"
            value={formData.amount}
            onChange={(e) => {
              const val = parseFloat(e.target.value);
              setFormData({ ...formData, amount: isNaN(val) ? 0 : val });
            }}
            className="w-full px-4 py-2 rounded-lg bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 focus:ring-2 focus:ring-indigo-500 outline-none transition-all"
            placeholder="0.00"
          />
        </div>
      </div>

      <button
        type="submit"
        className="mt-6 w-full bg-slate-900 hover:bg-slate-800 dark:bg-white dark:hover:bg-slate-200 text-white dark:text-slate-900 font-medium py-2.5 px-4 rounded-lg transition-colors flex items-center justify-center gap-2 text-sm"
      >
        <Plus className="w-4 h-4" />
        Guardar Presupuesto
      </button>
    </form>
  );
};
