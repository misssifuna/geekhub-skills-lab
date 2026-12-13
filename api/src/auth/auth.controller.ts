import { Controller, Get, UseGuards } from '@nestjs/common';
import type { User } from '@supabase/supabase-js';
import { AuthGuard } from './auth.guard';
import { CurrentUser } from './current-user.decorator';

@Controller('auth')
@UseGuards(AuthGuard)
export class AuthController {
  @Get('me')
  getCurrentUser(@CurrentUser() user: User) {
    return {
      id: user.id,
      email: user.email ?? null,
    };
  }
}
