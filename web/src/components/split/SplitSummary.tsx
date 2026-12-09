import { Users } from 'lucide-react';
import type { SplitDraft } from '../../hooks/useSplitDraft';
import SplitExpenseFields from './SplitExpenseFields';

const METHOD = { EQUAL: 'split equally', EXACT: 'split by amounts', PERCENTAGE: 'split by percent', SHARES: 'split by shares' };

const inr = (n: number) => `₹${n.toLocaleString('en-IN', { maximumFractionDigits: 2 })}`;

function describe(draft: SplitDraft): { title: string; detail: string } {
	const { mode, people, selectedIds, payerId, splitType, result } = draft;
	const others = people.filter((p) => selectedIds.includes(p.id) && p.name !== 'You').map((p) => p.name);
	const title =
		mode === 'group'
			? (draft.group?.name ?? 'Choose a group')
			: others.length === 0
				? 'Choose who to split with'
				: others.length <= 2
					? others.join(' and ')
					: `${others[0]}, ${others[1]} and ${others.length - 2} more`;
	if (draft.targetError) return { title, detail: draft.ready ? draft.targetError : 'Loading…' };

	const payer = people.find((p) => p.id === payerId)?.name ?? 'You';
	const paidBy = `Paid by ${payer === 'You' ? 'you' : payer}`;
	if (selectedIds.length === 0) return { title, detail: `${paidBy} · not split` };

	const parts = [paidBy, METHOD[splitType]];
	if (splitType === 'EQUAL' && result.ok) parts.push(`${inr(draft.amount / selectedIds.length)} each`);
	else parts.push(selectedIds.length === 1 ? '1 person' : `${selectedIds.length} people`);
	return { title, detail: parts.join(' · ') };
}

/** One line saying how the bill is divided. Most splits need nothing else; tap it to change anything. */
export default function SplitSummary({
	draft,
	expanded,
	onToggle,
}: {
	draft: SplitDraft;
	expanded: boolean;
	onToggle: () => void;
}) {
	const { title, detail } = describe(draft);

	return (
		<div className="bg-surface rounded-[20px]">
			<button
				type="button"
				onClick={onToggle}
				aria-expanded={expanded}
				className="w-full flex items-center gap-3 px-4 py-3 text-left cursor-pointer rounded-[20px] focus:outline-none focus-visible:ring-2 focus-visible:ring-fg/20"
			>
				<span className="w-9 h-9 rounded-full bg-card text-text flex items-center justify-center shrink-0">
					<Users size={16} strokeWidth={1.75} />
				</span>
				<span className="flex-1 min-w-0 text-left">
					<span className="block text-sm font-medium text-text truncate">{title}</span>
					<span className="block text-[12px] text-text-muted">{detail}</span>
				</span>
				<span className="text-[12px] font-medium text-fg shrink-0">{expanded ? 'Done' : 'Change'}</span>
			</button>
			{expanded && (
				<div className="px-3 pb-4 pt-1">
					<SplitExpenseFields draft={draft} />
				</div>
			)}
		</div>
	);
}
