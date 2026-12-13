/**
 * Stage 6 — Assessment application service
 *
 * Orchestrates assessment workflows without depending on Supabase or UI code.
 * Persistence adapters must enforce the documented atomicity guarantees.
 */

import {
  canStartAssessmentAttempt,
  validateAssessmentAttempt,
  validateAssessmentAttemptTransition,
  validatePracticalSubmission,
  type AssessmentAttempt,
  type AssessmentAttemptResponse,
  type AssessmentDefinition,
  type AssessmentQuestionDefinition,
  type AssessmentVersion,
  type PracticalAssessmentSubmission,
  createAssessmentMarkingResult,
  createLearnerAssessmentResult,
  validateAssessmentReview,
  validateAssessmentFeedback,
  markObjectiveResponse,
  validateMarkingConfiguration,
  validateObjectiveAnswerKey,
  type AssessmentMarkingConfiguration,
  type AssessmentMarkingResult,
  type AssessmentQuestionAnswerKey,
  type AssessmentQuestionMark,
  type AssessmentAttemptReview,
  type AssessmentFeedback,
  type AssessmentFeedbackItem,
  type AssessmentPassConfiguration,
  type AssessmentReviewDecision,
  type LearnerAssessmentResult,
} from "./assessments.ts";

export type StoredAssessmentAttempt = AssessmentAttempt & {
  resultReleasedAt: string | null;
};

export type StartAssessmentAttemptInput = {
  learnerId: string;
  assessmentId: string;
  assessmentVersionId: string;
};

export type AssessmentStartRepository = {
  getAssessment(assessmentId: string): Promise<AssessmentDefinition | null>;
  getAssessmentVersion(
    assessmentVersionId: string,
  ): Promise<AssessmentVersion | null>;
  listLearnerAttempts(
    learnerId: string,
    assessmentId: string,
  ): Promise<StoredAssessmentAttempt[]>;
  /**
   * A database adapter must enforce the attempt limit and unique attempt
   * number atomically, preventing concurrent requests from bypassing policy.
   */
  createAttempt(attempt: AssessmentAttempt): Promise<AssessmentAttempt>;
};

export type SubmitAssessmentAttemptInput = {
  attemptId: string;
  learnerId: string;
};

export type AssessmentSubmissionRepository = {
  getAttempt(attemptId: string): Promise<AssessmentAttempt | null>;

  listQuestions(
    assessmentVersionId: string,
  ): Promise<AssessmentQuestionDefinition[]>;

  listResponses(
    attemptId: string,
  ): Promise<AssessmentAttemptResponse[]>;

  getPracticalSubmission(
    attemptId: string,
  ): Promise<PracticalAssessmentSubmission | null>;

  /**
   * Must atomically change only an IN_PROGRESS attempt to SUBMITTED.
   * Return null if the attempt has already changed or cannot be submitted.
   */
  submitAttempt(
    attemptId: string,
    submittedAt: string,
  ): Promise<AssessmentAttempt | null>;
};

export type AssessmentMarkingRepository = {
  getAttempt(attemptId: string): Promise<AssessmentAttempt | null>;

  listQuestions(
    assessmentVersionId: string,
  ): Promise<AssessmentQuestionDefinition[]>;

  listResponses(
    attemptId: string,
  ): Promise<AssessmentAttemptResponse[]>;

  getAnswerKey(
    questionId: string,
  ): Promise<AssessmentQuestionAnswerKey | null>;

  getMarkingConfiguration(
    questionId: string,
  ): Promise<AssessmentMarkingConfiguration | null>;

  /**
   * Must atomically persist all marks and the aggregate result,
   * changing only a SUBMITTED attempt to its calculated next status.
   * Return null if the attempt changed concurrently.
   */
  saveAutomaticMarking(input: {
    attemptId: string;
    marks: AssessmentQuestionMark[];
    result: AssessmentMarkingResult;
    nextStatus: "AUTO_GRADED" | "AWAITING_REVIEW";
    completedAt: string | null;
  }): Promise<AssessmentAttempt | null>;
};

export type MarkAssessmentAttemptInput = {
  attemptId: string;
};

