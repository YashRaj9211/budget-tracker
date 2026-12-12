import { Settings, CalendarRange, PlusCircle, ListFilter } from 'lucide-react';
import { Link } from 'react-router';
import { Card } from '../ui/Card';
import ProgressBar from '../ui/ProgressBar';
import Chip from '../ui/Chip';
import { useDailyBudget } from '../../hooks/useDailyBudget';
import { formatDisplayDate } from '../../utils/date';

interface DailyBudgetCardProps {
	/** When set, tapping the card toggles the budget-only expense list. */
	onToggleExpenses?: () => void;
	expensesShown?: boolean;
}

function DailyBudgetCard({ onToggleExpenses, expensesShown = false }: DailyBudgetCardProps) {
	const budgetData = useDailyBudget();

	if (!budgetData.hasBudget) {
		return (
			<Card variant="white" className="flex flex-col items-center justify-center gap-3 text-center my-4 py-8">
				<CalendarRange size={28} className="text-text-muted" />
				<div>
					<p className="text-[15px] font-medium text-text">No active budget</p>
					<p className="text-[12px] text-text-muted mt-1">
						Set up a budget with a date range to track your spending.
					</p>
				</div>
				<Link
					to="/budget"
					className="flex items-center gap-1.5 text-sm font-medium bg-ink text-white rounded-full px-5 py-2.5 mt-2 active:scale-[0.98] transition-transform"
				>
					<PlusCircle size={16} />
					Create Budget
				</Link>
			</Card>
		);
	}

	const {
		budget,
		totalLimit,
		daysRemaining,
		dailyAllowance,
		progressPercent,
		isOverToday,
		isActive,
		isAlert,
		rangeExpense,
	} = budgetData;

	const mood = isOverToday || rangeExpense > totalLimit ? 'over' : isAlert ? 'watchful' : 'happy';

	return (
		<Card
			variant="ink"
			className={`!p-5 my-4 ${onToggleExpenses ? 'cursor-pointer active:scale-[0.99] transition-transform' : ''}`}
			onClick={onToggleExpenses}
			role={onToggleExpenses ? 'button' : undefined}
			tabIndex={onToggleExpenses ? 0 : undefined}
			aria-pressed={onToggleExpenses ? expensesShown : undefined}
			onKeyDown={(e) => {
				if (onToggleExpenses && (e.key === 'Enter' || e.key === ' ')) {
					e.preventDefault();
					onToggleExpenses();
				}
			}}
		>
			<div className="flex justify-between items-start mb-2">
				<div>
					<h3 className="text-[15px] font-medium text-white mb-1">Budget</h3>
					<p className="text-[12px] text-text-on-ink-muted flex items-center gap-1">
						<CalendarRange size={12} />
						{formatDisplayDate(budget.startDate)} → {formatDisplayDate(budget.endDate)}
					</p>
				</div>
				<Link
					to="/budget"
					onClick={(e) => e.stopPropagation()}
					className="text-text-on-ink-muted hover:text-white transition-colors flex items-center"
					aria-label="Budget settings"
				>
					<Settings size={20} />
				</Link>
			</div>

			{/* The pot shows how the budget is going: full, running low or tipped over */}
			<div className="flex items-end justify-between gap-2 mb-4">
				<div className="flex flex-col items-start gap-2">
					<span className="text-[12px] text-text-on-ink-muted">Today's allowance</span>
					<span className="text-[36px] leading-none font-medium text-white tabular-nums">
						₹{dailyAllowance > 0 ? dailyAllowance.toFixed(0) : '0'}
					</span>
					{isActive && totalLimit > 0 && (
						<Chip variant={isOverToday ? 'negative' : 'positive'}>
							{isOverToday ? "Over budget" : "Under budget"}
						</Chip>
					)}
				</div>
				<img src={`/illustrations/budget_${mood}.png`} alt="" className="h-28 w-28 min-w-0 object-contain object-bottom" />
			</div>

			<div className="mb-4">
				<ProgressBar progress={progressPercent} variant="ink" />
			</div>

			<div className="flex justify-between items-center text-[12px] text-text-on-ink-muted">
				<span>₹{rangeExpense.toFixed(0)} of ₹{totalLimit.toFixed(0)}</span>
				<span>{daysRemaining} days left</span>
			</div>
			{onToggleExpenses && (
				/* Filter state shows in the hint's brightness, not in a colored border. */
				<p className={`mt-3 pt-3 border-t border-white/10 text-[12px] flex items-center gap-2 transition-colors ${expensesShown ? 'text-white' : 'text-text-on-ink-muted'}`}>
					<ListFilter size={12} />
					{expensesShown ? 'Showing budget expenses · tap to show all' : 'Tap to see expenses in this budget'}
				</p>
			)}
		</Card>
	);
}

export default DailyBudgetCard;
