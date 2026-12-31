import { useCallback, useEffect, useRef, useState } from 'react';
import { useLocation, useNavigate } from 'react-router';
import { checkUsernameApi } from '../api/authApi';
import { useAuthStore } from '../stores/authStore';
import { useBudgetStore } from '../stores/budgetStore';
import { toast } from '../stores/toastStore';
import AuthLoadingView from '../components/auth/AuthLoadingView';
import AuthScene from '../components/auth/AuthScene';
import { CodeField, Field, LINK, PRIMARY, PasswordField, QUIET } from '../components/auth/fields';
import {
	CODE_LENGTH,
	MIN_PASSWORD,
	SIGN_UP_STEPS,
	cleanUsername,
	isEmail,
	reachableStep,
	stepForError,
	stepProblem,
	suggestUsername,
	type SignUpForm,
	type SignUpStep,
} from '../components/auth/authSteps';
import Onboarding from '../components/onboarding/Onboarding';
import { clearStarterAmount, formatRupees, markIntroSeen, readStarterAmount, starterBudget } from '../utils/onboarding';
import { todayStr } from '../utils/date';

const RESEND_SECONDS = 30;

type SignInStep = 'password' | 'email' | 'code';
type UsernameStatus = { state: 'idle' | 'checking' | 'ok' | 'bad'; reason?: string };

const SIGN_UP_COLORS: Record<SignUpStep, string> = {
	name: 'bg-stage-butter',
	email: 'bg-lavender',
	password: 'bg-stage-sage',
	code: 'bg-mint',
};

/** Saves the amount picked in the intro as the new account's first budget. */
async function saveStarterBudget() {
	const amount = readStarterAmount();
	if (!amount) return;
	clearStarterAmount();
	try {
		await useBudgetStore.getState().saveBudget(starterBudget(amount, todayStr(), crypto.randomUUID()));
	} catch (err) {
		console.warn('[Auth] Could not save the first budget:', err);
		toast.error(`Set your ${formatRupees(amount)} budget again from Home.`, { title: 'Budget not saved' });
	}
}

