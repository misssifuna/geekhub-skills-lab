import { Injectable } from '@nestjs/common';
import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { loadApiEnvironment } from '../config/environment';

@Injectable()
export class SupabaseService {
  private readonly environment = loadApiEnvironment();

  createUserClient(accessToken: string): SupabaseClient {
    return createClient(
      this.environment.supabaseUrl,
      this.environment.supabasePublishableKey,
      {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
          detectSessionInUrl: false,
        },
        global: {
          headers: {
            Authorization: `Bearer ${accessToken}`,
          },
        },
      },
    );
  }
}
