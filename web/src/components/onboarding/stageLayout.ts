import { BLOBS, type BlobName } from './blobs';

export type IntroStep = 0 | 1 | 2 | 3 | 4;
export const LAST_STEP = 4;

/** Coins in a full stack. */
export const MAX_COINS = 12;
/** Height of the top bar the scenes stay clear of. */
const TOP_BAR = 56;
const COIN_ASPECT = 235 / 480;
export const RECEIPT_HEAD = 92;
export const CARD_HEIGHT = 156;
const CARD_GAP = 24;

export interface Spot {
	/** Centre, in stage pixels from the left. */
	x: number;
	/** Bottom edge, in pixels above the panel. Negative values stand behind the panel. */
	y: number;
	/** Width in pixels. */
	size: number;
	z: number;
}

export interface StageState {
	step: IntroStep;
	coins: number;
	receiptLines: number;
	/** Friends who joined the dinner. */
	joined: BlobName[];
}

export const FRIENDS: BlobName[] = ['meera', 'kabir', 'zoya'];

export function stageLayout(w: number, h: number, { step, coins, receiptLines, joined }: StageState) {
	// Scenes scale with the smaller side, so short phones keep the whole scene in view
	const u = Math.min(w, h * 0.92);
	const tall = (name: BlobName, size: number) => size * BLOBS[name].aspect;

	const coinWidth = u * 0.41;
	const coinHeight = coinWidth * COIN_ASPECT;
	const youOnCoins = u * 0.36;
	const coinX = w - 20 - coinWidth / 2;
	const stackRoom = h - TOP_BAR - tall('you', youOnCoins) - coinHeight - 4;
	const coinStep = Math.min(coinWidth * 0.125, Math.max(4, stackRoom / (MAX_COINS - 1)));
	const stackTop = 12 + (coins - 1) * coinStep + coinHeight;

	const youAtReceipt = u * (h < 340 ? 0.38 : 0.48);
	const lineHeight = h < 340 ? 24 : 30;
	// The paper stops rising before the blob's head reaches the top bar. New items print on top, so they stay in view
	const receiptRoom = h - TOP_BAR - tall('you', youAtReceipt) * 0.6;
	const receiptHeight = Math.min(receiptRoom, RECEIPT_HEAD + receiptLines * lineHeight + (receiptLines ? 14 : 0));

	const seat = u * 0.235;
	// The pizza hangs in the middle of the room between the top bar and the price tags
	const pizzaRoom = h - TOP_BAR - seat - 40;
	const pizzaRadius = Math.min(w * 0.33, pizzaRoom / 2 - 6);
	const pizzaY = seat + 40 + pizzaRoom / 2;

	const cardTop = CARD_GAP + CARD_HEIGHT;

	const spots = {} as Record<BlobName, Spot>;
	const hide = (name: BlobName, x: number, size: number) => {
		spots[name] = { x, y: -tall(name, size) - 30, size, z: 1 };
	};

	if (step === 0) {
		// On tall screens the group stands a little higher, never so high that its feet show
		const lift = Math.min(u * 0.08, Math.max(0, h - u * 0.95));
		spots.meera = { x: w * 0.76, y: lift - u * 0.1, size: u * 0.5, z: 1 };
		spots.kabir = { x: w * 0.14, y: lift - u * 0.16, size: u * 0.64, z: 2 };
		spots.zoya = { x: w * 0.95, y: lift - u * 0.33, size: u * 0.46, z: 3 };
		spots.you = { x: w * 0.51, y: lift - u * 0.32, size: u * 0.68, z: 4 };
	} else if (step === 3) {
		(['you', ...FRIENDS] as BlobName[]).forEach((name, i) => {
			// The round one is drawn larger, so his base stays behind the panel
			const size = name === 'kabir' ? seat * 1.18 : seat;
			const height = tall(name, size);
			const here = name === 'you' || joined.includes(name);
			spots[name] = { x: w * (0.14 + i * 0.24), y: (here ? seat * 0.98 : seat * 0.42) - height, size, z: 3 };
		});
	} else {
		hide('meera', w * 0.78, u * 0.3);
		hide('kabir', w * 0.18, u * 0.3);
		hide('zoya', w * 0.9, u * 0.3);
		if (step === 1) spots.you = { x: coinX, y: stackTop - coinHeight * 0.52, size: youOnCoins, z: 5 };
		if (step === 2) spots.you = { x: w / 2, y: receiptHeight - tall('you', youAtReceipt) * 0.4, size: youAtReceipt, z: 2 };
		if (step === 4) {
			spots.meera = { x: w * 0.79, y: cardTop - tall('meera', u * 0.24) * 0.62, size: u * 0.24, z: 1 };
			spots.kabir = { x: w * 0.2, y: cardTop - tall('kabir', u * 0.24) * 0.45, size: u * 0.24, z: 1 };
			spots.you = { x: w * 0.49, y: cardTop - tall('you', u * 0.36) * 0.2, size: u * 0.36, z: 2 };
		}
	}

	// Where everybody looks when no finger is on the screen, in the same coordinates
	const focus = {
		0: { x: w * 0.5, y: -h * 0.4 },
		1: { x: w * 0.2, y: stackTop + 10 },
		2: { x: w * 0.42, y: receiptHeight - 80 },
		3: { x: w / 2, y: pizzaY },
		4: { x: w * 0.4, y: cardTop - 90 },
	}[step];

	return {
		spots,
		focus,
		coin: { x: coinX, width: coinWidth, height: coinHeight, step: coinStep, top: stackTop },
		receipt: { height: receiptHeight, line: lineHeight, width: Math.min(w * 0.68, 270) },
		pizza: { radius: pizzaRadius, y: pizzaY },
		seat,
		card: { bottom: CARD_GAP },
	};
}

/** Direction from a blob's eyes to a point, eased so near things need only a small glance. */
export function lookAt(spot: Spot, aspect: number, target: { x: number; y: number }) {
	const dx = target.x - spot.x;
	const dy = spot.y + spot.size * aspect * 0.66 - target.y;
	const reach = Math.hypot(dx, dy) || 1;
	const pull = Math.min(1, reach / 90);
	return { x: (dx / reach) * pull, y: (dy / reach) * pull };
}

const ARC_POINTS = 24;
/** One wedge of the pizza. Always the same number of points, so wedges can morph into each other. */
export function wedge(index: number, people: number): string {
	const from = Math.min(index / people, 1);
	const to = Math.min((index + 1) / people, 1);
	const points = ['50% 50%'];
	for (let i = 0; i <= ARC_POINTS; i++) {
		const angle = (from + ((to - from) * i) / ARC_POINTS) * Math.PI * 2 - Math.PI / 2;
		points.push(`${(50 + Math.cos(angle) * 72).toFixed(2)}% ${(50 + Math.sin(angle) * 72).toFixed(2)}%`);
	}
	return `polygon(${points.join(', ')})`;
}

export function wedgeShift(index: number, people: number, distance: number): string {
	if (people < 2 || index >= people) return 'translate(0px, 0px)';
	const angle = ((index + 0.5) / people) * Math.PI * 2 - Math.PI / 2;
	return `translate(${(Math.cos(angle) * distance).toFixed(1)}px, ${(Math.sin(angle) * distance).toFixed(1)}px)`;
}
