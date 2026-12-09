import { useState } from 'react';
import { Check, Layers, Search, User, Users } from 'lucide-react';
import type { SplitDraft } from '../../hooks/useSplitDraft';
import type { SplitType } from '../../api/financeHubApi';
import { Select } from '../ui/Select';

const TYPES: { id: SplitType; label: string; hint: string; unit: string }[] = [
	{ id: 'EQUAL', label: 'Equally', hint: 'Everyone pays the same', unit: '' },
	{ id: 'EXACT', label: 'Amounts', hint: 'Type what each person owes. The last one is filled in for you.', unit: '₹' },
	{ id: 'PERCENTAGE', label: 'Percent', hint: 'Must add up to 100%. The last one is filled in for you.', unit: '%' },
	{ id: 'SHARES', label: 'Shares', hint: 'e.g. 2 shares vs 1 share', unit: '×' },
];

/** Past this many people, finding a name among the chips needs a search box. */
const SEARCH_FROM = 10;

const labelStyle = 'block text-[12px] font-medium text-text-muted mb-1.5';

const chipStyle = (on: boolean) =>
	`h-9 px-3.5 max-w-full rounded-full text-xs font-medium flex items-center gap-1.5 transition-all cursor-pointer active:scale-95 ${
		on ? 'bg-ink text-white shadow-2xs' : 'bg-card text-text-muted hover:text-text'
	}`;

/**
 * The "who shares this expense" part of the form: group or friends, who paid,
 * who is included, and how to divide. All state lives in useSplitDraft.
 */
