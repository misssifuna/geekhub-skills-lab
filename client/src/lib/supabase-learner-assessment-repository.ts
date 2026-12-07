/**
 * Stage 6 — Authenticated learner assessment repository.
 *
 * Uses the signed-in Supabase client. Attempt creation, response writes and
 * submission are performed only through database RPCs; this module never
 * writes directly to assessment attempt tables or reads answer-key tables.
 *
 * The database remains authoritative for identity, enrolment, attempt limits,
 * ownership and attempt-state transitions.
 */

import type { SupabaseClient } from "@supabase/supabase-js";
import { supabase } from "./supabase";
import type {
  AssessmentAttempt,
  AssessmentAttemptResponse,
  AssessmentDefinition,
  AssessmentKind,
  AssessmentQuestionDefinition,
  AssessmentQuestionOption,
  AssessmentQuestionType,
  AssessmentResponseValue,
  AssessmentVersion,
  AssessmentVersionStatus,
} from "./assessments.ts";

type AssessmentRow = {
  id: string;
  title: string;
  description: string | null;
  assessment_type: "FORMAL" | "PRACTICAL";
  status: "DRAFT" | "ACTIVE" | "ARCHIVED";
  current_published_version_id: string | null;
  created_at: string;
  updated_at: string;
};

type AssessmentVersionRow = {
  id: string;
  assessment_id: string;
  version_number: number;
  status: "DRAFT" | "PUBLISHED" | "RETIRED";
  instructions: string | null;
  duration_minutes: number | null;
  pass_percentage: number | string | null;
  maximum_score: number | string;
};

type QuestionRow = {
  id: string;
  assessment_version_id: string;
  question_type: AssessmentQuestionType;
  prompt: string;
  points: number | string;
  position: number;
  is_required: boolean;
};

type QuestionOptionRow = {
  id: string;
  question_id: string;
  option_text: string;
  boolean_value: boolean | null;
  position: number;
};

type LearnerAttemptRow = {
  attempt_id: string;
  assessment_id: string;
  assessment_version_id: string;
  learner_id: string;
  assessment_type: "FORMAL" | "PRACTICAL";
  attempt_number: number;
  attempt_status: AssessmentAttempt["status"];
  started_at: string;
  submitted_at: string | null;
  completed_at: string | null;
};

type ResponseRow = {
  question_id: string;
  response_value: unknown;
  saved_at: string;
  updated_at: string;
};

export type LearnerAssessmentVersion = AssessmentVersion & {
  instructions: string | null;
  durationMinutes: number | null;
  passPercentage: number | null;
  maximumScore: number;
};

export type LearnerAssessment = {
  assessment: AssessmentDefinition & {
    currentPublishedVersionId: string;
  };
  version: LearnerAssessmentVersion;
  questions: AssessmentQuestionDefinition[];
};

function fail(operation: string, error: { message: string }): never {
  throw new Error(`${operation}: ${error.message}`);
}

function mapAssessmentKind(kind: AssessmentRow["assessment_type"] | LearnerAttemptRow["assessment_type"]): AssessmentKind {
  return kind === "FORMAL" ? "FORMAL_EXAM" : "PRACTICAL";
}

function mapAssessmentStatus(status: AssessmentRow["status"]): AssessmentDefinition["status"] {
  if (status === "ACTIVE") return "PUBLISHED";
  return status;
}

function mapVersionStatus(status: AssessmentVersionRow["status"]): AssessmentVersionStatus {
  return status === "RETIRED" ? "ARCHIVED" : status;
}

