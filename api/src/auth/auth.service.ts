import { Injectable, UnauthorizedException } from '@nestjs/common';
import type { User } from '@supabase/supabase-js';
import { SupabaseService } from '../supabase/supabase.service';

@Injectable()
export class AuthService {
  constructor(private readonly supabaseService: SupabaseService) {}

  async validateAccessToken(accessToken: string): Promise<User> {
    if (!accessToken.trim()) {
      throw new UnauthorizedException('Missing access token.');
    }

    const supabase = this.supabaseService.createUserClient(accessToken);

    const {
      data: { user },
      error,
    } = await supabase.auth.getUser(accessToken);

    if (error || !user) {
      throw new UnauthorizedException('Invalid or expired access token.');
    }

    return user;
  }
}
