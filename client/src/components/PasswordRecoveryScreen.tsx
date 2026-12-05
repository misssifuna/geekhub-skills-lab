import { useState, type FormEvent } from 'react';
import { LockKeyhole, ShieldCheck } from 'lucide-react';
import { useAuth } from '../contexts/AuthContext';

export default function PasswordRecoveryScreen() {
  const { updatePassword, signOut } = useAuth();

  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [success, setSuccess] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setError('');

    if (password.length < 8) {
      setError('Your password must contain at least 8 characters.');
      return;
    }

    if (password !== confirmation) {
      setError('The passwords do not match. Please try again.');
      return;
    }

    setSubmitting(true);

    try {
      await updatePassword(password);
      setSuccess(true);
      setPassword('');
      setConfirmation('');
    } catch {
      setError(
        'We could not update your password. Your recovery link may have expired. Request a new one and try again.',
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handleReturnToSignIn = async () => {
    setSubmitting(true);
    try {
      await signOut();
    } catch {
      setError('We could not end the recovery session. Please try again.');
      setSubmitting(false);
    }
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
            {success ? (
              <ShieldCheck size={24} />
            ) : (
              <LockKeyhole size={24} />
            )}
          </div>

          <p className="eyebrow">ACCOUNT RECOVERY</p>
          <h1>{success ? 'Password updated' : 'Choose a new password'}</h1>
          <p>
            {success
              ? 'Your password has been changed successfully. Return to sign in using your new password.'
              : 'Create a new password for your GeekHub Skills Lab account.'}
          </p>
        </div>

        {success ? (
          <button
            className="auth-submit"
            type="button"
            onClick={() => void handleReturnToSignIn()}
            disabled={submitting}
          >
            {submitting ? 'Signing out…' : 'Return to sign in'}
          </button>
        ) : (
          <form className="auth-form" onSubmit={handleSubmit}>
            <label className="auth-label" htmlFor="new-password">
              New password
            </label>

            <div className="auth-input-wrap">
              <LockKeyhole size={18} aria-hidden="true" />
              <input
                id="new-password"
                type="password"
                autoComplete="new-password"
                placeholder="Enter your new password"
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                minLength={8}
                required
                disabled={submitting}
              />
            </div>

            <label className="auth-label" htmlFor="confirm-password">
              Confirm new password
            </label>

            <div className="auth-input-wrap">
              <LockKeyhole size={18} aria-hidden="true" />
              <input
                id="confirm-password"
                type="password"
                autoComplete="new-password"
                placeholder="Enter your new password again"
                value={confirmation}
                onChange={(event) => setConfirmation(event.target.value)}
                minLength={8}
                required
                disabled={submitting}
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
              disabled={submitting || !password || !confirmation}
            >
              {submitting ? 'Updating password…' : 'Update password'}
            </button>
          </form>
        )}

        <p className="auth-invite-note">
          <LockKeyhole size={14} />
          Keep your password private. GeekHub will never ask you to share it.
        </p>
      </section>

      <p className="auth-footer">
        Research. Reach. Results. <span>·</span> GeekHub Solutions
      </p>
    </main>
  );
}
