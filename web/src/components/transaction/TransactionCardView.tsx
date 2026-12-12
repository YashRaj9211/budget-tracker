import { useState } from 'react';
import type React from 'react';

/**
 * The look of one transaction row, shared by the home list (`TransactionCard`) and the
 * group expense list (`GroupExpenseItem`). It knows nothing about where the data comes
 * from: callers pass the icon, title, chips, amount and the action buttons.
 * Tapping the row swaps the amount for the action buttons.
 */

export function Chip({ children, className = '' }: { children: React.ReactNode; className?: string }) {
	return (
		<span
			className={`inline-flex items-center gap-1 rounded-full px-1.5 py-0.5 text-[10.5px] leading-none font-medium whitespace-nowrap bg-surface text-text-muted ${className}`}
		>
			{children}
		</span>
	);
}

type ActionTone = 'neutral' | 'danger' | 'surface';

const actionToneClasses: Record<ActionTone, string> = {
	neutral: 'bg-card text-text-muted hover:text-text hover:bg-surface border-border/40',
	danger: 'bg-card text-danger hover:bg-danger-soft border-danger/30',
	surface: 'bg-surface text-text-muted hover:text-text hover:bg-card border-border/40',
};

export function CardAction({
	label,
	onClick,
	tone = 'neutral',
	disabled,
	children,
}: {
	label: string;
	onClick: () => void;
	tone?: ActionTone;
	disabled?: boolean;
	children: React.ReactNode;
}) {
	return (
		<button
			type="button"
			onClick={(e) => {
				e.stopPropagation();
				onClick();
			}}
			disabled={disabled}
			className={`w-7 h-7 rounded-full flex items-center justify-center transition-colors cursor-pointer shadow-2xs border disabled:opacity-50 ${actionToneClasses[tone]}`}
			title={label}
			aria-label={label}
		>
			{children}
		</button>
	);
}

export interface TransactionCardViewProps {
	icon: React.ReactNode;
	iconClassName?: string;
	title: string;
	/** Small grey line under the title, e.g. "Rahul paid ₹1,200". */
	subtitle?: React.ReactNode;
	chips?: React.ReactNode;
	/** Main figure on the right, e.g. "-₹250". Leave empty to show only `sub`. */
	amount?: string;
	amountClassName?: string;
	/** Small line under the amount, e.g. "You owe". */
	sub?: { text: string; className?: string } | null;
	/** Buttons shown in place of the amount after a tap. Receives a closer for the swap. */
	actions: (close: () => void) => React.ReactNode;
	className?: string;
}

function TransactionCardView({
	icon,
	iconClassName,
	title,
	subtitle,
	chips,
	amount,
	amountClassName = 'text-text',
	sub,
	actions,
	className = '',
}: TransactionCardViewProps) {
	const [showActions, setShowActions] = useState(false);
	const close = () => setShowActions(false);

	return (
		<div
			onClick={() => setShowActions((prev) => !prev)}
			className={`rounded-[16px] px-2.5 transition-colors hover:bg-surface/50 cursor-pointer select-none ${className}`}
		>
			<div className="flex items-center justify-between py-2.5">
				<div className="flex items-center gap-3 min-w-0">
					<div
						className={`w-10 h-10 rounded-full flex items-center justify-center shrink-0 ${iconClassName || 'bg-surface text-text'}`}
					>
						{icon}
					</div>
					<div className="flex flex-col min-w-0">
						<span className="text-[14px] font-medium text-text truncate">{title}</span>
						{subtitle && <span className="text-[12px] text-text-muted mt-0.5 truncate">{subtitle}</span>}
						{chips && <div className="flex flex-wrap items-center gap-1 mt-1">{chips}</div>}
					</div>
				</div>
				<div className="shrink-0 ml-3">
					<div className="relative flex items-center justify-end min-h-8 min-w-[70px]">
						<div
							className={`flex items-center justify-end transition-all duration-200 ease-out ${
								showActions ? 'opacity-0 scale-90 pointer-events-none' : 'opacity-100 scale-100'
							}`}
						>
							<div className="flex flex-col items-end">
								{amount && (
									<span className={`text-[15px] font-medium shrink-0 ${amountClassName}`}>{amount}</span>
								)}
								{sub && (
									<span
										className={`text-[11px] whitespace-nowrap ${amount ? 'mt-0.5' : ''} ${sub.className ?? 'text-text-muted'}`}
									>
										{sub.text}
									</span>
								)}
							</div>
						</div>

						<div
							className={`absolute right-0 flex items-center gap-1.5 transition-all duration-200 ease-out ${
								showActions ? 'opacity-100 scale-100 pointer-events-auto' : 'opacity-0 scale-90 pointer-events-none'
							}`}
							onClick={(e) => e.stopPropagation()}
						>
							{actions(close)}
						</div>
					</div>
				</div>
			</div>
		</div>
	);
}

export default TransactionCardView;
