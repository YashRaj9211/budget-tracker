import { useState } from 'react';
import { Trash2, Info, Users, Wallet, EyeOff, CloudOff } from 'lucide-react';
import type { Transaction } from '../../types';
import { useTransactionStore } from '../../stores/transactionStore';
import { useSplitStore } from '../../stores/splitStore';
import { useNavigate } from 'react-router';
import { getCategoryVisual } from '../../utils/indianCategoryIcons';
import TransactionCardView, { CardAction, Chip } from './TransactionCardView';

interface TransactionCardProps {
	transaction: Transaction;
}

const fmt = (n: number) =>
	n.toLocaleString(undefined, { minimumFractionDigits: 0, maximumFractionDigits: 2 });

const isReal = (v?: string) => !!v && v.toLowerCase() !== 'default';

function TransactionCard({ transaction }: TransactionCardProps) {
	const [isDeleting, setIsDeleting] = useState(false);
	const deleteTransaction = useTransactionStore((s) => s.deleteTransaction);
	const setSelectedGroupId = useSplitStore((s) => s.setSelectedGroupId);
	const navigate = useNavigate();
	const isIncome = transaction.type === 'income';

	const visual = getCategoryVisual(
		transaction.category,
		transaction.description,
		isIncome,
		transaction.isSplit
	);

	const formattedAmount = `${isIncome ? '+₹' : '-₹'}${fmt(transaction.amount)}`;

	let subAmount: { text: string; className: string } | null = null;
	if (transaction.isSplit) {
		if (transaction.paidByMe && transaction.lentAmount) {
			subAmount = { text: `Lent ₹${fmt(transaction.lentAmount)}`, className: 'text-lavender-deep font-medium' };
		} else if (transaction.paidByMe && (transaction.totalAmount ?? 0) > transaction.amount) {
			subAmount = { text: 'Settled', className: 'text-text-muted' };
		} else if (!transaction.paidByMe) {
			subAmount = { text: 'You owe', className: 'text-danger font-medium' };
		}
	} else if (transaction.totalAmount && transaction.totalAmount !== transaction.amount) {
		subAmount = { text: `of ₹${fmt(transaction.totalAmount)}`, className: 'text-text-muted' };
	}

	const hasCategory = isReal(transaction.category);
	const hasAccount = isReal(transaction.account);

	return (
		<TransactionCardView
			icon={visual.icon}
			iconClassName={visual.bg}
			title={transaction.description}
			amount={formattedAmount}
			amountClassName={isIncome ? 'text-mint-deep' : 'text-text'}
			sub={subAmount}
			chips={
				<>
					{hasCategory && <Chip>{transaction.category}</Chip>}
					{hasAccount && (
						<Chip>
							<Wallet size={10} strokeWidth={1.75} />
							{transaction.account}
						</Chip>
					)}
					{transaction.isSplit && (
						<Chip className="!text-lavender-deep">
							<Users size={10} strokeWidth={1.75} />
							Split
						</Chip>
					)}
					{transaction.includeInBudget === false && (
						<Chip>
							<EyeOff size={10} strokeWidth={1.75} />
							Not in budget
						</Chip>
					)}
					{transaction.syncStatus === 'pending' && (
						<Chip className="!bg-danger-soft !text-danger">
							<CloudOff size={10} strokeWidth={1.75} />
							Not synced
						</Chip>
					)}
				</>
			}
			actions={() => (
				<>
					{transaction.isSplit && transaction.groupId ? (
						<CardAction
							label="View group in split"
							onClick={() => {
								if (transaction.groupId) {
									setSelectedGroupId(transaction.groupId);
									navigate('/split');
								}
							}}
						>
							<Users size={13} strokeWidth={1.5} />
						</CardAction>
					) : null}
					<CardAction
						label="Delete transaction"
						tone="danger"
						disabled={isDeleting}
						onClick={async () => {
							if (isDeleting) return;
							setIsDeleting(true);
							try {
								await deleteTransaction(transaction.id);
							} finally {
								setIsDeleting(false);
							}
						}}
					>
						<Trash2 size={13} strokeWidth={1.5} />
					</CardAction>
					<CardAction label="View details" tone="surface" onClick={() => navigate(`/transaction/${transaction.id}`)}>
						<Info size={13} strokeWidth={1.75} />
					</CardAction>
				</>
			)}
		/>
	);
}

export default TransactionCard;