export type AssessmentServiceErrorCode =
  | "INVALID_INPUT"
  | "ASSESSMENT_NOT_FOUND"
  | "VERSION_NOT_FOUND"
  | "VERSION_MISMATCH"
  | "ASSESSMENT_NOT_AVAILABLE"
  | "ATTEMPT_LIMIT_REACHED"
  | "PREVIOUS_RESULT_NOT_RELEASED"
  | "ATTEMPT_NOT_FOUND"
  | "NOT_ATTEMPT_OWNER"
  | "ATTEMPT_NOT_IN_PROGRESS"
  | "INVALID_RESPONSES"
  | "MISSING_REQUIRED_RESPONSES"
  | "PRACTICAL_SUBMISSION_REQUIRED"
  | "SUBMISSION_CONFLICT"
  | "ATTEMPT_NOT_SUBMITTED"
  | "ANSWER_KEY_NOT_FOUND"
  | "MARKING_CONFIGURATION_NOT_FOUND"
  | "INVALID_MARKING_DATA"
  | "MARKING_CONFLICT";

export type AssessmentServiceResult<T> =
  | { ok: true; value: T }
  | { ok: false; code: AssessmentServiceErrorCode; message: string };

export type AssessmentServiceDependencies = {
  repository: AssessmentStartRepository;
  now?: () => string;
  createId?: () => string;
};

export type AssessmentSubmissionDependencies = {
  repository: AssessmentSubmissionRepository;
  now?: () => string;
};

const MAXIMUM_ATTEMPTS = 5;

/**
 * Starts the next attempt against an exact published assessment version.
 * Attempt numbering is continuous across versions of the same assessment.
 */
export async function startAssessmentAttempt(
  input: StartAssessmentAttemptInput,
  dependencies: AssessmentServiceDependencies,
): Promise<AssessmentServiceResult<AssessmentAttempt>> {
  const learnerId = input.learnerId.trim();
  const assessmentId = input.assessmentId.trim();
  const assessmentVersionId = input.assessmentVersionId.trim();

  if (!learnerId || !assessmentId || !assessmentVersionId) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "Learner, assessment and assessment version IDs are required.",
    };
  }

  const { repository } = dependencies;
  const assessment = await repository.getAssessment(assessmentId);

  if (!assessment) {
    return {
      ok: false,
      code: "ASSESSMENT_NOT_FOUND",
      message: "The requested assessment could not be found.",
    };
  }

  const version = await repository.getAssessmentVersion(assessmentVersionId);

  if (!version) {
    return {
      ok: false,
      code: "VERSION_NOT_FOUND",
      message: "The requested assessment version could not be found.",
    };
  }

  if (version.assessmentId !== assessment.id) {
    return {
      ok: false,
      code: "VERSION_MISMATCH",
      message: "The selected version does not belong to this assessment.",
    };
  }

  if (!canStartAssessmentAttempt(assessment.status, version.status)) {
    return {
      ok: false,
      code: "ASSESSMENT_NOT_AVAILABLE",
      message: "Only published assessments and published versions can be attempted.",
    };
  }

  const previousAttempts = await repository.listLearnerAttempts(
    learnerId,
    assessment.id,
  );

  const orderedAttempts = [...previousAttempts].sort(
    (left, right) => left.attemptNumber - right.attemptNumber,
  );

  if (orderedAttempts.length >= MAXIMUM_ATTEMPTS) {
    return {
      ok: false,
      code: "ATTEMPT_LIMIT_REACHED",
      message: "The maximum of five attempts for this assessment has been reached.",
    };
  }

  const latestAttempt = orderedAttempts.at(-1);

  if (latestAttempt && !latestAttempt.resultReleasedAt) {
    return {
      ok: false,
      code: "PREVIOUS_RESULT_NOT_RELEASED",
      message: "The previous attempt must have its result released before another attempt can begin.",
    };
  }

  const attempt: AssessmentAttempt = {
    id: (dependencies.createId ?? (() => crypto.randomUUID()))(),
    learnerId,
    assessmentVersionId: version.id,
    assessmentKind: assessment.kind,
    attemptNumber: (orderedAttempts.at(-1)?.attemptNumber ?? 0) + 1,
    status: "IN_PROGRESS",
    startedAt: (dependencies.now ?? (() => new Date().toISOString()))(),
    submittedAt: null,
    completedAt: null,
  };

  const validationErrors = validateAssessmentAttempt(attempt);

  if (validationErrors.length > 0) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: validationErrors.join(" "),
    };
  }

  const createdAttempt = await repository.createAttempt(attempt);
  return { ok: true, value: createdAttempt };
}

