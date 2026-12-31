/// Progress of a submit on the login or sign-up form.
enum AuthFormStatus { initial, submitting, failure }

/// Sign-up asks one thing at a time, in this order.
enum SignupStep { name, email, password, code }

/// Sign-in shows details first, then the 6-digit code.
enum AuthFormStep { details, code }

enum LoginMethod { password, code }

/// Live username check on the sign-up form.
enum UsernameCheckStatus { idle, checking, available, unavailable }
