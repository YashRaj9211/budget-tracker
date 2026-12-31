import { Card } from '../ui/Card';
import { Checkbox } from '../ui/Checkbox';
import { useTransactionStore } from '../../stores/transactionStore';
import { toast } from '../../stores/toastStore';
import type { Transaction } from '../../types';

const inr = (n: number) => `₹${n.toLocaleString('en-IN', { maximumFractionDigits: 2 })}`;

/** Whether my share of a split uses up my budget. Works for bills other people added too. */
export default function ShareBudgetToggle({ transaction, className = '' }: { transaction: Transaction; className?: string }) {
	const setShareInBudget = useTransactionStore((s) => s.setShareInBudget);

	return (
		<Card variant="white" nested className={className}>
			<Checkbox
				checked={transaction.includeInBudget !== false}
				onChange={(next) => {
					setShareInBudget(transaction.id, next).catch(() => toast.error('Could not save your choice'));
				}}
				label={`Count my share (${inr(transaction.amount)}) in budget`}
				description="Only changes your budget. It stays in your total spending."
				className="w-full"
			/>
		</Card>
	);
}
