import {
  createContext,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from 'react';
import type { Session, User } from '@supabase/supabase-js';
import { supabase } from '../lib/supabase';

export type MemberStatus = 'INVITED' | 'ACTIVE' | 'SUSPENDED';

export type MemberRole =
  | 'ADMIN'
  | 'TRAINER'
  | 'SUPERVISOR'
  | 'LEARNER';

export interface MemberProfile {
  id: string;
  display_name: string;
  email: string;
  avatar_url: string | null;
  status: MemberStatus;
  role: MemberRole;
}

interface AuthContextValue {
  session: Session | null;
  user: User | null;
  profile: MemberProfile | null;
  loading: boolean;
  error: string | null;
  isPasswordRecovery: boolean;
  signIn: (email: string, password: string) => Promise<void>;
  signOut: () => Promise<void>;
  refreshProfile: () => Promise<void>;
  requestPasswordReset: (email: string) => Promise<void>;
  updatePassword: (password: string) => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<MemberProfile | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [isPasswordRecovery, setIsPasswordRecovery] = useState(false);

  const loadProfile = async (userId: string) => {
    const { data: profileData, error: profileError } = await supabase
      .from('profiles')
      .select('id, display_name, email, avatar_url, status')
      .eq('id', userId)
      .single();

    if (profileError) {
      setProfile(null);
      setError(profileError.message);
      return;
    }

    const { data: roleAssignments, error: roleError } = await supabase
      .from('role_assignments')
      .select('role, department_id')
      .eq('member_id', userId);

    if (roleError) {
      setProfile(null);
      setError(roleError.message);
      return;
    }

    if (!roleAssignments || roleAssignments.length === 0) {
      setProfile(null);
      setError('No role assignment was found for this member.');
      return;
    }

    const globalRoleAssignments = roleAssignments.filter(
      (assignment) => assignment.department_id === null,
    );


    const rolePriority: MemberRole[] = [
      'ADMIN',
      'TRAINER',
      'SUPERVISOR',
      'LEARNER',

    ];


    const role =
      rolePriority.find((candidate) =>
        globalRoleAssignments.some(
          (assignment) => assignment.role === candidate,
        ),
      ) ?? 'LEARNER';

    setProfile({
      ...profileData,
      role,
    } as MemberProfile);

    setError(null);
  };

  useEffect(() => {
    let active = true;

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((event, newSession) => {
      setSession(newSession);

      if (event === 'PASSWORD_RECOVERY') {
        setIsPasswordRecovery(true);
      }

      if (event === 'SIGNED_OUT') {
        setIsPasswordRecovery(false);
      }

      queueMicrotask(() => {
        if (!active) return;

        if (!newSession?.user) {
          setProfile(null);
          setError(null);
          setLoading(false);
          return;
        }

        void loadProfile(newSession.user.id).finally(() => {
          if (active) setLoading(false);
        });
      });
    });

    const initialise = async () => {
      const { data, error: sessionError } = await supabase.auth.getSession();

      if (!active) return;

      if (sessionError) {
        setError(sessionError.message);
        setLoading(false);
        return;
      }

      const currentSession = data.session;
      setSession(currentSession);

      if (currentSession?.user) {
        await loadProfile(currentSession.user.id);
      } else {
        setProfile(null);
      }

      if (active) setLoading(false);
    };

    void initialise();

    return () => {
      active = false;
      subscription.unsubscribe();
    };
  }, []);

  const signIn = async (email: string, password: string) => {
    setLoading(true);
    setError(null);

    const { error: signInError } = await supabase.auth.signInWithPassword({
      email,
      password,
    });

    if (signInError) {
      setError(signInError.message);
      setLoading(false);
      throw signInError;
    }
  };

  const signOut = async () => {
    const { error: signOutError } = await supabase.auth.signOut();

    if (signOutError) {
      setError(signOutError.message);
      throw signOutError;
    }
  };

  const refreshProfile = async () => {
    if (!session?.user) return;

    setLoading(true);
    await loadProfile(session.user.id);
    setLoading(false);
  };

  const requestPasswordReset = async (email: string) => {
    const { error: resetError } = await supabase.auth.resetPasswordForEmail(
      email.trim(),
      {
        redirectTo: `${window.location.origin}/`,
      },
    );

    if (resetError) {
      throw resetError;
    }
  };

  const updatePassword = async (password: string) => {
    const { error: updateError } = await supabase.auth.updateUser({
      password,
    });

    if (updateError) {
      throw updateError;
    }

  };

  return (
    <AuthContext.Provider
      value={{
        session,
        user: session?.user ?? null,
        profile,
        loading,
        error,
        isPasswordRecovery,
        signIn,
        signOut,
        refreshProfile,
        requestPasswordReset,
        updatePassword,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const context = useContext(AuthContext);

  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider.');
  }

  return context;
}
