import { useCallback, useEffect, useState } from "react";
import { CheckCircle2, RefreshCw, ShieldCheck, XCircle } from "lucide-react";
import {
  fetchPendingAiReviews,
  fetchAiReviewsReadyToFinalise,
  submitAiReviewDecision,
  finaliseAiReview,
  fetchFormalResultsReadyToRelease,
  releaseFormalAssessmentResult,
  publishQaAssessmentVersion,
  type FormalResultReleaseItem,
  type AiReviewItem,
  type AiReviewReadyItem,
  type AiReviewDecision,
} from "../lib/ai-review";

type Props = { onBack?: () => void; isAdmin?: boolean };

function responseText(value: unknown): string {
  if (value === null || value === undefined) return "No response recorded";
  if (typeof value === "string") return value;
  return JSON.stringify(value, null, 2);
}

export default function AiReviewWorkspace({ onBack, isAdmin = false }: Props) {
  const [items, setItems] = useState<AiReviewItem[]>([]);
  const [readyItems, setReadyItems] = useState<AiReviewReadyItem[]>([]);
  const [releaseItems, setReleaseItems] = useState<FormalResultReleaseItem[]>([]);
  const [releasingId, setReleasingId] = useState<string | null>(null);
  const [publishingQa, setPublishingQa] = useState(false);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [success, setSuccess] = useState<string | null>(null);
  const [busyId, setBusyId] = useState<string | null>(null);
  const [finalisingId, setFinalisingId] = useState<string | null>(null);
  const [replacementScores, setReplacementScores] = useState<Record<string, string>>({});
  const [decisions, setDecisions] = useState<Record<string, {
    points: string;
    reason: string;
    feedback: string;
  }>>({});

  const load = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [pending, ready, release] = await Promise.all([
        fetchPendingAiReviews(),
        fetchAiReviewsReadyToFinalise(),
        fetchFormalResultsReadyToRelease(),
      ]);
      setItems(pending);
      setReadyItems(ready);
      setReleaseItems(release);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not load trainer reviews.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { void load(); }, [load]);

  const draft = (item: AiReviewItem) => decisions[item.evaluation_item_id] ?? {
    points: String(item.proposed_points),
    reason: "",
    feedback: "",
  };

  const updateDraft = (item: AiReviewItem, field: "points" | "reason" | "feedback", value: string) => {
    setDecisions((current) => ({
      ...current,
      [item.evaluation_item_id]: { ...draft(item), [field]: value },
    }));
  };

  const decide = async (item: AiReviewItem, decision: AiReviewDecision) => {
    const current = draft(item);
    const acceptedPoints = Number(current.points);
    const replacementPoints = Number(replacementScores[item.evaluation_item_id] ?? "");
    if (decision === "ADJUSTED" && (!current.reason.trim() || !Number.isFinite(acceptedPoints) || acceptedPoints < 0 || acceptedPoints > Number(item.maximum_points))) {
      setError("For an adjustment, enter a valid score within the maximum and explain why you changed the AI proposal.");
      return;
    }
    if (decision === "REJECTED" && (!current.reason.trim() || !Number.isFinite(replacementPoints) || replacementPoints < 0 || replacementPoints > Number(item.maximum_points))) {
      setError("To reject the proposal, enter a replacement score within the maximum and explain why.");
      return;
    }

    setBusyId(item.evaluation_item_id);
    setError(null);
    setSuccess(null);
    try {
      await submitAiReviewDecision({
        evaluationItemId: item.evaluation_item_id,
        decision,
        acceptedPoints: decision === "ADJUSTED" ? acceptedPoints : null,
        replacementPoints: decision === "REJECTED" ? replacementPoints : null,
        trainerFeedback: current.feedback,
        reason: decision === "APPROVED" ? null : current.reason.trim(),
      });
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "The decision could not be saved.");
    } finally {
      setBusyId(null);
    }
  };

  const release = async (item: FormalResultReleaseItem) => {
    const confirmed = window.confirm(`Release ${item.assessment_title} result for ${item.learner_name}? The learner will be able to see the result.`);
    if (!confirmed) return;
    setReleasingId(item.attempt_id);
    setError(null);
    setSuccess(null);
    try {
      const result = await releaseFormalAssessmentResult(item.attempt_id);
      setSuccess(`Result released: ${result.totalPoints} / ${result.maximumPoints} (${result.percentage}%) — ${result.outcome}.`);
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not release this result.");
    } finally {
      setReleasingId(null);
    }
  };


  const publishQa = async () => {
    const confirmed = window.confirm(
      "Publish the dedicated QA formal assessment? This makes it available to its enrolled test learner. The publication checks will validate its questions, answer key, rubric and scoring."
    );
    if (!confirmed) return;
    setPublishingQa(true);
    setError(null);
    setSuccess(null);
    try {
      await publishQaAssessmentVersion();
      setSuccess("The QA assessment version was published successfully.");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not publish the QA assessment.");
    } finally {
      setPublishingQa(false);
    }
  };

  const finalise = async (item: AiReviewReadyItem) => {
    setFinalisingId(item.attempt_id);
    setError(null);
    setSuccess(null);
    try {
      const result = await finaliseAiReview(item.attempt_id);
      setSuccess(`Review finalised: ${result.totalPoints} / ${result.maximumPoints} (${result.percentage}%). The learner result remains unreleased.`);
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not finalise this review.");
    } finally {
      setFinalisingId(null);
    }
  };

  return (
    <section className="dashboard-grid">
      <div className="panel learning-panel">
        <div className="eyebrow">GEEKHUB SKILLS LAB · TRAINER WORKSPACE</div>
        <h2>AI marking review</h2>
        <p>Review each AI suggestion against the learner's actual response and the assessment rubric. Your decision is recorded for audit; this screen does not release a final learner result.</p>
        <div className="role-indicator"><ShieldCheck size={16} /> Authorised trainer review</div>
        {onBack && <button type="button" className="text-button" onClick={onBack}>Back to workspace</button>}
      </div>


      {isAdmin && (
        <div className="panel learning-panel">
          <div className="eyebrow">CONTROLLED QA SETUP</div>
          <h3>Publish the QA assessment</h3>
          <p>This action is limited to administrators and targets only the dedicated QA assessment. The database validates the draft before publication.</p>
          <button type="button" className="primary-button" disabled={publishingQa} onClick={() => void publishQa()}>
            {publishingQa ? "Publishing…" : "Publish QA assessment"}
          </button>
        </div>
      )}

      <div className="panel learning-panel">
        <div className="panel-heading">
          <div><div className="eyebrow">PENDING DECISIONS</div><h3>{items.length} question{items.length === 1 ? "" : "s"} awaiting review</h3></div>
          <button type="button" className="secondary-button" onClick={() => void load()} disabled={loading}>
            <RefreshCw size={15} /> Refresh
          </button>
        </div>
        {loading && <p>Loading reviews you are authorised to access…</p>}
        {error && <p role="alert" className="error-message">{error}</p>}
        {success && <p role="status">{success}</p>}
        {!loading && !error && items.length === 0 && readyItems.length === 0 && releaseItems.length === 0 && (
          <div className="assignment-empty-state">
            <CheckCircle2 size={30} />
            <h3>No pending AI suggestions</h3>
            <p>When a formal assessment with AI-marked short answers is ready for your pathway, it will appear here.</p>
          </div>
        )}
      </div>

      {readyItems.length > 0 && (
        <div className="panel learning-panel">
          <div className="eyebrow">ALL DECISIONS RECORDED</div>
          <h3>{readyItems.length} assessment{readyItems.length === 1 ? "" : "s"} ready for finalisation</h3>
          <p>Finalisation records the trainer's final marks and recommendation. It does not release the learner's result.</p>
          {readyItems.map((item) => (
            <div className="panel next-panel" key={item.attempt_id}>
              <div className="panel-heading">
                <div><strong>{item.learner_name}</strong><p>{item.assessment_title} · {item.question_count} reviewed questions</p></div>
                <button type="button" className="primary-button" disabled={finalisingId === item.attempt_id} onClick={() => void finalise(item)}>
                  {finalisingId === item.attempt_id ? "Finalising…" : "Finalise assessment"}
                </button>
              </div>
            </div>
          ))}
        </div>
      )}

      {releaseItems.length > 0 && (
        <div className="panel learning-panel">
          <div className="eyebrow">RESULTS READY FOR RELEASE</div>
          <h3>{releaseItems.length} formal result{releaseItems.length === 1 ? "" : "s"} awaiting trainer authorisation</h3>
          <p>Releasing makes the result visible to the learner. Check the assessment and score before confirming.</p>
          {releaseItems.map((item) => (
            <div className="panel next-panel" key={item.attempt_id}>
              <div className="panel-heading">
                <div>
                  <strong>{item.learner_name}</strong>
                  <p>{item.assessment_title}</p>
                  <p>{item.total_points_earned} / {item.total_maximum_points} · {item.score_percentage}% · {item.outcome}</p>
                </div>
                <button type="button" className="primary-button" disabled={releasingId === item.attempt_id} onClick={() => void release(item)}>
                  {releasingId === item.attempt_id ? "Releasing…" : "Release result"}
                </button>
              </div>
            </div>
          ))}
        </div>
      )}

      {items.map((item) => {
        const current = draft(item);
        const isBusy = busyId === item.evaluation_item_id;
        return (
          <article className="panel learning-panel" key={item.evaluation_item_id}>
            <div className="eyebrow">{item.assessment_title} · Question {item.question_position}</div>
            <h3>{item.learner_name}</h3>
            <p><strong>Question</strong></p>
            <p>{item.question_prompt}</p>
            <div className="panel next-panel">
              <strong>Learner's submitted response</strong>
              <pre style={{ whiteSpace: "pre-wrap", overflowWrap: "anywhere", fontFamily: "inherit" }}>{responseText(item.learner_response)}</pre>
            </div>
            <div className="panel next-panel">
              <div className="panel-heading">
                <strong>AI proposal</strong>
                <strong>{item.proposed_points} / {item.maximum_points}</strong>
              </div>
              <p>{item.feedback}</p>
              {item.rationale && <p><strong>Rationale:</strong> {item.rationale}</p>}
              {item.strengths.length > 0 && <p><strong>Strengths:</strong> {item.strengths.join(" · ")}</p>}
              {item.improvements.length > 0 && <p><strong>Suggested improvements:</strong> {item.improvements.join(" · ")}</p>}
            </div>
            <div className="form-group">
              <label htmlFor={`ai-points-${item.evaluation_item_id}`}>Accepted score (only used when adjusting)</label>
              <input id={`ai-points-${item.evaluation_item_id}`} type="number" min="0" max={item.maximum_points} step="0.01" value={current.points} onChange={(event) => updateDraft(item, "points", event.target.value)} />
            </div>
            <div className="form-group">
              <label htmlFor={`ai-replacement-${item.evaluation_item_id}`}>Replacement score (required when rejecting)</label>
              <input id={`ai-replacement-${item.evaluation_item_id}`} type="number" min="0" max={item.maximum_points} step="0.01" value={replacementScores[item.evaluation_item_id] ?? ""} onChange={(event) => setReplacementScores((currentScores) => ({ ...currentScores, [item.evaluation_item_id]: event.target.value }))} />
            </div>
            <div className="form-group">
              <label htmlFor={`ai-feedback-${item.evaluation_item_id}`}>Trainer feedback (optional)</label>
              <textarea id={`ai-feedback-${item.evaluation_item_id}`} rows={2} value={current.feedback} onChange={(event) => updateDraft(item, "feedback", event.target.value)} placeholder="Add guidance for the learner or record a review note" />
            </div>
            <div className="form-group">
              <label htmlFor={`ai-reason-${item.evaluation_item_id}`}>Reason (required for adjust or reject)</label>
              <textarea id={`ai-reason-${item.evaluation_item_id}`} rows={2} value={current.reason} onChange={(event) => updateDraft(item, "reason", event.target.value)} placeholder="Explain the adjustment or rejection" />
            </div>
            <div className="assignment-tabs">
              <button type="button" className="primary-button" disabled={isBusy} onClick={() => void decide(item, "APPROVED")}><CheckCircle2 size={15} /> Approve AI proposal</button>
              <button type="button" className="secondary-button" disabled={isBusy} onClick={() => void decide(item, "ADJUSTED")}><ShieldCheck size={15} /> Save adjusted score</button>
              <button type="button" className="secondary-button" disabled={isBusy} onClick={() => void decide(item, "REJECTED")}><XCircle size={15} /> Reject proposal</button>
            </div>
            {isBusy && <p>Saving your decision…</p>}
          </article>
        );
      })}
    </section>
  );
}
