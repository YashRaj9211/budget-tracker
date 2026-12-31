import { useId, useRef, useState, type InputHTMLAttributes } from 'react';
import { CODE_LENGTH } from './authSteps';

const BOX =
	'flex items-center h-14 rounded-[18px] bg-surface text-text border-2 border-transparent focus-within:border-fg focus-within:bg-card transition-colors';
const INPUT =
	'flex-1 min-w-0 h-full bg-transparent px-4 text-[17px]! placeholder:text-text-muted/60 outline-none';

export const PRIMARY =
	'w-full h-[52px] shrink-0 rounded-full bg-ink dark:bg-white hover:bg-ink-soft dark:hover:bg-white/90 active:scale-[0.98] text-white dark:text-ink font-medium text-[15px] transition-[background-color,transform] cursor-pointer disabled:opacity-40 disabled:pointer-events-none';
export const QUIET = 'w-full h-11 shrink-0 mt-1 rounded-full text-text font-medium text-sm hover:bg-surface transition-colors cursor-pointer';
export const LINK = 'font-medium text-text underline underline-offset-4 decoration-fg/30 hover:decoration-fg cursor-pointer disabled:no-underline disabled:text-text-muted disabled:cursor-default';

interface FieldProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'onChange'> {
	label: string;
	/** The heading already asks the question, so the label is only for screen readers. */
	hideLabel?: boolean;
	prefix?: string;
	onChange: (value: string) => void;
}

export function Field({ label, hideLabel = false, prefix, onChange, ...input }: FieldProps) {
	const id = useId();
	return (
		<div>
			<label htmlFor={id} className={hideLabel ? 'sr-only' : 'block mb-1.5 text-[14px] text-text-muted'}>
				{label}
			</label>
			<div className={BOX}>
				{prefix && <span className="pl-4 -mr-3.5 text-[17px] text-text-muted">{prefix}</span>}
				<input id={id} {...input} onChange={(e) => onChange(e.target.value)} className={INPUT} />
			</div>
		</div>
	);
}

interface PasswordFieldProps extends FieldProps {
	shown: boolean;
	onToggle: () => void;
}

export function PasswordField({ label, hideLabel = false, shown, onToggle, onChange, ...input }: PasswordFieldProps) {
	const id = useId();
	const ref = useRef<HTMLInputElement>(null);
	return (
		<div>
			<label htmlFor={id} className={hideLabel ? 'sr-only' : 'block mb-1.5 text-[14px] text-text-muted'}>
				{label}
			</label>
			<div className={BOX}>
				<input id={id} ref={ref} {...input} type={shown ? 'text' : 'password'} onChange={(e) => onChange(e.target.value)} className={INPUT} />
				<button
					type="button"
					// Keeps the keyboard open and the cursor where it is
					onPointerDown={(e) => e.preventDefault()}
					onClick={() => {
						onToggle();
						ref.current?.focus();
					}}
					aria-pressed={shown}
					aria-label="Show password"
					className="h-full px-4 text-[14px] font-medium text-text cursor-pointer"
				>
					{shown ? 'Hide' : 'Show'}
				</button>
			</div>
		</div>
	);
}

interface CodeFieldProps {
	code: string;
	onChange: (code: string) => void;
	disabled?: boolean;
}

/** Six coins over one real input, so typing, pasting and the phone's code autofill all just work. */
export function CodeField({ code, onChange, disabled }: CodeFieldProps) {
	const [focused, setFocused] = useState(false);
	const active = Math.min(code.length, CODE_LENGTH - 1);
	return (
		<div className="relative">
			<div aria-hidden className="grid grid-cols-6 gap-2">
				{Array.from({ length: CODE_LENGTH }, (_, i) => (
					<span
						key={i}
						className={`aspect-square rounded-full grid place-items-center text-[22px] font-medium tabular-nums border-2 transition-colors ${
							code[i] ? 'bg-mint text-ink' : 'bg-surface'
						} ${focused && i === active ? 'border-fg' : 'border-transparent'}`}
					>
						{code[i]}
					</span>
				))}
			</div>
			<input
				value={code}
				onChange={(e) => onChange(e.target.value.replace(/\D/g, '').slice(0, CODE_LENGTH))}
				onFocus={() => setFocused(true)}
				onBlur={() => setFocused(false)}
				disabled={disabled}
				autoFocus
				inputMode="numeric"
				autoComplete="one-time-code"
				aria-label="6-digit code"
				className="absolute inset-0 w-full h-full opacity-0 cursor-text"
			/>
		</div>
	);
}
