import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router';
import {
	ArrowLeft,
	Plus,
	Handshake,
	Trash2,
	UserPlus,
	EllipsisVertical,
	ArrowRight,
	CheckCircle2,
	Info,
	Users,
} from 'lucide-react';
import { useSplitStore } from '../../stores/splitStore';
import { statusSheet } from '../../stores/statusSheetStore';
import { Card } from '../ui/Card';
import { Button } from '../common/Button';
import { BottomSheet } from '../ui/BottomSheet';
import AddMemberToGroupModal from './AddMemberToGroupModal';
import GroupCover from './GroupCover';
import AddTransactionForm, { type AddTransactionFormHandle } from '../transaction/AddTransactionForm';
import { getCategoryVisual } from '../../utils/indianCategoryIcons';
import TransactionsHeader from '../transaction/TransactionsHeader';
import { getDayName, getDayNum } from '../../utils/date';
import TransactionCardView, { CardAction, Chip } from '../transaction/TransactionCardView';
import { getSharesPaise } from '../../utils/splitShares';
import type { SplitExpense } from '../../types/split';

interface GroupDetailViewProps {
	groupId: string;
	onBack: () => void;
}

interface GroupExpenseItemProps {
	split: SplitExpense;
	onDelete: (split: SplitExpense) => void;
}

/** Newest day first, like the home list. Older months get the month name after the weekday. */
function groupByDay(splits: SplitExpense[]) {
	const now = new Date();
	const thisMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
	const byDate = new Map<string, SplitExpense[]>();
	for (const split of [...splits].sort((a, b) => b.date.localeCompare(a.date))) {
		const list = byDate.get(split.date);
		if (list) list.push(split);
		else byDate.set(split.date, [split]);
	}
	return [...byDate].map(([date, daySplits]) => {
		const d = new Date(`${date}T00:00:00`);
		const month = date.slice(0, 7) === thisMonth ? '' : ` · ${d.toLocaleDateString('en-IN', { month: 'short', year: 'numeric' })}`;
		return { date, dayNum: getDayNum(date), dayName: `${getDayName(date)}${month}`, splits: daySplits };
	});
}

function GroupExpenseItem({ split, onDelete }: GroupExpenseItemProps) {
	const navigate = useNavigate();

	const inr = (n: number) =>
		`₹${n.toLocaleString('en-IN', { minimumFractionDigits: 0, maximumFractionDigits: 2 })}`;

	const people = split.splitAmong ?? [];
	const shares = getSharesPaise(split);
	const isUserPayer = split.paidBy === 'You';
	const myIndex = people.indexOf('You');
	const isUserInvolved = myIndex >= 0;
	const userShare = isUserInvolved ? shares[myIndex] / 100 : 0;
	// Shares already settled on their own no longer count as lent / owed.
	const lentOpen =
		people.reduce((sum, name, i) => (name === split.paidBy || split.splitPaid?.[i] ? sum : sum + shares[i]), 0) / 100;
	const myShareSettled = isUserInvolved && !!split.splitPaid?.[myIndex];
	const visual = getCategoryVisual({ description: split.title, isSplit: true });

	// Right-hand summary: a short caption over the amount.
	let caption: string;
	let amountText = '';
	let tone = 'text-text-muted';
	if (people.length === 0) {
		caption = isUserPayer ? 'you paid' : 'not split';
		amountText = isUserPayer ? inr(split.amount) : '';
		tone = isUserPayer ? 'text-text' : 'text-text-muted';
	} else if (split.isSettlement) {
		caption = isUserPayer ? 'you paid' : isUserInvolved ? 'you received' : 'payment';
		amountText = inr(split.amount);
		tone = isUserPayer ? 'text-text' : isUserInvolved ? 'text-mint-deep' : 'text-text-muted';
	} else if (isUserPayer) {
		caption = lentOpen > 0 ? 'you lent' : 'all settled';
		amountText = lentOpen > 0 ? inr(lentOpen) : '';
		tone = 'text-mint-deep';
	} else if (isUserInvolved) {
		caption = myShareSettled ? 'settled' : 'you owe';
		amountText = inr(userShare);
		tone = myShareSettled ? 'text-mint-deep' : 'text-danger';
	} else {
		caption = 'not involved';
	}

	const capitalized = caption.charAt(0).toUpperCase() + caption.slice(1);

	return (
		<TransactionCardView
			icon={visual.icon}
			iconClassName={visual.bg}
			title={split.title}
			subtitle={`${split.paidBy} paid ${inr(split.amount)}`}
			amount={amountText}
			amountClassName={tone}
			sub={{ text: capitalized, className: amountText ? `${tone} font-medium` : 'text-text-muted' }}
			chips={
				<>
					{split.isSettlement ? (
						<Chip className="!bg-mint !text-ink">
							<Handshake size={10} strokeWidth={1.75} />
							Settlement
						</Chip>
					) : (
						<Chip className="!text-lavender-deep">
							<Users size={10} strokeWidth={1.75} />
							Split
						</Chip>
					)}
				</>
			}
			actions={(close) => (
				<>
					<CardAction
						label="Delete split expense"
						tone="danger"
						onClick={() => {
							close();
							onDelete(split);
						}}
					>
						<Trash2 size={13} strokeWidth={1.5} />
					</CardAction>
					<CardAction label="View details" tone="surface" onClick={() => navigate(`/split/expense/${split.id}`)}>
						<Info size={13} strokeWidth={1.75} />
					</CardAction>
				</>
			)}
		/>
	);
}

