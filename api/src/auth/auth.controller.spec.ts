import { describe, expect, it } from '@jest/globals';
import type { User } from '@supabase/supabase-js';
import { AuthController } from './auth.controller';

describe('AuthController', () => {
  const controller = new AuthController();

  it('returns the authenticated user identity', () => {
    const user = {
      id: 'test-user-id',
      email: 'learner@example.com',
      role: 'authenticated',
    } as User;

    expect(controller.getCurrentUser(user)).toEqual({
      id: 'test-user-id',
      email: 'learner@example.com',
    });
  });

  it('returns null when the user has no email', () => {
    const user = {
      id: 'test-user-id',
      email: undefined,
    } as User;

    expect(controller.getCurrentUser(user)).toEqual({
      id: 'test-user-id',
      email: null,
    });
  });
});
