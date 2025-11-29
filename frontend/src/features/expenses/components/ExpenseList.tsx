import React from "react";
import { Trash2, Calendar, Tag } from "lucide-react";
import type { Expense } from "../types/expense.types";

interface ExpenseListProps {
  expenses: Expense[];
  onDelete: (id: string) => void;
}

export const ExpenseList: React.FC<ExpenseListProps> = ({
  expenses,
  onDelete,
}) => {
  if (expenses.length === 0) {
    return (
      <div className="text-center py-12 text-slate-500 dark:text-slate-400">
        <p className="text-lg">No hay gastos registrados aún.</p>
        <p className="text-sm">Agrega uno nuevo para comenzar.</p>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      {expenses.map((expense) => (
        <div
          key={expense.id}
          className="bg-white dark:bg-slate-800 p-4 rounded-xl border border-slate-100 dark:border-slate-700 flex items-center justify-between group hover:bg-slate-50 dark:hover:bg-slate-700/50 transition-colors"
        >
          <div className="flex-1">
            <h3 className="font-medium text-slate-900 dark:text-white text-base">
              {expense.title}
            </h3>
            <div className="flex items-center gap-4 mt-1 text-sm text-slate-500 dark:text-slate-400">
              <span className="flex items-center gap-1.5">
                <Tag className="w-3.5 h-3.5" /> {expense.category}
              </span>
              <span className="flex items-center gap-1.5">
                <Calendar className="w-3.5 h-3.5" />{" "}
                {new Date(expense.date + "T00:00:00").toLocaleDateString()}
              </span>
            </div>
          </div>

          <div className="flex items-center gap-6">
            <span className="font-semibold text-slate-900 dark:text-white text-lg">
              ${Number(expense.amount).toFixed(2)}
            </span>
            <button
              onClick={() => onDelete(expense.id)}
              className="p-2 text-slate-400 hover:text-red-600 hover:bg-red-50 dark:hover:bg-red-900/20 rounded-lg transition-all opacity-0 group-hover:opacity-100"
              title="Eliminar gasto"
            >
              <Trash2 className="w-4 h-4" />
            </button>
          </div>
        </div>
      ))}
    </div>
  );
};
