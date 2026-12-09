import React, { useRef } from 'react';

interface AmountCalculatorInputProps {
	amountInput: string;
	evaluatedAmount: number | null;
	onChange: (e: React.ChangeEvent<HTMLInputElement>) => void;
	onBlur: () => void;
	onAppendOperator: (op: string) => void;
	autoFocus?: boolean;
	accent?: 'danger' | 'success' | 'ink';
}

// Phone number pads have no maths keys, so we provide them
const OPERATORS = [
	{ op: '+', sign: '+', label: 'Plus' },
	{ op: '-', sign: '−', label: 'Minus' },
	{ op: '*', sign: '×', label: 'Times' },
	{ op: '/', sign: '÷', label: 'Divided by' },
];

const ACCENT_TEXT: Record<NonNullable<AmountCalculatorInputProps['accent']>, string> = {
	danger: 'text-danger',
	success: 'text-mint-deep',
	ink: 'text-fg',
};

export const AmountCalculatorInput: React.FC<AmountCalculatorInputProps> = ({
	amountInput,
	evaluatedAmount,
	onChange,
	onBlur,
	onAppendOperator,
	autoFocus,
	accent = 'ink',
}) => {
	const inputRef = useRef<HTMLInputElement>(null);

	return (
		<div
			className="bg-surface rounded-[24px] px-4 pt-3 pb-4 text-center cursor-text focus-within:ring-2 focus-within:ring-fg/20 transition-all"
			onClick={() => inputRef.current?.focus()}
		>
			<label
				htmlFor="txn-amount"
				className="block text-[11px] font-medium uppercase tracking-wider text-text-muted"
			>
				Amount
			</label>
			<div className="flex items-center justify-center gap-1 mt-1">
				<span className={`text-3xl font-bold select-none ${ACCENT_TEXT[accent]} opacity-60`}>₹</span>
				<input
					id="txn-amount"
					ref={inputRef}
					type="text"
					inputMode="decimal"
					value={amountInput}
					onChange={onChange}
					onBlur={onBlur}
					placeholder="0"
					size={Math.max(amountInput.length, 1)}
					className={`min-w-[2ch] max-w-full bg-transparent text-center text-4xl font-bold tracking-tight placeholder:text-text-muted/30 focus:outline-none ${ACCENT_TEXT[accent]}`}
					autoFocus={autoFocus}
					autoComplete="off"
					required
				/>
			</div>
			{evaluatedAmount !== null && (
				<span className="inline-block mt-1 text-xs font-semibold text-mint-deep bg-mint/20 px-2.5 py-0.5 rounded-full">
					= ₹
					{evaluatedAmount.toLocaleString('en-IN', {
						minimumFractionDigits: 0,
						maximumFractionDigits: 2,
					})}
				</span>
			)}
			<div className="flex justify-center gap-2 mt-2">
				{OPERATORS.map(({ op, sign, label }) => (
					<button
						key={op}
						type="button"
						aria-label={label}
						disabled={!amountInput}
						onMouseDown={(e) => e.preventDefault()} // keep the keyboard open
						onClick={() => onAppendOperator(op)}
						className="w-11 h-9 rounded-full bg-card text-text text-base font-medium cursor-pointer active:scale-95 transition-all disabled:opacity-40 disabled:cursor-default"
					>
						{sign}
					</button>
				))}
			</div>
		</div>
	);
};

export default AmountCalculatorInput;
