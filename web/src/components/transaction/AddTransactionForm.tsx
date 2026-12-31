import React, { useId, useState } from 'react';
import { Plus, Mic, Calendar as CalendarIcon } from 'lucide-react';
import { useTransactionStore } from '../../stores/transactionStore';
import { useSplitDraft, errorMessage } from '../../hooks/useSplitDraft';
import CustomCalendar from '../common/Calendar';
import SplitSummary from '../split/SplitSummary';
import { AmountCalculatorInput } from './AmountCalculatorInput';
import { CategoryAccountSelector } from './CategoryAccountSelector';
import VoiceCaptureOverlay from '../voice/VoiceCaptureOverlay';
import type { VoiceTransaction } from '../../api/voiceApi';
import { Button } from '../common/Button';
import { BottomSheet } from '../ui/BottomSheet';
import { toast } from '../../stores/toastStore';
import { getCategoryVisual, suggestCategoryFromText } from '../../utils/indianCategoryIcons';
import { formatFriendlyDate } from '../../utils/date';
import { appendOperator, isExpression, parseAmount } from '../../utils/amountExpression';
import { loadEntryDefaults, saveEntryDefaults } from '../../utils/entryDefaults';
import { useAuthStore } from '../../stores/authStore';

import { useBudgetStore } from '../../stores/budgetStore';
import { Checkbox } from '../ui';

const inr = (n: number) => `₹${n.toLocaleString('en-IN', { maximumFractionDigits: 2 })}`;

interface AddTransactionFormProps {
	dateContext?: string;
	onClose?: () => void;
	/** Pin the form to one group: it opens as a group expense and the group can't be changed. */
	fixedGroupId?: string;
	/** Only for splitting: no expense/income switch and no floating button (open it through the ref). */
	splitOnly?: boolean;
}

export interface AddTransactionFormHandle {
	open: () => void;
}