/**
 * Submits an in-progress assessment attempt.
 *
 * Validates ownership, attempt state, question membership, response types,
 * required responses and practical submission evidence before persistence.
 * The repository must enforce the final status transition atomically.
 */
export async function submitAssessmentAttempt(
  input: SubmitAssessmentAttemptInput,
  dependencies: AssessmentSubmissionDependencies,
): Promise<AssessmentServiceResult<AssessmentAttempt>> {
  const attemptId = input.attemptId.trim();
  const learnerId = input.learnerId.trim();

  if (!attemptId || !learnerId) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "Attempt and learner IDs are required.",
    };
  }

  const { repository } = dependencies;
  const attempt = await repository.getAttempt(attemptId);

  if (!attempt) {
    return {
      ok: false,
      code: "ATTEMPT_NOT_FOUND",
      message: "The assessment attempt could not be found.",
    };
  }

  if (attempt.learnerId !== learnerId) {
    return {
      ok: false,
      code: "NOT_ATTEMPT_OWNER",
      message: "Only the learner who owns this attempt can submit it.",
    };
  }

  const transitionErrors = validateAssessmentAttemptTransition(
    attempt.status,
    "SUBMITTED",
  );

  if (transitionErrors.length > 0) {
    return {
      ok: false,
      code: "ATTEMPT_NOT_IN_PROGRESS",
      message: transitionErrors.join(" "),
    };
  }

  const questions = await repository.listQuestions(
    attempt.assessmentVersionId,
  );
  const responses = await repository.listResponses(attempt.id);

  const questionById = new Map(
    questions.map((question) => [question.id, question]),
  );

  const responseQuestionIds = new Set<string>();
  const invalidResponseReasons: string[] = [];

  for (const response of responses) {
    const question = questionById.get(response.questionId);

    if (
      response.attemptId !== attempt.id ||
      !question ||
      question.assessmentVersionId !== attempt.assessmentVersionId ||
      responseQuestionIds.has(response.questionId)
    ) {
      invalidResponseReasons.push(
        "A response is duplicated or does not belong to this attempt's assessment version.",
      );
      continue;
    }

    responseQuestionIds.add(response.questionId);

    const value = response.response;

    switch (question.questionType) {
      case "SINGLE_CHOICE":
        if (
          typeof value !== "string" ||
          !question.options.some((option) => option.id === value)
        ) {
          invalidResponseReasons.push(
            `Question ${question.id} has an invalid single-choice response.`,
          );
        }
        break;

      case "MULTIPLE_CHOICE":
        if (
          !Array.isArray(value) ||
          value.length === 0 ||
          new Set(value).size !== value.length ||
          value.some(
            (optionId) =>
              !question.options.some((option) => option.id === optionId),
          )
        ) {
          invalidResponseReasons.push(
            `Question ${question.id} has an invalid multiple-choice response.`,
          );
        }
        break;

      case "TRUE_FALSE":
        if (typeof value !== "boolean") {
          invalidResponseReasons.push(
            `Question ${question.id} requires a true or false response.`,
          );
        }
        break;

      case "SHORT_ANSWER":
        if (typeof value !== "string" || !value.trim()) {
          invalidResponseReasons.push(
            `Question ${question.id} requires a written response.`,
          );
        }
        break;
    }
  }

  if (invalidResponseReasons.length > 0) {
    return {
      ok: false,
      code: "INVALID_RESPONSES",
      message: invalidResponseReasons.join(" "),
    };
  }

  const missingRequiredQuestions = questions.filter(
    (question) =>
      question.required && !responseQuestionIds.has(question.id),
  );

  if (missingRequiredQuestions.length > 0) {
    return {
      ok: false,
      code: "MISSING_REQUIRED_RESPONSES",
      message: `${missingRequiredQuestions.length} required question(s) still need responses.`,
    };
  }

  if (attempt.assessmentKind === "PRACTICAL") {
    const practicalSubmission = await repository.getPracticalSubmission(
      attempt.id,
    );

    if (!practicalSubmission) {
      return {
        ok: false,
        code: "PRACTICAL_SUBMISSION_REQUIRED",
        message: "A practical assessment submission is required before submitting this attempt.",
      };
    }

    const practicalErrors = validatePracticalSubmission(
      practicalSubmission,
      attempt,
    );

    if (practicalErrors.length > 0) {
      return {
        ok: false,
        code: "INVALID_RESPONSES",
        message: practicalErrors.join(" "),
      };
    }
  }

  const submittedAt = (dependencies.now ?? (() => new Date().toISOString()))();
  const updatedAttempt = await repository.submitAttempt(
    attempt.id,
    submittedAt,
  );

  if (!updatedAttempt) {
    return {
      ok: false,
      code: "SUBMISSION_CONFLICT",
      message: "The attempt changed before submission could be completed. Refresh and try again.",
    };
  }

  return { ok: true, value: updatedAttempt };
}

