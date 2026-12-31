import { useEffect } from 'react';
import './App.css';
import BottomNav from './components/common/BottomNav';
import SyncStatusBanner from './components/common/SyncStatusBanner';
import './styles/gradient.css';
import { Outlet, useNavigate } from 'react-router';
import ToastContainer from './components/common/ToastContainer';
import { StatusActionSheet } from './components/ui/StatusActionSheet';
import { useAuthStore } from './stores/authStore';
import { useWebSocket } from './hooks/useWebSocket';
import { syncService } from './services/syncService';
import { toast } from './stores/toastStore';
import { listenForPushNavigation, syncSubscription } from './services/pushService';
import AndroidInstallGuide from './components/common/AndroidInstallGuide';
import IOSInstallGuide from './components/common/IOSInstallGuide';

function App() {
	const isAuthenticated = useAuthStore((state) => state.isAuthenticated);
	const { onEvent } = useWebSocket();
	const navigate = useNavigate();

	// Re-register this device for push on every sign-in (endpoints can change). This
	// never prompts: it only acts if the user already allowed notifications.
	useEffect(() => {
		if (isAuthenticated) syncSubscription().catch((err) => console.warn('[push] sync failed', err));
	}, [isAuthenticated]);

	// Tapping a notification while the app is open routes inside the app.
	useEffect(() => listenForPushNavigation(navigate), [navigate]);

	useEffect(() => {
		syncService.init();
		if (isAuthenticated) {
			syncService.syncAll();
		}
	}, [isAuthenticated]);

	useEffect(() => {
		if (!isAuthenticated) return;

		const unsubReq = onEvent('FRIEND_REQUEST_RECEIVED', () => {
			toast.info('You have received a new friend request!', { title: 'Friend Request' });
		});

		const unsubAcc = onEvent('FRIEND_REQUEST_ACCEPTED', () => {
			toast.success('Your friend request was accepted!', { title: 'Friends' });
		});

		return () => {
			unsubReq();
			unsubAcc();
		};
	}, [isAuthenticated, onEvent]);

	return (
		<div
			className={`w-full max-w-md mx-auto min-h-screen relative flex flex-col overflow-x-hidden ${
				isAuthenticated ? 'bg-canvas text-text' : 'bg-card text-text'
			}`}
		>
			<ToastContainer />
			<StatusActionSheet />
			<AndroidInstallGuide paused={!isAuthenticated} />
			<IOSInstallGuide paused={!isAuthenticated} />
			{isAuthenticated && <SyncStatusBanner />}
			<main className={`flex-1 w-full ${isAuthenticated ? 'px-3 sm:px-4 pt-3 sm:pt-4 pb-28' : 'p-0 flex flex-col'}`}>
				<Outlet />
			</main>
			{isAuthenticated && <BottomNav />}
		</div>
	);
}

export default App;
