import React, { useMemo } from "react";
import ReactECharts from "echarts-for-react";
import {
  TrendingUp,
  TrendingDown,
  DollarSign,
  PiggyBank,
  Wallet,
} from "lucide-react";
import type { Expense } from "../../expenses/types/expense.types";
import type { Budget } from "../../budgets/types/budget.types";
import type { Income } from "../../incomes/types/income.types";
import type { SavingGoal } from "../../savings/types/saving.types";

interface DashboardProps {
  expenses: Expense[];
  recurringExpenses: Expense[];
  budgets: Budget[];
  incomes: Income[];
  savings: SavingGoal[];
  selectedDate: Date | null;
}

export const Dashboard: React.FC<DashboardProps> = ({
  expenses,
  recurringExpenses,
  budgets,
  incomes,
  savings,
  selectedDate,
}) => {
  const {
    totalIncomes,
    totalExpenses,
    totalSavings,
    balance,
    availableBalance,
  } = useMemo(() => {
    const inc = incomes.reduce((sum, i) => sum + Number(i.amount), 0);
    const exp = expenses.reduce((sum, e) => sum + Number(e.amount), 0);
    const sav = savings.reduce((sum, s) => sum + Number(s.currentAmount), 0);
    const bal = inc - exp;

    return {
      totalIncomes: inc,
      totalExpenses: exp,
      totalSavings: sav,
      balance: bal,
      availableBalance: bal - sav,
    };
  }, [expenses, incomes, savings]);

  const pieOption = useMemo(() => {
    const grouped = expenses.reduce((acc, expense) => {
      acc[expense.category] =
        (acc[expense.category] || 0) + Number(expense.amount);
      return acc;
    }, {} as Record<string, number>);

    const data = Object.entries(grouped).map(([name, value]) => ({
      name,
      value,
    }));

    return {
      tooltip: {
        trigger: "item",
        formatter: "{b}: ${c} ({d}%)",
      },
      legend: {
        bottom: "0%",
        left: "center",
      },
      series: [
        {
          name: "Gastos",
          type: "pie",
          radius: ["40%", "70%"],
          avoidLabelOverlap: false,
          itemStyle: {
            borderRadius: 10,
            borderColor: "#fff",
            borderWidth: 2,
          },
          label: {
            show: false,
            position: "center",
          },
          emphasis: {
            label: {
              show: true,
              fontSize: 20,
              fontWeight: "bold",
            },
          },
          labelLine: {
            show: false,
          },
          data: data,
        },
      ],
    };
  }, [expenses]);

  const barOption = useMemo(() => {
    const categories = budgets.map((b) => b.category);
    const budgetData = budgets.map((b) => Number(b.amount));

    const spentData = budgets.map((b) => {
      // 1. Gasto Real (ya registrado)
      const actualSpent = expenses
        .filter((e) => e.category === b.category)
        .reduce((sum, e) => sum + Number(e.amount), 0);

      // 2. Proyección Recurrente (futuro en este mes)
      let projectedSpent = 0;

      if (selectedDate) {
        const startOfMonth = new Date(
          selectedDate.getFullYear(),
          selectedDate.getMonth(),
          1
        );
        const endOfMonth = new Date(
          selectedDate.getFullYear(),
          selectedDate.getMonth() + 1,
          0
        );
        const today = new Date();
        today.setHours(0, 0, 0, 0);

        // Solo proyectar si estamos viendo el mes actual o futuro
        if (endOfMonth >= today) {
          const categoryRecurring = recurringExpenses.filter(
            (r) => r.category === b.category
          );

          categoryRecurring.forEach((recurring) => {
            if (!recurring.nextOccurrence) return;

            let nextDate = new Date(recurring.nextOccurrence);
            // Asegurar que nextDate tenga hora 00:00:00 para comparaciones correctas
            nextDate = new Date(
              nextDate.toISOString().split("T")[0] + "T00:00:00"
            );

            // Mientras la próxima ocurrencia esté dentro del mes seleccionado
            while (nextDate <= endOfMonth) {
              // Solo sumar si es una fecha futura (o hoy) que aún no está en "expenses"
              // (Asumimos que expenses ya tiene lo de hoy si ya se ejecutó el cron,
              // pero para proyección visual es mejor sumar si nextDate >= today)
              if (nextDate >= today) {
                projectedSpent += Number(recurring.amount);
              }

              // Avanzar fecha
              switch (recurring.frequency) {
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
        }
      }

      return actualSpent + projectedSpent;
    });

    return {
      tooltip: {
        trigger: "axis",
        axisPointer: {
          type: "shadow",
        },
        formatter: (params: any) => {
          const budget = params[0];
          const spent = params[1];
          // Calcular cuánto es real vs proyectado sería ideal, pero por ahora mostramos el total
          return `
            <div class="font-bold mb-1">${budget.axisValue}</div>
            <div class="flex justify-between gap-4">
              <span style="color:${budget.color}">Presupuesto:</span>
              <span class="font-bold">$${Number(budget.value).toFixed(2)}</span>
            </div>
            <div class="flex justify-between gap-4">
              <span style="color:${spent.color}">Gastado + Proyectado:</span>
              <span class="font-bold">$${Number(spent.value).toFixed(2)}</span>
            </div>
          `;
        },
      },
      legend: {
        data: ["Presupuesto", "Gastado (Inc. Proyección)"],
        bottom: "0%",
      },
      grid: {
        left: "3%",
        right: "4%",
        bottom: "10%",
        containLabel: true,
      },
      xAxis: {
        type: "category",
        data: categories,
      },
      yAxis: {
        type: "value",
      },
      series: [
        {
          name: "Presupuesto",
          type: "bar",
          data: budgetData,
          itemStyle: { color: "#82ca9d" },
        },
        {
          name: "Gastado (Inc. Proyección)",
          type: "bar",
          data: spentData,
          itemStyle: { color: "#8884d8" },
        },
      ],
    };
  }, [expenses, budgets, recurringExpenses, selectedDate]);

  const balanceOption = useMemo(() => {
    return {
      tooltip: {
        trigger: "item",
      },
      legend: {
        top: "5%",
        left: "center",
      },
      series: [
        {
          name: "Flujo",
          type: "pie",
          radius: ["40%", "70%"],
          center: ["50%", "70%"],
          startAngle: 180,
          endAngle: 360,
          data: [
            {
              value: totalIncomes,
              name: "Ingresos",
              itemStyle: { color: "#10b981" },
            },
            {
              value: totalExpenses,
              name: "Gastos",
              itemStyle: { color: "#ef4444" },
            },
            {
              value: totalSavings,
              name: "Ahorros",
              itemStyle: { color: "#3b82f6" },
            },
          ],
        },
      ],
    };
  }, [totalIncomes, totalExpenses, totalSavings]);

  if (
    expenses.length === 0 &&
    budgets.length === 0 &&
    incomes.length === 0 &&
    savings.length === 0
  ) {
    return null;
  }

  return (
    <div className="space-y-8 mb-12">
      {/* Tarjetas de Resumen */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {/* Ingresos */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between mb-4">
            <div className="p-3 bg-emerald-50 dark:bg-emerald-900/20 rounded-xl">
              <TrendingUp className="w-6 h-6 text-emerald-600 dark:text-emerald-400" />
            </div>
            <span className="text-xs font-medium text-emerald-600 dark:text-emerald-400 bg-emerald-50 dark:bg-emerald-900/20 px-2 py-1 rounded-lg">
              +Ingresos
            </span>
          </div>
          <div>
            <p className="text-sm text-slate-500 dark:text-slate-400 mb-1">
              Ingresos Totales
            </p>
            <h3 className="text-2xl font-bold text-slate-900 dark:text-white">
              ${totalIncomes.toFixed(2)}
            </h3>
          </div>
        </div>

        {/* Gastos */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between mb-4">
            <div className="p-3 bg-red-50 dark:bg-red-900/20 rounded-xl">
              <TrendingDown className="w-6 h-6 text-red-600 dark:text-red-400" />
            </div>
            <span className="text-xs font-medium text-red-600 dark:text-red-400 bg-red-50 dark:bg-red-900/20 px-2 py-1 rounded-lg">
              -Gastos
            </span>
          </div>
          <div>
            <p className="text-sm text-slate-500 dark:text-slate-400 mb-1">
              Gastos Totales
            </p>
            <h3 className="text-2xl font-bold text-slate-900 dark:text-white">
              ${totalExpenses.toFixed(2)}
            </h3>
          </div>
        </div>

        {/* Ahorros */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm hover:shadow-md transition-shadow">
          <div className="flex items-center justify-between mb-4">
            <div className="p-3 bg-blue-50 dark:bg-blue-900/20 rounded-xl">
              <PiggyBank className="w-6 h-6 text-blue-600 dark:text-blue-400" />
            </div>
            <span className="text-xs font-medium text-blue-600 dark:text-blue-400 bg-blue-50 dark:bg-blue-900/20 px-2 py-1 rounded-lg">
              Ahorrado
            </span>
          </div>
          <div>
            <p className="text-sm text-slate-500 dark:text-slate-400 mb-1">
              En Alcancía
            </p>
            <h3 className="text-2xl font-bold text-slate-900 dark:text-white">
              ${totalSavings.toFixed(2)}
            </h3>
          </div>
        </div>

        {/* Disponible Real */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm hover:shadow-md transition-shadow ring-2 ring-indigo-500/20 dark:ring-indigo-500/40">
          <div className="flex items-center justify-between mb-4">
            <div className="p-3 bg-indigo-50 dark:bg-indigo-900/20 rounded-xl">
              <Wallet className="w-6 h-6 text-indigo-600 dark:text-indigo-400" />
            </div>
            <span className="text-xs font-medium text-indigo-600 dark:text-indigo-400 bg-indigo-50 dark:bg-indigo-900/20 px-2 py-1 rounded-lg">
              Disponible
            </span>
          </div>
          <div>
            <p className="text-sm text-slate-500 dark:text-slate-400 mb-1">
              Para Gastar
            </p>
            <h3
              className={`text-2xl font-bold ${
                availableBalance >= 0
                  ? "text-indigo-600 dark:text-indigo-400"
                  : "text-red-600 dark:text-red-400"
              }`}
            >
              ${availableBalance.toFixed(2)}
            </h3>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        {/* Gráfico de Balance (Ingresos vs Gastos vs Ahorros) */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm min-w-0">
          <h3 className="text-lg font-bold mb-6 text-slate-900 dark:text-white">
            Flujo de Dinero
          </h3>
          <ReactECharts
            option={balanceOption}
            style={{ height: "300px", width: "100%" }}
          />
        </div>

        {/* Gráfico de Gastos por Categoría */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm min-w-0">
          <h3 className="text-lg font-bold mb-6 text-slate-900 dark:text-white">
            Gastos por Categoría
          </h3>
          <ReactECharts
            option={pieOption}
            style={{ height: "300px", width: "100%" }}
          />
        </div>

        {/* Gráfico de Presupuesto vs Gasto */}
        <div className="bg-white dark:bg-slate-800 p-6 rounded-2xl border border-slate-200 dark:border-slate-700 shadow-sm min-w-0">
          <h3 className="text-lg font-bold mb-6 text-slate-900 dark:text-white">
            Presupuesto vs Gasto
          </h3>
          {budgets.length > 0 ? (
            <ReactECharts
              option={barOption}
              style={{ height: "300px", width: "100%" }}
            />
          ) : (
            <div className="h-[300px] flex items-center justify-center text-slate-500 text-sm">
              No hay presupuestos definidos para comparar.
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
