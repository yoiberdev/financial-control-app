import React, { useState } from "react";
import {
  Plus,
  Calendar,
  DollarSign,
  Briefcase,
  Type,
  Repeat,
} from "lucide-react";
import type { CreateIncomeDto } from "../types/income.types";

interface IncomeFormProps {
  onSubmit: (income: CreateIncomeDto) => void;
}

export const IncomeForm: React.FC<IncomeFormProps> = ({ onSubmit }) => {
  const [formData, setFormData] = useState<CreateIncomeDto>({
    title: "",
    amount: 0,
    source: "",
    date: new Date().toISOString().split("T")[0],
    isRecurring: false,
    frequency: "MONTHLY",
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSubmit(formData);
    setFormData({
      title: "",
      amount: 0,
      source: "",
      date: new Date().toISOString().split("T")[0],
      isRecurring: false,
      frequency: "MONTHLY",
    });
  };

  return (
    <form
      onSubmit={handleSubmit}
      className="bg-white dark:bg-slate-800 p-6 rounded-xl border border-slate-200 dark:border-slate-700 shadow-sm mb-8"
    >
      <h2 className="text-lg font-semibold mb-6 text-slate-900 dark:text-white flex items-center gap-2">
        Nuevo Ingreso
      </h2>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <div className="space-y-1">
          <label className="text-sm font-medium text-slate-500 dark:text-slate-400 flex items-center gap-1">
            <Type className="w-4 h-4" /> Título
          </label>
          <input
            type="text"
            required
            value={formData.title}
            onChange={(e) =>
              setFormData({ ...formData, title: e.target.value })
            }
            className="w-full px-4 py-2 rounded-lg bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 focus:ring-2 focus:ring-emerald-500 outline-none transition-all"
            placeholder="Ej: Salario Mensual"
          />
        </div>

        <div className="space-y-1">
          <label className="text-sm font-medium text-slate-500 dark:text-slate-400 flex items-center gap-1">
            <DollarSign className="w-4 h-4" /> Monto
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
            className="w-full px-4 py-2 rounded-lg bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 focus:ring-2 focus:ring-emerald-500 outline-none transition-all"
            placeholder="0.00"
          />
        </div>

        <div className="space-y-1">
          <label className="text-sm font-medium text-slate-500 dark:text-slate-400 flex items-center gap-1">
            <Briefcase className="w-4 h-4" /> Fuente
          </label>
          <select
            required
            value={formData.source}
            onChange={(e) =>
              setFormData({ ...formData, source: e.target.value })
            }
            className="w-full px-4 py-2 rounded-lg bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 focus:ring-2 focus:ring-emerald-500 outline-none transition-all"
          >
            <option value="">Seleccionar fuente</option>
            <option value="Salario">Salario</option>
            <option value="Freelance">Freelance</option>
            <option value="Inversión">Inversión</option>
            <option value="Regalo">Regalo</option>
            <option value="Venta">Venta</option>
            <option value="Otros">Otros</option>
          </select>
        </div>

        <div className="space-y-1">
          <label className="text-sm font-medium text-slate-500 dark:text-slate-400 flex items-center gap-1">
            <Calendar className="w-4 h-4" /> Fecha
          </label>
          <input
            type="date"
            required
            value={formData.date}
            onChange={(e) => setFormData({ ...formData, date: e.target.value })}
            className="w-full px-4 py-2 rounded-lg bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 focus:ring-2 focus:ring-emerald-500 outline-none transition-all"
          />
        </div>

        <div className="md:col-span-2 flex items-center gap-4 p-4 bg-slate-50 dark:bg-slate-900 rounded-lg border border-slate-100 dark:border-slate-700">
          <div className="flex items-center gap-2">
            <input
              type="checkbox"
              id="isRecurringIncome"
              checked={formData.isRecurring || false}
              onChange={(e) =>
                setFormData({ ...formData, isRecurring: e.target.checked })
              }
              className="w-4 h-4 text-emerald-600 rounded focus:ring-emerald-500 border-gray-300"
            />
            <label
              htmlFor="isRecurringIncome"
              className="text-sm font-medium text-slate-700 dark:text-slate-300 select-none cursor-pointer flex items-center gap-1"
            >
              <Repeat className="w-3.5 h-3.5" /> Ingreso Recurrente
            </label>
          </div>

          {formData.isRecurring && (
            <select
              value={formData.frequency || "MONTHLY"}
              onChange={(e) =>
                setFormData({ ...formData, frequency: e.target.value as any })
              }
              className="px-3 py-1.5 rounded-lg bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-sm focus:ring-2 focus:ring-emerald-500 outline-none"
            >
              <option value="DAILY">Diario</option>
              <option value="WEEKLY">Semanal</option>
              <option value="MONTHLY">Mensual</option>
              <option value="YEARLY">Anual</option>
            </select>
          )}
        </div>
      </div>

      <button
        type="submit"
        className="mt-6 w-full bg-emerald-600 hover:bg-emerald-700 text-white font-medium py-2.5 px-4 rounded-lg transition-colors flex items-center justify-center gap-2 text-sm"
      >
        <Plus className="w-4 h-4" />
        Registrar Ingreso
      </button>
    </form>
  );
};
