import { supabase } from "./supabase";

export type AiMarkingSubmissionResult =
  | {
      evaluationId: string;
      status: "COMPLETED";
      approvalRequired: true;
      message: string;
      items: Array<{
        questionId: string;
        itemId: string;
        points: number;
        feedback: string;
        rationale: string;
        strengths: string[];
        improvements: string[];
      }>;
    }
  | {
      evaluationId: null;
      status: "NOT_REQUIRED";
      approvalRequired: false;
      message: string;
      items: [];
    };

export async function requestAiMarking(
  attemptId: string,
): Promise<AiMarkingSubmissionResult> {
  const { data, error } = await supabase.auth.getSession();
  if (error) throw new Error(error.message);
  const accessToken = data.session?.access_token;
  if (!accessToken) {
    throw new Error("Your session has expired. Sign in again before requesting marking.");
  }

  const apiOrigin = (import.meta.env.VITE_API_URL || "http://localhost:3000")
    .replace(/\/$/, "");
  let response: Response;
  try {
    response = await fetch(
      `${apiOrigin}/api/ai-marking/attempts/${encodeURIComponent(attemptId)}/mark`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${accessToken}`,
          Accept: "application/json",
        },
      },
    );
  } catch {
    throw new Error("The Skills Lab API could not be reached. Your submission is saved; please retry when the service is available.");
  }

  const payload: unknown = await response.json().catch(() => null);
  if (!response.ok) {
    const message =
      payload && typeof payload === "object" && "message" in payload
        ? (payload as { message?: unknown }).message
        : null;
    throw new Error(
      typeof message === "string"
        ? message
        : "AI marking could not be completed. Your submission remains saved.",
    );
  }

  if (!payload || typeof payload !== "object" || !("status" in payload)) {
    throw new Error("The marking service returned an unexpected response. Your submission remains saved.");
  }

  const result = payload as Record<string, unknown>;
  if (
    result.status === "COMPLETED" &&
    typeof result.evaluationId === "string" &&
    result.approvalRequired === true
  ) {
    return payload as AiMarkingSubmissionResult;
  }
  if (
    result.status === "NOT_REQUIRED" &&
    result.evaluationId === null &&
    result.approvalRequired === false
  ) {
    return payload as AiMarkingSubmissionResult;
  }

  throw new Error("The marking service returned an unexpected response. Your submission remains saved.");
}
