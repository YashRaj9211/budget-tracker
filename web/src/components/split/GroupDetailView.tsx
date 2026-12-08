import { useRef, useState } from 'react';
import { useNavigate } from 'react-router';
import {
	ArrowLeft,
	Plus,
	Handshake,
	Trash2,
	UserCheck,
	ArrowRight,
	Receipt,
	CheckCircle2,
	Info,
} from 'lucide-react';
import { useSplitStore } from '../../stores/splitStore';
import { statusSheet } from '../../stores/statusSheetStore';
import { Card } from '../ui/Card';
import { Button } from '../common/Button';
import { BottomSheet } from '../ui/BottomSheet';
import AddMemberToGroupModal from './AddMemberToGroupModal';
import AddTransactionForm, { type AddTransactionFormHandle } from '../transaction/AddTransactionForm';
import { getCategoryVisual } from '../../utils/indianCategoryIcons';
import type { SplitExpense } from '../../types/split';

interface GroupDetailViewProps {
	groupId: string;
	onBack: () => void;
}

interface GroupExpenseItemProps {
	split: SplitExpense;
	onDelete: (split: SplitExpense) => void;
}

function formatDate(date: string): string {
	const d = new Date(`${date}T00:00:00`);
	return Number.isNaN(d.getTime())
		? date
		: d.toLocaleDateString('en-IN', { day: 'numeric', month: 'short', year: 'numeric' });
}