export default function SplitExpenseFields({ draft }: { draft: SplitDraft }) {
	const { mode, allowFriends, groups, people, selectedIds, splitType } = draft;
	const [search, setSearch] = useState('');
	const perPerson = draft.result.ok ? new Map(draft.result.splits.map((s) => [s.userId, s.amount])) : new Map<string, string | number>();
	const current = TYPES.find((t) => t.id === splitType) ?? TYPES[0];
	const everyone = selectedIds.length === people.length;
	const query = search.trim().toLowerCase();
	const shown = query ? people.filter((p) => p.name.toLowerCase().includes(query)) : people;
	// "Enter an amount first" only matters on save; showing it from the start is noise
	const visibleError = draft.targetError ?? (draft.amount > 0 ? draft.error : null);

	return (
		<div className="space-y-4">
			{draft.loadError && (
				<p className="rounded-[16px] bg-danger-soft p-2.5 text-xs font-medium text-danger">
					{draft.loadError}
				</p>
			)}

			{/* Group or friends switch */}
			{allowFriends && (
				<div className="flex bg-card p-1 rounded-full gap-1" role="group" aria-label="Split with">
					{(
						[
							['group', 'A group', Layers],
							['friends', 'Friends', Users],
						] as const
					).map(([id, text, Icon]) => (
						<button
							key={id}
							type="button"
							aria-pressed={mode === id}
							onClick={() => {
								setSearch('');
								draft.switchMode(id);
							}}
							className={`flex-1 py-2 text-xs font-medium rounded-full flex items-center justify-center gap-1.5 transition-all cursor-pointer ${
								mode === id ? 'bg-ink text-white shadow-2xs' : 'text-text-muted hover:text-text'
							}`}
						>
							<Icon size={14} strokeWidth={1.5} /> {text}
						</button>
					))}
				</div>
			)}

			{mode === 'group' && !draft.lockedGroup && (
				<div>
					<label className={labelStyle}>Group</label>
					{groups.length === 0 ? (
						<p className="text-xs text-text-muted rounded-[16px] bg-card p-3">
							You are not in any group yet. Create one on the Split screen.
						</p>
					) : (
						<Select
							ariaLabel="Group"
							variant="card"
							value={draft.groupId}
							onChange={draft.switchGroup}
							options={groups.map((g) => ({ id: g.id, label: g.name }))}
							placeholder="Select a group..."
						/>
					)}
				</div>
			)}

			{/* Who is included: tap a name to add or remove it */}
			<div>
				<div className="flex items-center justify-between mb-1.5">
					<span className="text-[12px] font-medium text-text-muted">
						{mode === 'friends' ? 'Split with' : 'Shared by'}
					</span>
					{mode === 'group' && people.length > 1 && !everyone && (
						<button
							type="button"
							onClick={draft.selectAll}
							className="text-[11px] font-medium text-fg hover:underline cursor-pointer"
						>
							Select everyone
						</button>
					)}
				</div>
				{people.length >= SEARCH_FROM && (
					<div className="flex items-center gap-2 bg-card rounded-full h-9 px-3.5 mb-2">
						<Search size={14} strokeWidth={1.5} className="text-text-muted shrink-0" />
						<input
							type="text"
							value={search}
							onChange={(e) => setSearch(e.target.value)}
							onKeyDown={(e) => e.key === 'Enter' && e.preventDefault()}
							placeholder="Find a person"
							aria-label="Find a person"
							className="w-full bg-transparent text-xs text-text placeholder:text-text-muted focus:outline-none"
						/>
					</div>
				)}
				{people.length === 0 ? (
					<p className="text-xs text-text-muted rounded-[16px] bg-card p-3">No one to show yet.</p>
				) : (
					<div className="flex flex-wrap gap-1.5" role="group" aria-label="People sharing this expense">
						{shown.map((p) => {
							const on = selectedIds.includes(p.id);
							return (
								<button key={p.id} type="button" aria-pressed={on} onClick={() => draft.toggle(p.id)} className={chipStyle(on)}>
									{on && <Check size={13} strokeWidth={2.5} className="shrink-0" />}
									<span className="truncate">{p.name}</span>
								</button>
							);
						})}
					</div>
				)}
				{mode === 'group' && people.length > 0 && selectedIds.length === 0 && (
					<p className="text-[11px] text-text-muted mt-1.5 italic">
						No members selected — will be added as a group expense without splits.
					</p>
				)}
			</div>

			{/* Who paid */}
			<div>
				<label className={`${labelStyle} flex items-center gap-1`}>
					<User size={12} strokeWidth={1.5} /> Paid by
				</label>
				<Select
					ariaLabel="Paid by"
					variant="card"
					value={draft.payerId}
					onChange={draft.setPayerChoice}
					options={people.map((p) => ({ id: p.id, label: p.name }))}
					placeholder="Select person..."
				/>
			</div>

			{/* How to divide */}
			{selectedIds.length > 0 && (
				<div>
					<label className={labelStyle}>Split method</label>
					<div className="flex bg-card p-1 rounded-full gap-1" role="group" aria-label="Split type">
						{TYPES.map((t) => (
							<button
								key={t.id}
								type="button"
								aria-pressed={splitType === t.id}
								onClick={() => draft.setSplitType(t.id)}
								className={`flex-1 py-1.5 text-xs font-medium rounded-full cursor-pointer transition-all ${
									splitType === t.id ? 'bg-ink text-white shadow-2xs' : 'text-text-muted hover:text-text'
								}`}
							>
								{t.label}
							</button>
						))}
					</div>
					<p className="text-[11px] text-text-muted mt-1 px-1">{current.hint}</p>

					{splitType !== 'EQUAL' && (
						<ul className="space-y-1.5 mt-2">
							{people
								.filter((p) => selectedIds.includes(p.id))
								.map((p) => (
									<li key={p.id} className="flex items-center gap-2 py-2 px-3 rounded-[16px] bg-card">
										<div className="flex-1 min-w-0">
											<span className="block text-sm font-medium text-text truncate">{p.name}</span>
											{splitType !== 'EXACT' && perPerson.has(p.id) && (
												<span className="block text-[11px] text-text-muted">₹{perPerson.get(p.id)}</span>
											)}
										</div>
										<input
											aria-label={`${current.label} for ${p.name}`}
											type="number"
											inputMode="decimal"
											min="0"
											step="any"
											placeholder={draft.autoFilled?.userId === p.id ? draft.autoFilled.value : '0'}
											value={draft.values[p.id] ?? (splitType === 'SHARES' ? '1' : '')}
											onChange={(e) => draft.setValue(p.id, e.target.value)}
											className="w-24 bg-surface rounded-full px-3 py-1.5 text-right text-sm font-medium text-text placeholder:text-text-muted focus:outline-none focus:ring-2 focus:ring-fg/20"
										/>
										<span className="text-xs text-text-muted w-4 font-medium">{current.unit}</span>
									</li>
								))}
						</ul>
					)}
				</div>
			)}

			{visibleError && (
				<p className="text-xs font-medium text-amber-700" role="status">
					{visibleError}
				</p>
			)}
		</div>
	);
}
