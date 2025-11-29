import { useState, useMemo } from "react";
import { Wallet, Settings, Repeat } from "lucide-react";
import { Toaster, toast } from "sonner";
import { ExpenseForm } from "./features/expenses/components/ExpenseForm";
import { ExpenseList } from "./features/expenses/components/ExpenseList";
import { useExpenses } from "./features/expenses/hooks/useExpenses";
import { BudgetForm } from "./features/budgets/components/BudgetForm";
import { BudgetList } from "./features/budgets/components/BudgetList";
import { useBudgets } from "./features/budgets/hooks/useBudgets";
import { IncomeForm } from "./features/incomes/components/IncomeForm";
import { IncomeList } from "./features/incomes/components/IncomeList";
import { useIncomes } from "./features/incomes/hooks/useIncomes";
import { SavingGoalForm } from "./features/savings/components/SavingGoalForm";
import { SavingGoalList } from "./features/savings/components/SavingGoalList";
import { useSavings } from "./features/savings/hooks/useSavings";
import { Dashboard } from "./features/dashboard/components/Dashboard";
import { ConfirmDialog } from "./components/ui/ConfirmDialog";
import { DateFilter } from "./components/ui/DateFilter";
import { CategoryManager } from "./features/categories/components/CategoryManager";
import { RecurringManager } from "./features/expenses/components/RecurringManager";
import { ProjectionsModal } from "./features/projections/components/ProjectionsModal";
import type { CreateExpenseDto } from "./features/expenses/types/expense.types";
import type { CreateBudgetDto } from "./features/budgets/types/budget.types";
import type { CreateIncomeDto } from "./features/incomes/types/income.types";
import type {
  CreateSavingGoalDto,
  UpdateSavingGoalDto,
} from "./features/savings/types/saving.types";

