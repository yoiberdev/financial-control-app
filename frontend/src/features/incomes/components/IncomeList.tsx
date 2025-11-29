import React from "react";
import { Trash2, DollarSign, Calendar, Briefcase, Repeat } from "lucide-react";
import type { Income } from "../types/income.types";

interface IncomeListProps {
  incomes: Income[];
  onDelete: (id: string) => void;
}

export const IncomeList: React.FC<IncomeListProps> = ({
  incomes,
  onDelete,
}) => {
  if (incomes.length === 0) {
    return (
      <div className="text-center py-12 bg-white dark:bg-slate-800 rounded-xl border border-slate-200 dark:border-slate-700 shadow-sm">
        <div className="bg-emerald-50 dark:bg-emerald-900/20 w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4">
          <DollarSign className="w-8 h-8 text-emerald-500" />
        </div>
        <h3 className="text-lg font-medium text-slate-900 dark:text-white mb-1">
          Sin ingresos registrados
        </h3>
        <p className="text-slate-500 dark:text-slate-400 text-sm">
          Comienza agregando tus fuentes de ingreso.
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      {incomes.map((income) => (
        <div
          key={income.id}
          className="group bg-white dark:bg-slate-800 p-4 rounded-xl border border-slate-200 dark:border-slate-700 shadow-sm hover:shadow-md transition-all flex items-center justify-between"
        >
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 rounded-full bg-emerald-50 dark:bg-emerald-900/20 flex items-center justify-center flex-shrink-0">
              <DollarSign className="w-6 h-6 text-emerald-600 dark:text-emerald-400" />
            </div>
            <div>
              <h3 className="font-medium text-slate-900 dark:text-white flex items-center gap-2">
                {income.title}
                {income.isRecurring && (
                  <span className="text-xs bg-emerald-100 dark:bg-emerald-900/30 text-emerald-700 dark:text-emerald-300 px-2 py-0.5 rounded-full flex items-center gap-1">
                    <Repeat className="w-3 h-3" />
                    {income.frequency}
                  </span>
                )}
              </h3>
              <div className="flex items-center gap-3 mt-1 text-sm text-slate-500 dark:text-slate-400">
                <span className="flex items-center gap-1">
                  <Briefcase className="w-3.5 h-3.5" />
                  {income.source}
                </span>
                <span className="flex items-center gap-1">
                  <Calendar className="w-3.5 h-3.5" />
                  {new Date(income.date + "T00:00:00").toLocaleDateString()}
                </span>
              </div>
            </div>
          </div>

          <div className="flex items-center gap-4">
            <span className="font-semibold text-emerald-600 dark:text-emerald-400 text-lg">
              +${Number(income.amount).toFixed(2)}
            </span>
            <button
              onClick={() => onDelete(income.id)}
              className="p-2 text-slate-400 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 rounded-lg transition-colors opacity-0 group-hover:opacity-100"
              title="Eliminar ingreso"
            >
              <Trash2 className="w-5 h-5" />
            </button>
          </div>
        </div>
      ))}
    </div>
  );
};
