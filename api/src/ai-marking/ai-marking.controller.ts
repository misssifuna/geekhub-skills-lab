import {
  BadRequestException,
  Controller,
  Headers,
  Param,
  Post,
  UnauthorizedException,
} from '@nestjs/common';
import { AiMarkingWorkflowService } from './ai-marking-workflow.service';

@Controller('ai-marking')
export class AiMarkingController {
  constructor(private readonly workflow: AiMarkingWorkflowService) {}

  @Post('attempts/:attemptId/mark')
  markAttempt(
    @Param('attemptId') attemptId: string,
    @Headers('authorization') authorization?: string,
  ) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(attemptId)) {
      throw new BadRequestException('A valid assessment attempt ID is required.');
    }
    const match = authorization?.match(/^Bearer\s+(.+)$/i);
    if (!match?.[1]) throw new UnauthorizedException('A valid learner session is required.');
    return this.workflow.markFormalAttempt(attemptId, match[1]);
  }
}
