import { useEffect } from 'react';
import { Navigate, Outlet } from 'react-router';
import { useAuthStore } from '../../stores/authStore';
import { isIntroSeen, markIntroSeen } from '../../utils/onboarding';

export default function ProtectedRoute() {
	const isAuthenticated = useAuthStore((state) => state.isAuthenticated);

	// Whoever has been signed in here does not need the intro after signing out
	useEffect(() => {
		if (isAuthenticated) markIntroSeen();
	}, [isAuthenticated]);

	if (!isAuthenticated) {
		return <Navigate to={isIntroSeen() ? '/login' : '/auth'} replace />;
	}

	return <Outlet />;
}
