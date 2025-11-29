import React, { useState, useMemo } from "react";
import {
  X,
  Calendar,
  TrendingUp,
  TrendingDown,
  ChevronRight,
  ChevronDown,
} from "lucide-react";
import type { Expense } from "../../expenses/types/expense.types";
import type { Income } from "../../incomes/types/income.types";

interface ProjectionsModalProps {
  isOpen: boolean;
  onClose: () => void;
  recurringExpenses: Expense[];
  recurringIncomes: Income[];
}

interface ProjectionEvent {
  date: Date;
  type: "expense" | "income";
  title: string;
  amount: number;
  frequency: string;
}

interface MonthlyProjection {
  monthYear: string; // "Noviembre 2025"
  events: ProjectionEvent[];
  totalIncome: number;
  totalExpense: number;
  balance: number;
}

export const ProjectionsModal: React.FC<ProjectionsModalProps> = ({
  isOpen,
  onClose,
  recurringExpenses,
  recurringIncomes,
}) => {
  const [projectionMonths, setProjectionMonths] = useState(6);
  const [expandedMonths, setExpandedMonths] = useState<Record<string, boolean>>(
    {}
  );

  const toggleMonth = (monthYear: string) => {
    setExpandedMonths((prev) => ({
      ...prev,
      [monthYear]: !prev[monthYear],
    }));
  };

  const projections = useMemo(() => {
    const months: MonthlyProjection[] = [];
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const endDate = new Date(today);
    endDate.setMonth(today.getMonth() + projectionMonths);

    // Helper to generate events
    const generateEvents = (
      items: (Expense | Income)[],
      type: "expense" | "income"
    ) => {
      const events: ProjectionEvent[] = [];

      items.forEach((item) => {
        if (!item.nextOccurrence || !item.frequency) return;

        let nextDate = new Date(item.nextOccurrence);
        // Fix timezone offset issue by setting time to noon or using UTC split logic
        // Here we assume input is YYYY-MM-DD and we want local date
        nextDate = new Date(item.nextOccurrence + "T12:00:00");

        while (nextDate <= endDate) {
          if (nextDate >= today) {
            events.push({
              date: new Date(nextDate),
              type,
              title: item.title,
              amount: Number(item.amount),
              frequency: item.frequency,
            });
          }

          // Advance date
          switch (item.frequency) {
            case "DAILY":
              nextDate.setDate(nextDate.getDate() + 1);
              break;
            case "WEEKLY":
              nextDate.setDate(nextDate.getDate() + 7);
              break;
            case "MONTHLY":
              nextDate.setMonth(nextDate.getMonth() + 1);
              break;
            case "YEARLY":
              nextDate.setFullYear(nextDate.getFullYear() + 1);
              break;
          }
        }
      });
      return events;
    };

    const allEvents = [
      ...generateEvents(recurringExpenses, "expense"),
      ...generateEvents(recurringIncomes, "income"),
    ].sort((a, b) => a.date.getTime() - b.date.getTime());

    // Group by month
    let currentMonthDate = new Date(today);
    currentMonthDate.setDate(1); // Start of current month

    for (let i = 0; i < projectionMonths; i++) {
      const monthEnd = new Date(currentMonthDate);
      monthEnd.setMonth(monthEnd.getMonth() + 1);
      monthEnd.setDate(0); // End of this month

      const monthEvents = allEvents.filter(
        (e) => e.date >= currentMonthDate && e.date <= monthEnd
      );

      const totalIncome = monthEvents
        .filter((e) => e.type === "income")
        .reduce((sum, e) => sum + e.amount, 0);

      const totalExpense = monthEvents
        .filter((e) => e.type === "expense")
        .reduce((sum, e) => sum + e.amount, 0);

      const monthName = currentMonthDate.toLocaleDateString("es-ES", {
        month: "long",
        year: "numeric",
      });

      months.push({
        monthYear: monthName.charAt(0).toUpperCase() + monthName.slice(1),
        events: monthEvents,
        totalIncome,
        totalExpense,
        balance: totalIncome - totalExpense,
      });

      // Next month iteration
      currentMonthDate.setMonth(currentMonthDate.getMonth() + 1);
    }

    return months;
  }, [recurringExpenses, recurringIncomes, projectionMonths]);

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 backdrop-blur-sm p-4 animate-in fade-in duration-200">
      <div className="bg-white dark:bg-slate-900 rounded-2xl shadow-xl w-full max-w-3xl max-h-[85vh] flex flex-col animate-in zoom-in-95 duration-200 border border-slate-200 dark:border-slate-700">
        {/* Header */}
        <div className="flex items-center justify-between p-6 border-b border-slate-100 dark:border-slate-800">
          <div>
            <h2 className="text-xl font-bold text-slate-900 dark:text-white flex items-center gap-2">
              <Calendar className="w-6 h-6 text-indigo-500" />
              Proyecciones Financieras
            </h2>
            <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
              Estimación basada en tus gastos e ingresos recurrentes
            </p>
          </div>
          <button
            onClick={onClose}
            className="p-2 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors text-slate-500 dark:text-slate-400"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Controls */}
        <div className="p-4 border-b border-slate-100 dark:border-slate-800 bg-slate-50/50 dark:bg-slate-900/50 flex justify-center gap-2">
          {[3, 6, 12].map((months) => (
            <button
              key={months}
              onClick={() => setProjectionMonths(months)}
              className={`px-4 py-1.5 rounded-full text-sm font-medium transition-colors ${
                projectionMonths === months
                  ? "bg-indigo-100 text-indigo-700 dark:bg-indigo-900/40 dark:text-indigo-300"
                  : "text-slate-600 dark:text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800"
              }`}
            >
              {months} Meses
            </button>
          ))}
        </div>

        {/* Content */}
        <div className="flex-1 overflow-y-auto p-6 space-y-4">
          {projections.map((month, index) => {
            const isExpanded = expandedMonths[month.monthYear] ?? index === 0; // Default expand first month

            return (
              <div
                key={month.monthYear}
                className="bg-white dark:bg-slate-800 rounded-xl border border-slate-200 dark:border-slate-700 overflow-hidden"
              >
                <button
                  onClick={() => toggleMonth(month.monthYear)}
                  className="w-full flex items-center justify-between p-4 hover:bg-slate-50 dark:hover:bg-slate-800/50 transition-colors"
                >
                  <div className="flex items-center gap-3">
                    {isExpanded ? (
                      <ChevronDown className="w-5 h-5 text-slate-400" />
                    ) : (
                      <ChevronRight className="w-5 h-5 text-slate-400" />
                    )}
                    <h3 className="font-semibold text-slate-900 dark:text-white text-lg">
                      {month.monthYear}
                    </h3>
                  </div>
                  <div className="flex items-center gap-4 text-sm">
                    <div className="flex items-center gap-1 text-emerald-600 dark:text-emerald-400">
                      <TrendingUp className="w-4 h-4" />
                      <span>+${month.totalIncome.toFixed(0)}</span>
                    </div>
                    <div className="flex items-center gap-1 text-red-600 dark:text-red-400">
                      <TrendingDown className="w-4 h-4" />
                      <span>-${month.totalExpense.toFixed(0)}</span>
                    </div>
                    <div
                      className={`font-bold px-2 py-1 rounded ${
                        month.balance >= 0
                          ? "bg-emerald-100 text-emerald-700 dark:bg-emerald-900/30 dark:text-emerald-300"
                          : "bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-300"
                      }`}
                    >
                      ${month.balance.toFixed(0)}
                    </div>
                  </div>
                </button>

                {isExpanded && (
                  <div className="border-t border-slate-100 dark:border-slate-800 bg-slate-50/30 dark:bg-slate-900/30 p-4">
                    {month.events.length === 0 ? (
                      <p className="text-center text-slate-500 text-sm py-2">
                        No hay movimientos proyectados.
                      </p>
                    ) : (
                      <div className="space-y-2">
                        {month.events.map((event, idx) => (
                          <div
                            key={idx}
                            className="flex items-center justify-between text-sm p-2 rounded hover:bg-white dark:hover:bg-slate-800 transition-colors"
                          >
                            <div className="flex items-center gap-3">
                              <div
                                className={`w-1.5 h-1.5 rounded-full ${
                                  event.type === "income"
                                    ? "bg-emerald-500"
                                    : "bg-red-500"
                                }`}
                              />
                              <span className="text-slate-500 dark:text-slate-400 w-24">
                                {event.date.toLocaleDateString()}
                              </span>
                              <span className="font-medium text-slate-700 dark:text-slate-200">
                                {event.title}
                              </span>
                              <span className="text-xs text-slate-400 px-1.5 py-0.5 bg-slate-100 dark:bg-slate-800 rounded border border-slate-200 dark:border-slate-700">
                                {event.frequency}
                              </span>
                            </div>
                            <span
                              className={`font-medium ${
                                event.type === "income"
                                  ? "text-emerald-600"
                                  : "text-red-600"
                              }`}
                            >
                              {event.type === "income" ? "+" : "-"}$
                              {event.amount.toFixed(2)}
                            </span>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                )}
              </div>
            );
          })}
        </div>

        <div className="p-4 border-t border-slate-100 dark:border-slate-800 bg-slate-50/50 dark:bg-slate-900/50 rounded-b-2xl">
          <p className="text-xs text-slate-500 dark:text-slate-400 text-center">
            * Estas proyecciones son estimaciones basadas en tus configuraciones
            actuales y pueden variar.
          </p>
        </div>
      </div>
    </div>
  );
};
