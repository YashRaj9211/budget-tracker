/** Sign-up asks one thing at a time, in this order. */
export type SignUpStep = 'name' | 'email' | 'password' | 'code';
export const SIGN_UP_STEPS: SignUpStep[] = ['name', 'email', 'password', 'code'];

export const MIN_PASSWORD = 6;
export const CODE_LENGTH = 6;

export interface SignUpForm {
	name: string;
	username: string;
	email: string;
	password: string;
	phone: string;
}

export const suggestUsername = (name: string) => name.toLowerCase().replace(/[^a-z0-9]/g, '').slice(0, 20);
export const cleanUsername = (text: string) => text.toLowerCase().replace(/[^a-z0-9_]/g, '').slice(0, 20);

const EMAIL = /^\S+@\S+\.\S+$/;
export const isEmail = (text: string) => EMAIL.test(text.trim());

/** What is still missing before this step can be left, or null. */
export function stepProblem(step: SignUpStep, form: SignUpForm): string | null {
	switch (step) {
		case 'name':
			if (!form.name.trim()) return 'Enter your name';
			return form.username.length < 3 ? 'Usernames need at least 3 letters or numbers' : null;
		case 'email':
			return isEmail(form.email) ? null : 'Enter an email like name@example.com';
		case 'password':
			return form.password.length < MIN_PASSWORD ? `Use at least ${MIN_PASSWORD} characters` : null;
		case 'code':
			return null;
	}
}

/** The step to show. A reload or a deep link cannot land past an unanswered question. */
export function reachableStep(wanted: SignUpStep, form: SignUpForm, codeSent: boolean): SignUpStep {
	for (const step of SIGN_UP_STEPS) {
		if (step === wanted) return step === 'code' && !codeSent ? 'password' : step;
		if (stepProblem(step, form)) return step;
	}
	return wanted;
}

/** The question a server error is about, so the form can go back to it. */
export function stepForError(message: string): SignUpStep | null {
	if (/username/i.test(message)) return 'name';
	if (/email/i.test(message) && !/code/i.test(message)) return 'email';
	if (/password/i.test(message)) return 'password';
	return null;
}
