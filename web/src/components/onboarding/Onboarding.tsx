import { useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import type { PointerEvent as ReactPointerEvent } from 'react';
import { useLocation, useNavigate } from 'react-router';
import { ArrowLeft, Check, Plus } from 'lucide-react';
import ProgressBar from '../ui/ProgressBar';
import { getCategoryVisual } from '../../utils/indianCategoryIcons';
import {
	AMOUNT_STOPS,
	BUDGET_DAYS,
	DEFAULT_AMOUNT,
	MAX_AMOUNT,
	allowanceAfter,
	formatRupees,
	isIntroSeen,
	joinNames,
	keepStarterAmount,
	nearestStop,
	readStarterAmount,
	starterBudget,
} from '../../utils/onboarding';
import { formatDisplayDate, todayStr } from '../../utils/date';
import ClayBlob from './ClayBlob';
import { BLOBS, type BlobName } from './blobs';
import { FRIENDS, LAST_STEP, MAX_COINS, lookAt, stageLayout, wedge, wedgeShift, type IntroStep } from './stageLayout';
import './onboarding.css';

/** The panel's rounded top overlaps the stage by this much. */
const OVERLAP = 28;
/** Blobs are laid out at this width and scaled down, so they stay sharp. */
const BLOB_BASE = 240;
const COINS_X = [0, -5, 4, -2, 6, -4, 2, 5, -3, 3, -5, 1];

const SHOP = [
	{ name: 'Chai', category: 'Food', price: 20 },
	{ name: 'Auto', category: 'Travel', price: 120 },
	{ name: 'Lunch', category: 'Food', price: 240 },
	{ name: 'Movie', category: 'Entertainment', price: 380 },
	{ name: 'Shoes', category: 'Other', price: 2499 },
];
const DINNER = 1200;
const NAMES: Record<BlobName, string> = { you: 'You', meera: 'Meera', kabir: 'Kabir', zoya: 'Zoya' };

const STAGE_COLORS = ['bg-mint', 'bg-lavender', 'bg-stage-butter', 'bg-stage-sage', 'bg-mint'];

const PRIMARY =
	'w-full h-[52px] shrink-0 rounded-full bg-ink dark:bg-white hover:bg-ink-soft dark:hover:bg-white/90 active:scale-[0.98] text-white dark:text-ink font-medium text-[15px] transition-[background-color,transform] cursor-pointer disabled:opacity-40 disabled:cursor-default';
const QUIET = 'w-full h-11 shrink-0 mt-1 rounded-full text-text font-medium text-sm hover:bg-surface transition-colors cursor-pointer';
const PILL =
	'h-10 inline-flex items-center gap-1.5 rounded-full pl-1.5 pr-3.5 text-[14px] cursor-pointer transition-colors active:scale-[0.97]';

/** Width of the amount in em, so its underline ends where the digits do. */
const amountWidth = (text: string) => [...text].reduce((sum, char) => sum + (char === ',' ? 0.24 : 0.63), 0.1);

interface OnboardingProps {
	onSignUp: () => void;
	onSignIn: () => void;
}

export default function Onboarding({ onSignUp, onSignIn }: OnboardingProps) {
	const navigate = useNavigate();
	const location = useLocation();
	// The step lives in the browser history, so the phone's back button goes back one step
	const saved = Number((location.state as { introStep?: number } | null)?.introStep);
	const step = (saved >= 0 && saved <= LAST_STEP ? saved : 0) as IntroStep;
	const goTo = (next: number) => navigate('/auth', { state: { introStep: next } });

	const [amount, setAmount] = useState(() => readStarterAmount() ?? DEFAULT_AMOUNT);
	const [bought, setBought] = useState<string[]>([]);
	const [joined, setJoined] = useState<BlobName[]>([]);

	// ── Stage size ──
	const stageRef = useRef<HTMLDivElement>(null);
	const [size, setSize] = useState({ w: 375, h: 400 });
	useLayoutEffect(() => {
		const el = stageRef.current;
		if (!el) return;
		const measure = () => setSize({ w: el.clientWidth, h: el.clientHeight - OVERLAP });
		measure();
		const observer = new ResizeObserver(measure);
		observer.observe(el);
		return () => observer.disconnect();
	}, []);

	// ── Eyes follow the finger or mouse, then go back to the scene ──
	const [pointer, setPointer] = useState<{ x: number; y: number } | null>(null);
	const restTimer = useRef<ReturnType<typeof setTimeout>>(undefined);
	const follow = (e: ReactPointerEvent) => {
		const box = stageRef.current?.getBoundingClientRect();
		if (!box) return;
		clearTimeout(restTimer.current);
		setPointer({ x: e.clientX - box.left, y: box.bottom - OVERLAP - e.clientY });
	};
	const rest = () => {
		clearTimeout(restTimer.current);
		restTimer.current = setTimeout(() => setPointer(null), 900);
	};
	useEffect(() => () => clearTimeout(restTimer.current), []);

	// Screen readers and keyboards start at the new step, not at the old button
	const headingRef = useRef<HTMLHeadingElement>(null);
	const lastStep = useRef(step);
	useEffect(() => {
		if (lastStep.current !== step) headingRef.current?.focus({ preventScroll: true });
		lastStep.current = step;
	}, [step]);

	const stop = nearestStop(amount);
	const coins = 1 + Math.round((stop / (AMOUNT_STOPS.length - 1)) * (MAX_COINS - 1));
	const basket = SHOP.filter((item) => bought.includes(item.name));
	const spent = basket.reduce((sum, item) => sum + item.price, 0);
	const day = allowanceAfter(amount, spent);
	const people = 1 + joined.length;
	const share = DINNER / people;

	const layout = useMemo(
		() => stageLayout(size.w, size.h, { step, coins, receiptLines: bought.length, joined }),
		[size, step, coins, bought.length, joined]
	);
	const target = pointer ?? layout.focus;

	// ── Pull the coin stack up or down ──
	const [dragging, setDragging] = useState(false);
	const pullStack = useCallback(
		(clientY: number) => {
			const box = stageRef.current?.getBoundingClientRect();
			if (!box) return;
			const height = box.bottom - OVERLAP - clientY - layout.coin.height;
			const ratio = Math.min(1, Math.max(0, height / (layout.coin.step * (MAX_COINS - 1))));
			setAmount(AMOUNT_STOPS[Math.round(ratio * (AMOUNT_STOPS.length - 1))]);
		},
		[layout.coin.height, layout.coin.step]
	);

	const toggleItem = (name: string) =>
		setBought((list) => (list.includes(name) ? list.filter((n) => n !== name) : [...list, name]));
	const toggleFriend = (name: BlobName) =>
		setJoined((list) => (list.includes(name) ? list.filter((n) => n !== name) : [...list, name]));

	const blink = `${step}-${bought.length}-${joined.length}`;
	const preview = starterBudget(amount, todayStr(), 'preview');

	const spendLine =
		spent === 0
			? 'This is practice, so nothing is saved.'
			: day.tomorrow === 0
				? 'That is the whole budget. Nothing is left for the other 29 days.'
				: day.left < 0
					? `You went over, so tomorrow drops to ${formatRupees(day.tomorrow)}.`
					: `Stop here and tomorrow gives you ${formatRupees(day.tomorrow)}.`;
	const joinedNames = FRIENDS.filter((f) => joined.includes(f)).map((f) => NAMES[f]);
	const splitLine =
		joinedNames.length === 0
			? 'You paid the bill. Tap the friends who ate with you.'
			: `${joinNames(joinedNames)} ${joinedNames.length > 1 ? 'each owe' : 'owes'} you ${formatRupees(share)}.`;

	return (
		<div className="intro flex-1 flex flex-col min-h-dvh" onPointerMove={follow} onPointerDown={follow} onPointerUp={rest} onPointerLeave={rest}>
			{/* ── The stage ── */}
			<div ref={stageRef} className={`intro-stage relative flex-1 min-h-[260px] overflow-hidden text-text ${STAGE_COLORS[step]}`}>
				{step > 0 && (
					<div className="absolute z-20 inset-x-0 top-0 px-2 pt-[max(0.25rem,env(safe-area-inset-top))] flex items-center justify-between h-14 text-ink">
						<button type="button" onClick={() => navigate(-1)} aria-label="Go back" className="w-12 h-12 rounded-full grid place-items-center hover:bg-black/5 cursor-pointer">
							<ArrowLeft className="w-5 h-5" strokeWidth={1.75} />
						</button>
						{step < LAST_STEP && <span className="text-[14px] tabular-nums">{step} of 3</span>}
						{step < LAST_STEP ? (
							<button type="button" onClick={onSignUp} className="h-12 px-4 rounded-full text-[14px] hover:bg-black/5 cursor-pointer">
								Skip
							</button>
						) : (
							<span className="w-12" />
						)}
					</div>
				)}

				{/* Pizza */}
				<div
					aria-hidden
					className="intro-mover z-[1]"
					style={{
						width: layout.pizza.radius * 2,
						height: layout.pizza.radius * 2,
						transformOrigin: '50% 50%',
						transform: `translate(${size.w / 2 - layout.pizza.radius}px, ${step === 3 ? -(layout.pizza.y - layout.pizza.radius + OVERLAP) : -(size.h + 80)}px) rotate(${step === 3 ? 0 : -70}deg)`,
					}}
				>
					{[0, 1, 2, 3].map((i) => (
						<div key={i} className="intro-slice absolute inset-0" style={{ transform: wedgeShift(i, people, 9) }}>
							<div
								className="absolute inset-0 bg-contain bg-center bg-no-repeat"
								style={{
									backgroundImage: 'url(/illustrations/onboarding_pizza.webp)',
									clipPath: wedge(i, people),
									transition: 'clip-path 420ms var(--glide)',
								}}
							/>
						</div>
					))}
				</div>

				{/* Coin stack */}
				{COINS_X.map((offset, i) => {
					const placed = step === 1 && i < coins;
					const x = placed || step !== 1 ? layout.coin.x - layout.coin.width / 2 + (offset * layout.coin.width) / 150 : size.w + 24;
					const y = step === 1 ? 12 + i * layout.coin.step : -layout.coin.height * 3;
					return (
						<img
							key={i}
							src="/illustrations/onboarding_coin.webp"
							alt=""
							draggable={false}
							data-dragging={dragging}
							className="intro-mover z-[4] max-w-none"
							style={{ width: layout.coin.width, transform: `translate(${x}px, ${-(y + OVERLAP)}px)` }}
						/>
					);
				})}

				{/* The blobs. The same four stay on stage for the whole intro. */}
				{(Object.keys(BLOBS) as BlobName[]).map((name) => {
					const spot = layout.spots[name];
					const isFriend = step === 3 && name !== 'you';
					return (
						<div
							key={name}
							aria-hidden
							data-dragging={dragging}
							onClick={isFriend ? () => toggleFriend(name) : undefined}
							className={`intro-mover ${isFriend ? 'cursor-pointer' : 'pointer-events-none'}`}
							style={{
								width: BLOB_BASE,
								zIndex: spot.z,
								transform: `translate(${spot.x - BLOB_BASE / 2}px, ${-(spot.y + OVERLAP)}px) scale(${spot.size / BLOB_BASE})`,
							}}
						>
							<div key={name === 'you' ? `${bought.length}-${joined.length}` : 'still'} className={name === 'you' && bought.length + joined.length > 0 ? 'intro-hop' : ''}>
								<ClayBlob name={name} look={lookAt(spot, BLOBS[name].aspect, target)} blink={blink} />
							</div>
						</div>
					);
				})}

				{/* Step 1: the amount rides next to the blob */}
				{step === 1 && (
					<>
						<div
							className="absolute z-[6] inset-y-14 right-0 cursor-ns-resize touch-none"
							style={{ width: layout.coin.width + 40 }}
							onPointerDown={(e) => {
								e.currentTarget.setPointerCapture(e.pointerId);
								setDragging(true);
								pullStack(e.clientY);
							}}
							onPointerMove={(e) => dragging && pullStack(e.clientY)}
							onPointerUp={() => setDragging(false)}
							onPointerCancel={() => setDragging(false)}
						/>
						<div
							data-dragging={dragging}
							className="intro-mover z-[7] text-ink"
							style={{ transform: `translate(24px, ${-(Math.max(24, layout.coin.top - 24) + OVERLAP)}px)` }}
						>
							<div className="intro-in">
								<input
									value={formatRupees(amount)}
									onChange={(e) => setAmount(Math.min(MAX_AMOUNT, Number(e.target.value.replace(/\D/g, ''))))}
									onKeyDown={(e) => e.key === 'Enter' && e.currentTarget.blur()}
									inputMode="numeric"
									aria-label="Budget for the next 30 days, in rupees"
									style={{ width: `${amountWidth(formatRupees(amount))}em` }}
									className="block bg-transparent p-0 text-[clamp(32px,10.5vw,44px)]! leading-[1.15] font-medium tracking-[-0.03em] tabular-nums border-b-2 border-ink/25 focus:border-ink outline-none"
								/>
								<p className="mt-2 text-[15px]">{formatRupees(day.today)} a day</p>
							</div>
						</div>
					</>
				)}

				{/* Step 2: the receipt */}
				<div
					className="intro-mover z-[8] bg-white text-ink px-5 pt-5"
					aria-hidden={step !== 2}
					style={{
						width: layout.receipt.width,
						height: layout.receipt.height + OVERLAP + 60,
						bottom: -60,
						transform: `translate(${(size.w - layout.receipt.width) / 2}px, ${step === 2 ? 0 : layout.receipt.height + OVERLAP + 90}px)`,
						mask: 'conic-gradient(from 135deg at top, #0000, #000 1deg 89deg, #0000 90deg) 50% / 14px 100%',
						transition: 'transform 480ms var(--glide), height 360ms var(--glide)',
					}}
				>
					<div style={{ height: 72 }}>
						<p className="text-[13px] text-[#5d625c]">{day.left < 0 ? 'Over for today' : 'Left for today'}</p>
						<p className={`text-[34px] leading-tight font-medium tracking-[-0.03em] tabular-nums ${day.left < 0 ? 'text-[#C62828]' : ''}`}>{formatRupees(Math.abs(day.left))}</p>
					</div>
					{[...bought].reverse().map((name) => {
						const item = SHOP.find((s) => s.name === name)!;
						return (
							<div key={name} className="intro-in flex items-center text-[14px]" style={{ height: layout.receipt.line }}>
								<span>{item.name}</span>
								<span className="ml-2 text-[12px] text-[#5d625c]">{item.category}</span>
								<span className="ml-auto tabular-nums">{formatRupees(item.price)}</span>
							</div>
						);
					})}
				</div>

				{/* Step 3: what each person pays */}
				{step === 3 &&
					(['you', ...FRIENDS] as BlobName[])
						.filter((name) => name === 'you' || joined.includes(name))
						.map((name) => (
							<div key={name} aria-hidden className="intro-mover z-[9] pointer-events-none" style={{ transform: `translate(${layout.spots[name].x}px, ${-(layout.seat * 0.98 + 6 + OVERLAP)}px)` }}>
								<span className="intro-in block -ml-10 w-20 text-center">
									<span className="inline-block rounded-full bg-ink text-white text-[13px] tabular-nums px-2.5 py-1">{formatRupees(share)}</span>
								</span>
							</div>
						))}

				{/* Step 4: the card that waits on Home */}
				<div
					aria-hidden={step !== LAST_STEP}
					className="intro-mover z-[8] rounded-[28px] bg-[#1E1E1E] text-white p-5 flex flex-col"
					style={{
						left: 24,
						right: 24,
						bottom: OVERLAP + layout.card.bottom,
						height: 156,
						transform: `translateY(${step === LAST_STEP ? 0 : 240}px)`,
					}}
				>
					<div className="flex justify-between text-[12px] text-text-on-ink-muted">
						<span>Today's allowance</span>
						<span>
							{formatDisplayDate(preview.startDate)} → {formatDisplayDate(preview.endDate)}
						</span>
					</div>
					<span className="mt-1.5 text-[36px] leading-none font-medium tabular-nums">{formatRupees(day.today)}</span>
					<div className="mt-auto mb-3">
						<ProgressBar progress={0} variant="ink" />
					</div>
					<div className="flex justify-between text-[12px] text-text-on-ink-muted">
						<span>₹0 of {formatRupees(amount)}</span>
						<span>{BUDGET_DAYS} days left</span>
					</div>
				</div>
			</div>

			{/* ── Words and controls ── */}
			<div className="relative z-20 -mt-7 rounded-t-[28px] bg-card px-6 pt-6 pb-[max(1rem,env(safe-area-inset-bottom))] min-h-[322px] flex flex-col">
				<div key={step} className="intro-in flex-1 flex flex-col">
					<h1 ref={headingRef} tabIndex={-1} className="text-[clamp(24px,7.2vw,28px)] leading-[1.2] font-medium tracking-[-0.02em] text-balance outline-none">
						{
							[
								'Track what you spend. Split what you share',
								'What can you spend in the next 30 days?',
								'Go on, buy something',
								`Dinner was ${formatRupees(DINNER)}. Who joined you?`,
								'Your budget is ready',
							][step]
						}
					</h1>
					<p aria-live={step === 2 || step === 3 ? 'polite' : undefined} className="mt-2 text-[15px] leading-relaxed text-text-muted text-pretty">
						{
							[
								'Your daily budget and the bills you share with friends, in one place.',
								'Drag, or tap the amount to type it.',
								spendLine,
								splitLine,
								'Create an account and this card will be on your home screen.',
							][step]
						}
					</p>

					{step === 1 && (
						<input
							type="range"
							className="intro-range mt-5"
							min={0}
							max={AMOUNT_STOPS.length - 1}
							value={stop}
							onChange={(e) => setAmount(AMOUNT_STOPS[Number(e.target.value)])}
							aria-label="Budget for the next 30 days"
							aria-valuetext={`${formatRupees(amount)}, ${formatRupees(day.today)} a day`}
							style={{ '--fill': `${(stop / (AMOUNT_STOPS.length - 1)) * 100}%` } as React.CSSProperties}
						/>
					)}

					{step === 2 && (
						<div className="mt-3 flex flex-wrap gap-2">
							{SHOP.map((item) => {
								const on = bought.includes(item.name);
								const visual = getCategoryVisual({ category: item.category, description: item.name, iconSize: 15 });
								return (
									<button
										key={item.name}
										type="button"
										aria-pressed={on}
										onClick={() => toggleItem(item.name)}
										className={`${PILL} ${on ? 'bg-ink text-white dark:bg-white dark:text-ink' : 'bg-surface text-text'}`}
									>
										<span className={`w-7 h-7 rounded-full grid place-items-center ${on ? 'bg-mint text-ink' : visual.bg}`}>{on ? <Check size={15} /> : visual.icon}</span>
										{item.name}
										<span className="tabular-nums opacity-70">{formatRupees(item.price)}</span>
									</button>
								);
							})}
						</div>
					)}

					{step === 3 && (
						<div className="mt-3 flex flex-wrap gap-2">
							{FRIENDS.map((name) => {
								const on = joined.includes(name);
								return (
									<button
										key={name}
										type="button"
										aria-pressed={on}
										onClick={() => toggleFriend(name)}
										className={`${PILL} ${on ? 'bg-ink text-white dark:bg-white dark:text-ink' : 'bg-surface text-text'}`}
									>
										<span className={`w-7 h-7 rounded-full grid place-items-center ${on ? 'bg-mint text-ink' : 'bg-card text-text-muted'}`}>{on ? <Check size={15} /> : <Plus size={15} />}</span>
										{NAMES[name]}
									</button>
								);
							})}
						</div>
					)}

					<div className="flex-1 min-h-4" />

					{step === 0 && (
						<>
							<button type="button" onClick={isIntroSeen() ? onSignUp : () => goTo(1)} className={PRIMARY}>
								{isIntroSeen() ? 'Create account' : 'Get started'}
							</button>
							<button type="button" onClick={onSignIn} className={QUIET}>
								I already have an account
							</button>
						</>
					)}
					{step === 1 && (
						<button
							type="button"
							disabled={amount <= 0}
							onClick={() => {
								keepStarterAmount(amount);
								goTo(2);
							}}
							className={PRIMARY}
						>
							{amount > 0 ? `Set ${formatRupees(amount)}` : 'Enter an amount'}
						</button>
					)}
					{(step === 2 || step === 3) && (
						<button type="button" onClick={() => goTo(step + 1)} className={PRIMARY}>
							Continue
						</button>
					)}
					{step === LAST_STEP && (
						<>
							<button type="button" onClick={onSignUp} className={PRIMARY}>
								Create account
							</button>
							<button type="button" onClick={() => goTo(1)} className={QUIET}>
								Change the amount
							</button>
						</>
					)}
				</div>
			</div>
		</div>
	);
}
