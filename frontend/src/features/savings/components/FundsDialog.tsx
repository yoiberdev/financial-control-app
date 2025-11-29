import React, { useState, useEffect } from "react";
import { X, DollarSign, ArrowDownCircle, ArrowUpCircle } from "lucide-react";

export type TransactionType = "deposit" | "withdraw";

interface FundsDialogProps {
  isOpen: boolean;
  goalTitle: string;
  currentAmount: number;
  type: TransactionType;
  onConfirm: (amount: number) => void;
  onCancel: () => void;
}

export const FundsDialog: React.FC<FundsDialogProps> = ({
  isOpen,
  goalTitle,
  currentAmount,
  type,
  onConfirm,
  onCancel,
}) => {
  const [amount, setAmount] = useState("");

  useEffect(() => {
    if (isOpen) setAmount("");
  }, [isOpen]);

  if (!isOpen) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const numAmount = parseFloat(amount);
    if (!isNaN(numAmount) && numAmount > 0) {
      onConfirm(numAmount);
    }
  };

  const isDeposit = type === "deposit";
  const maxWithdraw = type === "withdraw" ? currentAmount : Infinity;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm animate-in fade-in duration-200">
      <div className="bg-white dark:bg-slate-800 rounded-2xl shadow-xl max-w-sm w-full overflow-hidden animate-in zoom-in-95 duration-200 border border-slate-200 dark:border-slate-700">
        <div className="p-6">
          <div className="flex items-start justify-between mb-6">
            <div className="flex items-center gap-3">
              <div
                className={`p-3 rounded-xl ${
                  isDeposit
                    ? "bg-blue-50 dark:bg-blue-900/20"
                    : "bg-amber-50 dark:bg-amber-900/20"
                }`}
              >
                {isDeposit ? (
                  <ArrowUpCircle
                    className={`w-6 h-6 ${
                      isDeposit
                        ? "text-blue-600 dark:text-blue-400"
                        : "text-amber-600 dark:text-amber-400"
                    }`}
                  />
                ) : (
                  <ArrowDownCircle className="w-6 h-6 text-amber-600 dark:text-amber-400" />
                )}
              </div>
              <div>
                <h3 className="text-lg font-bold text-slate-900 dark:text-white">
                  {isDeposit ? "Añadir Fondos" : "Retirar Fondos"}
                </h3>
                <p className="text-xs text-slate-500 dark:text-slate-400">
                  {goalTitle}
                </p>
              </div>
            </div>
            <button
              onClick={onCancel}
              className="text-slate-400 hover:text-slate-500 dark:hover:text-slate-300 transition-colors"
            >
              <X className="w-5 h-5" />
            </button>
          </div>

          <form onSubmit={handleSubmit}>
            <div className="mb-6">
              <div className="flex justify-between mb-2">
                <label className="block text-sm font-medium text-slate-700 dark:text-slate-300">
                  Cantidad
                </label>
                {!isDeposit && (
                  <span className="text-xs text-slate-500">
                    Máx: ${currentAmount.toFixed(2)}
                  </span>
                )}
              </div>
              <div className="relative">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                  <DollarSign className="h-5 w-5 text-slate-400" />
                </div>
                <input
                  type="number"
                  min="0.01"
                  max={isDeposit ? undefined : maxWithdraw}
                  step="0.01"
                  required
                  autoFocus
                  value={amount}
                  onChange={(e) => setAmount(e.target.value)}
                  className="block w-full pl-10 pr-4 py-3 bg-slate-50 dark:bg-slate-900 border border-slate-200 dark:border-slate-700 rounded-xl text-slate-900 dark:text-white placeholder-slate-400 focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all text-lg font-medium"
                  placeholder="0.00"
                />
              </div>
            </div>

            <div className="flex gap-3">
              <button
                type="button"
                onClick={onCancel}
                className="flex-1 px-4 py-3 text-slate-700 dark:text-slate-300 bg-slate-100 dark:bg-slate-700 hover:bg-slate-200 dark:hover:bg-slate-600 rounded-xl font-medium transition-colors"
              >
                Cancelar
              </button>
              <button
                type="submit"
                disabled={
                  !amount ||
                  parseFloat(amount) <= 0 ||
                  (!isDeposit && parseFloat(amount) > maxWithdraw)
                }
                className={`flex-1 px-4 py-3 text-white rounded-xl font-medium transition-colors shadow-lg disabled:opacity-50 disabled:cursor-not-allowed ${
                  isDeposit
                    ? "bg-blue-600 hover:bg-blue-700 shadow-blue-500/20"
                    : "bg-amber-600 hover:bg-amber-700 shadow-amber-500/20"
                }`}
              >
                {isDeposit ? "Depositar" : "Retirar"}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
};
