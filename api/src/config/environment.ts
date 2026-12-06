export interface ApiEnvironment {
  supabaseUrl: string;
  supabasePublishableKey: string;
}

export function loadApiEnvironment(): ApiEnvironment {
  const supabaseUrl = process.env.SUPABASE_URL;
  const supabasePublishableKey = process.env.SUPABASE_PUBLISHABLE_KEY;

  if (!supabaseUrl || !supabasePublishableKey) {
    throw new Error(
      'Missing required environment variables: SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY.',
    );
  }

  let parsedUrl: URL;

  try {
    parsedUrl = new URL(supabaseUrl);
  } catch {
    throw new Error('SUPABASE_URL must be a valid URL.');
  }

  if (parsedUrl.protocol !== 'https:' && parsedUrl.hostname !== 'localhost') {
    throw new Error('SUPABASE_URL must use HTTPS, except for localhost.');
  }

  return {
    supabaseUrl: parsedUrl.origin,
    supabasePublishableKey,
  };
}
