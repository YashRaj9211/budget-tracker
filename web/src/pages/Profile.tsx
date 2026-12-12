import { useState } from 'react';
import { useNavigate, Link } from 'react-router';
import {
	User,
	Mail,
	Phone,
	Sliders,
	UserCheck,
	BarChart3,
	LogOut,
	ShieldAlert,
	CheckCircle,
	FileSpreadsheet,
	Download,
	Wallet,
	Receipt,
	Bell,
	Palette,
} from 'lucide-react';
import { useThemePref } from '../utils/theme';
import { useAuthStore } from '../stores/authStore';
import { FINANCE_ENABLED } from '../features';
import ExcelTools from '../components/common/ExcelTools';
import { Card } from '../components/ui/Card';
import { Button } from '../components/common/Button';
import Chip from '../components/ui/Chip';
import AndroidInstallGuide from '../components/common/AndroidInstallGuide';
import IOSInstallGuide from '../components/common/IOSInstallGuide';
import { usePushNotifications } from '../hooks/usePushNotifications';

export default function Profile() {
	const navigate = useNavigate();
	const user = useAuthStore((s) => s.user);
	const logout = useAuthStore((s) => s.logout);
	const [showLogoutConfirm, setShowLogoutConfirm] = useState(false);
	const [showAndroidGuide, setShowAndroidGuide] = useState(false);
	const [showIOSGuide, setShowIOSGuide] = useState(false);
	const push = usePushNotifications();
		const [themePref, setThemePref] = useThemePref();

	const handleLogout = () => {
		logout();
		navigate('/login');
	};

	const initials = user?.name?.trim()
		? user.name
				.trim()
				.split(/\s+/)
				.map((n) => n[0])
				.join('')
				.toUpperCase()
				.slice(0, 2)
		: '';

	const shortcuts = [
		{
			to: '/hub',
			icon: Wallet,
			label: 'Finance',
			caption: 'Savings, income & cashflow',
			variant: 'mint' as const,
		},
		{
			to: '/budget',
			icon: Sliders,
			label: 'Budget settings',
			caption: 'Configure allowance',
			variant: 'lavender' as const,
		},
		{
			to: '/split',
			icon: Receipt,
			label: 'Split expenses',
			caption: 'Groups & shared bills',
			variant: 'white' as const,
		},
		{
			to: '/friends',
			icon: UserCheck,
			label: 'Friends',
			caption: 'Manage connections',
			variant: 'white' as const,
		},
		{
			to: '/stats',
			icon: BarChart3,
			label: 'Analytics',
			caption: 'Trends & breakdown',
			variant: 'white' as const,
		},
	].filter((s) => FINANCE_ENABLED || s.to !== '/hub');

	return (
		<div className="space-y-3 pb-28">
			{/* Title */}
			<div className="mb-4">
				<h1 className="text-[20px] font-medium text-text flex items-center gap-2">
					<User className="w-5 h-5 text-text-muted" strokeWidth={1.5} /> Profile & account
				</h1>
				<p className="text-[12px] text-text-muted mt-0.5">Manage your session and settings</p>
			</div>

			{/* Profile hero card */}
			<Card variant="ink">
				<div className="flex items-center gap-4">
					<div className="w-14 h-14 rounded-full bg-mint flex items-center justify-center font-medium text-xl text-ink shrink-0 overflow-hidden">
						{initials || <img src="/illustrations/profile_avatar_empty.png" alt="" className="h-full w-full object-cover" />}
					</div>
					<div className="flex-1 min-w-0">
						<h2 className="text-[15px] font-medium text-white truncate">
							{user?.name || user?.username || 'Budget User'}
						</h2>
						<p className="text-[12px] text-text-on-ink-muted truncate">
							@{user?.username || 'user'}{user?.tag ? `#${user.tag}` : ''}
						</p>
						<div className="mt-2">
							<Chip variant="positive">
								<CheckCircle size={10} className="mr-1" /> Active session
							</Chip>
						</div>
					</div>
				</div>
			</Card>

			{/* Contact info */}
			<Card variant="white" className="!p-0">
				{[
					{ icon: Mail, label: 'Email', value: user?.email || 'None' },
					{ icon: Phone, label: 'Phone', value: user?.phone || 'Not provided' },
				].map((row, i) => (
					<div
						key={row.label}
						className={`flex items-center gap-3 px-5 py-3.5 ${i > 0 ? 'border-t border-fg/5' : ''}`}
					>
						<row.icon size={16} className="text-text-muted shrink-0" strokeWidth={1.5} />
						<div>
							<span className="text-[12px] text-text-muted block">{row.label}</span>
							<span className="text-[14px] font-medium text-text">{row.value}</span>
						</div>
					</div>
				))}
			</Card>

			{/* Management shortcuts 2x2 */}
			<div>
				<h3 className="text-[12px] text-text-muted mb-3 px-1">Management shortcuts</h3>
				<div className="grid grid-cols-2 gap-3">
					{shortcuts.map((s) => (
						<Link key={s.to} to={s.to} className="block active:scale-[0.98] transition-transform">
							<Card variant={s.variant} nested className="flex flex-col gap-2">
								<div
									className={`w-8 h-8 rounded-full flex items-center justify-center ${s.variant === 'white' ? 'bg-surface text-text' : 'bg-fg/10 text-text'}`}
								>
									<s.icon size={16} strokeWidth={1.5} />
								</div>
								<span className="text-[14px] font-medium text-text">{s.label}</span>
								<span className="text-[12px] text-text-muted">{s.caption}</span>
							</Card>
						</Link>
					))}
				</div>
			</div>

			{/* Appearance */}
			<Card variant="white" className="space-y-3">
				<div className="flex items-center gap-3">
					<div className="w-10 h-10 rounded-full bg-lavender flex items-center justify-center shrink-0">
						<Palette size={18} className="text-ink" strokeWidth={1.5} />
					</div>
					<div className="flex-1 min-w-0">
						<h3 className="text-[14px] font-medium text-text">Appearance</h3>
						<p className="text-[12px] text-text-muted">Choose light, dark or follow your device</p>
					</div>
				</div>
				<div className="grid grid-cols-3 gap-2" role="radiogroup" aria-label="Theme">
					{(['system', 'light', 'dark'] as const).map((opt) => (
						<button
							key={opt}
							type="button"
							role="radio"
							aria-checked={themePref === opt}
							onClick={() => setThemePref(opt)}
							className={`px-3 py-2 text-xs font-medium rounded-xl cursor-pointer active:scale-95 transition-all capitalize ${
								themePref === opt
									? 'bg-ink text-text-on-ink'
									: 'bg-card hover:bg-surface border border-fg/10 text-text'
							}`}
						>
							{opt}
						</button>
					))}
				</div>
			</Card>

			{/* Push notifications */}
			<Card variant="white" className="space-y-3">
				<div className="flex items-center gap-3">
					<div className="w-10 h-10 rounded-full bg-mint flex items-center justify-center shrink-0">
						<Bell size={18} className="text-ink" strokeWidth={1.5} />
					</div>
					<div className="flex-1 min-w-0">
						<h3 className="text-[14px] font-medium text-text">Notifications</h3>
						<p className="text-[12px] text-text-muted">Friend requests, new splits & settlements</p>
					</div>
				</div>
				{push.support === 'unsupported' && (
					<p className="text-[12px] text-text-muted">
						This browser doesn&apos;t support push notifications.
					</p>
				)}
				{push.support === 'needs-install' && (
					<>
						<p className="text-[12px] text-text-muted">
							On iPhone and iPad, notifications only work after you add the app to your Home Screen.
						</p>
						<button
							type="button"
							onClick={() => setShowIOSGuide(true)}
							className="w-full px-3 py-2 text-xs font-medium bg-card hover:bg-surface border border-fg/10 rounded-xl cursor-pointer text-text active:scale-95 transition-all shadow-xs"
						>
							How to add to Home Screen
						</button>
					</>
				)}
				{push.support === 'supported' && push.permission === 'denied' && (
					<p className="text-[12px] text-text-muted">
						Notifications are blocked. Turn them back on in your browser or device settings for this
						app, then return here.
					</p>
				)}
				{push.support === 'supported' && push.permission !== 'denied' && (
					<button
						type="button"
						disabled={push.busy}
						onClick={push.subscribed ? push.disable : push.enable}
						className="w-full px-3 py-2 text-xs font-medium bg-card hover:bg-surface border border-fg/10 rounded-xl cursor-pointer text-text active:scale-95 transition-all shadow-xs disabled:opacity-50"
					>
						{push.busy
							? 'Working…'
							: push.subscribed
								? 'Turn off notifications on this device'
								: 'Turn on notifications'}
					</button>
				)}
				{push.error && <p className="text-[12px] text-danger">{push.error}</p>}
			</Card>

			{/* Excel backup */}
			<Card variant="white" className="space-y-3">
				<div className="flex items-center gap-3">
					<div className="w-10 h-10 rounded-full bg-mint flex items-center justify-center shrink-0">
						<FileSpreadsheet size={18} className="text-ink" strokeWidth={1.5} />
					</div>
					<div className="flex-1 min-w-0">
						<h3 className="text-[14px] font-medium text-text">Excel backup</h3>
						<p className="text-[12px] text-text-muted">Import or export transaction data</p>
					</div>
				</div>
				<ExcelTools />
			</Card>

			{/* App edition & Mascot */}
			<Card variant="light" nested className="space-y-3">
				{/* <div className="flex items-center justify-between">
					<div className="flex items-center gap-2 text-text-muted">
						<Smartphone size={16} strokeWidth={1.5} />
						<span className="text-[12px]">App edition</span>
					</div>
					<Chip variant="neutral">Mobile-First v1.0</Chip>
				</div> */}

				{/* <div className="pt-2 border-t border-fg/5 flex items-center justify-between">
					<div className="flex items-center gap-3">
						<button
							type="button"
							onClick={cycleMascotState}
							title="Click to change expression!"
							className="cursor-pointer active:scale-95 transition-transform"
						>
							<AnimatedLogo state={mascotState} size={42} title="Interactive Mascot" />
						</button>
						<div>
							<div className="text-[12px] font-medium text-text flex items-center gap-1.5">
								<span>Divvit Mascot</span>
								<span className="text-[10px] font-mono uppercase bg-mint text-mint-deep px-1.5 py-0.2 rounded-full">
									{mascotState}
								</span>
							</div>
							<p className="text-[11px] text-text-muted">Tap to cycle animations</p>
						</div>
					</div>

					<Link
						to="/logo-demo"
						className="text-[11px] font-medium text-mint-deep hover:underline cursor-pointer"
					>
						Demo Lab &rarr;
					</Link>
				</div> */}

				<div className="pt-2.5 border-t border-fg/5">
					<div className="text-[12px] font-medium text-text mb-1">PWA Install Guides</div>
					<p className="text-[11px] text-text-muted mb-2"></p>
					<div className="flex gap-2">
						<button
							type="button"
							onClick={() => setShowAndroidGuide(true)}
							className="flex-1 inline-flex items-center justify-center gap-1.5 px-3 py-2 text-xs font-medium bg-card hover:bg-surface border border-fg/10 rounded-xl cursor-pointer text-text active:scale-95 transition-all shadow-xs"
						>
							<Download size={13} className="text-mint-deep" />
							Android
						</button>
						<button
							type="button"
							onClick={() => setShowIOSGuide(true)}
							className="flex-1 inline-flex items-center justify-center gap-1.5 px-3 py-2 text-xs font-medium bg-card hover:bg-surface border border-fg/10 rounded-xl cursor-pointer text-text active:scale-95 transition-all shadow-xs"
						>
							<Download size={13} className="text-mint-deep" />
							iOS
						</button>
					</div>
				</div>
			</Card>

			<AndroidInstallGuide
				isOpen={showAndroidGuide}
				onClose={() => setShowAndroidGuide(false)}
			/>

			<IOSInstallGuide
				isOpen={showIOSGuide}
				onClose={() => setShowIOSGuide(false)}
			/>

			{/* Logout */}
			<Card variant="white">
				<div className="flex items-center gap-2 text-danger mb-3">
					<ShieldAlert size={16} strokeWidth={1.5} />
					<span className="text-[14px] font-medium">Session security</span>
				</div>
				<p className="text-[12px] text-text-muted mb-4 leading-relaxed">
					Log out to disconnect active live synchronization and clear your local credentials on this
					device.
				</p>
				{showLogoutConfirm ? (
					<div className="space-y-2">
						<p className="text-[12px] text-text text-center mb-3">
							Are you sure you want to log out?
						</p>
						<div className="flex gap-2">
							<Button
								variant="primary"
								onClick={handleLogout}
								className="flex-1 flex items-center justify-center gap-1.5 !bg-danger"
							>
								<LogOut size={14} /> Yes, log out
							</Button>
							<Button
								variant="secondary"
								onClick={() => setShowLogoutConfirm(false)}
								className="flex-1"
							>
								Cancel
							</Button>
						</div>
					</div>
				) : (
					<Button
						variant="secondary"
						onClick={() => setShowLogoutConfirm(true)}
						className="w-full flex items-center justify-center gap-2 !border-danger !text-danger"
					>
						<LogOut size={15} strokeWidth={1.5} /> Log out
					</Button>
				)}
			</Card>
		</div>
	);
}
