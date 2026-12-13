import {
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import type { User } from '@supabase/supabase-js';
import { SupabaseService } from '../supabase/supabase.service';
import { AuthService } from './auth.service';

describe('AuthService', () => {
  const getUser = jest.fn();
  const createUserClient = jest.fn();

  const supabaseService = {
    createUserClient,
  } as unknown as SupabaseService;

  const mockUser = {
    id: 'test-user-id',
    email: 'learner@example.com',
  } as User;

  let service: AuthService;

  beforeEach(() => {
    jest.clearAllMocks();

    createUserClient.mockReturnValue({
      auth: { getUser },
    });

    service = new AuthService(supabaseService);
  });

  it('accepts a valid access token', async () => {
    getUser.mockResolvedValue({
      data: { user: mockUser },
      error: null,
    });

    await expect(
      service.validateAccessToken('valid-test-token'),
    ).resolves.toEqual(mockUser);

    expect(createUserClient).toHaveBeenCalledWith('valid-test-token');
    expect(getUser).toHaveBeenCalledWith('valid-test-token');
  });

  it('rejects an empty access token', async () => {
    await expect(
      service.validateAccessToken('   '),
    ).rejects.toBeInstanceOf(UnauthorizedException);

    expect(createUserClient).not.toHaveBeenCalled();
  });

  it('rejects an invalid or expired token', async () => {
    getUser.mockResolvedValue({
      data: { user: null },
      error: new Error('Invalid token'),
    });

    await expect(
      service.validateAccessToken('invalid-test-token'),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('rejects a response without a user', async () => {
    getUser.mockResolvedValue({
      data: { user: null },
      error: null,
    });

    await expect(
      service.validateAccessToken('test-token'),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
