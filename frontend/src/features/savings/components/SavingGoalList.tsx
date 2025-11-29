import React, { useState } from "react";
import { Trash2, Target, Calendar, Plus, Minus } from "lucide-react";
import type { SavingGoal, UpdateSavingGoalDto } from "../types/saving.types";
import { FundsDialog, type TransactionType } from "./FundsDialog";

interface SavingGoalListProps {
  savings: SavingGoal[];
  onDelete: (id: string) => void;
  onUpdate: (id: string, data: UpdateSavingGoalDto) => void;
}

export const SavingGoalList: React.FC<SavingGoalListProps> = ({
  savings,
  onDelete,
  onUpdate,
}) => {
  const [dialogState, setDialogState] = useState<{
    isOpen: boolean;
    goal: SavingGoal | null;
    type: TransactionType;
  }>({
    isOpen: false,
    goal: null,
    type: "deposit",
  });

  if (savings.length === 0) {
    return (
      <div className="text-center py-12 text-slate-500 dark:text-slate-400">
        <Target className="w-12 h-12 mx-auto mb-4 opacity-50" />
        <p>No hay metas de ahorro definidas</p>
      </div>
    );
  }

  const calculateProgress = (current: number, target: number) => {
    if (target === 0) return 0;
    return Math.min(100, (current / target) * 100);
  };

  const handleTransaction = (amount: number) => {
    const { goal, type } = dialogState;
    if (goal) {
      const current = Number(goal.currentAmount);
      const newAmount =
        type === "deposit" ? current + amount : current - amount;

      onUpdate(goal.id, {
        currentAmount: newAmount,
      });
      setDialogState({ ...dialogState, isOpen: false });
    }
  };

  const openDialog = (goal: SavingGoal, type: TransactionType) => {
    setDialogState({
      isOpen: true,
      goal,
      type,
    });
  };

  return (
    <>
      <div className="space-y-4">
        {savings.map((goal) => {
          const progress = calculateProgress(
            Number(goal.currentAmount),
            Number(goal.targetAmount)
          );

          return (
            <div
              key={goal.id}
              className="bg-white dark:bg-slate-800 p-4 rounded-xl border border-slate-200 dark:border-slate-700 shadow-sm group hover:shadow-md transition-shadow"
            >
              <div className="flex items-start justify-between mb-3">
                <div className="flex items-center gap-3">
                  <div className="p-2 bg-blue-50 dark:bg-blue-900/20 rounded-lg">
                    <Target className="w-5 h-5 text-blue-600 dark:text-blue-400" />
                  </div>
                  <div>
                    <h4 className="font-medium text-slate-900 dark:text-white">
                      {goal.title}
                    </h4>
                    <div className="flex items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
                      {goal.deadline && (
                        <span className="flex items-center gap-1">
                          <Calendar className="w-3 h-3" />
                          {new Date(goal.deadline).toLocaleDateString()}
                        </span>
                      )}
                    </div>
                  </div>
                </div>
                <button
                  onClick={() => onDelete(goal.id)}
                  className="text-slate-400 hover:text-red-500 transition-colors opacity-0 group-hover:opacity-100"
                  title="Eliminar meta"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>

              <div className="space-y-2">
                <div className="flex justify-between text-sm">
                  <span className="text-slate-600 dark:text-slate-300">
                    ${Number(goal.currentAmount).toFixed(2)}
                  </span>
                  <span className="text-slate-500 dark:text-slate-400">
                    de ${Number(goal.targetAmount).toFixed(2)}
                  </span>
                </div>

                <div className="h-2 bg-slate-100 dark:bg-slate-700 rounded-full overflow-hidden">
                  <div
                    className="h-full bg-blue-500 rounded-full transition-all duration-500"
                    style={{ width: `${progress}%` }}
                  />
                </div>

                <div className="flex justify-between items-center pt-2 gap-2">
                  <span className="text-xs font-medium text-blue-600 dark:text-blue-400 flex-1">
                    {progress.toFixed(1)}% completado
                  </span>

                  <div className="flex gap-2">
                    <button
                      onClick={() => openDialog(goal, "withdraw")}
                      disabled={Number(goal.currentAmount) <= 0}
                      className="flex items-center gap-1 text-xs px-2 py-1 bg-amber-50 dark:bg-amber-900/20 text-amber-600 dark:text-amber-400 rounded hover:bg-amber-100 dark:hover:bg-amber-900/40 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                      title="Retirar fondos"
                    >
                      <Minus className="w-3 h-3" />
                      Retirar
                    </button>
                    <button
                      onClick={() => openDialog(goal, "deposit")}
                      className="flex items-center gap-1 text-xs px-2 py-1 bg-blue-50 dark:bg-blue-900/20 text-blue-600 dark:text-blue-400 rounded hover:bg-blue-100 dark:hover:bg-blue-900/40 transition-colors"
                      title="Añadir fondos"
                    >
                      <Plus className="w-3 h-3" />
                      Añadir
                    </button>
                  </div>
                </div>
              </div>
            </div>
          );
        })}
      </div>

      <FundsDialog
        isOpen={dialogState.isOpen}
        goalTitle={dialogState.goal?.title || ""}
        currentAmount={Number(dialogState.goal?.currentAmount || 0)}
        type={dialogState.type}
        onConfirm={handleTransaction}
        onCancel={() => setDialogState({ ...dialogState, isOpen: false })}
      />
    </>
  );
};
