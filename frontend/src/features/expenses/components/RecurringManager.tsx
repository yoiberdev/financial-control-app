import React, { useEffect, useState } from "react";
import {
  X,
  Repeat,
  Calendar,
  AlertCircle,
  CheckCircle2,
  TrendingUp,
  TrendingDown,
} from "lucide-react";
import { useExpenses } from "../../expenses/hooks/useExpenses";
import { useIncomes } from "../../incomes/hooks/useIncomes";
import type { Expense } from "../../expenses/types/expense.types";
import type { Income } from "../../incomes/types/income.types";
import { toast } from "sonner";

interface RecurringManagerProps {
  isOpen: boolean;
  onClose: () => void;
}

export const RecurringManager: React.FC<RecurringManagerProps> = ({
  isOpen,
  onClose,
}) => {
  const { getRecurringExpenses, stopRecurrence: stopExpenseRecurrence } =
    useExpenses();
  const { getRecurringIncomes, stopRecurrence: stopIncomeRecurrence } =
    useIncomes();

  const [recurringExpenses, setRecurringExpenses] = useState<Expense[]>([]);
  const [recurringIncomes, setRecurringIncomes] = useState<Income[]>([]);
  const [loading, setLoading] = useState(false);
  const [activeTab, setActiveTab] = useState<"expenses" | "incomes">(
    "expenses"
  );

  const loadRecurring = async () => {
    setLoading(true);
    try {
      const [expensesData, incomesData] = await Promise.all([
        getRecurringExpenses(),
        getRecurringIncomes(),
      ]);
      setRecurringExpenses(expensesData);
      setRecurringIncomes(incomesData);
    } catch (error) {
      toast.error("Error al cargar recurrentes");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (isOpen) {
      loadRecurring();
    }
  }, [isOpen]);

  const handleStopExpense = async (id: string) => {
    const success = await stopExpenseRecurrence(id);
    if (success) {
      toast.success("Suscripción cancelada correctamente");
      loadRecurring();
    } else {
      toast.error("Error al cancelar suscripción");
    }
  };

  const handleStopIncome = async (id: string) => {
    const success = await stopIncomeRecurrence(id);
    if (success) {
      toast.success("Ingreso recurrente cancelado");
      loadRecurring();
    } else {
      toast.error("Error al cancelar ingreso recurrente");
    }
  };

  if (!isOpen) return null;

  const renderList = (
    items: (Expense | Income)[],
    type: "expense" | "income"
  ) => {
    if (items.length === 0) {
      return (
        <div className="text-center py-12">
          <div
            className={`w-16 h-16 rounded-full flex items-center justify-center mx-auto mb-4 ${
              type === "expense"
                ? "bg-indigo-50 dark:bg-indigo-900/20"
                : "bg-emerald-50 dark:bg-emerald-900/20"
            }`}
          >
            <CheckCircle2
              className={`w-8 h-8 ${
                type === "expense" ? "text-indigo-500" : "text-emerald-500"
              }`}
            />
          </div>
          <h3 className="text-lg font-medium text-slate-900 dark:text-white mb-1">
            No tienes{" "}
            {type === "expense" ? "suscripciones" : "ingresos recurrentes"}{" "}
            activos
          </h3>
          <p className="text-slate-500 dark:text-slate-400 text-sm">
            Los {type === "expense" ? "gastos" : "ingresos"} marcados como
            "Recurrentes" aparecerán aquí.
          </p>
        </div>
      );
    }

    return (
      <div className="space-y-4">
        {items.map((item) => (
          <div
            key={item.id}
            className="bg-slate-50 dark:bg-slate-800/50 rounded-xl p-4 border border-slate-200 dark:border-slate-700 flex flex-col sm:flex-row sm:items-center justify-between gap-4"
          >
            <div className="flex items-start gap-4">
              <div
                className={`p-3 rounded-lg shadow-sm border ${
                  type === "expense"
                    ? "bg-white dark:bg-slate-800 border-slate-100 dark:border-slate-700"
                    : "bg-white dark:bg-slate-800 border-slate-100 dark:border-slate-700"
                }`}
              >
                {type === "expense" ? (
                  <TrendingDown className="w-6 h-6 text-red-500" />
                ) : (
                  <TrendingUp className="w-6 h-6 text-emerald-500" />
                )}
              </div>
              <div>
                <h3 className="font-semibold text-slate-900 dark:text-white text-lg">
                  {item.title}
                </h3>
                <div className="flex flex-wrap gap-3 mt-1 text-sm text-slate-500 dark:text-slate-400">
                  <span className="flex items-center gap-1">
                    <Repeat className="w-3.5 h-3.5" />
                    {item.frequency}
                  </span>
                  <span className="text-slate-300 dark:text-slate-600">|</span>
                  <span>
                    Próximo:{" "}
                    <span className="font-medium text-slate-700 dark:text-slate-300">
                      {item.nextOccurrence
                        ? new Date(
                            item.nextOccurrence + "T00:00:00"
                          ).toLocaleDateString()
                        : "N/A"}
                    </span>
                  </span>
                </div>
              </div>
            </div>

            <div className="flex items-center gap-4 sm:flex-col sm:items-end md:flex-row md:items-center">
              <span
                className={`text-xl font-bold ${
                  type === "expense"
                    ? "text-slate-900 dark:text-white"
                    : "text-emerald-600 dark:text-emerald-400"
                }`}
              >
                ${Number(item.amount).toFixed(2)}
              </span>
              <button
                onClick={() =>
                  type === "expense"
                    ? handleStopExpense(item.id)
                    : handleStopIncome(item.id)
                }
                className="px-4 py-2 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 hover:border-red-200 dark:hover:border-red-900 hover:bg-red-50 dark:hover:bg-red-900/20 text-slate-600 dark:text-slate-300 hover:text-red-600 dark:hover:text-red-400 rounded-lg text-sm font-medium transition-all flex items-center gap-2"
              >
                <AlertCircle className="w-4 h-4" />
                Cancelar
              </button>
            </div>
          </div>
        ))}
      </div>
    );
  };

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 backdrop-blur-sm p-4 animate-in fade-in duration-200">
      <div className="bg-white dark:bg-slate-900 rounded-2xl shadow-xl w-full max-w-2xl max-h-[80vh] flex flex-col animate-in zoom-in-95 duration-200 border border-slate-200 dark:border-slate-700">
        <div className="flex items-center justify-between p-6 border-b border-slate-100 dark:border-slate-800">
          <div>
            <h2 className="text-xl font-bold text-slate-900 dark:text-white flex items-center gap-2">
              <Repeat className="w-6 h-6 text-indigo-500" />
              Gestión de Recurrentes
            </h2>
            <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
              Administra tus gastos e ingresos automáticos
            </p>
          </div>
          <button
            onClick={onClose}
            className="p-2 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors text-slate-500 dark:text-slate-400"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        <div className="flex border-b border-slate-100 dark:border-slate-800 px-6">
          <button
            onClick={() => setActiveTab("expenses")}
            className={`py-4 px-4 text-sm font-medium border-b-2 transition-colors ${
              activeTab === "expenses"
                ? "border-indigo-500 text-indigo-600 dark:text-indigo-400"
                : "border-transparent text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200"
            }`}
          >
            Gastos Recurrentes
          </button>
          <button
            onClick={() => setActiveTab("incomes")}
            className={`py-4 px-4 text-sm font-medium border-b-2 transition-colors ${
              activeTab === "incomes"
                ? "border-emerald-500 text-emerald-600 dark:text-emerald-400"
                : "border-transparent text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200"
            }`}
          >
            Ingresos Recurrentes
          </button>
        </div>

        <div className="flex-1 overflow-y-auto p-6">
          {loading ? (
            <div className="flex justify-center py-12">
              <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-indigo-600"></div>
            </div>
          ) : activeTab === "expenses" ? (
            renderList(recurringExpenses, "expense")
          ) : (
            renderList(recurringIncomes, "income")
          )}
        </div>

        <div className="p-6 border-t border-slate-100 dark:border-slate-800 bg-slate-50/50 dark:bg-slate-900/50 rounded-b-2xl">
          <p className="text-xs text-slate-500 dark:text-slate-400 text-center">
            Cancelar una recurrencia detendrá los registros futuros, pero
            mantendrá el historial pasado.
          </p>
        </div>
      </div>
    </div>
  );
};