export const AddTransactionForm = React.forwardRef<AddTransactionFormHandle, AddTransactionFormProps>(function AddTransactionForm(
	{ dateContext, onClose, fixedGroupId, splitOnly = false },
	ref,
) {
	const alwaysSplit = splitOnly || !!fixedGroupId;
	const initialType = alwaysSplit ? 'split' : 'expense';
	const formId = useId();
	const userId = useAuthStore((s) => s.user?.id);
	const [isOpen, setIsOpen] = useState(false);
	const [voiceOpen, setVoiceOpen] = useState(false);
	const [holding, setHolding] = useState(false);
	const holdTimer = React.useRef<ReturnType<typeof setTimeout> | null>(null);
	const longPressed = React.useRef(false);
	const [type, setType] = useState<'expense' | 'income' | 'split'>(initialType);
	const [splitExpanded, setSplitExpanded] = useState(false);
	const [description, setDescription] = useState('');
	const [amountInput, setAmountInput] = useState('');
	const amount = parseAmount(amountInput);
	const evaluatedAmount = isExpression(amountInput) ? amount : null; // the "= ₹165" preview

	const initialDate = dateContext || new Date().toLocaleDateString('en-CA');
	const [date, setDate] = useState(initialDate);
	const [showCalendar, setShowCalendar] = useState(false);

	const categories = useBudgetStore((s) => s.categories);
	const accounts = useBudgetStore((s) => s.accounts);
	const addCategory = useBudgetStore((s) => s.addCategory);
	const deleteCategory = useBudgetStore((s) => s.deleteCategory);
	const addAccount = useBudgetStore((s) => s.addAccount);
	const deleteAccount = useBudgetStore((s) => s.deleteAccount);

	const [selectedAccount, setSelectedAccount] = useState('Cash');
	const [selectedCategory, setSelectedCategory] = useState('Food');
	const [userOverrodeCategory, setUserOverrodeCategory] = useState(false);
	const [includeInBudget, setIncludeInBudget] = useState(true);

	// Sync defaults when accounts or categories change if currently selected is missing
	React.useEffect(() => {
		if (accounts.length > 0 && !accounts.includes(selectedAccount)) {
			setSelectedAccount(accounts[0]);
		}
	}, [accounts, selectedAccount]);

	React.useEffect(() => {
		if (categories.length > 0 && !categories.includes(selectedCategory)) {
			setSelectedCategory(categories[0]);
		}
	}, [categories, selectedCategory]);

	const [submitError, setSubmitError] = useState<string | null>(null);

	const addTransaction = useTransactionStore((s) => s.addTransaction);
	const editTransaction = useTransactionStore((s) => s.editTransaction);
	const editingTransaction = useTransactionStore((s) => s.editingTransaction);
	const setEditingTransaction = useTransactionStore((s) => s.setEditingTransaction);

	React.useEffect(() => {
		if (editingTransaction) {
			setType(editingTransaction.type === 'income' ? 'income' : 'expense');
			setDescription(editingTransaction.description);
			setAmountInput(editingTransaction.amount.toString());
			if (editingTransaction.category) {
				setSelectedCategory(editingTransaction.category);
			}
			if (editingTransaction.account) {
				setSelectedAccount(editingTransaction.account);
			}
			setDate(editingTransaction.date);
			setUserOverrodeCategory(true);
			setSubmitError(null);
			setIncludeInBudget(editingTransaction.includeInBudget !== false);
			setIsOpen(true);
		}
	}, [editingTransaction]);

	const isSplit = type === 'split';
	const draft = useSplitDraft({ active: (isOpen || voiceOpen) && isSplit, allowFriends: !fixedGroupId, amount: amount ?? 0, fixedGroupId });

	// We can't guess who to split with: open the details. Stays open while people are being picked.
	const mustChoosePeople = isOpen && isSplit && draft.ready && !!draft.targetError;
	if (mustChoosePeople && !splitExpanded) setSplitExpanded(true);

	const detectedVisual = getCategoryVisual({
		description,
		category: selectedCategory,
		isIncome: type === 'income',
		isSplit: type === 'split',
		iconSize: 16,
	});

	const handleDescriptionChange = (e: React.ChangeEvent<HTMLInputElement>) => {
		const val = e.target.value;
		setDescription(val);

		if (!userOverrodeCategory && val.trim()) {
			const suggested = suggestCategoryFromText(val);
			if (suggested) {
				let targetCat = suggested;
				if (suggested === 'Travel' && categories.includes('Transport')) {
					targetCat = 'Transport';
				} else if (suggested === 'Groceries' && !categories.includes('Groceries')) {
					targetCat = 'Food';
				}

				if (categories.includes(targetCat)) {
					setSelectedCategory(targetCat);
				}
			}
		}
	};

	const handleAmountChange = (e: React.ChangeEvent<HTMLInputElement>) => {
		setAmountInput(e.target.value);
		setSubmitError(null);
	};

	const handleAmountBlur = () => {
		if (evaluatedAmount !== null) setAmountInput(evaluatedAmount.toString());
	};

	const handleAddCategory = async (newCat: string) => {
		await addCategory(newCat);
		setSelectedCategory(newCat);
	};

	const handleDeleteCategory = async (catToDelete: string) => {
		await deleteCategory(catToDelete);
		if (selectedCategory === catToDelete) {
			const remaining = categories.filter((c) => c !== catToDelete);
			if (remaining.length > 0) setSelectedCategory(remaining[0]);
		}
	};

	const handleAddAccount = async (newAcc: string) => {
		await addAccount(newAcc);
		setSelectedAccount(newAcc);
	};

	const handleDeleteAccount = async (accToDelete: string) => {
		await deleteAccount(accToDelete);
		if (selectedAccount === accToDelete) {
			const remaining = accounts.filter((a) => a !== accToDelete);
			if (remaining.length > 0) setSelectedAccount(remaining[0]);
		}
	};

	const handleClose = () => {
		setIsOpen(false);
		setSplitExpanded(false);
		setDescription('');
		setAmountInput('');
		setType(initialType);
		setUserOverrodeCategory(false);
		setIncludeInBudget(true);
		setEditingTransaction(null);
		setSubmitError(null);
		if (onClose) onClose();
	};

	const handleSubmit = async (e: React.FormEvent) => {
		e.preventDefault();
		if (amount === null) {
			setSubmitError('Enter an amount more than 0');
			return;
		}

		setSubmitError(null);
		const finalAmount = amount;
		const desc = description.trim() || (type === 'income' ? 'Income' : selectedCategory);
		const currentType = type;
		const currentCategory = selectedCategory;
		const currentAccount = selectedAccount;
		const currentDate = date;
		const activeEdit = editingTransaction;
		const currentInclude = currentType === 'income' ? true : includeInBudget;

		// Split expenses are validated before we close, so a bad split keeps the form open.
		if (!activeEdit && isSplit && draft.error) {
			setSubmitError(draft.error);
			setSplitExpanded(true);
			return;
		}
		if (!activeEdit) saveEntryDefaults(userId, { account: currentAccount });

		handleClose();

		// No confirmation sheet: the entry shows up immediately and syncs in the background.
		// Everything is saved on the device first, so this works offline too.
		try {
			if (activeEdit) {
				await editTransaction(activeEdit.id, {
					amount: finalAmount,
					type: currentType as 'income' | 'expense',
					includeInBudget: currentInclude,
					category: currentCategory,
					account: currentAccount,
					date: currentDate,
					description: desc,
				});
			} else if (isSplit) {
				const pending = draft.submit({
					description: desc,
					date: currentDate,
					amount: finalAmount,
					category: currentCategory,
					account: currentAccount,
					includeInBudget: currentInclude,
				});
				draft.reset(); // submit has already captured the values it needs
				await pending;
			} else {
				await addTransaction({
					amount: finalAmount,
					type: currentType as 'income' | 'expense',
					includeInBudget: currentInclude,
					category: currentCategory,
					account: currentAccount,
					date: currentDate,
					description: desc,
				});
			}
		} catch (err) {
			toast.error(errorMessage(err), { title: activeEdit ? 'Could not update' : 'Could not add expense' });
		}
	};

	// A voice row sent over from the overlay: prefill the form (creating an unknown category) and open it
	const handleVoiceParsed = async (parsed: VoiceTransaction) => {
		openAddForm();
		setVoiceOpen(false);
		if (parsed.amount) setAmountInput(parsed.amount.toString());
		setType(alwaysSplit ? 'split' : parsed.type);
		const cat = parsed.category?.trim();
		if (cat) {
			if (!categories.some((c) => c.toLowerCase() === cat.toLowerCase())) await addCategory(cat);
			setSelectedCategory(categories.find((c) => c.toLowerCase() === cat.toLowerCase()) ?? cat);
			setUserOverrodeCategory(true);
		}
		if (parsed.description) setDescription(parsed.description);
		if (parsed.account) setSelectedAccount(parsed.account);
		if (parsed.date) setDate(parsed.date);
		setIncludeInBudget(true);
	};

	const toLocalISO = (d: Date) => d.toLocaleDateString('en-CA');
	const todayISO = toLocalISO(new Date());
	const yesterdayISO = toLocalISO(new Date(Date.now() - 86400000));
	const isCustomDate = date !== todayISO && date !== yesterdayISO;
	const amountAccent = type === 'income' ? 'success' : type === 'split' ? 'ink' : 'danger';

	const chipClass = (active: boolean) =>
		`h-9 px-3.5 rounded-full text-xs font-medium whitespace-nowrap flex items-center gap-1.5 transition-all cursor-pointer active:scale-95 ${
			active ? 'bg-ink text-white shadow-2xs' : 'bg-surface text-text-muted hover:text-text'
		}`;

	// The split message follows the split: it changes or goes away as the problem is fixed
	const shownError = submitError && isSplit ? draft.error : submitError;

	const saveVoiceToGroup = (t: VoiceTransaction) =>
		draft.submit({ description: t.description, date: t.date, amount: t.amount, category: t.category, account: t.account });

	const RING = 2 * Math.PI * 26;

	React.useEffect(
		() => () => {
			if (holdTimer.current) clearTimeout(holdTimer.current);
		},
		[],
	);

	const cancelHold = () => {
		if (holdTimer.current) clearTimeout(holdTimer.current);
		holdTimer.current = null;
		setHolding(false);
	};

	const openAddForm = () => {
		const { account } = loadEntryDefaults(userId);
		if (account && accounts.includes(account)) setSelectedAccount(account);
		// The category names the entry when there is no description, so don't carry over an old one
		setSelectedCategory(categories.includes('Food') ? 'Food' : (categories[0] ?? 'Other'));
		draft.reset();
		setEditingTransaction(null);
		setSplitExpanded(false);
		setSubmitError(null);
		setDescription('');
		setAmountInput('');
		setType(initialType);
		setUserOverrodeCategory(false);
		setDate(initialDate);
		setIncludeInBudget(true);
		setIsOpen(true);
	};

	React.useImperativeHandle(ref, () => ({ open: openAddForm }));

	return (
		<>
			{/* Single FAB: tap = add form, hold = voice entry */}
			{!splitOnly && (
				<div
					className={`fixed bottom-24 right-4 z-10 flex flex-col items-end gap-2 transition-all duration-200 ${
						isOpen ? 'opacity-0 pointer-events-none' : 'opacity-100'
					}`}
				>
					<span
						className={`px-2.5 py-1 rounded-full bg-ink text-white text-[11px] font-medium shadow-md transition-all duration-200 ${
							holding ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-1'
						}`}
						aria-hidden="true"
					>
						Keep holding for voice…
					</span>
					<button
						onPointerDown={(e) => {
								if (e.pointerType === 'mouse' && e.button !== 0) return;
								if (holdTimer.current) clearTimeout(holdTimer.current);
							longPressed.current = false;
							setHolding(true);
							holdTimer.current = setTimeout(() => {
								longPressed.current = true;
								setHolding(false);
								draft.reset();
								navigator.vibrate?.(15);
								setVoiceOpen(true);
							}, 450);
						}}
						onPointerUp={cancelHold}
						onPointerLeave={cancelHold}
						onPointerCancel={cancelHold}
						onContextMenu={(e) => e.preventDefault()}
						onClick={() => {
							if (longPressed.current) {
								longPressed.current = false;
								return;
							}
							openAddForm();
						}}
						style={{ touchAction: 'none', WebkitTouchCallout: 'none', userSelect: 'none' }}
						className={`relative w-14 h-14 rounded-full flex items-center justify-center cursor-pointer shadow-sm transition-all duration-300 ${
							holding ? 'bg-mint text-ink scale-110' : 'bg-ink text-white hover:bg-ink-soft'
						}`}
						aria-label="Add transaction (hold for voice)"
					>
						<svg className="absolute inset-0 -rotate-90 pointer-events-none" viewBox="0 0 56 56" aria-hidden="true">
							<circle
								cx="28"
								cy="28"
								r="26"
								fill="none"
								stroke="currentColor"
								strokeWidth="2.5"
								strokeLinecap="round"
								strokeDasharray={RING}
								strokeDashoffset={holding ? 0 : RING}
								style={{ transition: holding ? 'stroke-dashoffset 450ms linear' : 'none' }}
							/>
						</svg>
						<Plus
							size={24}
							strokeWidth={2}
							className={`absolute transition-all duration-300 ${holding ? 'opacity-0 scale-50 rotate-90' : 'opacity-100'}`}
						/>
						<Mic
							size={22}
							strokeWidth={2}
							className={`absolute transition-all duration-300 ${holding ? 'opacity-100' : 'opacity-0 scale-50'}`}
						/>
					</button>
				</div>
			)}

			{voiceOpen && (
				<VoiceCaptureOverlay
					onClose={() => setVoiceOpen(false)}
					dateContext={dateContext}
					onEditInForm={handleVoiceParsed}
					group={fixedGroupId ? { name: draft.group?.name ?? 'this group', save: saveVoiceToGroup } : undefined}
				/>
			)}

			{/* Form Bottom Sheet Drawer */}
			<BottomSheet
				isOpen={isOpen}
				onClose={handleClose}
				title={
					editingTransaction
						? 'Edit transaction'
						: fixedGroupId
							? 'Add group expense'
							: isSplit
								? 'Split an expense'
								: 'Add transaction'
				}
				footer={
					<>
						{shownError && (
							<p role="alert" className="rounded-[16px] bg-danger-soft p-3 mb-3 text-xs font-medium text-danger">
								{shownError}
							</p>
						)}
						<Button type="submit" form={formId} variant="primary" className="w-full py-3 font-medium">
							{editingTransaction ? 'Save changes' : isSplit ? 'Add split' : `Add ${type}`}
						</Button>
					</>
				}
			>
				<form id={formId} onSubmit={handleSubmit} className="space-y-4 text-left">
					{/* Transaction Type Selector (hidden for a group-only form) */}
					{!alwaysSplit && (
					<div
						className="flex bg-surface p-1 rounded-full gap-1"
						role="group"
						aria-label="Transaction type"
					>
						{(
							editingTransaction
								? ([
										['expense', 'Expense'],
										['income', 'Income'],
								  ] as const)
								: ([
										['expense', 'Expense'],
										['income', 'Income'],
										['split', 'Split'],
								  ] as const)
						).map(([id, label]) => (
							<button
								key={id}
								type="button"
								aria-pressed={type === id}
								onClick={() => {
									setType(id);
									setSubmitError(null);
								}}
								className={`flex-1 h-10 text-sm font-medium rounded-full transition-all cursor-pointer ${
									type === id ? 'bg-ink text-white shadow-2xs' : 'text-text-muted hover:text-text'
								}`}
							>
								{label}
							</button>
						))}
					</div>
					)}

					{/* Amount with live math calculation */}
					<AmountCalculatorInput
						amountInput={amountInput}
						evaluatedAmount={evaluatedAmount}
						onChange={handleAmountChange}
						onBlur={handleAmountBlur}
						onAppendOperator={(op) => setAmountInput((prev) => appendOperator(prev, op))}
						autoFocus={!editingTransaction && !amountInput}
						accent={amountAccent}
					/>

					{/* Description Field */}
					<div>
						<label
							htmlFor="txn-description"
							className="block text-[12px] font-medium text-text-muted mb-1.5"
						>
							What was it for? <span className="font-normal text-text-muted/70">(optional)</span>
						</label>
						<div className="relative flex items-center">
							<div
								className={`absolute left-2 w-8 h-8 rounded-full flex items-center justify-center transition-all ${
									description.trim()
										? detectedVisual.bg
										: 'bg-card text-text-muted opacity-60'
								}`}
								title={`Auto icon: ${detectedVisual.iconName}`}
							>
								{detectedVisual.icon}
							</div>
							<input
								id="txn-description"
								type="text"
								value={description}
								onChange={handleDescriptionChange}
								placeholder="e.g. Chai tapri, Auto fare, Blinkit"
								className="w-full bg-surface rounded-full h-12 pl-12 pr-4 text-sm text-text placeholder:text-text-muted/60 focus:outline-none focus:ring-2 focus:ring-fg/20"
							/>
						</div>
					</div>

					{isSplit && (
						<SplitSummary
							draft={draft}
							expanded={splitExpanded}
							onToggle={() => setSplitExpanded((v) => !v)}
						/>
					)}

					{/* Date: quick chips + calendar */}
					<div>
						<label className="block text-[12px] font-medium text-text-muted mb-1.5">Date</label>
						<div className="flex items-center gap-2 overflow-x-auto">
							<button
								type="button"
								onClick={() => {
									setDate(todayISO);
									setShowCalendar(false);
								}}
								className={chipClass(date === todayISO)}
							>
								Today
							</button>
							<button
								type="button"
								onClick={() => {
									setDate(yesterdayISO);
									setShowCalendar(false);
								}}
								className={chipClass(date === yesterdayISO)}
							>
								Yesterday
							</button>
							<button
								type="button"
								onClick={() => setShowCalendar(!showCalendar)}
								aria-expanded={showCalendar}
								className={chipClass(isCustomDate || showCalendar)}
							>
								<CalendarIcon size={14} strokeWidth={1.75} />
								<span>{isCustomDate ? formatFriendlyDate(date) : 'Pick date'}</span>
							</button>
						</div>
						{showCalendar && (
							<div className="mt-2 bg-surface rounded-[20px] p-3">
								<CustomCalendar
									selectedDate={date}
									onSelectDate={(newDateStr) => {
										setDate(newDateStr);
										setShowCalendar(false);
									}}
								/>
							</div>
						)}
					</div>

					{/* Category & Payment Method selector (same across Expense, Income, and Split) */}
					<CategoryAccountSelector
						accounts={accounts}
						selectedAccount={selectedAccount}
						onSelectAccount={setSelectedAccount}
						onAddAccount={handleAddAccount}
						onDeleteAccount={handleDeleteAccount}
						categories={categories}
						selectedCategory={selectedCategory}
						onSelectCategory={(cat) => {
							setUserOverrodeCategory(true);
							setSelectedCategory(cat);
						}}
						onAddCategory={handleAddCategory}
						onDeleteCategory={handleDeleteCategory}
					/>

					{isSplit && draft.myShare > 0 && (
						<div className="bg-surface rounded-[20px] px-4 py-3 flex items-center">
							<Checkbox
								checked={includeInBudget}
								onChange={setIncludeInBudget}
								label={`Count my share (${inr(draft.myShare)}) in budget`}
								description={
									draft.lent > 0 ? `The ${inr(draft.lent)} you lend is never counted as spending.` : undefined
								}
								className="w-full"
							/>
						</div>
					)}

					{type === 'expense' && (
						<div className="bg-surface rounded-[20px] px-4 py-3 flex items-center">
							<Checkbox
								checked={includeInBudget}
								onChange={setIncludeInBudget}
								label="Count in budget"
								className="w-full"
							/>
						</div>
					)}

				</form>
			</BottomSheet>
		</>
	);
});

export default AddTransactionForm;
