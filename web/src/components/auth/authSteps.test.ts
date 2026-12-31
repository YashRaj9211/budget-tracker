import { describe, expect, it } from 'vitest';
import { cleanUsername, reachableStep, stepForError, stepProblem, suggestUsername, type SignUpForm } from './authSteps';

const empty: SignUpForm = { name: '', username: '', email: '', password: '', phone: '' };
const full: SignUpForm = { name: 'Test Person', username: 'testperson', email: 'a@b.co', password: '123456', phone: '' };

describe('sign-up steps', () => {
	it('suggests and cleans usernames', () => {
		expect(suggestUsername('Test O’Person 2')).toBe('testoperson2');
		expect(cleanUsername('Te st_9!')).toBe('test_9');
	});

	it('asks for what is missing', () => {
		expect(stepProblem('name', empty)).toBeTruthy();
		expect(stepProblem('name', { ...full, username: 'ab' })).toBeTruthy();
		expect(stepProblem('email', { ...full, email: 'a@b' })).toBeTruthy();
		expect(stepProblem('password', { ...full, password: '12345' })).toBeTruthy();
		expect(stepProblem('password', full)).toBeNull();
	});

	it('never lands past an unanswered question', () => {
		expect(reachableStep('code', empty, false)).toBe('name');
		expect(reachableStep('password', { ...full, email: '' }, false)).toBe('email');
		expect(reachableStep('code', full, false)).toBe('password');
		expect(reachableStep('code', full, true)).toBe('code');
		expect(reachableStep('name', full, true)).toBe('name');
	});

	it('sends each server error to its question', () => {
		expect(stepForError('This username is already taken. Please choose another.')).toBe('name');
		expect(stepForError('An account with this email already exists. Please sign in.')).toBe('email');
		expect(stepForError('Password is too long')).toBe('password');
		expect(stepForError('Too many wrong codes. Please request a new code.')).toBeNull();
		expect(stepForError('Network Error')).toBeNull();
	});
});