/**
 * Automatically marks objective questions for a submitted attempt.
 *
 * Answer keys and marking configurations are retrieved through the
 * trusted repository. Short-answer questions remain pending for
 * authorised human marking.
 *
 * The repository must persist all marks and the attempt transition
 * atomically.
 */
export async function markAssessmentAttempt(
  input: MarkAssessmentAttemptInput,
  dependencies: {
    repository: AssessmentMarkingRepository;
    now?: () => string;
  },
): Promise<AssessmentServiceResult<AssessmentAttempt>> {
  const attemptId = input.attemptId.trim();

  if (!attemptId) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "An attempt ID is required.",
    };
  }

  const {
    repository,
    now = () => new Date().toISOString(),
  } = dependencies;
  const attempt = await repository.getAttempt(attemptId);

  if (!attempt) {
    return {
      ok: false,
      code: "ATTEMPT_NOT_FOUND",
      message: "The assessment attempt could not be found.",
    };
  }

  if (attempt.status !== "SUBMITTED") {
    return {
      ok: false,
      code: "ATTEMPT_NOT_SUBMITTED",
      message: "Only submitted attempts can be automatically marked.",
    };
  }

  const questions = await repository.listQuestions(
    attempt.assessmentVersionId,
  );
  const responses = await repository.listResponses(attempt.id);

  if (
    questions.length === 0 ||
    questions.some(
      (question) =>
        question.assessmentVersionId !== attempt.assessmentVersionId,
    )
  ) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "The assessment questions are empty or inconsistent with the attempt version.",
    };
  }

  const questionById = new Map(
    questions.map((question) => [question.id, question]),
  );
  const responseByQuestionId = new Map<string, AssessmentAttemptResponse>();

  for (const response of responses) {
    if (
      response.attemptId !== attempt.id ||
      !questionById.has(response.questionId) ||
      responseByQuestionId.has(response.questionId)
    ) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: "A response is duplicated or does not belong to this attempt.",
      };
    }

    responseByQuestionId.set(response.questionId, response);
  }

  const marks: AssessmentQuestionMark[] = [];

  for (const question of questions) {
    if (!question.id.trim() || !Number.isFinite(question.points) || question.points <= 0) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: `Question ${question.id} has invalid marking data.`,
      };
    }

    const configuration = await repository.getMarkingConfiguration(
      question.id,
    );

    if (!configuration) {
      return {
        ok: false,
        code: "MARKING_CONFIGURATION_NOT_FOUND",
        message: `The marking configuration for question ${question.id} could not be found.`,
      };
    }

    const configurationErrors = validateMarkingConfiguration(
      question,
      configuration,
    );

    if (configurationErrors.length > 0) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: configurationErrors.join(" "),
      };
    }
    const response = responseByQuestionId.get(question.id);

    if (question.required && !response) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: `Required question ${question.id} has no submitted response.`,
      };
    }

    if (
      question.questionType === "SHORT_ANSWER" &&
      response &&
      (typeof response.response !== "string" ||
        response.response.trim().length === 0)
    ) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: `Short-answer question ${question.id} has an invalid response.`,
      };
    }

    if (question.questionType === "SHORT_ANSWER") {
      if (configuration.method !== "MANUAL") {
        return {
          ok: false,
          code: "INVALID_MARKING_DATA",
          message: `Short-answer question ${question.id} must use manual marking.`,
        };
      }

      continue;
    }

    const answerKey = await repository.getAnswerKey(question.id);

    if (!answerKey) {
      return {
        ok: false,
        code: "ANSWER_KEY_NOT_FOUND",
        message: `The protected answer key for question ${question.id} could not be found.`,
      };
    }

    const answerKeyErrors = validateObjectiveAnswerKey(
      question,
      answerKey,
    );

    if (answerKeyErrors.length > 0) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: answerKeyErrors.join(" "),
      };
    }

    if (configuration.method !== "AUTOMATIC") {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: `Objective question ${question.id} must use automatic marking.`,
      };
    }

    if (!response) {
      if (question.required) {
        return {
          ok: false,
          code: "INVALID_MARKING_DATA",
          message: `Required question ${question.id} has no submitted response.`,
        };
      }

      marks.push({
        questionId: question.id,
        pointsEarned: 0,
        maximumPoints: question.points,
        markingMethod: "AUTOMATIC",
        feedback: "No response was submitted.",
      });

      continue;
    }

    const mark = markObjectiveResponse(
      question,
      answerKey,
      response.response,
      configuration,
    );

    if (!mark) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: `Question ${question.id} could not be automatically marked.`,
      };
    }

    marks.push(mark);
  }

  const markingResult = createAssessmentMarkingResult(
    questions,
    marks,
  );

  if (!markingResult) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "The aggregate marking result could not be validated.",
    };
  }

  const nextStatus =
    attempt.assessmentKind === "PRACTICAL" ||
    markingResult.requiresHumanReview
      ? "AWAITING_REVIEW"
      : "AUTO_GRADED";

  const completedAt =
    nextStatus === "AWAITING_REVIEW" ? null : now();

  const updatedAttempt = await repository.saveAutomaticMarking({
    attemptId: attempt.id,
    marks: markingResult.marks,
    result: markingResult,
    nextStatus,
    completedAt,
  });

  if (!updatedAttempt) {
    return {
      ok: false,
      code: "MARKING_CONFLICT",
      message: "The attempt changed before marking could be saved. Refresh and try again.",
    };
  }

  return { ok: true, value: updatedAttempt };
}


