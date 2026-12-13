import { afterEach, describe, expect, it } from '@jest/globals';
import { loadApiEnvironment } from './environment';

const originalUrl = process.env.SUPABASE_URL;
const originalKey = process.env.SUPABASE_PUBLISHABLE_KEY;

afterEach(() => {
  if (originalUrl === undefined) {
    delete process.env.SUPABASE_URL;
  } else {
    process.env.SUPABASE_URL = originalUrl;
  }

  if (originalKey === undefined) {
    delete process.env.SUPABASE_PUBLISHABLE_KEY;
  } else {
    process.env.SUPABASE_PUBLISHABLE_KEY = originalKey;
  }
});

describe('loadApiEnvironment', () => {
  it('loads valid Supabase configuration', () => {
    process.env.SUPABASE_URL = 'https://example.supabase.co';
    process.env.SUPABASE_PUBLISHABLE_KEY = 'test-publishable-key';

    expect(loadApiEnvironment()).toEqual({
      supabaseUrl: 'https://example.supabase.co',
      supabasePublishableKey: 'test-publishable-key',
    });
  });

  it('rejects missing configuration', () => {
    delete process.env.SUPABASE_URL;
    delete process.env.SUPABASE_PUBLISHABLE_KEY;

    expect(() => loadApiEnvironment()).toThrow(
      'Missing required environment variables',
    );
  });

  it('rejects an invalid URL', () => {
    process.env.SUPABASE_URL = 'not-a-url';
    process.env.SUPABASE_PUBLISHABLE_KEY = 'test-publishable-key';

    expect(() => loadApiEnvironment()).toThrow(
      'SUPABASE_URL must be a valid URL.',
    );
  });

  it('rejects non-HTTPS URLs outside localhost', () => {
    process.env.SUPABASE_URL = 'http://example.supabase.co';
    process.env.SUPABASE_PUBLISHABLE_KEY = 'test-publishable-key';

    expect(() => loadApiEnvironment()).toThrow(
      'SUPABASE_URL must use HTTPS',
    );
  });

  it('allows localhost for local development', () => {
    process.env.SUPABASE_URL = 'http://localhost:54321';
    process.env.SUPABASE_PUBLISHABLE_KEY = 'test-publishable-key';

    expect(loadApiEnvironment().supabaseUrl).toBe(
      'http://localhost:54321',
    );
  });
});
