import { Schema } from 'effect'

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

const Email = Schema.String.check(
  // set length to the RFC 5321 maximum and prevents slow regex backtracking on massive strings
  Schema.isMaxLength(254),
  Schema.isPattern(EMAIL_REGEX, { message: 'Enter a valid email address' }),
)

const Password = Schema.String.check(
  Schema.isTrimmed(),
  Schema.isMinLength(12, { message: 'Password must be at least 12 characters' }),
  Schema.isMaxLength(64, { message: 'Password must be at most 64 characters' }),
)

export const SignUpFormSchema = Schema.Struct({
  confirmPassword: Password,
  password: Password,
  username: Email,
}).check(
  Schema.makeFilter((input) =>
    input.password === input.confirmPassword
      ? undefined
      : {
          issue: 'Passwords do not match',
          path: ['confirmPassword'],
        },
  ),
)