/**
 * Trainer review and result-release persistence contracts.
 *
 * Adapters must enforce authorisation and each state transition atomically.
 */
export type AssessmentTrainerReviewRepository = {
  getAttempt(attemptId: string): Promise<AssessmentAttempt | null>;
  listQuestions(assessmentVersionId: string): Promise<AssessmentQuestionDefinition[]>;
  getMarkingResult(attemptId: string): Promise<AssessmentMarkingResult | null>;
  getReview(attemptId: string): Promise<AssessmentAttemptReview | null>;
  saveTrainerReview(input: {
    attemptId: string;
    review: AssessmentAttemptReview;
    marks: AssessmentQuestionMark[];
    markingResult: AssessmentMarkingResult;
    feedback: AssessmentFeedback;
    completedAt: string;
  }): Promise<AssessmentAttempt | null>;
};

export type AssessmentResultReleaseRepository = {
  getAttempt(attemptId: string): Promise<AssessmentAttempt | null>;
  listQuestions(assessmentVersionId: string): Promise<AssessmentQuestionDefinition[]>;
  getMarkingResult(attemptId: string): Promise<AssessmentMarkingResult | null>;
  getReview(attemptId: string): Promise<AssessmentAttemptReview | null>;
  listFeedback(attemptId: string): Promise<AssessmentFeedback[]>;
  releaseResult(
    attemptId: string,
    releasedAt: string,
    result: LearnerAssessmentResult,
  ): Promise<StoredAssessmentAttempt | null>;
};

