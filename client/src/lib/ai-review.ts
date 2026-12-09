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

export async function fetchPendingAiReviews(): Promise<AiReviewItem[]> {
  const { data, error } = await supabase.rpc("get_my_pending_assessment_ai_reviews");
  if (error) throw new Error(`Could not load AI reviews: ${error.message}`);
  return (data ?? []) as AiReviewItem[];
}

export async function submitAiReviewDecision(input: {
  evaluationItemId: string;
  decision: AiReviewDecision;
  acceptedPoints?: number | null;\n  replacementPoints?: number | null;
  trainerFeedback?: string;
  reason?: string | null;
}): Promise<string> {
  const { data, error } = await supabase.rpc("submit_assessment_ai_decision_with_replacement", {
    p_evaluation_item_id: input.evaluationItemId,
    p_decision: input.decision,
    p_accepted_points: input.acceptedPoints ?? null,\n    p_replacement_points: input.replacementPoints ?? null,
    p_accepted_qualitative_outcome: null,
    p_trainer_feedback: input.trainerFeedback ?? "",
    p_reason: input.reason ?? null,
  });
  if (error) throw new Error(`Could not save trainer decision: ${error.message}`);
  return data as string;
}


export type AiReviewReadyItem = {
  attempt_id: string;
  evaluation_id: string;
  learner_id: string;
  learner_name: string;
  assessment_title: string;
  question_count: number;
  submitted_at: string | null;
};

export async function fetchAiReviewsReadyToFinalise(): Promise<AiReviewReadyItem[]> {
  const { data, error } = await supabase.rpc("get_my_assessment_ai_reviews_ready_to_finalise");
  if (error) throw new Error(`Could not load reviews ready to finalise: ${error.message}`);
  return (data ?? []) as AiReviewReadyItem[];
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
