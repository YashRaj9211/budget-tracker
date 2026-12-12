import { useState } from 'react';
import { useNavigate } from 'react-router';
import { BarChart3, Bell, LogOut, Receipt, SlidersVertical, Smartphone, UserCheck, Wallet } from 'lucide-react';
import { useThemePref } from '../utils/theme';
import { useAuthStore } from '../stores/authStore';
import { FINANCE_ENABLED } from '../features';
import ExcelTools from '../components/common/ExcelTools';
import ArtBand from '../components/ui/ArtBand';
import SegmentedTabs from '../components/ui/SegmentedTabs';
import AndroidInstallGuide from '../components/common/AndroidInstallGuide';
import IOSInstallGuide from '../components/common/IOSInstallGuide';
import LogOutSheet from '../components/profile/LogOutSheet';
import { ProfileActionRow, ProfileRows, ProfileSection, ProfileValueRow } from '../components/profile/ProfileSection';
import { usePushNotifications } from '../hooks/usePushNotifications';

const THEMES = [
	{ id: 'system', label: 'System' },
	{ id: 'light', label: 'Light' },
	{ id: 'dark', label: 'Dark' },
];

export default function Profile() {
	const navigate = useNavigate();
	const user = useAuthStore((s) => s.user);
	const logout = useAuthStore((s) => s.logout);
	const [isLogOutOpen, setIsLogOutOpen] = useState(false);
	const [showAndroidGuide, setShowAndroidGuide] = useState(false);
	const [showIOSGuide, setShowIOSGuide] = useState(false);
	const push = usePushNotifications();
	const [themePref, setThemePref] = useThemePref();

	const handleLogout = () => {
		logout();
		navigate('/login');
	};

	const name = user?.name?.trim();
	const initials = name
		? name
				.split(/\s+/)
				.map((n) => n[0])
				.join('')
				.toUpperCase()
				.slice(0, 2)
		: '';

	const pushNote =
		push.support === 'unsupported'
			? "This browser doesn't support push notifications."
			: push.support === 'needs-install'
				? 'On iPhone and iPad, notifications only work after you add the app to your Home Screen.'
				: push.support === 'supported' && push.permission === 'denied'
					? 'Notifications are blocked. Turn them back on in your browser or device settings for this app, then return here.'
					: 'Friend requests, new splits & settlements';

	return (
		<div className="pb-28">
			<h1 className="text-[20px] font-medium text-text">Profile</h1>

			{/* Banner, then initials (or the mascot when there is no name) overlapping it, name and handle */}
			<ArtBand src="/illustrations/profile_banner.png" align="right" className="h-32 mt-4 rounded-[28px]" />
			<div className="px-4">
				<div className="relative -mt-10 w-20 h-20 border-4 border-canvas rounded-full bg-mint flex items-center justify-center font-medium text-[26px] text-ink shrink-0 overflow-hidden">
					{initials || <img src="/illustrations/profile_avatar_empty.png" alt="" className="h-full w-full object-cover" />}
				</div>
				<div className="mt-2">
					<p className="text-[20px] leading-snug font-medium text-text line-clamp-2">{name || user?.username || 'Budget User'}</p>
					<p className="text-[14px] text-text-muted truncate">
						@{user?.username || 'user'}
						{user?.tag ? `#${user.tag}` : ''}
					</p>
				</div>
			</div>

			<ProfileSection label="Account">
				<ProfileRows>
					<ProfileValueRow label="Email" value={user?.email} />
					<ProfileValueRow label="Phone" value={user?.phone} />
				</ProfileRows>
			</ProfileSection>

			<ProfileSection label="Manage">
				<ProfileRows>
					{FINANCE_ENABLED && <ProfileActionRow icon={Wallet} label="Finance" to="/hub" />}
					<ProfileActionRow icon={SlidersVertical} label="Budget settings" to="/budget" />
					<ProfileActionRow icon={Receipt} label="Split expenses" to="/split" />
					<ProfileActionRow icon={UserCheck} label="Friends" to="/friends" />
					<ProfileActionRow icon={BarChart3} label="Analytics" to="/stats" />
				</ProfileRows>
			</ProfileSection>

			<ProfileSection label="Appearance">
				<SegmentedTabs tabs={THEMES} activeId={themePref} onChange={(id) => setThemePref(id as typeof themePref)} />
			</ProfileSection>

			<ProfileSection label="Notifications">
				{push.support === 'needs-install' && (
					<ProfileRows>
						<ProfileActionRow icon={Bell} label="Add to Home Screen first" onClick={() => setShowIOSGuide(true)} />
					</ProfileRows>
				)}
				{push.support === 'supported' && push.permission !== 'denied' && (
					<ProfileRows>
						<ProfileActionRow
							icon={Bell}
							label={push.subscribed ? 'Turn off notifications' : 'Turn on notifications'}
							value={push.busy ? 'Working…' : push.subscribed ? 'On' : 'Off'}
							onClick={push.subscribed ? push.disable : push.enable}
							disabled={push.busy}
						/>
					</ProfileRows>
				)}
				<p className="px-4 pt-2 text-[12px] leading-relaxed text-text-muted">{pushNote}</p>
				{push.error && <p className="px-4 pt-1 text-[12px] text-danger">{push.error}</p>}
			</ProfileSection>

			<ProfileSection label="Excel backup">
				<ExcelTools />
			</ProfileSection>

			<ProfileSection label="Install the app">
				<ProfileRows>
					<ProfileActionRow icon={Smartphone} label="Android" onClick={() => setShowAndroidGuide(true)} />
					<ProfileActionRow icon={Smartphone} label="iPhone and iPad" onClick={() => setShowIOSGuide(true)} />
				</ProfileRows>
			</ProfileSection>

			<div className="pt-6">
				<ProfileRows>
					<ProfileActionRow icon={LogOut} label="Log out" danger onClick={() => setIsLogOutOpen(true)} />
				</ProfileRows>
			</div>

			<AndroidInstallGuide isOpen={showAndroidGuide} onClose={() => setShowAndroidGuide(false)} />
			<IOSInstallGuide isOpen={showIOSGuide} onClose={() => setShowIOSGuide(false)} />
			<LogOutSheet isOpen={isLogOutOpen} onClose={() => setIsLogOutOpen(false)} onConfirm={handleLogout} />
		</div>
	);
}