function App() {
  const {
    expenses,
    recurringExpenses,
    loading,
    error,
    addExpense,
    removeExpense,
  } = useExpenses();
  const { budgets, addBudget, removeBudget } = useBudgets();
  const { incomes, recurringIncomes, addIncome, removeIncome } = useIncomes();
  const { savings, addSavingGoal, updateSavingGoal, removeSavingGoal } =
    useSavings();

  const [isCategoryManagerOpen, setIsCategoryManagerOpen] = useState(false);
  const [isRecurringManagerOpen, setIsRecurringManagerOpen] = useState(false);
  const [isProjectionsOpen, setIsProjectionsOpen] = useState(false);
  const [selectedDate, setSelectedDate] = useState<Date | null>(new Date());

  // Estado para el diálogo de confirmación
  const [confirmDialog, setConfirmDialog] = useState<{
    isOpen: boolean;
    title: string;
    message: string;
    onConfirm: () => void;
  }>({
    isOpen: false,
    title: "",
    message: "",
    onConfirm: () => {},
  });

  const closeConfirmDialog = () => {
    setConfirmDialog((prev) => ({ ...prev, isOpen: false }));
  };

  // Filtrado de datos
  const filteredExpenses = useMemo(() => {
    if (!selectedDate) return expenses;
    return expenses.filter((expense) => {
      const expenseDate = new Date(expense.date + "T00:00:00");
      return (
        expenseDate.getMonth() === selectedDate.getMonth() &&
        expenseDate.getFullYear() === selectedDate.getFullYear()
      );
    });
  }, [expenses, selectedDate]);

  const filteredIncomes = useMemo(() => {
    if (!selectedDate) return incomes;
    return incomes.filter((income) => {
      const incomeDate = new Date(income.date + "T00:00:00");
      return (
        incomeDate.getMonth() === selectedDate.getMonth() &&
        incomeDate.getFullYear() === selectedDate.getFullYear()
      );
    });
  }, [incomes, selectedDate]);

  const handleCreateExpense = async (data: CreateExpenseDto) => {
    try {
      await addExpense(data);
      toast.success("Gasto registrado correctamente");
    } catch (error) {
      toast.error("Error al registrar el gasto");
    }
  };

  const handleDeleteExpense = (id: string) => {
    setConfirmDialog({
      isOpen: true,
      title: "Eliminar Gasto",
      message:
        "¿Estás seguro de que deseas eliminar este gasto? Esta acción no se puede deshacer.",
      onConfirm: async () => {
        try {
          await removeExpense(id);
          toast.success("Gasto eliminado correctamente");
        } catch (error) {
          toast.error("Error al eliminar el gasto");
        }
        closeConfirmDialog();
      },
    });
  };

  const handleCreateBudget = async (data: CreateBudgetDto) => {
    try {
      await addBudget(data);
      toast.success("Presupuesto creado correctamente");
    } catch (error) {
      toast.error("Error al crear el presupuesto");
    }
  };

  const handleDeleteBudget = (id: string) => {
    setConfirmDialog({
      isOpen: true,
      title: "Eliminar Presupuesto",
      message: "¿Estás seguro de que deseas eliminar este presupuesto?",
      onConfirm: async () => {
        try {
          await removeBudget(id);
          toast.success("Presupuesto eliminado correctamente");
        } catch (error) {
          toast.error("Error al eliminar el presupuesto");
        }
        closeConfirmDialog();
      },
    });
  };

  const handleCreateIncome = async (data: CreateIncomeDto) => {
    try {
      await addIncome(data);
      toast.success("Ingreso registrado correctamente");
    } catch (error) {
      toast.error("Error al registrar el ingreso");
    }
  };

  const handleDeleteIncome = (id: string) => {
    setConfirmDialog({
      isOpen: true,
      title: "Eliminar Ingreso",
      message: "¿Estás seguro de que deseas eliminar este ingreso?",
      onConfirm: async () => {
        try {
          await removeIncome(id);
          toast.success("Ingreso eliminado correctamente");
        } catch (error) {
          toast.error("Error al eliminar el ingreso");
        }
        closeConfirmDialog();
      },
    });
  };

  const handleCreateSavingGoal = async (data: CreateSavingGoalDto) => {
    try {
      await addSavingGoal(data);
      toast.success("Meta de ahorro creada correctamente");
    } catch (error) {
      toast.error("Error al crear la meta de ahorro");
    }
  };

  const handleUpdateSavingGoal = async (
    id: string,
    data: UpdateSavingGoalDto
  ) => {
    try {
      await updateSavingGoal(id, data);
      toast.success("Meta de ahorro actualizada");
    } catch (error) {
      toast.error("Error al actualizar la meta");
    }
  };

  const handleDeleteSavingGoal = (id: string) => {
    setConfirmDialog({
      isOpen: true,
      title: "Eliminar Meta de Ahorro",
      message:
        "¿Estás seguro de que deseas eliminar esta meta? Los fondos ahorrados no se perderán del balance global, pero la meta desaparecerá.",
      onConfirm: async () => {
        try {
          await removeSavingGoal(id);
          toast.success("Meta de ahorro eliminada");
        } catch (error) {
          toast.error("Error al eliminar la meta");
        }
        closeConfirmDialog();
      },
    });
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-slate-50 dark:bg-slate-900 flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="min-h-screen bg-slate-50 dark:bg-slate-900 flex items-center justify-center">
        <div className="text-red-500 text-center">
          <p className="text-xl font-semibold mb-2">Error</p>
          <p>{error}</p>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-slate-900 transition-colors duration-200">
      <Toaster position="top-center" richColors />

      <ConfirmDialog
        isOpen={confirmDialog.isOpen}
        title={confirmDialog.title}
        message={confirmDialog.message}
        onConfirm={confirmDialog.onConfirm}
        onCancel={closeConfirmDialog}
      />

      <CategoryManager
        isOpen={isCategoryManagerOpen}
        onClose={() => setIsCategoryManagerOpen(false)}
      />

      <RecurringManager
        isOpen={isRecurringManagerOpen}
        onClose={() => setIsRecurringManagerOpen(false)}
      />

      <ProjectionsModal
        isOpen={isProjectionsOpen}
        onClose={() => setIsProjectionsOpen(false)}
        recurringExpenses={recurringExpenses}
        recurringIncomes={recurringIncomes}
      />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <header className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-8">
          <div className="flex items-center">
            <div className="p-3 bg-blue-600 rounded-xl shadow-lg shadow-blue-600/20">
              <Wallet className="w-8 h-8 text-white" />
            </div>
            <div className="ml-4">
              <h1 className="text-2xl font-bold text-slate-900 dark:text-white">
                Control Financiero
              </h1>
              <p className="text-slate-500 dark:text-slate-400">
                Resumen financiero personal
              </p>
            </div>
          </div>

          <div className="flex items-center gap-4">
            <DateFilter
              currentDate={selectedDate}
              onDateChange={setSelectedDate}
            />
            <button
              onClick={() => setIsRecurringManagerOpen(true)}
              className="p-2 text-slate-500 hover:text-indigo-600 dark:text-slate-400 dark:hover:text-indigo-400 transition-colors"
              title="Gestionar Suscripciones"
            >
              <Repeat className="w-6 h-6" />
            </button>
            <button
              onClick={() => setIsProjectionsOpen(true)}
              className="p-2 text-slate-500 hover:text-indigo-600 dark:text-slate-400 dark:hover:text-indigo-400 transition-colors"
              title="Ver Proyecciones"
            >
              <Wallet className="w-6 h-6" />
            </button>
            <button
              onClick={() => setIsCategoryManagerOpen(true)}
              className="p-2 text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200 transition-colors"
              title="Gestionar Categorías"
            >
              <Settings className="w-6 h-6" />
            </button>
          </div>
        </header>

        {/* Dashboard Section */}
        {/* Dashboard Section */}
        <Dashboard
          expenses={filteredExpenses}
          recurringExpenses={recurringExpenses}
          budgets={budgets}
          incomes={filteredIncomes}
          savings={savings}
          selectedDate={selectedDate}
        />

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-12">
          {/* Columna Izquierda: Formularios */}
          <div className="lg:col-span-1 space-y-8">
            <section>
              <h2 className="text-xl font-semibold mb-4 text-slate-900 dark:text-white">
                Nuevo Registro
              </h2>
              <div className="space-y-6">
                <ExpenseForm onSubmit={handleCreateExpense} />
                <IncomeForm onSubmit={handleCreateIncome} />
                <BudgetForm onSubmit={handleCreateBudget} />
                <SavingGoalForm onSubmit={handleCreateSavingGoal} />
              </div>
            </section>
          </div>

          {/* Columna Derecha: Listados */}
          <div className="lg:col-span-2 space-y-8">
            <section>
              <h2 className="text-xl font-semibold mb-4 text-slate-900 dark:text-white">
                Metas de Ahorro
              </h2>
              <SavingGoalList
                savings={savings}
                onDelete={handleDeleteSavingGoal}
                onUpdate={handleUpdateSavingGoal}
              />
            </section>

            <section>
              <h2 className="text-xl font-semibold mb-4 text-slate-900 dark:text-white">
                Ingresos Recientes
              </h2>
              <IncomeList
                incomes={filteredIncomes}
                onDelete={handleDeleteIncome}
              />
            </section>

            <section>
              <h2 className="text-xl font-semibold mb-4 text-slate-900 dark:text-white">
                Presupuestos Activos
              </h2>
              <BudgetList budgets={budgets} onDelete={handleDeleteBudget} />
            </section>

            <section>
              <h2 className="text-xl font-semibold mb-4 text-slate-900 dark:text-white">
                Gastos Recientes
              </h2>
              <ExpenseList
                expenses={filteredExpenses}
                onDelete={handleDeleteExpense}
              />
            </section>
          </div>
        </div>
      </div>
    </div>
  );
}

export default App;