const formatINR = (n: number) =>
	`₹${n.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

export default function GroupDetailView({ groupId, onBack }: GroupDetailViewProps) {
	const groups = useSplitStore((s) => s.groups);
	const splits = useSplitStore((s) => s.splits);
	const removeSplit = useSplitStore((s) => s.removeSplit);
	const removeGroup = useSplitStore((s) => s.removeGroup);
	const addExpenseRef = useRef<AddTransactionFormHandle>(null);
	const setSettleUpOpen = useSplitStore((s) => s.setSettleUpOpen);
	const getGroupBalances = useSplitStore((s) => s.getGroupBalances);
	const toggleSimplifyDebts = useSplitStore((s) => s.toggleSimplifyDebts);

	const [confirmDelete, setConfirmDelete] = useState(false);
	const [isMenuOpen, setIsMenuOpen] = useState(false);
	const [splitToDelete, setSplitToDelete] = useState<SplitExpense | null>(null);
	const [isAddMemberOpen, setIsAddMemberOpen] = useState(false);
	const [isToggling, setIsToggling] = useState(false);
	const [showSimplifyInfo, setShowSimplifyInfo] = useState(false);

	useEffect(() => {
		if (!isMenuOpen) return;
		const onKeyDown = (e: KeyboardEvent) => {
			if (e.key === 'Escape') setIsMenuOpen(false);
		};
		window.addEventListener('keydown', onKeyDown);
		return () => window.removeEventListener('keydown', onKeyDown);
	}, [isMenuOpen]);

	const group = groups.find((g) => g.id === groupId);
	if (!group) return null;

	const groupSplits = splits.filter((s) => s.groupId === groupId);
	const { memberBalances, debts } = getGroupBalances(groupId);

	const simplifyOn = group.simplifyDebts ?? true;
	const handleToggleSimplify = async () => {
		if (isToggling) return;
		setIsToggling(true);
		try {
			await toggleSimplifyDebts(groupId);
		} catch {
			statusSheet.showError({ title: 'Could not update', message: 'Check your connection and try again' });
		} finally {
			setIsToggling(false);
		}
	};

	const handleDeleteGroup = async () => {
		await removeGroup(groupId);
		onBack();
	};

	const handleConfirmDeleteSplit = async () => {
		if (!splitToDelete) return;
		const id = splitToDelete.id;
		setSplitToDelete(null);
		await statusSheet.execute({
			action: async () => {
				await removeSplit(id);
			},
			processingTitle: 'Deleting expense...',
			processingMessage: 'Removing expense from group',
			successTitle: 'Expense deleted',
			successMessage: 'The group expense has been deleted',
			buttonText: 'Done',
		});
	};

	return (
		<div className="space-y-4">
			{/* Detail View Header */}
			{/* No overflow-hidden here: it would clip the options menu */}
			<Card variant="white" className="!p-0">
				<GroupCover name={group.name} className="h-36 rounded-t-[28px]" />
				<div className="p-4 flex items-center justify-between">
				<div className="flex items-center gap-3">
					<button
						onClick={onBack}
						className="w-9 h-9 rounded-full bg-surface flex items-center justify-center text-text hover:bg-surface/80 transition-colors"
						title="Back to Groups"
					>
						<ArrowLeft className="w-4 h-4" strokeWidth={1.5} />
					</button>
					<div>
						<h2 className="font-medium text-[17px] text-text leading-tight">{group.name}</h2>
						<p className="text-[12px] text-text-muted mt-0.5">{group.members.length} {group.members.length === 1 ? 'member' : 'members'}</p>
					</div>
				</div>

				<div className="flex items-center gap-2">
					{confirmDelete ? (
						<div className="flex items-center gap-2">
							<button
								onClick={handleDeleteGroup}
								className="px-3 py-1 bg-danger text-white font-medium text-xs rounded-full hover:bg-danger/90 transition-colors"
							>
								Confirm
							</button>
							<button
								onClick={() => setConfirmDelete(false)}
								className="px-3 py-1 bg-surface text-text font-medium text-xs rounded-full hover:bg-surface/80 transition-colors"
							>
								Cancel
							</button>
						</div>
					) : (
						/* Add member and delete share one menu, so delete is never a single tap away. */
						<div className="relative">
							<button
								type="button"
								onClick={() => setIsMenuOpen((v) => !v)}
								aria-label="Group options"
								aria-haspopup="menu"
								aria-expanded={isMenuOpen}
								className="w-10 h-10 -mr-2 rounded-full hover:bg-surface text-text flex items-center justify-center transition-colors cursor-pointer"
							>
								<EllipsisVertical className="w-[18px] h-[18px]" strokeWidth={1.5} />
							</button>
							{isMenuOpen && (
								<>
									<button
										type="button"
										aria-label="Close menu"
										tabIndex={-1}
										onClick={() => setIsMenuOpen(false)}
										className="fixed inset-0 z-40 cursor-default"
									/>
									<div role="menu" className="absolute right-0 top-full mt-1 z-50 min-w-44 py-2 rounded-[12px] bg-surface shadow-md">
										<button
											type="button"
											role="menuitem"
											onClick={() => {
												setIsMenuOpen(false);
												setIsAddMemberOpen(true);
											}}
											className="w-full h-11 px-4 flex items-center gap-3 text-[14px] text-text hover:bg-fg/5 transition-colors cursor-pointer"
										>
											<UserPlus className="w-4 h-4" strokeWidth={1.5} /> Add member
										</button>
										<button
											type="button"
											role="menuitem"
											onClick={() => {
												setIsMenuOpen(false);
												setConfirmDelete(true);
											}}
											className="w-full h-11 px-4 flex items-center gap-3 text-[14px] text-danger hover:bg-fg/5 transition-colors cursor-pointer"
										>
											<Trash2 className="w-4 h-4" strokeWidth={1.5} /> Delete group
										</button>
									</div>
								</>
							)}
						</div>
					)}
				</div>
				</div>
			</Card>

			{/* Action Buttons: Add Split & Settle Up */}
			<div className="grid grid-cols-2 gap-3">
				<Button
					variant="primary"
					onClick={() => addExpenseRef.current?.open()}
					className="flex items-center justify-center gap-2 py-3"
				>
					<Plus className="w-4 h-4" strokeWidth={1.5} />
					<span>Add expense</span>
				</Button>

				<Button
					variant="secondary"
					onClick={() => setSettleUpOpen(true)}
					className="flex items-center justify-center gap-2 py-3"
				>
					<Handshake className="w-4 h-4" strokeWidth={1.5} />
					<span>Settle Up</span>
				</Button>
			</div>

			{/* Summary / Who Owes Whom Section */}
			<Card variant="white" className="p-4 sm:p-5">
				<h3 className="font-medium text-[14px] text-text mb-3">Member Balances & Settlement</h3>

				<div className="relative flex items-center justify-between gap-3 px-3 py-2.5 mb-3 rounded-[16px] bg-surface">
					<div className="flex items-center gap-1.5 min-w-0">
						<span className="text-[13px] font-medium text-text">Simplify debts</span>
						<button
							type="button"
							onClick={() => setShowSimplifyInfo((v) => !v)}
							aria-label="What does simplify debts mean?"
							aria-expanded={showSimplifyInfo}
							className="w-6 h-6 rounded-full flex items-center justify-center text-text-muted hover:text-text hover:bg-card transition-colors cursor-pointer"
						>
							<Info className="w-4 h-4" strokeWidth={1.5} />
						</button>
					</div>

					{showSimplifyInfo && (
						<>
							{/* Invisible backdrop: tap anywhere outside to dismiss */}
							<button
								type="button"
								aria-label="Close"
								tabIndex={-1}
								onClick={() => setShowSimplifyInfo(false)}
								className="fixed inset-0 z-40 cursor-default"
							/>
							<div
								role="dialog"
								className="absolute left-0 right-0 top-full mt-2 z-50 p-3.5 rounded-[16px] bg-card border border-border/50 shadow-xl text-left animate-in fade-in zoom-in-95 duration-150"
							>
								<p className="text-[13px] font-medium text-text">How simplify debts works</p>
								<p className="text-[12px] text-text-muted mt-1 leading-relaxed">
									<span className="font-medium text-text">On:</span> balances are netted across the whole group, so
									everyone makes the fewest possible payments. You may pay someone who didn't share that expense with you.
								</p>
								<p className="text-[12px] text-text-muted mt-1.5 leading-relaxed">
									<span className="font-medium text-text">Off:</span> each person settles only with the people they
									actually shared expenses with.
								</p>
								<p className="text-[12px] text-text mt-2">
									Currently <span className="font-medium">{simplifyOn ? 'on' : 'off'}</span>.
								</p>
							</div>
						</>
					)}
					<button
						type="button"
						role="switch"
						aria-checked={simplifyOn}
						aria-label="Simplify debts"
						disabled={isToggling}
						onClick={handleToggleSimplify}
						className={`relative w-11 h-6 rounded-full shrink-0 transition-colors cursor-pointer disabled:opacity-50 ${
							simplifyOn ? 'bg-mint-deep' : 'bg-border'
						}`}
					>
						<span
							className={`absolute top-0.5 left-0.5 w-5 h-5 rounded-full bg-white shadow transition-transform ${
								simplifyOn ? 'translate-x-5' : ''
							}`}
						/>
					</button>
				</div>

				{debts.length === 0 ? (
					<div className="flex items-center gap-2 py-1 text-text-muted text-[13px]">
						<CheckCircle2 className="w-4 h-4 shrink-0 text-mint-deep" strokeWidth={1.5} />
						<span>Everyone is all settled up in this group!</span>
					</div>
				) : (
					<div className="space-y-2">
						{debts.map((debt, idx) => {
							const youOwe = debt.from === 'You';
							const owedToYou = debt.to === 'You';
							const involved = youOwe || owedToYou;
							return (
								<div key={idx} className="p-3 rounded-[16px] bg-surface">
									<div className="flex items-center justify-between gap-3">
										<div className="min-w-0">
											<p className="text-[13px] font-medium text-text truncate">
												{youOwe ? `You owe ${debt.to}` : owedToYou ? `${debt.from} owes you` : `${debt.from} owes ${debt.to}`}
											</p>
											<p className="text-[11px] text-text-muted mt-0.5 flex items-center gap-1 truncate">
												{debt.from} <ArrowRight className="w-3 h-3 shrink-0" strokeWidth={1.5} /> {debt.to}
											</p>
										</div>
										<span
											className={`shrink-0 text-[15px] font-medium tabular-nums ${
												youOwe ? 'text-danger' : owedToYou ? 'text-mint-deep' : 'text-text'
											}`}
										>
											{formatINR(debt.amount)}
										</span>
									</div>
									{involved && (
										<button
											type="button"
											onClick={() =>
												setSettleUpOpen(true, { payer: debt.from, receiver: debt.to, amount: debt.amount })
											}
											className="mt-3 w-full h-9 border border-fg text-fg text-[13px] font-medium rounded-full hover:bg-fg/5 active:scale-[0.98] transition-[background-color,transform] cursor-pointer"
										>
											{youOwe ? `Pay ${formatINR(debt.amount)}` : 'Record payment received'}
										</button>
									)}
								</div>
							);
						})}
					</div>
				)}

				{/* One ledger line per member: only the signed figure carries color */}
				<div className="mt-3 pt-2 border-t border-surface">
					{memberBalances.map((b) => (
						<div key={b.member} className="h-9 flex items-center justify-between gap-3 text-[13px]">
							<span className="text-text truncate">{b.member}</span>
							<span
								className={`shrink-0 font-medium tabular-nums ${
									b.netAmount > 0 ? 'text-mint-deep' : b.netAmount < 0 ? 'text-danger' : 'text-text-muted'
								}`}
							>
								{b.netAmount > 0 ? `+${formatINR(b.netAmount)}` : b.netAmount < 0 ? `-${formatINR(Math.abs(b.netAmount))}` : '₹0'}
							</span>
						</div>
					))}
				</div>
			</Card>

			{/* Group Expenses Activity Feed */}
			{/* Same layout as the home list: heading on the page, rows in one white card */}
			<div>
				<h3 className="font-medium text-[14px] text-text mb-3 px-1">Group Expenses ({groupSplits.length})</h3>

				{groupSplits.length === 0 ? (
					<div className="p-8 bg-surface rounded-[24px] text-center flex flex-col items-center">
						<img src="/illustrations/empty_group_expenses.png" alt="" className="h-36 w-36 object-contain mb-3" />
						<p className="text-[13px] text-text-muted">No expenses in this group yet</p>
					</div>
				) : (
					groupByDay(groupSplits).map((day) => (
						<div key={day.date} className="mb-4 last:mb-0">
							<TransactionsHeader dayNum={day.dayNum} dayName={day.dayName} income={0} expense={0} />
							<Card variant="white" nested className="p-2 shadow-sm divide-y divide-surface">
								{day.splits.map((split) => (
									<GroupExpenseItem key={split.id} split={split} onDelete={setSplitToDelete} />
								))}
							</Card>
						</div>
					))
				)}
			</div>

			{/* Same add-expense form as the home screen, pinned to this group */}
			<AddTransactionForm ref={addExpenseRef} fixedGroupId={groupId} />

			<AddMemberToGroupModal
				isOpen={isAddMemberOpen}
				onClose={() => setIsAddMemberOpen(false)}
				group={group}
			/>

			{/* Delete Confirmation Bottom Bar */}
			<BottomSheet
				isOpen={!!splitToDelete}
				onClose={() => setSplitToDelete(null)}
				title={
					<span className="flex items-center gap-2">
						<Trash2 className="w-5 h-5 text-danger" strokeWidth={1.5} /> Delete expense?
					</span>
				}
			>
				<div className="flex flex-col justify-between min-h-[340px] sm:min-h-[300px] pb-6">
					<div className="space-y-4 pt-2">
						{/* Detail preview card matching app design */}
						<div className="p-4 rounded-[20px] bg-surface flex items-center justify-between gap-3">
							<div className="min-w-0">
								<p className="text-[11px] font-medium text-text-muted uppercase tracking-wider mb-0.5">
									Expense to delete
								</p>
								<p className="text-[16px] font-medium text-text truncate">
									{splitToDelete?.title}
								</p>
								<p className="text-[12px] text-text-muted mt-0.5">
									Paid by {splitToDelete?.paidBy} • {splitToDelete?.date}
								</p>
							</div>
							<div className="text-right shrink-0">
								<span className="text-[18px] font-semibold text-text">
									₹{splitToDelete?.amount.toLocaleString(undefined, { minimumFractionDigits: 0, maximumFractionDigits: 2 })}
								</span>
							</div>
						</div>

						<div className="p-3.5 rounded-[16px] bg-danger-soft/60 border border-danger/10 text-danger text-[13px] leading-relaxed">
							This action is permanent and will recalculate balances for everyone in <span className="font-medium text-text">{group.name}</span>.
						</div>
					</div>

					<div className="space-y-2.5 pt-6">
						<button
							type="button"
							onClick={handleConfirmDeleteSplit}
							className="w-full py-3.5 rounded-full bg-danger text-white text-[14px] font-medium hover:bg-danger/90 active:scale-[0.98] transition-all cursor-pointer shadow-sm"
						>
							Yes, Delete Expense
						</button>
						<button
							type="button"
							onClick={() => setSplitToDelete(null)}
							className="w-full py-3 rounded-full bg-surface text-text text-[14px] font-medium hover:bg-surface/80 active:scale-[0.98] transition-all cursor-pointer"
						>
							Cancel
						</button>
					</div>
				</div>
			</BottomSheet>
		</div>
	);
}
