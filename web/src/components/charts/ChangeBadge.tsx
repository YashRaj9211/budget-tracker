import { ArrowDownRight, ArrowUpRight, Minus } from 'lucide-react';

interface ChangeBadgeProps {
	/** % change, or null when there is nothing to compare with. */
	change: number | null;
	/** For spending, a rise is bad. For income/savings, a rise is good. */
	higherIsBetter?: boolean;
	label?: string;
	/** Light tones for the ink card. */
	onInk?: boolean;
}

/** Plain ▲ 12% / ▼ 5% line. Green = good news, red = bad news, grey = no real change. */
export default function ChangeBadge({ change, higherIsBetter = false, label = 'vs last month', onInk = false }: ChangeBadgeProps) {
	const neutral = onInk ? 'text-text-on-ink-muted' : 'text-text-muted';
	if (change === null) {
		return <span className={`text-[12px] ${neutral}`}>New · no data {label.replace('vs ', 'for ')}</span>;
	}
	const flat = Math.abs(change) < 1;
	const up = change > 0;
	const good = flat ? null : up === higherIsBetter;
	const color = flat
		? neutral
		: good
			? onInk ? 'text-mint' : 'text-mint-deep'
			: onInk ? 'text-danger-on-ink' : 'text-danger';
	const Icon = flat ? Minus : up ? ArrowUpRight : ArrowDownRight;
	return (
		<span className={`inline-flex items-center gap-1 text-[12px] ${color}`}>
			<Icon size={14} strokeWidth={1.5} className="shrink-0" />
			{flat ? 'No change' : `${Math.abs(change).toFixed(0)}% ${up ? 'higher' : 'lower'}`} {label}
		</span>
	);
}
