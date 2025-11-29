import React from "react";
import { ChevronLeft, ChevronRight, Calendar, X } from "lucide-react";

interface DateFilterProps {
  currentDate: Date | null;
  onDateChange: (date: Date | null) => void;
}

export const DateFilter: React.FC<DateFilterProps> = ({
  currentDate,
  onDateChange,
}) => {
  const handlePrevMonth = () => {
    if (!currentDate) {
      onDateChange(new Date());
      return;
    }
    const newDate = new Date(currentDate);
    newDate.setMonth(newDate.getMonth() - 1);
    onDateChange(newDate);
  };

  const handleNextMonth = () => {
    if (!currentDate) {
      onDateChange(new Date());
      return;
    }
    const newDate = new Date(currentDate);
    newDate.setMonth(newDate.getMonth() + 1);
    onDateChange(newDate);
  };

  const formatMonthYear = (date: Date) => {
    return date.toLocaleDateString("es-ES", {
      month: "long",
      year: "numeric",
    });
  };

  return (
    <div className="flex items-center gap-2 bg-white dark:bg-slate-800 p-1.5 rounded-lg border border-slate-200 dark:border-slate-700 shadow-sm">
      <div className="flex items-center">
        <button
          onClick={handlePrevMonth}
          className="p-1.5 hover:bg-slate-100 dark:hover:bg-slate-700 rounded-md text-slate-500 dark:text-slate-400 transition-colors"
          title="Mes anterior"
        >
          <ChevronLeft className="w-4 h-4" />
        </button>

        <div className="flex items-center gap-2 px-3 min-w-[140px] justify-center">
          <Calendar className="w-4 h-4 text-slate-400" />
          <span className="text-sm font-medium text-slate-700 dark:text-slate-200 capitalize">
            {currentDate ? formatMonthYear(currentDate) : "Todo el historial"}
          </span>
        </div>

        <button
          onClick={handleNextMonth}
          className="p-1.5 hover:bg-slate-100 dark:hover:bg-slate-700 rounded-md text-slate-500 dark:text-slate-400 transition-colors"
          title="Mes siguiente"
        >
          <ChevronRight className="w-4 h-4" />
        </button>
      </div>

      {currentDate && (
        <>
          <div className="w-px h-4 bg-slate-200 dark:bg-slate-700 mx-1" />
          <button
            onClick={() => onDateChange(null)}
            className="p-1.5 hover:bg-red-50 dark:hover:bg-red-900/20 text-slate-400 hover:text-red-500 rounded-md transition-colors"
            title="Ver todo"
          >
            <X className="w-4 h-4" />
          </button>
        </>
      )}
    </div>
  );
};