export type ReviewAssessmentAttemptInput = {
  attemptId: string;
  reviewerId: string;
  decision: AssessmentReviewDecision;
  feedback: string;
  marks: AssessmentQuestionMark[];
};

export type AssessmentReviewDependencies = {
  repository: AssessmentTrainerReviewRepository;
  now?: () => string;
  createId?: () => string;
};

export type ReleaseAssessmentResultInput = {
  attemptId: string;
  /**
   * Required for formal examinations. Practical outcomes are determined
   * by the trainer decision, so the service supplies a neutral internal
   * compatibility threshold for the existing result builder.
   */
  passConfiguration?: AssessmentPassConfiguration;
};

export type AssessmentResultReleaseDependencies = {
  repository: AssessmentResultReleaseRepository;
  now?: () => string;
};

/**
 * Records a trainer's final assessment decision and completes manual marking.
 *
 * This operation does not award competencies. Competency recognition remains
 * subject to the separate Stage 4 authorised evidence-review workflow.
 */
export async function reviewAssessmentAttempt(
  input: ReviewAssessmentAttemptInput,
  dependencies: AssessmentReviewDependencies,
): Promise<AssessmentServiceResult<AssessmentAttempt>> {
  const attemptId = input.attemptId.trim();
  const reviewerId = input.reviewerId.trim();
  const feedbackText = input.feedback.trim();

  if (!attemptId || !reviewerId || !feedbackText) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "Attempt, reviewer, and review feedback are required.",
    };
  }

  const { repository } = dependencies;
  const attempt = await repository.getAttempt(attemptId);

  if (!attempt) {
    return {
      ok: false,
      code: "ATTEMPT_NOT_FOUND",
      message: "The assessment attempt could not be found.",
    };
  }

  if (attempt.status !== "AWAITING_REVIEW") {
    return {
      ok: false,
      code: "ATTEMPT_NOT_SUBMITTED",
      message: "Only attempts awaiting trainer review can be reviewed.",
    };
  }

  if (await repository.getReview(attemptId)) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "A trainer review already exists for this attempt.",
    };
  }

  const questions = await repository.listQuestions(attempt.assessmentVersionId);
  const previousResult = await repository.getMarkingResult(attemptId);

  if (
    questions.length === 0 ||
    questions.some(
      (question) =>
        question.assessmentVersionId !== attempt.assessmentVersionId,
    ) ||
    !previousResult
  ) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "The attempt's questions or initial marking result are unavailable or inconsistent with its version.",
    };
  }

  const existingMarks = [...previousResult.marks];
  const manualQuestions = questions.filter(
    (question) => question.questionType === "SHORT_ANSWER",
  );
  const suppliedManualIds = new Set<string>();

  for (const mark of input.marks) {
    const question = questions.find((item) => item.id === mark.questionId);

    if (
      !question ||
      question.questionType !== "SHORT_ANSWER" ||
      mark.markingMethod !== "MANUAL" ||
      suppliedManualIds.has(mark.questionId)
    ) {
      return {
        ok: false,
        code: "INVALID_MARKING_DATA",
        message: "Trainer marks must uniquely reference manual short-answer questions.",
      };
    }

    suppliedManualIds.add(mark.questionId);
  }

  if (
    manualQuestions.some((question) => !suppliedManualIds.has(question.id))
  ) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "Every manually marked question requires a trainer mark.",
    };
  }

  const automaticIds = new Set(existingMarks.map((mark) => mark.questionId));
  if (input.marks.some((mark) => automaticIds.has(mark.questionId))) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "A trainer mark cannot replace an existing mark in this review operation.",
    };
  }

  const markingResult = createAssessmentMarkingResult(
    questions,
    [...existingMarks, ...input.marks],
  );

  if (!markingResult || markingResult.requiresHumanReview) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "The completed marks failed validation or still require human marking.",
    };
  }

  const now = dependencies.now ?? (() => new Date().toISOString());
  const createId = dependencies.createId ?? (() => crypto.randomUUID());
  const reviewedAt = now();

  const review: AssessmentAttemptReview = {
    id: createId(),
    attemptId,
    reviewerId,
    decision: input.decision,
    feedback: feedbackText,
    reviewedAt,
  };

  if (validateAssessmentReview(review, attempt).length > 0) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "The trainer review did not pass domain validation.",
    };
  }

  const feedback: AssessmentFeedback = {
    id: createId(),
    attemptId,
    source: "TRAINER",
    authorId: reviewerId,
    summary: feedbackText,
    items: [] as AssessmentFeedbackItem[],
    createdAt: reviewedAt,
  };

  if (validateAssessmentFeedback(feedback, attempt, questions).length > 0) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "Trainer feedback did not pass domain validation.",
    };
  }

  const updatedAttempt = await repository.saveTrainerReview({
    attemptId,
    review,
    marks: markingResult.marks,
    markingResult,
    feedback,
    completedAt: reviewedAt,
  });

  if (!updatedAttempt) {
    return {
      ok: false,
      code: "MARKING_CONFLICT",
      message: "The attempt changed before the trainer review could be saved.",
    };
  }

  return { ok: true, value: updatedAttempt };
}

