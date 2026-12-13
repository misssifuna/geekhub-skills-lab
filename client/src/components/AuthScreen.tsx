import { useState, type FormEvent } from 'react';
import {
  ArrowRight,
  LockKeyhole,
  Mail,
  ShieldCheck,
} from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';

export default function AuthScreen() {
  const { signIn, requestPasswordReset } = useAuth();

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [resetMode, setResetMode] = useState(false);
  const [resetRequested, setResetRequested] = useState(false);
  const [error, setError] = useState('');
  const [message, setMessage] = useState('');

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setError('');
    setMessage('');
    setSubmitting(true);

    try {
      await signIn(email.trim(), password);
    } catch {
      setError(
        'We could not sign you in. Check your email and password, then try again.',
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handlePasswordReset = async (
    event: FormEvent<HTMLFormElement>,
  ) => {
    event.preventDefault();
    setError('');
    setMessage('');
    setSubmitting(true);

    try {
      await requestPasswordReset(email);
      setResetRequested(true);
      setMessage(
        'If an account exists for that email address, a password recovery link will be sent. Check your inbox and spam folder.',
      );
    } catch {
      setError(
        'We could not process the recovery request. Please try again later.',
      );
    } finally {
      setSubmitting(false);
    }
  };

  const returnToSignIn = () => {
    setResetMode(false);
    setResetRequested(false);
    setPassword('');
    setError('');
    setMessage('');
  };

  return (
    <main className="auth-page">
      <section className="auth-card">
        <div className="auth-brand">
          <div className="auth-brand-mark">G</div>
          <div>
            <p className="auth-brand-name">GeekHub Solutions</p>
            <p className="auth-brand-caption">Skills Lab</p>
          </div>
        </div>

        <div className="auth-heading">
          <div className="auth-icon">
            {resetMode ? (
              <LockKeyhole size={24} />
            ) : (
              <ShieldCheck size={24} />
            )}
          </div>

          <p className="eyebrow">
            {resetMode ? 'ACCOUNT RECOVERY' : 'MEMBER ACCESS'}
          </p>

          <h1>{resetMode ? 'Reset your password' : 'Welcome back'}</h1>

          <p>
            {resetMode
              ? 'Enter your account email address and we will send you a recovery link.'
              : 'Sign in to access your GeekHub Skills Lab workspace.'}
          </p>
        </div>

        {resetMode ? (
          <form
            className="auth-form"
            onSubmit={handlePasswordReset}
          >
            <label className="auth-label" htmlFor="auth-email">
              Email address
            </label>

            <div className="auth-input-wrap">
              <Mail size={18} aria-hidden="true" />
              <input
                id="auth-email"
                type="email"
                autoComplete="email"
                placeholder="you@example.com"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                required
                disabled={submitting || resetRequested}
              />
            </div>

            {error && (
              <p className="auth-error" role="alert">
                {error}
              </p>
            )}

            {message && (
              <p className="auth-invite-note" role="status">
                {message}
              </p>
            )}

            {!resetRequested && (
              <button
                className="auth-submit"
                type="submit"
                disabled={submitting || !email.trim()}
              >
                {submitting ? 'Sending…' : 'Send recovery link'}
                {!submitting && <ArrowRight size={18} />}
              </button>
            )}

            <button
              className="secondary-button full-button"
              type="button"
              onClick={returnToSignIn}
              disabled={submitting}
            >
              Back to sign in
            </button>
          </form>
        ) : (
          <form className="auth-form" onSubmit={handleSubmit}>
            <label className="auth-label" htmlFor="auth-email">
              Email address
            </label>

            <div className="auth-input-wrap">
              <Mail size={18} aria-hidden="true" />
              <input
                id="auth-email"
                type="email"
                autoComplete="username"
                placeholder="you@example.com"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                required
              />
            </div>

            <label className="auth-label" htmlFor="auth-password">
              Password
            </label>

            <div className="auth-input-wrap">
              <LockKeyhole size={18} aria-hidden="true" />
              <input
                id="auth-password"
                type="password"
                autoComplete="current-password"
                placeholder="Enter your password"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                required
              />
            </div>

            {error && (
              <p className="auth-error" role="alert">
                {error}
              </p>
            )}

            <button
              className="auth-submit"
              type="submit"
              disabled={submitting || !email.trim() || !password}
            >
              {submitting ? 'Signing in…' : 'Sign in'}
              {!submitting && <ArrowRight size={18} />}
            </button>

            <button
              className="secondary-button full-button"
              type="button"
              onClick={() => {
                setResetMode(true);
                setError('');
                setMessage('');
              }}
            >
              Forgot password?
            </button>
          </form>
        )}

        <p className="auth-invite-note">
          <LockKeyhole size={14} />
          Access is available to invited GeekHub members only.
        </p>
      </section>

      <p className="auth-footer">
        Research. Reach. Results. <span>·</span> GeekHub Solutions
      </p>
    </main>
  );
}
