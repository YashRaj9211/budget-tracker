import { useEffect, useMemo, useState } from 'react';
import { useNavigate, useParams } from 'react-router';
import { ArrowLeft, CalendarDays, CheckCircle2, Users, Wallet } from 'lucide-react';
import { useSplitStore } from '../stores/splitStore';
import { useTransactionStore } from '../stores/transactionStore';
import { Card } from '../components/ui/Card';
import ShareBudgetToggle from '../components/split/ShareBudgetToggle';
import { getCategoryVisual } from '../utils/indianCategoryIcons';
import { getSharesPaise } from '../utils/splitShares';
import { statusSheet } from '../stores/statusSheetStore';
import { toast } from '../stores/toastStore';

const AVATAR_COLORS = ['bg-blue-500', 'bg-orange-500', 'bg-emerald-500', 'bg-purple-500', 'bg-rose-500', 'bg-cyan-600'];

const colorFor = (name: string) => {
	let h = 0;
	for (const ch of name) h = (h * 31 + ch.charCodeAt(0)) >>> 0;
	return AVATAR_COLORS[h % AVATAR_COLORS.length];
};

const inr = (n: number) => `₹${n.toLocaleString('en-IN', { minimumFractionDigits: 0, maximumFractionDigits: 2 })}`;

function Avatar({ name }: { name: string }) {
	return (
		<div className={`w-10 h-10 rounded-full flex items-center justify-center text-white text-[13px] font-medium shrink-0 ${colorFor(name)}`}>
			{name.trim().slice(0, 2).toUpperCase() || '?'}
		</div>
	);
}