function mapAssessment(row: AssessmentRow): AssessmentDefinition & {
  currentPublishedVersionId: string | null;
} {
  return {
    id: row.id,
    title: row.title,
    description: row.description,
    kind: mapAssessmentKind(row.assessment_type),
    status: mapAssessmentStatus(row.status),
    currentPublishedVersionId: row.current_published_version_id,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

function mapVersion(row: AssessmentVersionRow): LearnerAssessmentVersion {
  return {
    id: row.id,
    assessmentId: row.assessment_id,
    versionNumber: row.version_number,
    status: mapVersionStatus(row.status),
    instructions: row.instructions,
    durationMinutes: row.duration_minutes,
    passPercentage:
      row.pass_percentage === null ? null : Number(row.pass_percentage),
    maximumScore: Number(row.maximum_score),
  };
}

function mapAttempt(row: LearnerAttemptRow): AssessmentAttempt {
  return {
    id: row.attempt_id,
    learnerId: row.learner_id,
    assessmentVersionId: row.assessment_version_id,
    assessmentKind: mapAssessmentKind(row.assessment_type),
    attemptNumber: row.attempt_number,
    status: row.attempt_status,
    startedAt: row.started_at,
    submittedAt: row.submitted_at,
    completedAt: row.completed_at,
  };
}

function isResponseValue(value: unknown): value is AssessmentResponseValue {
  return (
    typeof value === "string" ||
    typeof value === "boolean" ||
    (Array.isArray(value) &&
      value.every((item) => typeof item === "string"))
  );
}

export class SupabaseLearnerAssessmentRepository {
  private readonly client: SupabaseClient;

  constructor(client: SupabaseClient = supabase) {
    this.client = client;
  }

  /**
   * Returns an active assessment visible to the signed-in learner.
   * Row-level security limits visibility to published pathway content.
   */
  async getPublishedAssessment(
    assessmentId: string,
  ): Promise<(AssessmentDefinition & { currentPublishedVersionId: string }) | null> {
    const { data, error } = await this.client
      .from("assessments")
      .select(
        "id, title, description, assessment_type, status, current_published_version_id, created_at, updated_at",
      )
      .eq("id", assessmentId)
      .eq("status", "ACTIVE")
      .maybeSingle();

    if (error) fail("Could not load the assessment", error);
    if (!data) return null;

    const assessment = mapAssessment(data as unknown as AssessmentRow);
    if (!assessment.currentPublishedVersionId) return null;

    return assessment as AssessmentDefinition & {
      currentPublishedVersionId: string;
    };
  }

  async getPublishedAssessmentVersion(
    versionId: string,
  ): Promise<LearnerAssessmentVersion | null> {
    const { data, error } = await this.client
      .from("assessment_versions")
      .select(
        "id, assessment_id, version_number, status, instructions, duration_minutes, pass_percentage, maximum_score",
      )
      .eq("id", versionId)
      .eq("status", "PUBLISHED")
      .maybeSingle();

    if (error) fail("Could not load the published assessment version", error);
    return data
      ? mapVersion(data as unknown as AssessmentVersionRow)
      : null;
  }

  /**
   * Loads learner-visible assessment content. Answer keys and marking
   * configuration are deliberately absent from every select.
   */
  async getLearnerAssessment(
    assessmentId: string,
  ): Promise<LearnerAssessment | null> {
    const assessment = await this.getPublishedAssessment(assessmentId);
    if (!assessment) return null;

    const version = await this.getPublishedAssessmentVersion(
      assessment.currentPublishedVersionId,
    );
    if (!version || version.assessmentId !== assessment.id) return null;

    const questions = await this.listQuestions(version.id);

    return {
      assessment,
      version,
      questions,
    };
  }

  async listQuestions(
    assessmentVersionId: string,
  ): Promise<AssessmentQuestionDefinition[]> {
    const { data: questionRows, error: questionsError } = await this.client
      .from("assessment_questions")
      .select(
        "id, assessment_version_id, question_type, prompt, points, position, is_required",
      )
      .eq("assessment_version_id", assessmentVersionId)
      .order("position", { ascending: true });

    if (questionsError) fail("Could not load assessment questions", questionsError);

    const rows = (questionRows ?? []) as unknown as QuestionRow[];
    if (rows.length === 0) return [];

    const questionIds = rows.map((question) => question.id);
    const { data: optionRows, error: optionsError } = await this.client
      .from("assessment_question_options")
      .select("id, question_id, option_text, boolean_value, position")
      .in("question_id", questionIds)
      .order("position", { ascending: true });

    if (optionsError) fail("Could not load assessment question options", optionsError);

    const optionsByQuestion = new Map<string, AssessmentQuestionOption[]>();
    for (const option of (optionRows ?? []) as unknown as QuestionOptionRow[]) {
      const mappedOption: AssessmentQuestionOption = {
        id: option.id,
        text: option.option_text,
        ...(typeof option.boolean_value === "boolean"
          ? { booleanValue: option.boolean_value }
          : {}),
      };
      const existing = optionsByQuestion.get(option.question_id) ?? [];
      existing.push(mappedOption);
      optionsByQuestion.set(option.question_id, existing);
    }

    return rows.map((question) => ({
      id: question.id,
      assessmentVersionId: question.assessment_version_id,
      questionType: question.question_type,
      prompt: question.prompt,
      options: optionsByQuestion.get(question.id) ?? [],
      points: Number(question.points),
      position: question.position,
      required: question.is_required,
    }));
  }

  /**
   * Starts a formal attempt through the database. The RPC derives auth.uid(),
   * verifies enrolment and creates the attempt using the current published
   * version. Practical submissions require a separate evidence-draft RPC
   * and are intentionally not started through this first learner workflow.
   */
  async startAttempt(assessmentId: string): Promise<AssessmentAttempt> {
    const assessment = await this.getPublishedAssessment(assessmentId);
    if (!assessment) {
      throw new Error("This assessment is unavailable or is not published.");
    }
    if (assessment.kind !== "FORMAL_EXAM") {
      throw new Error(
        "Practical assessments are not enabled in this learner workflow yet.",
      );
    }

    const { data, error } = await this.client.rpc(
      "start_assessment_attempt",
      { p_assessment_id: assessmentId },
    );
    if (error) fail("Could not start the assessment attempt", error);

    const attemptId = typeof data === "string" ? data : null;
    if (!attemptId) {
      throw new Error("The database did not return a new assessment attempt ID.");
    }

    const attempt = await this.getAttempt(attemptId);
    if (!attempt) {
      throw new Error("The new assessment attempt could not be retrieved.");
    }
    return attempt;
  }

  /**
   * Retrieves only the signed-in learner's own attempt via a protected RPC.
   * Direct reads from assessment_attempts are intentionally not used.
   */
  async getAttempt(attemptId: string): Promise<AssessmentAttempt | null> {
    const { data, error } = await this.client.rpc(
      "get_my_assessment_attempt",
      { p_attempt_id: attemptId },
    );
    if (error) fail("Could not retrieve the assessment attempt", error);

    const rows = (data ?? []) as unknown as LearnerAttemptRow[];
    if (rows.length === 0) return null;
    if (rows.length > 1) {
      throw new Error("The attempt retrieval RPC returned more than one row.");
    }
    return mapAttempt(rows[0]);
  }

  async getResponses(
    attemptId: string,
  ): Promise<AssessmentAttemptResponse[]> {
    const { data, error } = await this.client.rpc(
      "get_assessment_attempt_responses",
      { p_attempt_id: attemptId },
    );
    if (error) fail("Could not retrieve saved assessment responses", error);

    return ((data ?? []) as unknown as ResponseRow[]).map((row) => {
      if (!isResponseValue(row.response_value)) {
        throw new Error(
          `The saved response for question ${row.question_id} has an unsupported value.`,
        );
      }
      return {
        id: `${attemptId}:${row.question_id}`,
        attemptId,
        questionId: row.question_id,
        response: row.response_value,
        savedAt: row.updated_at || row.saved_at,
      };
    });
  }

  async saveResponse(
    attemptId: string,
    questionId: string,
    response: AssessmentResponseValue,
  ): Promise<void> {
    const attempt = await this.getAttempt(attemptId);
    if (!attempt) throw new Error("The assessment attempt could not be found.");
    if (attempt.assessmentKind !== "FORMAL_EXAM") {
      throw new Error("Responses can only be saved for formal examinations.");
    }
    if (attempt.status !== "IN_PROGRESS") {
      throw new Error("Responses can only be saved while the attempt is in progress.");
    }

    const { error } = await this.client.rpc(
      "save_assessment_attempt_response",
      {
        p_attempt_id: attemptId,
        p_question_id: questionId,
        p_response_value: response,
      },
    );
    if (error) fail("Could not save the assessment response", error);
  }

  /**
   * Submits through the atomic database RPC, then retrieves the updated
   * attempt because submit_assessment_attempt intentionally returns void.
   */
  async submitAttempt(attemptId: string): Promise<AssessmentAttempt> {
    const attempt = await this.getAttempt(attemptId);
    if (!attempt) throw new Error("The assessment attempt could not be found.");
    if (attempt.assessmentKind !== "FORMAL_EXAM") {
      throw new Error(
        "Practical submission evidence must be saved before a practical attempt can be submitted.",
      );
    }
    if (attempt.status !== "IN_PROGRESS") {
      throw new Error("Only an in-progress attempt can be submitted.");
    }

    const { error } = await this.client.rpc(
      "submit_assessment_attempt",
      { p_attempt_id: attemptId },
    );
    if (error) fail("Could not submit the assessment attempt", error);

    const updatedAttempt = await this.getAttempt(attemptId);
    if (!updatedAttempt || updatedAttempt.status !== "SUBMITTED") {
      throw new Error(
        "The submission was accepted, but the updated attempt could not be confirmed. Refresh before retrying.",
      );
    }
    return updatedAttempt;
  }
}
