import { Fragment, type ReactNode } from 'react';
import { Link } from 'react-router';
import { ChevronRight, type LucideIcon } from 'lucide-react';
import { Card } from '../ui/Card';

/** A muted label over its content. */
export function ProfileSection({ label, children }: { label: string; children: ReactNode }) {
	return (
		<section className="pt-6">
			<h2 className="pl-4 pb-2 text-[12px] text-text-muted">{label}</h2>
			{children}
		</section>
	);
}

/** White card holding rows split by hairlines. */
export function ProfileRows({ children }: { children: ReactNode[] | ReactNode }) {
	const rows = (Array.isArray(children) ? children : [children]).filter(Boolean);
	return (
		<Card variant="white" nested className="!p-0 overflow-hidden">
			{rows.map((row, i) => (
				<Fragment key={i}>
					{i > 0 && <div className="h-px mx-4 bg-fg/6" />}
					{row}
				</Fragment>
			))}
		</Card>
	);
}

const ROW_CLASS = 'w-full min-h-[52px] px-4 py-3 flex items-center text-left';

/** Label on the left, read-only value on the right. */
export function ProfileValueRow({ label, value }: { label: string; value?: string | null }) {
	return (
		<div className={`${ROW_CLASS} gap-4 text-[14px]`}>
			<span className="text-text-muted shrink-0">{label}</span>
			<span className={`flex-1 text-right truncate ${value ? 'text-text' : 'text-text-muted'}`}>
				{value || 'Not provided'}
			</span>
		</div>
	);
}

interface ProfileActionRowProps {
	icon: LucideIcon;
	label: string;
	/** Opens a page. Without it the row is a button. */
	to?: string;
	onClick?: () => void;
	/** Quiet text in place of the chevron. */
	value?: string;
	danger?: boolean;
	disabled?: boolean;
}

/** Icon and label that open or do something. */
export function ProfileActionRow({ icon: Icon, label, to, onClick, value, danger = false, disabled }: ProfileActionRowProps) {
	const className = `${ROW_CLASS} gap-3 hover:bg-fg/5 transition-colors cursor-pointer disabled:opacity-50 disabled:pointer-events-none focus-visible:outline-none focus-visible:bg-fg/5`;
	const content = (
		<>
			<Icon size={18} strokeWidth={1.5} className={`shrink-0 ${danger ? 'text-danger' : 'text-text-muted'}`} />
			<span className={`flex-1 min-w-0 truncate text-left text-[14px] font-medium ${danger ? 'text-danger' : 'text-text'}`}>{label}</span>
			{value ? (
				<span className="text-[14px] text-text-muted">{value}</span>
			) : (
				!danger && <ChevronRight size={18} strokeWidth={1.5} className="shrink-0 text-text-muted" />
			)}
		</>
	);
	return to ? (
		<Link to={to} className={className}>
			{content}
		</Link>
	) : (
		<button type="button" onClick={onClick} disabled={disabled} className={className}>
			{content}
		</button>
	);
}
