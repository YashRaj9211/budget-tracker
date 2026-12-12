import ArtBand from '../ui/ArtBand';

/** Groups have no type, so the picture comes from a word in the name. First match wins. */
const COVERS: [string, RegExp][] = [
	['trip', /\b(trip|travel|tour|vacation|holiday|roadtrip|trek|camping|picnic|safari|beach|flight|hotel|goa|manali|shimla|kashmir|ladakh|kerala|jaipur)s?\b/i],
	['home', /\b(home|house|flat|flatmate|apartment|room|roommate|roomie|rent|pg|hostel|family|ghar)s?\b/i],
	['food', /\b(food|lunch|dinner|breakfast|brunch|restaurant|cafe|coffee|chai|pizza|biryani|snack|tiffin|mess|canteen)s?\b/i],
	['party', /\b(party|parties|birthday|bday|wedding|shaadi|anniversary|celebration|festival|diwali|holi|christmas|farewell|reunion)s?\b/i],
];

/** Picture band of a group, e.g. a camper van for "Goa trip". */
export default function GroupCover({ name, className }: { name: string; className?: string }) {
	const cover = COVERS.find(([, words]) => words.test(name))?.[0] ?? 'friends';
	return <ArtBand src={`/illustrations/group_${cover}.png`} className={className} />;
}
