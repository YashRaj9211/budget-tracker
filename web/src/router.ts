import { createBrowserRouter, redirect } from "react-router";
import { FINANCE_ENABLED } from "./features";
import Home from "./pages/Home";
import BudgetSettings from "./pages/Budget";
import App from "./App";
import Split from "./pages/Split";
import Friends from "./pages/Friends";
import Profile from "./pages/Profile";
import Auth from "./pages/Auth";
import ProtectedRoute from "./components/auth/ProtectedRoute";

// While Finance is hidden, its old links go to Home.
const financeRoute = FINANCE_ENABLED
	? { lazy: async () => ({ Component: (await import("./pages/HubDashboard")).default }) }
	: { loader: () => redirect("/") };

const router = createBrowserRouter([
	{
		Component: App,
		children: [
			{
				path: "/login",
				Component: Auth,
			},
			{
				path: "/auth",
				Component: Auth,
			},
			{
				path: "/signup",
				Component: Auth,
			},
			{
				path: "/logo-demo",
				lazy: async () => ({ Component: (await import("./pages/LogoDemo")).default }),
			},
			{
				Component: ProtectedRoute,
				children: [
					{
						path: "/",
						Component: Home,
					},
					{
						path: "/hub",
						// Chart pages load on demand so the charting library is not in the first download
						...financeRoute,
					},
					{
						path: "/finance",
						...financeRoute,
					},
					{
						path: "/budget",
						Component: BudgetSettings,
					},
					{
						path: "/stats",
						lazy: async () => ({ Component: (await import("./pages/Stats")).default }),
					},
					{
						path: "/split",
						Component: Split,
					},
					{
						path: "/split/expense/:id",
						lazy: async () => ({ Component: (await import("./pages/SplitExpenseDetail")).default }),
					},
					{
						path: "/friends",
						Component: Friends,
					},
					{
						path: "/money",
						...financeRoute,
					},
					{
						path: "/transaction/:id",
						lazy: async () => ({ Component: (await import("./pages/TransactionDetails")).default }),
					},
					{
						path: "/profile",
						Component: Profile,
					},
				],
			},
		],
	},
]);

export default router;
