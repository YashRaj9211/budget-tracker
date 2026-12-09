import { useState } from 'react';
import type React from 'react';
import { Edit2, Trash2, Info, Users, Wallet, Clock, EyeOff, CloudOff } from 'lucide-react';
import type { Transaction } from '../../types';
import { useTransactionStore } from '../../stores/transactionStore';
import { useSplitStore } from '../../stores/splitStore';
import { useNavigate } from 'react-router';
import { getCategoryVisual } from '../../utils/indianCategoryIcons';

interface TransactionCardProps {
	transaction: Transaction;
}

const fmt = (n: number) =>
	n.toLocaleString(undefined, { minimumFractionDigits: 0, maximumFractionDigits: 2 });

const isReal = (v?: string) => !!v && v.toLowerCase() !== 'default';

function formatTime(ts?: number) {
	if (!ts) return '';
	return new Date(ts).toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' });
}

function Chip({ children, className = '' }: { children: React.ReactNode; className?: string }) {
	return (
		<span
			className={`inline-flex items-center gap-1 rounded-full px-1.5 py-0.5 text-[10.5px] leading-none font-medium whitespace-nowrap bg-surface text-text-muted ${className}`}
		>
			{children}
		</span>
	);
}

function TransactionCard({ transaction }: TransactionCardProps) {
	const [showActions, setShowActions] = useState(false);
	const [isDeleting, setIsDeleting] = useState(false);
	const deleteTransaction = useTransactionStore((s) => s.deleteTransaction);
	const setEditingTransaction = useTransactionStore((s) => s.setEditingTransaction);
	const setSelectedGroupId = useSplitStore((s) => s.setSelectedGroupId);
	const navigate = useNavigate();
	const isIncome = transaction.type === 'income';

	const handleCardClick = () => {
		setShowActions((prev) => !prev);
	};

	const visual = getCategoryVisual(
		transaction.category,
		transaction.description,
		isIncome,
		transaction.isSplit
	);

	const formattedAmount = `${isIncome ? '+₹' : '-₹'}${transaction.amount.toLocaleString(undefined, {
		minimumFractionDigits: 0,
		maximumFractionDigits: 2,
	})}`;

	let subAmount: { text: string; className: string } | null = null;
	if (transaction.isSplit) {
		if (transaction.paidByMe && transaction.lentAmount) {
			subAmount = { text: `Lent ₹${fmt(transaction.lentAmount)}`, className: 'text-lavender-deep font-medium' };
		} else if (!transaction.paidByMe) {
			subAmount = { text: 'You owe', className: 'text-danger font-medium' };
		}
	} else if (transaction.totalAmount && transaction.totalAmount !== transaction.amount) {
		subAmount = { text: `of ₹${fmt(transaction.totalAmount)}`, className: 'text-text-muted' };
	}

	const time = formatTime(transaction.createdAt);
	const hasCategory = isReal(transaction.category);
	const hasAccount = isReal(transaction.account);

	const rightContent = (
		<div className="relative flex items-center justify-end min-h-8 min-w-[70px]">
			{/* Price Display */}
			<div
				className={`flex items-center justify-end transition-all duration-200 ease-out ${
					showActions
						? 'opacity-0 scale-90 pointer-events-none'
						: 'opacity-100 scale-100'
				}`}
			>
				<div className="flex flex-col items-end">
					<span className={`text-[15px] font-medium shrink-0 ${isIncome ? 'text-mint-deep' : 'text-text'}`}>
						{formattedAmount}
					</span>
					{subAmount && (
						<span className={`text-[11px] mt-0.5 whitespace-nowrap ${subAmount.className}`}>
							{subAmount.text}
						</span>
					)}
				</div>
			</div>

			{/* Inline Action Swap Buttons */}
			<div
				className={`absolute right-0 flex items-center gap-1.5 transition-all duration-200 ease-out ${
					showActions
						? 'opacity-100 scale-100 pointer-events-auto'
						: 'opacity-0 scale-90 pointer-events-none'
				}`}
				onClick={(e) => e.stopPropagation()}
			>
				{transaction.isSplit && transaction.groupId ? (
					<button
						type="button"
						onClick={(e) => {
							e.stopPropagation();
							if (transaction.groupId) {
								setSelectedGroupId(transaction.groupId);
								navigate('/split');
							}
						}}
						className="w-7 h-7 rounded-full flex items-center justify-center bg-card text-text-muted hover:text-text hover:bg-surface transition-colors cursor-pointer shadow-2xs border border-border/40"
						title="View group"
						aria-label="View group in split"
					>
						<Users size={13} strokeWidth={1.5} />
					</button>
				) : transaction.isSplit ? null : (
					<button
						type="button"
						onClick={(e) => {
							e.stopPropagation();
							setEditingTransaction(transaction);
						}}
						className="w-7 h-7 rounded-full flex items-center justify-center bg-card text-text-muted hover:text-text hover:bg-surface transition-colors cursor-pointer shadow-2xs border border-border/40"
						title="Edit transaction"
						aria-label="Edit transaction"
					>
						<Edit2 size={13} strokeWidth={1.5} />
					</button>
				)}

				<button
					type="button"
					onClick={async (e) => {
						e.stopPropagation();
						if (isDeleting) return;
						setIsDeleting(true);
						try {
							await deleteTransaction(transaction.id);
						} finally {
							setIsDeleting(false);
						}
					}}
					disabled={isDeleting}
					className="w-7 h-7 rounded-full flex items-center justify-center bg-card text-danger hover:bg-danger-soft transition-colors cursor-pointer shadow-2xs border border-danger/30 disabled:opacity-50"
					title="Delete transaction"
					aria-label="Delete transaction"
				>
					<Trash2 size={13} strokeWidth={1.5} />
				</button>

				<button
					type="button"
					onClick={(e) => {
						e.stopPropagation();
						navigate(`/transaction/${transaction.id}`);
					}}
					className="w-7 h-7 rounded-full flex items-center justify-center bg-surface text-text-muted hover:text-text hover:bg-card transition-colors cursor-pointer shadow-2xs border border-border/40"
					title="View details"
					aria-label="View details"
				>
					<Info size={13} strokeWidth={1.75} />
				</button>
			</div>
		</div>
	);

	return (
		<div
			onClick={handleCardClick}
			className="rounded-[16px] px-2.5 transition-colors hover:bg-surface/50 cursor-pointer select-none"
		>
			<div className="flex items-center justify-between py-2.5">
				<div className="flex items-center gap-3 min-w-0">
					<div className={`w-10 h-10 rounded-full flex items-center justify-center shrink-0 ${visual.bg || 'bg-surface text-text'}`}>
						{visual.icon}
					</div>
					<div className="flex flex-col min-w-0">
						<span className="text-[14px] font-medium text-text truncate">{transaction.description}</span>
						<div className="flex flex-wrap items-center gap-1 mt-1">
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
							{time && (
								<span className="inline-flex items-center gap-0.5 text-[10.5px] text-text-muted whitespace-nowrap">
									<Clock size={10} strokeWidth={1.75} />
									{time}
								</span>
							)}
						</div>
					</div>
				</div>
				<div className="shrink-0 ml-3">{rightContent}</div>
			</div>
		</div>
	);
}

export default TransactionCard;