function GroupExpenseItem({ split, onDelete }: GroupExpenseItemProps) {
	const navigate = useNavigate();
	// Tapping the card swaps the amount for action buttons (same as home transactions).
	const [showActions, setShowActions] = useState(false);

	const inr = (n: number) =>
		`₹${n.toLocaleString('en-IN', { minimumFractionDigits: 0, maximumFractionDigits: 2 })}`;

	const people = split.splitAmong ?? [];
	const count = people.length || 1;
	const totalPaise = Math.round(split.amount * 100);
	const baseSharePaise = Math.floor(totalPaise / count);
	const isUserPayer = split.paidBy === 'You';
	const myIndex = people.indexOf('You');
	const isUserInvolved = myIndex >= 0;
	const userShare = baseSharePaise / 100;
	// Shares already settled on their own no longer count as lent / owed.
	const lentOpen = people.reduce(
		(sum, name, i) => (name === split.paidBy || split.splitPaid?.[i] ? sum : sum + baseSharePaise / 100),
		0,
	);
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

	// const splitLine =
	// 	people.length === 0
	// 		? 'Not split with anyone'
	// 		: split.isSettlement
	// 			? `Paid to ${people.join(', ')}`
	// 			: `Split between ${people.join(', ')}`;

	return (
		<div
			onClick={() => setShowActions((v) => !v)}
			className={`p-3.5 rounded-[16px] cursor-pointer select-none transition-colors ${
				split.isSettlement ? 'bg-mint/20 hover:bg-mint/30' : 'bg-surface hover:bg-surface/80'
			}`}
		>
			<div className="flex items-start gap-3">
				<div className={`w-10 h-10 rounded-full flex items-center justify-center shrink-0 ${visual.bg}`}>
					{visual.icon}
				</div>

				<div className="flex-1 min-w-0">
					<div className="flex items-center gap-2">
						<span className="font-medium text-[14px] text-text truncate">{split.title}</span>
						{split.isSettlement && (
							<span className="text-[10px] bg-mint text-ink font-medium px-2 py-0.5 rounded-full shrink-0">
								Settlement
							</span>
						)}
					</div>
					<p className="text-[12px] text-text-muted mt-0.5">
						<span className="text-text font-medium">{split.paidBy}</span> paid {inr(split.amount)}
					</p>
					{/* <p className="text-[12px] text-text-muted line-clamp-2">{splitLine}</p> */}
				</div>

				<div className="relative flex items-center justify-end min-h-8 min-w-[70px] shrink-0 pl-1">
					<div
						className={`text-right transition-all duration-200 ease-out ${
							showActions ? 'opacity-0 scale-90 pointer-events-none' : 'opacity-100 scale-100'
						}`}
					>
						<span className="block text-[11px] text-text-muted leading-tight">{caption}</span>
						{amountText && (
							<span className={`block text-[15px] font-semibold leading-tight mt-0.5 ${tone}`}>{amountText}</span>
						)}
					</div>

					<div
						className={`absolute right-0 flex items-center gap-1.5 transition-all duration-200 ease-out ${
							showActions ? 'opacity-100 scale-100 pointer-events-auto' : 'opacity-0 scale-90 pointer-events-none'
						}`}
						onClick={(e) => e.stopPropagation()}
					>
						<button
							type="button"
							onClick={(e) => {
								e.stopPropagation();
								setShowActions(false);
								onDelete(split);
							}}
							className="w-7 h-7 rounded-full flex items-center justify-center bg-card text-danger hover:bg-danger-soft transition-colors cursor-pointer shadow-2xs border border-danger/30"
							title="Delete split expense"
							aria-label="Delete split expense"
						>
							<Trash2 size={13} strokeWidth={1.5} />
						</button>
						<button
							type="button"
							onClick={(e) => {
								e.stopPropagation();
								navigate(`/split/expense/${split.id}`);
							}}
							className="w-7 h-7 rounded-full flex items-center justify-center bg-card text-text-muted hover:text-text hover:bg-surface transition-colors cursor-pointer shadow-2xs border border-border/40"
							title="View details"
							aria-label="View details"
						>
							<Info size={13} strokeWidth={1.75} />
						</button>
					</div>
				</div>
			</div>

			<div className="mt-2.5 pt-2.5 border-t border-fg/5">
				<span className="text-[11px] text-text-muted">{formatDate(split.date)}</span>
			</div>
		</div>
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
	const [splitToDelete, setSplitToDelete] = useState<SplitExpense | null>(null);
	const [isAddMemberOpen, setIsAddMemberOpen] = useState(false);
	const [isToggling, setIsToggling] = useState(false);
	const [showSimplifyInfo, setShowSimplifyInfo] = useState(false);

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
			<Card variant="white" className="p-4 flex items-center justify-between">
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
						<p className="text-[12px] text-text-muted mt-0.5">{group.members.length} Members</p>
					</div>
				</div>

				<div className="flex items-center gap-2">
					{!confirmDelete && (
						<button
							onClick={() => setIsAddMemberOpen(true)}
							className="px-3 py-1.5 bg-surface text-text font-medium text-xs rounded-full hover:bg-surface/80 transition-colors"
							title="Add Members"
						>
							Add Member
						</button>
					)}
					{confirmDelete ? (
						<div className="flex items-center gap-1.5">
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
						<button
							onClick={() => {
								setIsAddMemberOpen(false);
								setConfirmDelete(true);
							}}
							className="w-9 h-9 rounded-full bg-surface hover:bg-danger-soft text-text-muted hover:text-danger flex items-center justify-center transition-colors"
							title="Delete Group"
						>
							<Trash2 className="w-4 h-4" strokeWidth={1.5} />
						</button>
					)}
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
					<span>Add Expense</span>
				</Button>

				<Button
					variant="accent"
					onClick={() => setSettleUpOpen(true)}
					className="flex items-center justify-center gap-2 py-3"
				>
					<Handshake className="w-4 h-4" strokeWidth={1.5} />
					<span>Settle Up</span>
				</Button>
			</div>

			{/* Summary / Who Owes Whom Section */}
			<Card variant="white" className="p-4 sm:p-5">
				<h3 className="font-medium text-[14px] text-text mb-3 flex items-center gap-2">
					<UserCheck className="w-4 h-4 text-text-muted" strokeWidth={1.5} /> Member Balances & Settlement
				</h3>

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
					<div className="flex items-center gap-2 p-3.5 rounded-[16px] bg-mint/30 text-mint-deep text-[13px] font-medium">
						<CheckCircle2 className="w-4 h-4 shrink-0" strokeWidth={1.5} />
						<span>Everyone is all settled up in this group!</span>
					</div>
				) : (
					<div className="space-y-2">
						{debts.map((debt, idx) => {
							const youOwe = debt.from === 'You';
							const owedToYou = debt.to === 'You';
							const involved = youOwe || owedToYou;
							return (
								<div key={idx} className="p-3.5 rounded-[16px] bg-surface">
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
											className={`shrink-0 text-[15px] font-semibold ${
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
											className="mt-3 w-full py-2 bg-mint text-ink text-[13px] font-medium rounded-full hover:bg-mint/80 active:scale-[0.98] transition-all cursor-pointer"
										>
											{youOwe ? `Pay ${formatINR(debt.amount)}` : 'Record payment received'}
										</button>
									)}
								</div>
							);
						})}
					</div>
				)}

				{/* Individual Member Net Status Badges */}
				<div className="flex flex-wrap gap-2 mt-4 pt-3 border-t border-surface">
					{memberBalances.map((b) => (
						<div
							key={b.member}
							className={`text-[12px] px-3 py-1 rounded-full font-medium ${
								b.netAmount > 0
									? 'bg-mint/30 text-mint-deep'
									: b.netAmount < 0
									? 'bg-danger-soft text-danger'
									: 'bg-surface text-text-muted'
							}`}
						>
							{b.member}:{' '}
							<span>
								{b.netAmount > 0 ? `+${formatINR(b.netAmount)}` : b.netAmount < 0 ? `-${formatINR(Math.abs(b.netAmount))}` : '₹0'}
							</span>
						</div>
					))}
				</div>
			</Card>

			{/* Group Expenses Activity Feed */}
			<Card variant="white" className="p-4 sm:p-5">
				<h3 className="font-medium text-[14px] text-text mb-3 flex items-center gap-2">
					<Receipt className="w-4 h-4 text-text-muted" strokeWidth={1.5} /> Group Expenses ({groupSplits.length})
				</h3>

				{groupSplits.length === 0 ? (
					<p className="text-[13px] text-text-muted text-center py-6">
						No split expenses recorded in this group yet.
					</p>
				) : (
					<div className="space-y-2.5">
						{groupSplits.map((split) => (
							<GroupExpenseItem
								key={split.id}
								split={split}
								onDelete={setSplitToDelete}
							/>
						))}
					</div>
				)}
			</Card>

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
