import {
  BadRequestException,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { HuggingFaceMarkingService } from './huggingface-marking.service';

const AI_ASSESSOR_ID = 'a17e55a0-9c62-4f83-8c20-6d5e2f5a0001';
const PROMPT_VERSION = 'geekhub-formal-short-answer-v1';

interface AttemptRow {
  id: string;
  learner_id: string;
  assessment_id: string;
  assessment_version_id: string;
  status: string;
}

interface AssessmentRow {
  id: string;
  title: string;
  description: string | null;
  assessment_type: string;
}

interface QuestionRow {
  id: string;
  position: number;
  question_type: string;
  marking_method: string;
  prompt: string;
  points: number;
  is_required: boolean;
}

interface ResponseRow {
  question_id: string;
  response_value: unknown;
}

interface AssessmentVersionRow {
  id: string;
  instructions: string | null;
}

interface MarkingCriterionRow {
  id: string;
  position: number;
  description: string;
  maximum_points: number | string;
}

@Injectable()
export class AiMarkingWorkflowService {
  private readonly logger = new Logger(AiMarkingWorkflowService.name);

  private get supabaseUrl(): string {
    return (process.env.SUPABASE_URL ?? '').replace(/\/$/, '');
  }

  private get anonKey(): string {
    return process.env.SUPABASE_ANON_KEY ?? process.env.SUPABASE_PUBLISHABLE_KEY ?? '';
  }

  private get serviceKey(): string {
    return process.env.SUPABASE_SERVICE_ROLE_KEY ?? '';
  }

  private get serviceRoleJwt(): string {
    // New sb_secret_* keys are valid apikey values, but are not JWTs.
    // Use the legacy service_role JWT for the Authorization header.
    if (process.env.SUPABASE_SERVICE_ROLE_JWT) {
      return process.env.SUPABASE_SERVICE_ROLE_JWT;
    }
    return this.serviceKey.startsWith('sb_secret_') ? '' : this.serviceKey;
  }

  async markFormalAttempt(attemptId: string, accessToken: string) {
    this.assertConfiguration();

    const userResponse = await fetch(`${this.supabaseUrl}/auth/v1/user`, {
      headers: { apikey: this.anonKey, Authorization: `Bearer ${accessToken}` },
    });
    if (!userResponse.ok) {
      throw new UnauthorizedException('Sign in before requesting AI marking.');
    }
    const user = (await userResponse.json()) as { id?: string };
    if (!user.id) throw new UnauthorizedException('The learner session is invalid.');

    const attemptRows = await this.rest<AttemptRow[]>(
      `assessment_attempts?select=id,learner_id,assessment_id,assessment_version_id,status&id=eq.${attemptId}&learner_id=eq.${user.id}&limit=1`,
    );
    const attempt = attemptRows[0];
    if (!attempt) throw new NotFoundException('Assessment attempt not found.');

    const assessments = await this.rest<AssessmentRow[]>(
      `assessments?select=id,title,description,assessment_type&id=eq.${attempt.assessment_id}&limit=1`,
    );
    const assessment = assessments[0];
    if (!assessment) throw new NotFoundException('Assessment details not found.');
    if (assessment.assessment_type !== 'FORMAL') {
      throw new BadRequestException('AI marking is currently limited to formal assessments. Practical and capstone work remains human-reviewed.');
    }

    const versions = await this.rest<AssessmentVersionRow[]>(
      `assessment_versions?select=id,instructions&id=eq.${attempt.assessment_version_id}&limit=1`,
    );
    const assessmentVersion = versions[0];
    if (!assessmentVersion) throw new NotFoundException('The published assessment version could not be found.');

    const questions = await this.rest<QuestionRow[]>(
      `assessment_questions?select=id,position,question_type,marking_method,prompt,points,is_required&assessment_version_id=eq.${attempt.assessment_version_id}&question_type=eq.SHORT_ANSWER&marking_method=eq.MANUAL&order=position.asc`,
    );
    if (questions.length === 0) {
      return {
        evaluationId: null,
        status: 'NOT_REQUIRED' as const,
        approvalRequired: false,
        message: 'This assessment has no manually marked short-answer questions. No AI evaluation was necessary.',
        items: [],
      };
    }

    const responses = await this.rest<ResponseRow[]>(
      `assessment_attempt_responses?select=question_id,response_value&attempt_id=eq.${attemptId}&assessment_version_id=eq.${attempt.assessment_version_id}`,
    );
    const responseByQuestion = new Map(responses.map((row) => [row.question_id, row.response_value]));
    for (const question of questions) {
      if (question.is_required && !responseByQuestion.has(question.id)) {
        throw new BadRequestException(`A response is missing for required marking item ${question.position}.`);
      }
    }

    if (attempt.status === 'SUBMITTED') {
      await this.rpc<Record<string, unknown>>('prepare_assessment_attempt_for_ai_review', {
        p_attempt_id: attemptId,
        p_actor_id: AI_ASSESSOR_ID,
      });
    } else if (attempt.status !== 'AWAITING_REVIEW') {
      throw new BadRequestException(`This attempt is currently ${attempt.status}. Only submitted or awaiting-review formal attempts can be marked.`);
    }

    const evaluationId = await this.rpc<string>('create_assessment_ai_evaluation', {
      p_attempt_id: attemptId,
      p_actor_id: AI_ASSESSOR_ID,
      p_provider: 'huggingface',
      p_model: process.env.HF_MODEL ?? 'configured-model',
      p_prompt_version: PROMPT_VERSION,
      p_metadata: { assessmentTitle: assessment.title, initiatedBy: 'learner-request', scope: 'formal-short-answer-only' },
    });

    try {
      await this.rpc<void>('start_assessment_ai_evaluation', {
        p_evaluation_id: evaluationId,
        p_actor_id: AI_ASSESSOR_ID,
      });

      const results = [];
      for (const question of questions) {
        const rawResponse = responseByQuestion.get(question.id);
        const learnerResponse = typeof rawResponse === 'string'
          ? rawResponse
          : JSON.stringify(rawResponse ?? '');
        const criteria = await this.rest<MarkingCriterionRow[]>(
          `assessment_question_marking_criteria?select=id,position,description,maximum_points&question_id=eq.${question.id}&order=position.asc`,
        );
        const criterionMaximum = criteria.reduce(
          (total, criterion) => total + Number(criterion.maximum_points),
          0,
        );
        if (
          criteria.length > 0 &&
          Math.abs(criterionMaximum - Number(question.points)) > 0.01
        ) {
          throw new BadRequestException(
            `The marking rubric for question ${question.position} does not match its maximum score. Please ask a trainer to correct the rubric.`,
          );
        }

        const marking = await this.markingService.mark({
          assessmentInstructions: [
            assessment.description,
            assessmentVersion.instructions,
          ].filter((part): part is string => Boolean(part?.trim())).join('\n\n') || assessment.title,
          question: question.prompt,
          learnerResponse,
          maximumPoints: Number(question.points),
          criteria: criteria.map((criterion) => ({
            id: criterion.id,
            description: criterion.description,
            maximumPoints: Number(criterion.maximum_points),
          })),
        });

        const itemId = await this.rpc<string>('add_assessment_ai_evaluation_item', {
          p_evaluation_id: evaluationId,
          p_actor_id: AI_ASSESSOR_ID,
          p_question_id: question.id,
          p_practical_task_id: null,
          p_criterion_id: null,
          p_proposed_points: marking.points,
          p_maximum_points: Number(question.points),
          p_proposed_qualitative_outcome: null,
          p_feedback: marking.feedback,
          p_rationale: marking.rationale,
          p_metadata: { strengths: marking.strengths, improvements: marking.improvements },
        });
        results.push({ questionId: question.id, itemId, ...marking });
      }

      await this.rpc<void>('complete_assessment_ai_evaluation', {
        p_evaluation_id: evaluationId,
        p_actor_id: AI_ASSESSOR_ID,
      });

      return {
        evaluationId,
        status: 'COMPLETED',
        approvalRequired: true,
        message: 'AI suggestions are ready for trainer review. They are not yet a released learner result.',
        items: results,
      };
    } catch (error) {
      try {
        await this.rpc<void>('fail_assessment_ai_evaluation', {
          p_evaluation_id: evaluationId,
          p_actor_id: AI_ASSESSOR_ID,
          p_failure_code: 'AI_MARKING_WORKFLOW_FAILED',
        });
      } catch (failureError) {
        this.logger.error('Could not record AI evaluation failure.', failureError);
      }
      throw error;
    }
  }

  constructor(private readonly markingService: HuggingFaceMarkingService) {}

  private assertConfiguration(): void {
    if (!this.supabaseUrl || !this.anonKey || !this.serviceKey || !this.serviceRoleJwt) {
      throw new ServiceUnavailableException('Supabase server credentials are not configured.');
    }
  }

  private async rest<T>(path: string): Promise<T> {
    const response = await fetch(`${this.supabaseUrl}/rest/v1/${path}`, {
      headers: {
        apikey: this.serviceKey,
        Authorization: `Bearer ${this.serviceRoleJwt}`,
        Accept: 'application/json',
      },
    });
    if (!response.ok) {
      const detail = await response.text();
      this.logger.error(`Supabase read failed (${response.status}): ${detail.slice(0, 400)}`);
      throw new ServiceUnavailableException('Could not retrieve the submitted assessment for marking.');
    }
    return (await response.json()) as T;
  }

  private async rpc<T>(name: string, body: Record<string, unknown>): Promise<T> {
    const response = await fetch(`${this.supabaseUrl}/rest/v1/rpc/${name}`, {
      method: 'POST',
      headers: {
        apikey: this.serviceKey,
        Authorization: `Bearer ${this.serviceRoleJwt}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
    });
    if (!response.ok) {
      const detail = await response.text();
      this.logger.error(`Supabase RPC ${name} failed (${response.status}): ${detail.slice(0, 500)}`);
      throw new ServiceUnavailableException(`The assessment marking workflow could not complete step: ${name}.`);
    }
    if (response.status === 204) return undefined as T;
    return (await response.json()) as T;
  }
}