/** Intro, sign-up and sign-in. The step lives in the browser history, so the phone's back button goes back one step. */
export default function Auth() {
	const navigate = useNavigate();
	const location = useLocation();
	const { isAuthenticated, isLoading, error, login, signup, requestSignupOtp, requestOtp, verifyOtp, clearError } = useAuthStore();

	const [form, setForm] = useState<SignUpForm>({ name: '', username: '', email: '', password: '', phone: '' });
	const [code, setCode] = useState('');
	const [codeSentTo, setCodeSentTo] = useState('');
	const [resendIn, setResendIn] = useState(0);
	const [showPassword, setShowPassword] = useState(false);
	const [passwordFocused, setPasswordFocused] = useState(false);
	const [typed, setTyped] = useState('');
	// Set once the user picks a username, so it stops following the name
	const [ownUsername, setOwnUsername] = useState(false);
	const [withPhone, setWithPhone] = useState(false);
	const [usernameStatus, setUsernameStatus] = useState<UsernameStatus>({ state: 'idle' });
	const [problem, setProblem] = useState<string | null>(null);
	// True while the request that opens the session runs, not for quick steps like sending a code
	const [isEntering, setIsEntering] = useState(false);

	const view = location.pathname === '/signup' ? 'signup' : location.pathname === '/login' ? 'login' : 'intro';
	const wanted = (location.state as { step?: string } | null)?.step;
	const email = form.email.trim();
	const signUpStep = reachableStep(
		SIGN_UP_STEPS.find((s) => s === wanted) ?? 'name',
		form,
		codeSentTo === email
	);
	const signInStep: SignInStep = wanted === 'email' ? 'email' : wanted === 'code' && codeSentTo === email && email ? 'code' : 'password';

	useEffect(() => {
		window.hideSplashScreen?.();
		if (isAuthenticated) navigate('/', { replace: true });
	}, [isAuthenticated, navigate]);

	useEffect(() => {
		if (resendIn <= 0) return;
		const timer = setTimeout(() => setResendIn(resendIn - 1), 1000);
		return () => clearTimeout(timer);
	}, [resendIn]);

	// Live availability check, a moment after typing stops
	const usernameTimer = useRef<ReturnType<typeof setTimeout>>(undefined);
	const usernameRequest = useRef(0);
	useEffect(() => () => clearTimeout(usernameTimer.current), []);
	const checkUsername = useCallback((username: string) => {
		clearTimeout(usernameTimer.current);
		const request = ++usernameRequest.current;
		if (username.length < 3) {
			setUsernameStatus({ state: 'idle' });
			return;
		}
		setUsernameStatus({ state: 'checking' });
		usernameTimer.current = setTimeout(async () => {
			let next: UsernameStatus = { state: 'idle' }; // a failed check never blocks sign-up; the server checks again
			try {
				const res = await checkUsernameApi(username);
				next = res.available ? { state: 'ok' } : { state: 'bad', reason: res.reason };
			} catch {
				/* keep idle */
			}
			if (usernameRequest.current === request) setUsernameStatus(next);
		}, 350);
	}, []);

	const edit = (patch: Partial<SignUpForm>, text: string) => {
		setForm((old) => ({ ...old, ...patch }));
		setTyped(text);
		setProblem(null);
		if (error) clearError();
	};
	const editName = (name: string) => {
		const username = ownUsername ? form.username : suggestUsername(name);
		edit({ name, username }, name);
		if (!ownUsername) checkUsername(username);
	};
	const editUsername = (text: string) => {
		const username = cleanUsername(text);
		edit({ username }, username);
		checkUsername(username);
	};

	const go = (path: '/signup' | '/login', step?: string) => {
		setProblem(null);
		clearError();
		setCode('');
		setTyped('');
		navigate(path, { state: { step } });
	};
	const back = () => {
		clearError();
		setProblem(null);
		// Opened directly, there is no step to go back to inside the app
		if ((window.history.state?.idx ?? 0) > 0) navigate(-1);
		else navigate('/auth', { replace: true });
	};

	const sendCode = async () => {
		if (view === 'signup') await requestSignupOtp(email, form.username);
		else await requestOtp(email);
		setCodeSentTo(email);
		setResendIn(RESEND_SECONDS);
	};

	const enter = async (open: () => Promise<void>) => {
		setIsEntering(true);
		try {
			await open();
			navigate('/', { replace: true });
		} catch {
			// The message is in the auth store; the form shows it
			setCode('');
		} finally {
			setIsEntering(false);
		}
	};

	const submitCode = (value: string) =>
		enter(async () => {
			if (view === 'signup') {
				await signup({
					name: form.name.trim(),
					username: form.username,
					email,
					password: form.password,
					phone: form.phone.trim() || undefined,
					code: value,
				});
				await saveStarterBudget();
			} else {
				await verifyOtp(email, value);
				clearStarterAmount();
			}
		});
	const editCode = (value: string) => {
		setCode(value);
		if (error) clearError();
		if (value.length === CODE_LENGTH && value !== code) submitCode(value);
	};

	const submitSignUp = async () => {
		if (signUpStep === 'code') {
			if (code.length === CODE_LENGTH) await submitCode(code);
			return;
		}
		const missing =
			stepProblem(signUpStep, form) ??
			(signUpStep === 'name' && usernameStatus.state === 'bad' ? (usernameStatus.reason ?? 'That username is taken') : null);
		if (missing) {
			setProblem(missing);
			if (signUpStep === 'name' && form.name.trim()) setOwnUsername(true);
			return;
		}
		if (signUpStep !== 'password') {
			go('/signup', SIGN_UP_STEPS[SIGN_UP_STEPS.indexOf(signUpStep) + 1]);
			return;
		}
		try {
			await sendCode();
			go('/signup', 'code');
		} catch (err) {
			// Go back to the question the server did not like
			const message = err instanceof Error ? err.message : '';
			const about = stepForError(message);
			if (about && about !== 'password') {
				if (about === 'name') setOwnUsername(true);
				navigate('/signup', { state: { step: about } });
			}
		}
	};

	const submitSignIn = async () => {
		if (signInStep === 'code') {
			if (code.length === CODE_LENGTH) await submitCode(code);
			return;
		}
		if (!isEmail(email)) {
			setProblem('Enter an email like name@example.com');
			return;
		}
		if (signInStep === 'email') {
			try {
				await sendCode();
				go('/login', 'code');
			} catch {
				/* shown under the field */
			}
			return;
		}
		if (!form.password) {
			setProblem('Enter your password');
			return;
		}
		await enter(async () => {
			await login({ email, password: form.password });
			clearStarterAmount();
		});
	};

	if (isEntering) {
		return (
			<div className="flex-1 flex flex-col min-h-dvh bg-canvas text-text">
				<AuthLoadingView title={view === 'signup' ? 'Setting up your account' : 'Signing you in'} />
			</div>
		);
	}

	if (view === 'intro') {
		const leave = (path: '/signup' | '/login') => {
			markIntroSeen();
			go(path);
		};
		return <Onboarding onSignUp={() => leave('/signup')} onSignIn={() => leave('/login')} />;
	}

	const message = problem ?? error;
	const isCode = (view === 'signup' ? signUpStep : signInStep) === 'code';

	if (isCode) {
		return (
			<AuthScene
				scene="mail"
				color={view === 'signup' ? SIGN_UP_COLORS.code : 'bg-stage-butter'}
				typed={code}
				eyes="open"
				stepKey={`${view}-code`}
				progress={view === 'signup' ? `${SIGN_UP_STEPS.length} of ${SIGN_UP_STEPS.length}` : undefined}
				title="Check your email"
				note={
					<>
						Enter the 6 digits we sent to <span className="text-text [overflow-wrap:anywhere]">{email}</span>.{' '}
						<button type="button" onClick={() => go(view === 'signup' ? '/signup' : '/login', 'email')} className={LINK}>
							Change
						</button>
					</>
				}
				error={message}
				onBack={back}
				onSubmit={view === 'signup' ? submitSignUp : submitSignIn}
				actions={
					<>
						<button type="submit" disabled={isLoading || code.length < CODE_LENGTH} className={PRIMARY}>
							{view === 'signup' ? 'Create account' : 'Sign in'}
						</button>
						<p className="h-11 mt-1 flex items-center justify-center gap-1.5 text-sm text-text-muted">
							Nothing yet?
							<button type="button" disabled={resendIn > 0 || isLoading} onClick={() => sendCode().catch(() => {})} className={`${LINK} tabular-nums`}>
								{resendIn > 0 ? `Send again in ${resendIn}s` : 'Send again'}
							</button>
						</p>
					</>
				}
			>
				<CodeField code={code} onChange={editCode} disabled={isLoading} />
			</AuthScene>
		);
	}

	const isPrivate = passwordFocused || (view === 'signup' && signUpStep === 'password');
	const eyes = !isPrivate ? 'open' : showPassword ? 'peek' : 'closed';
	const passwordProps = {
		label: 'Password',
		value: form.password,
		onChange: (password: string) => edit({ password }, ''),
		onFocus: () => setPasswordFocused(true),
		onBlur: () => setPasswordFocused(false),
		shown: showPassword,
		onToggle: () => setShowPassword(!showPassword),
	};
	const emailField = (hideLabel: boolean) => (
		<Field
			label="Email"
			hideLabel={hideLabel}
			type="email"
			inputMode="email"
			autoComplete={view === 'login' ? 'username' : 'email'}
			autoCapitalize="none"
			placeholder={hideLabel ? 'name@example.com' : undefined}
			value={form.email}
			onChange={(value) => edit({ email: value }, value)}
			onFocus={() => setTyped(form.email)}
		/>
	);

	if (view === 'login') {
		const byCode = signInStep === 'email';
		return (
			<AuthScene
				scene="group"
				color="bg-stage-butter"
				typed={typed}
				eyes={eyes}
				stepKey={`login-${signInStep}`}
				title={byCode ? 'Sign in with a code' : 'Sign in'}
				note={byCode ? 'We email you 6 digits, no password needed.' : undefined}
				error={message}
				onBack={back}
				onSubmit={submitSignIn}
				actions={
					<>
						<button type="submit" disabled={isLoading} className={PRIMARY}>
							{byCode ? (isLoading ? 'Sending…' : 'Send my code') : 'Sign in'}
						</button>
						<button type="button" onClick={() => go('/login', byCode ? undefined : 'email')} className={QUIET}>
							{byCode ? 'Use my password' : 'Email me a code instead'}
						</button>
						<p className="h-11 flex items-center justify-center gap-1.5 text-sm text-text-muted">
							New here?
							<button type="button" onClick={() => go('/signup')} className={LINK}>
								Create an account
							</button>
						</p>
					</>
				}
			>
				{emailField(byCode)}
				{!byCode && <PasswordField {...passwordProps} autoComplete="current-password" />}
			</AuthScene>
		);
	}

	const left = MIN_PASSWORD - form.password.length;
	const copy = {
		name: { title: "What's your name?", note: 'Friends see it on the bills you share.' },
		email: { title: "What's your email?", note: 'We send a 6-digit code to check it is yours.' },
		password: {
			title: 'Choose a password',
			note: left === MIN_PASSWORD ? `At least ${MIN_PASSWORD} characters.` : left > 0 ? `${left} more to go.` : 'That is long enough.',
		},
	}[signUpStep as Exclude<SignUpStep, 'code'>];

	return (
		<AuthScene
			scene="card"
			color={SIGN_UP_COLORS[signUpStep]}
			card={{ name: form.name.trim(), username: form.username, email, budget: readStarterAmount() }}
			typed={typed}
			eyes={eyes}
			stepKey={`signup-${signUpStep}`}
			progress={`${SIGN_UP_STEPS.indexOf(signUpStep) + 1} of ${SIGN_UP_STEPS.length}`}
			title={copy.title}
			note={copy.note}
			error={message}
			onBack={back}
			onSubmit={submitSignUp}
			actions={
				<>
					<button type="submit" disabled={isLoading} className={PRIMARY}>
						{signUpStep === 'password' ? (isLoading ? 'Sending…' : 'Send my code') : 'Continue'}
					</button>
					{(signUpStep === 'name' || (signUpStep === 'email' && error)) && (
						<button type="button" onClick={() => go('/login')} className={QUIET}>
							{signUpStep === 'name' ? 'I already have an account' : 'Sign in instead'}
						</button>
					)}
				</>
			}
		>
			{signUpStep === 'name' && (
				<>
					<Field label="Full name" hideLabel autoComplete="name" autoCapitalize="words" value={form.name} onChange={editName} onFocus={() => setTyped(form.name)} />
					{ownUsername ? (
						<Field
							label="Username"
							prefix="@"
							autoComplete="off"
							autoCapitalize="none"
							spellCheck={false}
							value={form.username}
							onChange={editUsername}
							onFocus={() => setTyped(form.username)}
						/>
					) : null}
					<p aria-live="polite" className={`text-[14px] leading-6 text-text-muted ${message ? 'hidden' : ''}`}>
						{form.username.length < 3 ? null : usernameStatus.state === 'bad' ? (
							<span className="text-danger">{usernameStatus.reason ?? `@${form.username} is taken`}</span>
						) : (
							<>
								{ownUsername ? (usernameStatus.state === 'ok' ? `@${form.username} is free` : 'Checking…') : `You'll be @${form.username}`}
							</>
						)}
						{!ownUsername && form.username.length >= 3 && (
							<>
								{' '}
								<button type="button" onClick={() => setOwnUsername(true)} className={LINK}>
									Change
								</button>
							</>
						)}
					</p>
				</>
			)}
			{signUpStep === 'email' && (
				<>
					{emailField(true)}
					{withPhone ? (
						<Field label="Phone number (optional)" type="tel" autoComplete="tel" value={form.phone} onChange={(phone) => edit({ phone }, phone)} onFocus={() => setTyped(form.phone)} />
					) : (
						<p className="text-[14px] leading-6">
							<button type="button" onClick={() => setWithPhone(true)} className={LINK}>
								Add a phone number
							</button>{' '}
							<span className="text-text-muted">if you like</span>
						</p>
					)}
				</>
			)}
			{signUpStep === 'password' && (
				<>
					{/* Lets password managers save the password with the right account */}
					<input type="email" name="email" autoComplete="username" value={email} readOnly tabIndex={-1} aria-hidden className="sr-only" />
					<PasswordField {...passwordProps} hideLabel autoComplete="new-password" />
				</>
			)}
		</AuthScene>
	);
}
