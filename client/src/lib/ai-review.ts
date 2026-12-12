import { supabase } from "./supabase";

export type AiReviewItem = {
  evaluation_item_id: string;
  evaluation_id: string;
  attempt_id: string;
  learner_id: string;
  learner_name: string;
  assessment_title: string;
  question_position: number;
  question_prompt: string;
  learner_response: unknown;
  proposed_points: number;
  maximum_points: number;
  feedback: string;
  rationale: string;
  strengths: string[];
  improvements: string[];
  submitted_at: string | null;
};

export type AiReviewDecision = "APPROVED" | "ADJUSTED" | "REJECTED";

export type AiReviewReadyItem = {
  attempt_id: string;
  evaluation_id: string;
  learner_id: string;
  learner_name: string;
  assessment_title: string;
  question_count: number;
  submitted_at: string | null;
};

export async function fetchPendingAiReviews(): Promise<AiReviewItem[]> {
  const { data, error } = await supabase.rpc("get_my_pending_assessment_ai_reviews");
  if (error) throw new Error(`Could not load AI reviews: ${error.message}`);
  return (data ?? []) as AiReviewItem[];
}

export async function fetchAiReviewsReadyToFinalise(): Promise<AiReviewReadyItem[]> {
  const { data, error } = await supabase.rpc("get_my_assessment_ai_reviews_ready_to_finalise");
  if (error) throw new Error(`Could not load reviews ready to finalise: ${error.message}`);
  return (data ?? []) as AiReviewReadyItem[];
}

export async function submitAiReviewDecision(input: {
  evaluationItemId: string;
  decision: AiReviewDecision;
  acceptedPoints?: number | null;
  replacementPoints?: number | null;
  trainerFeedback?: string;
  reason?: string | null;
}): Promise<string> {
  const { data, error } = await supabase.rpc("submit_assessment_ai_decision_with_replacement", {
    p_evaluation_item_id: input.evaluationItemId,
    p_decision: input.decision,
    p_accepted_points: input.acceptedPoints ?? null,
    p_replacement_points: input.replacementPoints ?? null,
    p_trainer_feedback: input.trainerFeedback ?? "",
    p_reason: input.reason ?? null,
  });
  if (error) throw new Error(`Could not save trainer decision: ${error.message}`);
  return data as string;
}

export async function finaliseAiReview(attemptId: string): Promise<{
  attemptId: string;
  status: string;
  totalPoints: number;
  maximumPoints: number;
  percentage: number;
  recommendation: string;
  resultReleased: boolean;
}> {
  const { data, error } = await supabase.rpc("finalise_assessment_ai_review", {
    p_attempt_id: attemptId,
  });
  if (error) throw new Error(`Could not finalise assessment review: ${error.message}`);
  return data as {
    attemptId: string;
    status: string;
    totalPoints: number;
    maximumPoints: number;
    percentage: number;
    recommendation: string;
    resultReleased: boolean;
  };
}


export type FormalResultReleaseItem = {
  attempt_id: string;
  learner_id: string;
  learner_name: string;
  assessment_title: string;
  total_points_earned: number;
  total_maximum_points: number;
  score_percentage: number;
  outcome: "PASSED" | "NOT_PASSED";
  submitted_at: string | null;
  completed_at: string | null;
};

export async function fetchFormalResultsReadyToRelease(): Promise<FormalResultReleaseItem[]> {
  const { data, error } = await supabase.rpc("get_my_formal_assessment_results_ready_to_release");
  if (error) throw new Error(`Could not load results ready for release: ${error.message}`);
  return (data ?? []) as FormalResultReleaseItem[];
}

export async function releaseFormalAssessmentResult(attemptId: string): Promise<{
  resultId: string;
  attemptId: string;
  releaseStatus: string;
  totalPoints: number;
  maximumPoints: number;
  percentage: number;
  outcome: string;
  releasedAt: string;
}> {
  const { data, error } = await supabase.rpc("release_formal_assessment_result", {
    p_attempt_id: attemptId,
  });
  if (error) throw new Error(`Could not release assessment result: ${error.message}`);
  return data as {
    resultId: string;
    attemptId: string;
    releaseStatus: string;
    totalPoints: number;
    maximumPoints: number;
    percentage: number;
    outcome: string;
    releasedAt: string;
  };
}


/**
 * Publish only the dedicated QA assessment through the authenticated,
 * database-validated publication RPC. No service-role credentials are used.
 */
export async function publishQaAssessmentVersion(): Promise<void> {
  const { data: assessment, error: assessmentError } = await supabase
    .from("assessments")
    .select("id, title, status, current_published_version_id")
    .eq("slug", "qa-ai-marking-formal-test")
    .maybeSingle();

  if (assessmentError) throw new Error(`Could not find the QA assessment: ${assessmentError.message}`);
  if (!assessment) throw new Error("The dedicated QA assessment was not found.");
  if (assessment.title !== "QA — Formal Assessment and AI Marking Test") {
    throw new Error("The QA assessment identity did not match the expected title.");
  }
  if (assessment.status !== "DRAFT" || assessment.current_published_version_id) {
    throw new Error("The QA assessment is not in an unpublished draft state.");
  }

  const { data: versions, error: versionError } = await supabase
    .from("assessment_versions")
    .select("id, version_number, status")
    .eq("assessment_id", assessment.id)
    .eq("status", "DRAFT")
    .order("version_number", { ascending: false })
    .limit(2);

  if (versionError) throw new Error(`Could not load the QA draft version: ${versionError.message}`);
  if (!versions || versions.length !== 1) {
    throw new Error("Expected exactly one draft version for the QA assessment.");
  }

  const { error: publishError } = await supabase.rpc("publish_assessment_version", {
    p_version_id: versions[0].id,
  });
  if (publishError) throw new Error(`Assessment publication failed: ${publishError.message}`);
}
