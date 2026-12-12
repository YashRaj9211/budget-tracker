import { useEffect, useState } from 'react';

/** Full screen shown while a sign-in or sign-up request runs. The blob blinks once, never loops. */
export default function AuthLoadingView({ title }: { title: string }) {
	const [eyesClosed, setEyesClosed] = useState(false);

	useEffect(() => {
		const close = setTimeout(() => setEyesClosed(true), 500);
		const open = setTimeout(() => setEyesClosed(false), 700);
		return () => {
			clearTimeout(close);
			clearTimeout(open);
		};
	}, []);

	return (
		<div role="status" className="flex-1 flex flex-col items-center justify-center p-6 text-center">
			<div className="relative w-[200px] h-[200px] mb-6">
				<img src="/illustrations/onboarding_loading.png" alt="" className="absolute inset-0 w-full h-full object-contain" />
				<img
					src="/illustrations/onboarding_loading_blink.png"
					alt=""
					className={`absolute inset-0 w-full h-full object-contain transition-opacity duration-150 ${eyesClosed ? 'opacity-100' : 'opacity-0'}`}
				/>
			</div>
			<p className="text-[20px] font-medium text-text mb-2">{title}</p>
			<p className="text-[14px] text-text-muted">This takes a few seconds</p>
		</div>
	);
}