/**
 * Builds and releases the learner-facing result as a separate operation.
 *
 * Formal exam outcomes use the published pass configuration.
 * Practical outcomes use the trainer's final review decision.
 * Releasing a result never awards a competency.
 */
export async function releaseAssessmentResult(
  input: ReleaseAssessmentResultInput,
  dependencies: AssessmentResultReleaseDependencies,
): Promise<AssessmentServiceResult<LearnerAssessmentResult>> {
  const attemptId = input.attemptId.trim();

  if (!attemptId) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "An attempt ID is required.",
    };
  }

  const { repository } = dependencies;
  const attempt = await repository.getAttempt(attemptId);

  if (!attempt) {
    return {
      ok: false,
      code: "ATTEMPT_NOT_FOUND",
      message: "The assessment attempt could not be found.",
    };
  }

  if (attempt.status !== "AUTO_GRADED" && attempt.status !== "REVIEWED") {
    return {
      ok: false,
      code: "ATTEMPT_NOT_SUBMITTED",
      message: "The attempt must be fully marked and reviewed before its result can be released.",
    };
  }

  const questions = await repository.listQuestions(attempt.assessmentVersionId);
  const markingResult = await repository.getMarkingResult(attemptId);
  const review = await repository.getReview(attemptId);
  const feedback = await repository.listFeedback(attemptId);

  if (
    !markingResult ||
    questions.length === 0 ||
    questions.some(
      (question) =>
        question.assessmentVersionId !== attempt.assessmentVersionId,
    )
  ) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "The attempt's validated marking result or questions are unavailable or inconsistent with its version.",
    };
  }

  if (attempt.assessmentKind === "PRACTICAL" && !review) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "A practical assessment requires a trainer decision before release.",
    };
  }

  if (attempt.assessmentKind === "FORMAL_EXAM" && !input.passConfiguration) {
    return {
      ok: false,
      code: "INVALID_INPUT",
      message: "The published formal examination pass configuration is required.",
    };
  }

  const passConfiguration: AssessmentPassConfiguration =
    attempt.assessmentKind === "PRACTICAL"
      ? {
          assessmentVersionId: attempt.assessmentVersionId,
          passPercentage: 0,
        }
      : input.passConfiguration!;

  const result = createLearnerAssessmentResult(
    attempt,
    markingResult,
    passConfiguration,
    feedback,
    questions,
    review,
  );

  if (!result) {
    return {
      ok: false,
      code: "INVALID_MARKING_DATA",
      message: "The learner-facing result could not be validated.",
    };
  }

  const released = await repository.releaseResult(
    attemptId,
    (dependencies.now ?? (() => new Date().toISOString()))(),
    result,
  );

  if (!released) {
    return {
      ok: false,
      code: "MARKING_CONFLICT",
      message: "The result could not be released because the attempt changed or was already released.",
    };
  }

  return { ok: true, value: result };
}
