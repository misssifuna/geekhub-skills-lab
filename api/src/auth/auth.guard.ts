import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import type { Request } from 'express';
import type { User } from '@supabase/supabase-js';
import { AuthService } from './auth.service';

export interface AuthenticatedRequest extends Request {
  user: User;
}

@Injectable()
export class AuthGuard implements CanActivate {
  constructor(private readonly authService: AuthService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const authorization = request.headers.authorization;

    const [scheme, ...credentials] = authorization?.split(/\s+/) ?? [];

    if (scheme?.toLowerCase() !== 'bearer' || credentials.length !== 1) {
      throw new UnauthorizedException('Bearer access token is required.');
    }

    const accessToken = credentials[0].trim();

    if (!accessToken) {
      throw new UnauthorizedException('Bearer access token is required.');
    }

    request.user = await this.authService.validateAccessToken(accessToken);

    return true;
  }
}
