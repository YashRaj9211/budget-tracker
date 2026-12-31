import type { ReactNode } from 'react';
import { ArrowLeft, Edit2, Trash2, Users } from 'lucide-react';
import { Link, useNavigate, useParams } from 'react-router';
import { useTransactionStore } from '../stores/transactionStore';
import { useSplitStore } from '../stores/splitStore';
import { Card } from '../components/ui/Card';
import ShareBudgetToggle from '../components/split/ShareBudgetToggle';
import { getCategoryVisual } from '../utils/indianCategoryIcons';

const fmt = (n: number) =>
	n.toLocaleString(undefined, { minimumFractionDigits: 0, maximumFractionDigits: 2 });

const isReal = (v?: string) => !!v && v.toLowerCase() !== 'default';

function Row({ label, value }: { label: string; value: ReactNode }) {
	return (
		<div className="flex items-start justify-between gap-4 py-3">
			<span className="text-[13px] text-text-muted shrink-0">{label}</span>
			<span className="text-[14px] font-medium text-text text-right break-words min-w-0">{value}</span>
		</div>
	);
}

function TransactionDetails() {
	const { id } = useParams();
	const navigate = useNavigate();
	const transactions = useTransactionStore((s) => s.transactions);
	const allTransactions = useTransactionStore((s) => s.allTransactions);
	const deleteTransaction = useTransactionStore((s) => s.deleteTransaction);
	const setEditingTransaction = useTransactionStore((s) => s.setEditingTransaction);
	const setSelectedGroupId = useSplitStore((s) => s.setSelectedGroupId);

	const t = [...transactions, ...allTransactions].find((x) => x.id === id);

	const header = (
		<div className="flex items-center gap-3 mb-4">
			<Link
				to="/"
				className="w-10 h-10 rounded-full bg-surface hover:bg-surface/80 text-text flex items-center justify-center transition-colors active:scale-95 cursor-pointer"
				aria-label="Go back"
			>
				<ArrowLeft size={18} />
			</Link>
			<h1 className="text-[18px] font-medium text-text">Expense details</h1>
		</div>
	);

	if (!t) {
		return (
			<div className="w-full pb-28">
				{header}
				<Card variant="white">
					<p className="text-[14px] text-text-muted">This transaction could not be found.</p>
				</Card>
			</div>
		);
	}

	const isIncome = t.type === 'income';
	const visual = getCategoryVisual(t.category, t.description, isIncome, t.isSplit);
	const canChooseBudget = !!t.isSplit && t.amount > 0;
	const created = new Date(t.createdAt);
	const dateLabel = new Date(`${t.date}T00:00:00`).toLocaleDateString(undefined, {
		weekday: 'long',
		day: 'numeric',
		month: 'long',
		year: 'numeric',
	});

	return (
		<div className="w-full pb-28">
			{header}

			<Card variant="white" className="text-center">
				<div className={`w-14 h-14 rounded-full flex items-center justify-center mx-auto ${visual.bg}`}>
					{visual.icon}
				</div>
				<p className="text-[15px] font-medium text-text mt-3">{t.description}</p>
				<p className={`text-[28px] font-semibold mt-1 ${isIncome ? 'text-mint-deep' : 'text-text'}`}>
					{isIncome ? '+' : '-'}₹{fmt(t.amount)}
				</p>
			</Card>

			<Card variant="white" nested className="mt-3 divide-y divide-surface !py-1">
				<Row label="Type" value={isIncome ? 'Income' : 'Expense'} />
				{isReal(t.category) && <Row label="Category" value={t.category} />}
				{isReal(t.account) && <Row label="Account" value={t.account} />}
				<Row label="Date" value={dateLabel} />
				<Row
					label="Added at"
					value={created.toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' })}
				/>
				{!canChooseBudget && <Row label="Counts in budget" value={t.includeInBudget === false ? 'No' : 'Yes'} />}
				{t.isSplit && (
					<>
						<Row label="Paid by" value={t.paidByMe ? 'You' : 'Someone else'} />
						{t.totalAmount ? <Row label="Total bill" value={`₹${fmt(t.totalAmount)}`} /> : null}
						<Row
							label={t.paidByMe ? 'You lent' : 'You owe'}
							value={`₹${fmt(t.paidByMe ? (t.lentAmount ?? 0) : t.amount)}`}
						/>
					</>
				)}
				<Row label="Sync" value={t.syncStatus === 'pending' ? 'Not synced yet' : 'Synced'} />
			</Card>

			{canChooseBudget && <ShareBudgetToggle transaction={t} className="mt-3" />}

			{t.isSplit && (
				<p className="text-[12px] text-text-muted mt-3 px-1">
					The bill can't be edited yet. To change it, delete it and add it again.
				</p>
			)}

			<div className="flex gap-3 mt-4">
				{t.isSplit && t.groupId ? (
					<button
						type="button"
						onClick={() => {
							if (t.groupId) {
								setSelectedGroupId(t.groupId);
								navigate('/split');
							}
						}}
						className="flex-1 h-11 rounded-full bg-surface text-text text-[14px] font-medium flex items-center justify-center gap-2 cursor-pointer active:scale-95 transition"
					>
						<Users size={15} /> View group
					</button>
				) : t.isSplit ? null : (
					<button
						type="button"
						onClick={() => {
							setEditingTransaction(t);
							navigate('/');
						}}
						className="flex-1 h-11 rounded-full bg-surface text-text text-[14px] font-medium flex items-center justify-center gap-2 cursor-pointer active:scale-95 transition"
					>
						<Edit2 size={15} /> Edit
					</button>
				)}
				<button
					type="button"
					onClick={async () => {
						await deleteTransaction(t.id);
						navigate('/');
					}}
					className="flex-1 h-11 rounded-full bg-danger-soft text-danger text-[14px] font-medium flex items-center justify-center gap-2 cursor-pointer active:scale-95 transition"
				>
					<Trash2 size={15} /> Delete
				</button>
			</div>
		</div>
	);
}

export default TransactionDetails;
