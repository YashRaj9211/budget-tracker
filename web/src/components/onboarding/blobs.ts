interface Eye {
	/** Centre and size of the white of the eye, as fractions of the image. */
	x: number;
	y: number;
	w: number;
	h: number;
	/** Clay colour left and right of the eye, sampled from the image, for the shut eye. */
	clay: [string, string];
}

export interface BlobArt {
	src: string;
	/** Image height divided by width. */
	aspect: number;
	/** The art has blank eyes: pupils and lids are drawn here so they can move. No eyes means they are closed. */
	eyes: Eye[];
	/** Eyelid of a blink, and the crease of a shut eye. */
	lid: string;
	crease: string;
}

/** The four characters. When an image is replaced, only its entry here changes. */
export const BLOBS = {
	you: {
		src: '/illustrations/onboarding_you.webp',
		aspect: 803 / 640,
		eyes: [
			{ x: 0.3286, y: 0.3526, w: 0.2253, h: 0.2538, clay: ['#5c5c5a', '#4a4b47'] },
			{ x: 0.6543, y: 0.3515, w: 0.229, h: 0.2545, clay: ['#2a2b27', '#262823'] },
		],
		lid: '#3c3d39',
		crease: '#8d8e88',
	},
	meera: {
		src: '/illustrations/onboarding_friend_green.webp',
		aspect: 910 / 480,
		eyes: [
			{ x: 0.4149, y: 0.2178, w: 0.1837, h: 0.1558, clay: ['#6aa56c', '#437a46'] },
			{ x: 0.6719, y: 0.2311, w: 0.1813, h: 0.157, clay: ['#42713d', '#3a6339'] },
		],
		lid: '#4b8a4e',
		crease: '#1f4a24',
	},
	kabir: {
		src: '/illustrations/onboarding_friend_lavender.webp',
		aspect: 630 / 640,
		eyes: [
			{ x: 0.3601, y: 0.3542, w: 0.1783, h: 0.248, clay: ['#aca1d2', '#8f80bd'] },
			{ x: 0.6326, y: 0.3528, w: 0.1805, h: 0.249, clay: ['#8373a6', '#6f5f95'] },
		],
		lid: '#9486c4',
		crease: '#4b3f78',
	},
	zoya: {
		src: '/illustrations/onboarding_friend_cream.webp',
		aspect: 662 / 520,
		eyes: [],
		lid: '#d8cbb3',
		crease: '#b5a78c',
	},
} satisfies Record<string, BlobArt>;

/** "You" in the sign-up scenes: holding the member card, and popping out of the envelope. */
export const SCENE_ART = {
	holder: {
		src: '/illustrations/onboarding_holder.webp',
		aspect: 751 / 640,
		eyes: [
			{ x: 0.3423, y: 0.3526, w: 0.2106, h: 0.2538, clay: ['#575855', '#45463f'] },
			{ x: 0.6467, y: 0.3515, w: 0.214, h: 0.2545, clay: ['#282925', '#2d2e2a'] },
		],
		lid: '#3c3d39',
		crease: '#8d8e88',
	},
	mail: {
		src: '/illustrations/onboarding_mail.webp',
		aspect: 752 / 640,
		eyes: [
			{ x: 0.41, y: 0.3714, w: 0.1229, h: 0.1475, clay: ['#545552', '#40413d'] },
			{ x: 0.5862, y: 0.3704, w: 0.1254, h: 0.1475, clay: ['#282925', '#252622'] },
		],
		lid: '#3c3d39',
		crease: '#8d8e88',
	},
} satisfies Record<string, BlobArt>;

export type BlobName = keyof typeof BLOBS;
export type SceneArtName = keyof typeof SCENE_ART;
export const ALL_ART: Record<BlobName | SceneArtName, BlobArt> = { ...BLOBS, ...SCENE_ART };