export default function SplitExpenseDetail() {
	const { id } = useParams<{ id: string }>();
	const navigate = useNavigate();
	const split = useSplitStore((s) => s.splits.find((x) => x.id === id));
	const group = useSplitStore((s) => s.groups.find((g) => g.id === split?.groupId));
	// My share of this bill, as Home and the budget count it
	const mine = useTransactionStore((s) => s.allTransactions.find((t) => t.isSplit && (t.id === id || t.serverId === id)));
	const loadAllTransactions = useTransactionStore((s) => s.loadAllTransactions);
	const isLoading = useSplitStore((s) => s.isLoading);
	const loadData = useSplitStore((s) => s.loadData);
	const settleShare = useSplitStore((s) => s.settleShare);
	const [confirmIndex, setConfirmIndex] = useState<number | null>(null);

	useEffect(() => {
		if (!mine) loadAllTransactions();
		// Opened directly (e.g. page refresh): data isn't loaded yet.
		if (!split) loadData().then(() => window.hideSplashScreen?.());
		else window.hideSplashScreen?.();
		// eslint-disable-next-line react-hooks/exhaustive-deps
	}, []);

	const shares = useMemo(() => {
		if (!split || !split.splitAmong?.length) return [];
		const paise = getSharesPaise(split);
		return split.splitAmong.map((name, i) => ({ name, amount: paise[i] / 100 }));
	}, [split]);

	const back = () => (window.history.length > 1 ? navigate(-1) : navigate('/split'));

	const header = (
		<button
			onClick={back}
			className="w-9 h-9 rounded-full bg-surface flex items-center justify-center text-text hover:bg-surface/80 transition-colors"
			aria-label="Back"
		>
			<ArrowLeft className="w-4 h-4" strokeWidth={1.5} />
		</button>
	);

	if (!split) {
		return (
			<div className="space-y-4 p-4 max-w-2xl mx-auto">
				{header}
				<p className="text-[13px] text-text-muted text-center py-10">
					{isLoading ? 'Loading…' : 'Expense not found.'}
				</p>
			</div>
		);
	}

	const visual = getCategoryVisual({ description: split.title, isSplit: true });
	const payerIsYou = split.paidBy === 'You';
	const isPaidAt = (i: number) => !!split.splitPaid?.[i];
	const myIndex = shares.findIndex((s) => s.name === 'You');
	const myShare = myIndex >= 0 ? shares[myIndex].amount : 0;
	const myShareSettled = myIndex >= 0 && isPaidAt(myIndex);
	// What others still owe you on this expense (payer view), excluding shares already settled.
	const lentOpen = shares.reduce(
		(sum, s, i) => (s.name === split.paidBy || isPaidAt(i) ? sum : sum + s.amount),
		0,
	);
	// Individual settling needs the server record, so only synced, non-settlement expenses.
	const canSettle = !split.isSettlement && split.syncStatus !== 'pending' && !!split.splitIds?.length;

	let summary = { text: 'You are not involved', cls: 'bg-surface text-text-muted' };
	if (shares.length === 0) summary = { text: payerIsYou ? 'You paid · not split' : 'Not split', cls: 'bg-surface text-text-muted' };
	else if (payerIsYou) {
		summary = lentOpen > 0
			? { text: `You lent ${inr(lentOpen)}`, cls: 'bg-mint/30 text-mint-deep' }
			: { text: 'Everyone settled', cls: 'bg-mint/30 text-mint-deep' };
	} else if (myShare > 0) {
		summary = myShareSettled
			? { text: 'Your share is settled', cls: 'bg-mint/30 text-mint-deep' }
			: { text: `You owe ${inr(myShare)}`, cls: 'bg-danger-soft text-danger' };
	}

	const handleSettle = async (index: number) => {
		setConfirmIndex(null);
		const who = shares[index].name === 'You' ? 'your' : `${shares[index].name}'s`;
		await statusSheet.execute({
			action: () => settleShare(split.id, index),
			processingTitle: 'Settling...',
			processingMessage: `Marking ${who} share as settled`,
			successTitle: 'Settled!',
			successMessage: `${inr(shares[index].amount)} marked as settled for this expense`,
			buttonText: 'Done',
			minProcessingMs: 600,
			onError: (err) => toast.error(err?.message || 'Could not settle this share', { title: 'Settle failed' }),
		});
	};

	return (
		<div className="space-y-4 p-4 max-w-2xl mx-auto">
			<div className="flex items-center gap-3">
				{header}
				<h1 className="font-medium text-[17px] text-text">{split.isSettlement ? 'Settlement' : 'Expense details'}</h1>
			</div>

			<Card variant="white" className="p-6 flex flex-col items-center text-center gap-2">
				<div className={`w-14 h-14 rounded-full flex items-center justify-center ${visual.bg}`}>{visual.icon}</div>
				<h2 className="text-[16px] font-medium text-text">{split.title}</h2>
				<p className="text-[34px] leading-tight font-semibold text-text">{inr(split.amount)}</p>
				<p className="text-[12px] text-text-muted flex items-center gap-1.5">
					<CalendarDays className="w-3.5 h-3.5" strokeWidth={1.5} />
					{split.date}
					{group ? ` · ${group.name}` : ''}
				</p>
				<div className="flex flex-wrap justify-center gap-2 mt-1">
					<span className={`text-[12px] font-medium px-3 py-1 rounded-full ${summary.cls}`}>{summary.text}</span>
					{split.isSettlement && (
						<span className="text-[12px] font-medium px-3 py-1 rounded-full bg-mint text-ink">Settlement</span>
					)}
					{split.syncStatus === 'pending' && (
						<span className="text-[12px] font-medium px-3 py-1 rounded-full bg-surface text-text-muted">Syncing</span>
					)}
				</div>
			</Card>

			{mine && mine.amount > 0 && !split.isSettlement && <ShareBudgetToggle transaction={mine} />}

			<Card variant="white" className="p-5">
				<h3 className="font-medium text-[14px] text-text mb-3 flex items-center gap-2">
					<Wallet className="w-4 h-4 text-text-muted" strokeWidth={1.5} /> Paid by
				</h3>
				<div className="flex items-center gap-3">
					<Avatar name={split.paidBy} />
					<div className="flex-1 min-w-0">
						<p className="text-[14px] text-text font-medium truncate">{split.paidBy}</p>
						<p className="text-[12px] text-text-muted">Paid the full amount</p>
					</div>
					<span className="text-[14px] font-medium text-text">{inr(split.amount)}</span>
				</div>
			</Card>

			<Card variant="white" className="p-5">
				<h3 className="font-medium text-[14px] text-text mb-3 flex items-center gap-2">
					<Users className="w-4 h-4 text-text-muted" strokeWidth={1.5} />
					{split.isSettlement ? 'Paid to' : `Split between (${shares.length})`}
				</h3>
				{shares.length === 0 ? (
					<p className="text-[13px] text-text-muted text-center py-4">This expense isn't split with anyone.</p>
				) : (
					<ul className="divide-y divide-surface">
						{shares.map((s, i) => {
							const isPayer = s.name === split.paidBy;
							const paid = isPaidAt(i);
							const canActOnRow = canSettle && !isPayer && !paid && (s.name === 'You' || payerIsYou);
							return (
								<li key={`${s.name}-${i}`} className="py-3 first:pt-0 last:pb-0">
									<div className="flex items-center gap-3">
										<Avatar name={s.name} />
										<div className="flex-1 min-w-0">
											<p className="text-[14px] text-text font-medium truncate">{s.name}</p>
											<p className={`text-[12px] ${isPayer || paid ? 'text-mint-deep' : 'text-danger'}`}>
												{split.isSettlement
													? 'Received'
													: isPayer
														? 'Paid · own share'
														: paid
															? 'Settled'
															: `Owes ${split.paidBy}`}
											</p>
										</div>
										<div className="flex flex-col items-end gap-1">
											<span className={`text-[14px] font-medium ${paid ? 'text-text-muted line-through' : 'text-text'}`}>
												{inr(s.amount)}
											</span>
											{paid && !isPayer && (
												<CheckCircle2 className="w-4 h-4 text-mint-deep" strokeWidth={1.5} aria-label="Settled" />
											)}
										</div>
									</div>
									{canActOnRow &&
										(confirmIndex === i ? (
											<div className="flex gap-2 mt-2.5 pl-[52px]">
												<button
													type="button"
													onClick={() => setConfirmIndex(null)}
													className="flex-1 py-2 rounded-full bg-surface text-[12px] font-medium text-text active:scale-95 transition-all cursor-pointer"
												>
													Cancel
												</button>
												<button
													type="button"
													onClick={() => handleSettle(i)}
													className="flex-1 py-2 rounded-full bg-ink text-white text-[12px] font-medium active:scale-95 transition-all cursor-pointer"
												>
													Confirm {inr(s.amount)}
												</button>
											</div>
										) : (
											<button
												type="button"
												onClick={() => setConfirmIndex(i)}
												className="mt-2.5 ml-[52px] px-3 py-1.5 rounded-full bg-mint/40 text-mint-deep text-[12px] font-medium active:scale-95 transition-all cursor-pointer"
											>
												{s.name === 'You' ? 'Settle my share' : 'Mark as received'}
											</button>
										))}
								</li>
							);
						})}
					</ul>
				)}
			</Card>
		</div>
	);
}
