import { Fragment, type CSSProperties } from 'react';
import { ALL_ART, type BlobName, type SceneArtName } from './blobs';

/** `peek` opens one eye only. */
export type EyeState = 'open' | 'closed' | 'peek';

interface ClayBlobProps {
	name: BlobName | SceneArtName;
	/** Where the pupils point: -1 to 1 on both axes. */
	look: { x: number; y: number };
	/** A new value makes the blob blink once. */
	blink: string | number;
	eyes?: EyeState;
}

export default function ClayBlob({ name, look, blink, eyes = 'open' }: ClayBlobProps) {
	const art = ALL_ART[name];
	return (
		<div className="relative w-full" style={{ aspectRatio: `1 / ${art.aspect}` }}>
			<img src={art.src} alt="" draggable={false} className="absolute inset-0 w-full h-full" />
			{art.eyes.map((eye, i) => {
				const box: CSSProperties = {
					left: `${(eye.x - eye.w / 2) * 100}%`,
					top: `${(eye.y - eye.h / 2) * 100}%`,
					width: `${eye.w * 100}%`,
					height: `${eye.h * 100}%`,
				};
				const isShut = eyes === 'closed' || (eyes === 'peek' && i === 0);
				return (
					<Fragment key={i}>
					<div className="absolute overflow-hidden rounded-[50%]" style={box}>
						<div
							className="intro-pupil absolute left-[25%] top-[25%] w-[50%] h-[50%] rounded-[50%]"
							style={{
								background: 'radial-gradient(circle at 38% 30%, #55564f 0, #2b2b28 45%, #1c1c1a 100%)',
								transform: `translate(${look.x * 34}%, ${look.y * 36}%)`,
							}}
						/>
						<div key={blink} className="intro-lid absolute inset-0" style={{ background: art.lid }} />
					</div>
					{/* Shut: smooth clay over the eye with a crease, like a sleeping blob */}
					<svg
						viewBox="0 0 100 100"
						preserveAspectRatio="none"
						className={`intro-shut absolute ${isShut ? 'opacity-100' : 'opacity-0'}`}
						style={{
							left: `${(eye.x - eye.w * 0.66) * 100}%`,
							top: `${(eye.y - eye.h * 0.62) * 100}%`,
							width: `${eye.w * 132}%`,
							height: `${eye.h * 124}%`,
							background: `linear-gradient(90deg, ${eye.clay[0]}, ${eye.clay[1]})`,
							mask: 'radial-gradient(closest-side, #000 80%, transparent)',
						}}
					>
						<path d="M22 50 Q50 78 78 50" fill="none" stroke={art.crease} strokeWidth="7" strokeLinecap="round" />
					</svg>
					</Fragment>
				);
			})}
		</div>
	);
}
