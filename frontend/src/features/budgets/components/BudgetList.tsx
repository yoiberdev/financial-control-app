import React from "react";
import { Trash2, TrendingUp } from "lucide-react";
import type { Budget } from "../types/budget.types";

interface BudgetListProps {
  budgets: Budget[];
  onDelete: (id: string) => void;
}

export const BudgetList: React.FC<BudgetListProps> = ({
  budgets,
  onDelete,
}) => {
  if (budgets.length === 0) {
    return (
      <div className="text-center py-8 text-slate-500 dark:text-slate-400 bg-white dark:bg-slate-800 rounded-xl border border-slate-200 dark:border-slate-700">
        <p className="text-sm">No hay presupuestos definidos.</p>
      </div>
    );
  }

  return (
    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
      {budgets.map((budget) => (
        <div
          key={budget.id}
          className="bg-white dark:bg-slate-800 p-4 rounded-xl border border-slate-200 dark:border-slate-700 flex flex-col justify-between"
        >
          <div className="flex justify-between items-start mb-2">
            <div>
              <h3 className="font-medium text-slate-900 dark:text-white">
                {budget.category}
              </h3>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                {budget.period === "MONTHLY" ? "Mensual" : "Anual"}
              </p>
            </div>
            <button
              onClick={() => onDelete(budget.id)}
              className="text-slate-400 hover:text-red-600 transition-colors"
            >
              <Trash2 className="w-4 h-4" />
            </button>
          </div>

          <div className="flex items-center gap-2 mt-2">
            <TrendingUp className="w-4 h-4 text-indigo-500" />
            <span className="text-lg font-bold text-slate-900 dark:text-white">
              ${Number(budget.amount).toFixed(2)}
            </span>
          </div>
        </div>
      ))}
    </div>
  );
};
