import { useEffect, useRef, type FormEvent, type ReactNode } from 'react';
import { ArrowLeft } from 'lucide-react';
import { useElementSize } from '../../hooks/useElementSize';
import { useKeyboardInset } from '../../hooks/useKeyboardInset';
import { formatRupees } from '../../utils/onboarding';
import ClayBlob, { type EyeState } from '../onboarding/ClayBlob';
import { SCENE_ART, type BlobName, type SceneArtName } from '../onboarding/blobs';
import '../onboarding/onboarding.css';

const OVERLAP = 28;
const TOP_BAR = 52;
const BLOB_BASE = 240;
/** Share of the holder's height below the card's top edge. */
const HOLD = 0.363;

/** What stands on the stage: the member card being filled in, the group, or the envelope. */
export type Scene = 'card' | 'group' | 'mail';

export interface MemberCard {
	name: string;
	username: string;
	email: string;
	budget: number | null;
}

interface AuthSceneProps {
	scene: Scene;
	color: string;
	card?: MemberCard;
	/** Text in the focused field. The eyes run along with it. */
	typed: string;
	eyes: EyeState;
	/** A new value makes the blobs blink once and moves focus to the first field. */
	stepKey: string;
	/** For example "2 of 4". */
	progress?: string;
	title: string;
	note?: ReactNode;
	error?: string | null;
	onBack: () => void;
	onSubmit: () => void;
	children: ReactNode;
	actions: ReactNode;
}

/** The intro's stage and panel, holding a form. */
export default function AuthScene(props: AuthSceneProps) {
	const { scene, color, card, typed, eyes, stepKey, progress, title, note, error, onBack, onSubmit, children, actions } = props;
	const [stageRef, stage] = useElementSize<HTMLDivElement>({ w: 375, h: 400 });
	const formRef = useRef<HTMLFormElement>(null);
	const keyboard = useKeyboardInset(true);

	useEffect(() => {
		formRef.current?.querySelector<HTMLInputElement>('input:not([tabindex="-1"])')?.focus({ preventScroll: true });
	}, [stepKey]);

	// The page shrinks to what the keyboard leaves free, so there is nothing to scroll away from
	useEffect(() => {
		if (keyboard > 0) window.scrollTo(0, 0);
	}, [keyboard]);

	const w = stage.w;
	const h = stage.h - OVERLAP;
	const u = Math.min(w, h * 0.95);
	const look = { x: -0.8 + 1.6 * Math.min(typed.length / 22, 1), y: 0.95 };

	const cardHeight = card && card.budget !== null ? 148 : 118;
	const youOnCard = Math.min(u * 0.5, 205);
	const cardTop = Math.min(cardHeight + 24, h - TOP_BAR - youOnCard * SCENE_ART.holder.aspect * 0.64);
	const mailSize = Math.max(80, Math.min(h - TOP_BAR, 310)) / SCENE_ART.mail.aspect;
	const spots: Partial<Record<BlobName | SceneArtName, { x: number; y: number; size: number }>> =
		scene === 'card'
			? // The fingertips reach over the card's top edge
				{ holder: { x: w / 2, y: cardTop - youOnCard * SCENE_ART.holder.aspect * HOLD, size: youOnCard } }
			: scene === 'group'
				? {
						meera: { x: w * 0.8, y: -u * 0.22, size: u * 0.4 },
						kabir: { x: w * 0.17, y: -u * 0.12, size: u * 0.52 },
						you: { x: w * 0.48, y: -u * 0.2, size: u * 0.58 },
					}
				: { mail: { x: w / 2, y: -mailSize * 0.05, size: mailSize } };
	const place = (name: BlobName | SceneArtName) => {
		const spot = spots[name] ?? { x: w / 2, y: -u - 60, size: u * 0.4 };
		return {
			width: BLOB_BASE,
			transform: `translate(${spot.x - BLOB_BASE / 2}px, ${-(spot.y + OVERLAP)}px) scale(${spot.size / BLOB_BASE})`,
		};
	};

	const submit = (e: FormEvent) => {
		e.preventDefault();
		onSubmit();
	};

	return (
		<div className="intro flex-1 flex flex-col" style={{ minHeight: `calc(100dvh - ${keyboard}px)` }}>
			<div ref={stageRef} className={`intro-stage relative flex-1 overflow-hidden text-text ${keyboard > 0 ? 'min-h-[132px]' : 'min-h-[220px]'} ${color}`}>
				<div className="absolute z-20 inset-x-0 top-0 h-14 px-2 flex items-center justify-between text-ink">
					<button type="button" onClick={onBack} aria-label="Go back" className="w-12 h-12 rounded-full grid place-items-center hover:bg-black/5 cursor-pointer">
						<ArrowLeft className="w-5 h-5" strokeWidth={1.75} />
					</button>
					{progress && <span className="px-4 text-[14px] tabular-nums">{progress}</span>}
				</div>

				{(['meera', 'kabir', 'you', 'holder', 'mail'] as const).map((name) => (
						<div
							key={name}
							aria-hidden
							className="intro-mover pointer-events-none"
							style={place(name)}
						>
							<ClayBlob name={name} look={look} blink={stepKey} eyes={name === 'meera' || name === 'kabir' ? (eyes === 'open' ? 'open' : 'closed') : eyes} />
						</div>
				))}


				{card && (
					<div
						aria-hidden
						className="intro-mover left-1/2! w-[min(76%,300px)] rounded-[22px] bg-white text-ink px-5 py-5"
						style={{
							height: cardHeight,
							transform: `translate(-50%, ${scene === 'card' ? cardHeight - cardTop - OVERLAP : cardHeight + 60}px)`,
						}}
					>
						<CardLine text={card.name} blank="w-32 h-5" className="h-8 text-[22px] leading-8 font-medium tracking-[-0.02em]" />
						<CardLine text={card.username && `@${card.username}`} blank="w-20 h-3" className="h-6 text-[14px] leading-6 text-[#5d625c]" />
						<CardLine text={card.email} blank="w-40 h-3" className="h-6 text-[14px] leading-6 text-[#5d625c]" />
						{card.budget !== null && <p className="mt-1.5 text-[14px] leading-6">{formatRupees(card.budget)} for your first 30 days</p>}
					</div>
				)}
				<img src="/illustrations/onboarding_hands.webp" alt="" className="intro-mover pointer-events-none max-w-none" style={place('holder')} />
			</div>

			<form ref={formRef} onSubmit={submit} noValidate className="relative z-20 -mt-7 rounded-t-[28px] bg-card px-6 pt-6 pb-[max(1rem,env(safe-area-inset-bottom))] flex flex-col">
				<div key={stepKey} className="intro-in flex flex-col">
					<h1 className="text-[clamp(24px,7.2vw,28px)] leading-[1.2] font-medium tracking-[-0.02em] text-balance">{title}</h1>
					{note && <div className="mt-2 text-[15px] leading-relaxed text-text-muted text-pretty">{note}</div>}
					<div className="mt-4 flex flex-col gap-3">{children}</div>
					<p role="alert" className={`min-h-6 mt-2 text-[14px] leading-6 text-danger ${error ? '' : 'invisible'}`}>
						{error}
					</p>
					<div className="mt-2 flex flex-col">{actions}</div>
				</div>
			</form>
		</div>
	);
}

/** A line of the member card: a grey bar until there is something to show. */
function CardLine({ text, blank, className }: { text: string; blank: string; className: string }) {
	return (
		<p className={`flex items-center ${className}`}>
			{text ? <span className="truncate">{text}</span> : <span className={`${blank} rounded-full bg-black/[0.07]`} />}
		</p>
	);
}
