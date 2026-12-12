interface ArtBandProps {
	src: string;
	/** Height, corner radius and spacing of the band. */
	className?: string;
	align?: 'center' | 'right';
}

/** Soft mint strip with an illustration standing on its bottom edge. */
export default function ArtBand({ src, className = '', align = 'center' }: ArtBandProps) {
	return (
		<div className={`flex items-end bg-cover-band px-4 pt-3 ${align === 'right' ? 'justify-end' : 'justify-center'} ${className}`}>
			<img src={src} alt="" className="h-full max-w-full object-contain object-bottom" />
		</div>
	);
}
