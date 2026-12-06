import {
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from '@jest/globals';
import {
  UnauthorizedException,
  type ExecutionContext,
} from '@nestjs/common';
import type { User } from '@supabase/supabase-js';
import { AuthService } from './auth.service';
import {
  AuthGuard,
  type AuthenticatedRequest,
} from './auth.guard';

describe('AuthGuard', () => {
  const validateAccessToken = jest.fn<
    (token: string) => Promise<User>
  >();

  const authService = {
    validateAccessToken,
  } as unknown as AuthService;

  const mockUser = {
    id: 'test-user-id',
    email: 'learner@example.com',
  } as User;

  let guard: AuthGuard;

  function createContext(
    authorization?: string,
  ): ExecutionContext {
    const request = {
      headers: authorization ? { authorization } : {},
    } as AuthenticatedRequest;

    return {
      switchToHttp: () => ({
        getRequest: () => request,
      }),
    } as ExecutionContext;
  }

  beforeEach(() => {
    jest.clearAllMocks();
    guard = new AuthGuard(authService);
  });

  it('allows a request with a valid bearer token', async () => {
    validateAccessToken.mockResolvedValue(mockUser);

    const context = createContext('Bearer valid-test-token');

    await expect(guard.canActivate(context)).resolves.toBe(true);

    const request = context
      .switchToHttp()
      .getRequest<AuthenticatedRequest>();

    expect(request.user).toEqual(mockUser);
    expect(validateAccessToken).toHaveBeenCalledWith(
      'valid-test-token',
    );
  });

  it('accepts a lowercase bearer authorization scheme', async () => {
    validateAccessToken.mockResolvedValue(mockUser);

    await expect(
      guard.canActivate(createContext('bearer valid-test-token')),
    ).resolves.toBe(true);

    expect(validateAccessToken).toHaveBeenCalledWith('valid-test-token');
  });

  it('rejects a request without an authorization header', async () => {
    await expect(
      guard.canActivate(createContext()),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(validateAccessToken).not.toHaveBeenCalled();
  });

  it('rejects a non-bearer authorization scheme', async () => {
    await expect(
      guard.canActivate(createContext('Basic some-token')),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(validateAccessToken).not.toHaveBeenCalled();
  });

  it('rejects an empty bearer token', async () => {
    await expect(
      guard.canActivate(createContext('Bearer    ')),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(validateAccessToken).not.toHaveBeenCalled();
  });

  it('rejects a token that fails validation', async () => {
    validateAccessToken.mockRejectedValue(
      new UnauthorizedException('Invalid or expired access token.'),
    );

    await expect(
      guard.canActivate(createContext('Bearer invalid-test-token')),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
