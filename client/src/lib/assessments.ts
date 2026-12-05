/**
 * Stage 6 — Assessment domain
 *
 * Shared TypeScript contracts and pure validation utilities for formal
 * examinations and practical assessments.
 *
 * This module deliberately has no database or UI dependencies.
 */

export type AssessmentKind = "FORMAL_EXAM" | "PRACTICAL";

export type AssessmentStatus = "DRAFT" | "PUBLISHED" | "ARCHIVED";

export type AssessmentRequirement = "REQUIRED" | "OPTIONAL";

export type AssessmentDefinition = {
  id: string;
  title: string;
  description: string | null;
  kind: AssessmentKind;
  status: AssessmentStatus;
  createdAt: string;
  updatedAt: string;
};

export type AssessmentVersionReference = {
  id: string;
  assessmentId: string;
  versionNumber: number;
};

export type AssessmentVersionCompetencyMapping = {
  id: string;
  assessmentVersionId: string;
  competencyId: string;
  requirement: AssessmentRequirement;
  evidencePurpose: string;
  createdAt: string;
};

/**
 * A mapping always targets an exact assessment version.
 *
 * One assessment version may contribute evidence to multiple competencies.
 * A competency may receive evidence from multiple assessment versions.
 *
 * A mapping describes intended evidence contribution. It does not establish
 * learner completion or competency achievement.
 */
export type AssessmentVersionMappingSet = {
  assessmentVersionId: string;
  mappings: AssessmentVersionCompetencyMapping[];
};

export type AssessmentScore = {
  pointsEarned: number;
  maximumPoints: number;
};

export type AssessmentScoreResult = AssessmentScore & {
  percentage: number;
};

/**
 * Calculates a percentage only when the supplied score is valid.
 *
 * Returns null for invalid values, a zero or negative maximum, or a score
 * outside the permitted range.
 */
export function calculateScorePercentage(
  pointsEarned: number,
  maximumPoints: number,
): number | null {
  if (
    !Number.isFinite(pointsEarned) ||
    !Number.isFinite(maximumPoints) ||
    maximumPoints <= 0 ||
    pointsEarned < 0 ||
    pointsEarned > maximumPoints
  ) {
    return null;
  }

  return Math.round((pointsEarned / maximumPoints) * 10_000) / 100;
}

/**
 * Validates a score and returns a structured result when valid.
 */
export function createAssessmentScoreResult(
  score: AssessmentScore,
): AssessmentScoreResult | null {
  const percentage = calculateScorePercentage(
    score.pointsEarned,
    score.maximumPoints,
  );

  if (percentage === null) {
    return null;
  }

  return {
    ...score,
    percentage,
  };
}

/**
 * Checks that competency mappings target the supplied assessment version
 * and do not contain duplicate competency entries.
 */
export function validateAssessmentVersionMappings(
  mappingSet: AssessmentVersionMappingSet,
): string[] {
  const errors: string[] = [];
  const seenCompetencyIds = new Set<string>();

  if (!mappingSet.assessmentVersionId.trim()) {
    errors.push("An assessment version ID is required.");
  }

  for (const mapping of mappingSet.mappings) {
    if (mapping.assessmentVersionId !== mappingSet.assessmentVersionId) {
      errors.push(
        `Mapping ${mapping.id} does not belong to the specified assessment version.`,
      );
    }

    if (!mapping.competencyId.trim()) {
      errors.push(`Mapping ${mapping.id} has no competency ID.`);
      continue;
    }

    if (seenCompetencyIds.has(mapping.competencyId)) {
      errors.push(
        `Competency ${mapping.competencyId} is mapped more than once to this assessment version.`,
      );
    }

    seenCompetencyIds.add(mapping.competencyId);

    if (!mapping.evidencePurpose.trim()) {
      errors.push(
        `Mapping ${mapping.id} must describe its evidence contribution.`,
      );
    }
  }

  return errors;
}

/**
 * Assessment versions have their own lifecycle, separate from the
 * overall assessment definition.
 */
export type AssessmentVersionStatus =
  | "DRAFT"
  | "PUBLISHED"
  | "ARCHIVED";

export type AssessmentVersion = AssessmentVersionReference & {
  status: AssessmentVersionStatus;
};

/**
 * Only draft versions may be edited.
 *
 * Published and archived versions are immutable so historical attempts
 * remain tied to the exact content originally presented to learners.
 */
export function canEditAssessmentVersion(
  status: AssessmentVersionStatus,
): boolean {
  return status === "DRAFT";
}

/**
 * New attempts require both an active published assessment and a
 * published version.
 */
export function canStartAssessmentAttempt(
  assessmentStatus: AssessmentStatus,
  versionStatus: AssessmentVersionStatus,
): boolean {
  return (
    assessmentStatus === "PUBLISHED" &&
    versionStatus === "PUBLISHED"
  );
}

/**
 * Valid lifecycle transitions:
 *
 * DRAFT -> PUBLISHED
 * DRAFT -> ARCHIVED
 * PUBLISHED -> ARCHIVED
 *
 * ARCHIVED is terminal. Returning to an earlier state is not permitted.
 */
export function canTransitionAssessmentVersion(
  currentStatus: AssessmentVersionStatus,
  nextStatus: AssessmentVersionStatus,
): boolean {
  if (currentStatus === nextStatus) {
    return true;
  }

  if (currentStatus === "DRAFT") {
    return nextStatus === "PUBLISHED" || nextStatus === "ARCHIVED";
  }

  if (currentStatus === "PUBLISHED") {
    return nextStatus === "ARCHIVED";
  }

  return false;
}

/**
 * Validates a proposed assessment version transition.
 */
export function validateAssessmentVersionTransition(
  currentStatus: AssessmentVersionStatus,
  nextStatus: AssessmentVersionStatus,
): string[] {
  if (canTransitionAssessmentVersion(currentStatus, nextStatus)) {
    return [];
  }

  return [
    `An assessment version cannot transition from ${currentStatus} to ${nextStatus}.`,
  ];
}

/**
 * Determines the next sequential version number.
 *
 * Returns null if the supplied history contains invalid or duplicate
 * version numbers.
 */
export function getNextAssessmentVersionNumber(
  existingVersionNumbers: number[],
): number | null {
  const seen = new Set<number>();

  for (const versionNumber of existingVersionNumbers) {
    if (
      !Number.isInteger(versionNumber) ||
      versionNumber < 1 ||
      seen.has(versionNumber)
    ) {
      return null;
    }

    seen.add(versionNumber);
  }

  return existingVersionNumbers.length === 0
    ? 1
    : Math.max(...existingVersionNumbers) + 1;
}

/**
 * Assessment content delivered to learners.
 *
 * Correct answers and marking guidance are deliberately excluded.
 */
export type AssessmentQuestionType =
  | "SINGLE_CHOICE"
  | "MULTIPLE_CHOICE"
  | "TRUE_FALSE"
  | "SHORT_ANSWER";

export type AssessmentQuestionOption = {
  id: string;
  text: string;
  booleanValue?: boolean;
};

export type AssessmentQuestionDefinition = {
  id: string;
  assessmentVersionId: string;
  questionType: AssessmentQuestionType;
  prompt: string;
  options: AssessmentQuestionOption[];
  points: number;
  position: number;
  required: boolean;
};

/**
 * Protected marking information.
 *
 * This must remain in trusted assessment/marking services and must not
 * be included in learner-facing assessment responses.
 */
export type AssessmentQuestionAnswerKey = {
  questionId: string;
  correctOptionIds?: string[];
  explanation?: string;
};

/**
 * Practical assessment task content.
 */
export type PracticalAssessmentTask = {
  id: string;
  assessmentVersionId: string;
  title: string;
  instructions: string;
  expectedDeliverables: string[];
  position: number;
  required: boolean;
};

/**
 * Learner responses support objective answers and written responses.
 */
export type AssessmentResponseValue =
  | string
  | string[]
  | boolean;

export type AssessmentAttemptResponse = {
  id: string;
  attemptId: string;
  questionId: string;
  response: AssessmentResponseValue;
  savedAt: string;
};

/**
 * Practical submissions are separate from examination answers.
 * Evidence references may point to approved internal evidence storage.
 */
export type PracticalAssessmentSubmission = {
  id: string;
  attemptId: string;
  submissionDescription: string;
  evidenceReference: string | null;
  submittedAt: string;
};

/**
 * Attempt lifecycle.
 *
 * IN_PROGRESS -> SUBMITTED
 * SUBMITTED -> AUTO_GRADED
 * SUBMITTED -> AWAITING_REVIEW
 * AWAITING_REVIEW -> REVIEWED
 */
export type AssessmentAttemptStatus =
  | "IN_PROGRESS"
  | "SUBMITTED"
  | "AUTO_GRADED"
  | "AWAITING_REVIEW"
  | "REVIEWED";

export type AssessmentAttempt = {
  id: string;
  learnerId: string;
  assessmentVersionId: string;
  assessmentKind: AssessmentKind;
  attemptNumber: number;
  status: AssessmentAttemptStatus;
  startedAt: string;
  submittedAt: string | null;
  completedAt: string | null;
};

/**
 * Assessment-level review outcome.
 *
 * This is not a competency achievement decision.
 * Competency recognition remains subject to the existing Stage 4
 * authorised evidence-review workflow.
 */
export type AssessmentReviewDecision =
  | "PASSED"
  | "NOT_PASSED"
  | "NEEDS_REVISION";

export type AssessmentAttemptReview = {
  id: string;
  attemptId: string;
  reviewerId: string;
  decision: AssessmentReviewDecision;
  feedback: string;
  reviewedAt: string;
};

/**
 * A score is optional because some practical assessments require
 * qualitative human review rather than a numerical mark.
 */
export type AssessmentAttemptResult = {
  id: string;
  attemptId: string;
  score: AssessmentScoreResult | null;
  feedback: string | null;
  gradedAt: string;
};

/**
 * Valid assessment attempt transitions.
 */
export function canTransitionAssessmentAttempt(
  currentStatus: AssessmentAttemptStatus,
  nextStatus: AssessmentAttemptStatus,
): boolean {
  if (currentStatus === nextStatus) {
    return true;
  }

  switch (currentStatus) {
    case "IN_PROGRESS":
      return nextStatus === "SUBMITTED";

    case "SUBMITTED":
      return (
        nextStatus === "AUTO_GRADED" ||
        nextStatus === "AWAITING_REVIEW"
      );

    case "AWAITING_REVIEW":
      return nextStatus === "REVIEWED";

    case "AUTO_GRADED":
    case "REVIEWED":
      return false;
  }
}

/**
 * Validates an attempted transition.
 */
export function validateAssessmentAttemptTransition(
  currentStatus: AssessmentAttemptStatus,
  nextStatus: AssessmentAttemptStatus,
): string[] {
  if (canTransitionAssessmentAttempt(currentStatus, nextStatus)) {
    return [];
  }

  return [
    `An assessment attempt cannot transition from ${currentStatus} to ${nextStatus}.`,
  ];
}

/**
 * Validates the consistency of an assessment attempt.
 */
export function validateAssessmentAttempt(
  attempt: AssessmentAttempt,
): string[] {
  const errors: string[] = [];

  if (!attempt.learnerId.trim()) {
    errors.push("A learner ID is required.");
  }

  if (!attempt.assessmentVersionId.trim()) {
    errors.push("An assessment version ID is required.");
  }

  if (!Number.isInteger(attempt.attemptNumber) || attempt.attemptNumber < 1) {
    errors.push("Attempt number must be a positive integer.");
  }

  if (!attempt.startedAt.trim()) {
    errors.push("An attempt must have a start timestamp.");
  }

  if (
    attempt.status !== "IN_PROGRESS" &&
    !attempt.submittedAt
  ) {
    errors.push("A submitted attempt must have a submission timestamp.");
  }

  if (
    attempt.status === "REVIEWED" &&
    !attempt.completedAt
  ) {
    errors.push("A reviewed attempt must have a completion timestamp.");
  }

  return errors;
}

/**
 * Ensures a practical submission belongs to the same attempt
 * referenced by the assessment workflow.
 */
export function validatePracticalSubmission(
  submission: PracticalAssessmentSubmission,
  attempt: AssessmentAttempt,
): string[] {
  const errors: string[] = [];

  if (attempt.assessmentKind !== "PRACTICAL") {
    errors.push("Practical submissions require a practical assessment attempt.");
  }

  if (submission.attemptId !== attempt.id) {
    errors.push("The submission does not belong to the supplied attempt.");
  }

  if (!submission.submissionDescription.trim() &&
      !submission.evidenceReference?.trim()) {
    errors.push("A submission description or evidence reference is required.");
  }

  if (!submission.submittedAt.trim()) {
    errors.push("A submission timestamp is required.");
  }

  return errors;
}

/**
 * Validates assessment review records.
 *
 * Applies to practical assessments and formal assessments
 * that require manual marking. Reviewer authorisation must
 * still be enforced by the trusted backend.
 */
export function validateAssessmentReview(
  review: AssessmentAttemptReview,
  attempt: AssessmentAttempt,
): string[] {
  const errors: string[] = [];

  if (attempt.id !== review.attemptId) {
    errors.push("The review does not belong to the supplied attempt.");
  }

  if (attempt.status !== "AWAITING_REVIEW") {
    errors.push("Only attempts awaiting review can receive a review decision.");
  }

  if (!review.reviewerId.trim()) {
    errors.push("A reviewer ID is required.");
  }

  if (!review.feedback.trim()) {
    errors.push("Review feedback is required.");
  }

  if (!review.reviewedAt.trim()) {
    errors.push("A review timestamp is required.");
  }

  return errors;
}

/**
 * Stage 6 — Assessment marking contracts.
 *
 * These contracts separate automatic marking from human marking.
 * Answer keys and marking guidance must remain in trusted services.
 */

export type AssessmentMarkingMethod =
  | "AUTOMATIC"
  | "MANUAL";

export type AssessmentMarkingConfiguration = {
  questionId: string;
  method: AssessmentMarkingMethod;
  allowPartialCredit: boolean;
};

export type AssessmentQuestionMark = {
  questionId: string;
  pointsEarned: number;
  maximumPoints: number;
  markingMethod: AssessmentMarkingMethod;
  feedback: string | null;
};

export type AssessmentMarkingResult = {
  marks: AssessmentQuestionMark[];
  totalPointsEarned: number;
  totalMaximumPoints: number;
  percentage: number | null;
  requiresHumanReview: boolean;
};

/**
 * Determines whether a question can be automatically marked.
 */
export function canAutomaticallyMarkQuestion(
  questionType: AssessmentQuestionType,
): boolean {
  return questionType !== "SHORT_ANSWER";
}

/**
 * Validates marking configuration against its question.
 */
export function validateMarkingConfiguration(
  question: AssessmentQuestionDefinition,
  configuration: AssessmentMarkingConfiguration,
): string[] {
  const errors: string[] = [];

  if (configuration.questionId !== question.id) {
    errors.push("The marking configuration does not belong to this question.");
  }

  if (
    configuration.method === "AUTOMATIC" &&
    !canAutomaticallyMarkQuestion(question.questionType)
  ) {
    errors.push("Short-answer questions require human marking.");
  }

  if (
    configuration.allowPartialCredit &&
    question.questionType !== "MULTIPLE_CHOICE"
  ) {
    errors.push("Partial credit is only supported for multiple-choice questions.");
  }

  if (!Number.isFinite(question.points) || question.points <= 0) {
    errors.push("Question points must be greater than zero.");
  }

  return errors;
}


/**
 * Compares two arrays as sets, ignoring order and duplicate entries.
 */
function haveSameValues(
  first: string[],
  second: string[],
): boolean {
  const firstSet = new Set(first);
  const secondSet = new Set(second);

  return (
    firstSet.size === secondSet.size &&
    [...firstSet].every((value) => secondSet.has(value))
  );
}

/**
 * Validates an objective answer key against its question.
 */
export function validateObjectiveAnswerKey(
  question: AssessmentQuestionDefinition,
  answerKey: AssessmentQuestionAnswerKey,
): string[] {
  const errors: string[] = [];

  if (answerKey.questionId !== question.id) {
    errors.push("The answer key does not belong to this question.");
  }

  const correctOptionIds = answerKey.correctOptionIds ?? [];

  // Short-answer questions are assessed without selectable options.
  if (question.questionType === "SHORT_ANSWER") {
    if (question.options.length > 0 || correctOptionIds.length > 0) {
      errors.push(
        "A short-answer questions cannot contain selectable options or correct option IDs.",
      );
    }

    return errors;
  }

  // Validate the option definitions before validating the answer key.
  const optionIds = question.options.map((option) => option.id);

  if (optionIds.some((id) => id.trim().length === 0)) {
    errors.push("Every option must have a non-empty option ID.");
  }

  if (optionIds.some((id) => id !== id.trim())) {
    errors.push("Option IDs cannot contain leading or trailing whitespace.");
  }

  if (new Set(optionIds).size !== optionIds.length) {
    errors.push("The question contains duplicate option IDs.");
  }

  if (
    question.options.some(
      (option) => typeof option.text !== "string" || option.text.trim().length === 0,
    )
  ) {
    errors.push("Every option must have non-empty display text.");
  }

  if (question.options.length < 2) {
    errors.push("An objective question must have at least two options.");
  }

  if (question.questionType === "TRUE_FALSE") {
    const booleanValues = question.options.map(
      (option) => option.booleanValue,
    );

    if (
      question.options.length !== 2 ||
      booleanValues.filter((value) => value === true).length !== 1 ||
      booleanValues.filter((value) => value === false).length !== 1
    ) {
      errors.push(
        "A true/false question must have exactly one true option and one false option.",
      );
    }
  }

  const availableOptionIds = new Set(optionIds);

  if (correctOptionIds.length === 0) {
    errors.push("At least one correct option is required.");
  }

  if (new Set(correctOptionIds).size !== correctOptionIds.length) {
    errors.push("The answer key contains duplicate correct options.");
  }

  for (const optionId of correctOptionIds) {
    if (
      typeof optionId !== "string" ||
      optionId.trim().length === 0 ||
      !availableOptionIds.has(optionId.trim())
    ) {
      errors.push(`Correct option ${optionId} does not exist in the question.`);
    }
  }

  if (
    (question.questionType === "SINGLE_CHOICE" ||
      question.questionType === "TRUE_FALSE") &&
    correctOptionIds.length !== 1
  ) {
    errors.push("This question type must have exactly one correct option.");
  }

  return errors;
}

/**
 * Automatically marks an objective assessment response.
 *
 * Returns null when the question requires human marking or when
 * the supplied answer/key configuration is invalid.
 */
export function markObjectiveResponse(
  question: AssessmentQuestionDefinition,
  answerKey: AssessmentQuestionAnswerKey,
  response: AssessmentResponseValue,
  configuration: AssessmentMarkingConfiguration,
): AssessmentQuestionMark | null {
  if (
    validateObjectiveAnswerKey(question, answerKey).length > 0 ||
    validateMarkingConfiguration(question, configuration).length > 0 ||
    configuration.method !== "AUTOMATIC" ||
    question.questionType === "SHORT_ANSWER"
  ) {
    return null;
  }

  let selectedOptionIds: string[];

  if (question.questionType === "TRUE_FALSE") {
    if (typeof response !== "boolean") {
      return null;
    }

    const matchingOption = question.options.find(
      (option) => option.booleanValue === response,
    );

    if (!matchingOption) {
      return null;
    }

    selectedOptionIds = [matchingOption.id];
  } else if (question.questionType === "SINGLE_CHOICE") {
    if (typeof response !== "string") {
      return null;
    }

    selectedOptionIds = [response];
  } else {
    if (
      !Array.isArray(response) ||
      response.some((value) => typeof value !== "string")
    ) {
      return null;
    }

    selectedOptionIds = response;
  }

  const correctOptionIds = answerKey.correctOptionIds ?? [];

  if (
    selectedOptionIds.some(
      (optionId) => !question.options.some((option) => option.id === optionId),
    )
  ) {
    return null;
  }

  const correct = haveSameValues(selectedOptionIds, correctOptionIds);

  let pointsEarned = 0;

  if (correct) {
    pointsEarned = question.points;
  } else if (
    question.questionType === "MULTIPLE_CHOICE" &&
    configuration.allowPartialCredit
  ) {
    const selected = new Set(selectedOptionIds);
    const correctSet = new Set(correctOptionIds);

    const correctSelections = [...selected].filter(
      (optionId) => correctSet.has(optionId),
    ).length;

    const incorrectSelections = [...selected].filter(
      (optionId) => !correctSet.has(optionId),
    ).length;

    const fraction = Math.max(
      0,
      (correctSelections - incorrectSelections) / correctSet.size,
    );

    pointsEarned = Math.round(question.points * fraction * 100) / 100;
  }

  return {
    questionId: question.id,
    pointsEarned,
    maximumPoints: question.points,
    markingMethod: "AUTOMATIC",
    feedback: correct ? "Correct answer." : "Answer requires correction.",
  };
}

/**
 * Aggregates question marks into an assessment-level result.
 *
 * Unanswered objective questions receive zero marks.
 * Unmarked short-answer questions remain pending human review.
 * A final percentage is withheld until all questions are marked.
 *
 * Returns null if the supplied questions or marks are inconsistent.
 */
export function createAssessmentMarkingResult(
  questions: AssessmentQuestionDefinition[],
  suppliedMarks: AssessmentQuestionMark[],
): AssessmentMarkingResult | null {
  if (questions.length === 0) {
    return null;
  }

  const questionById = new Map<string, AssessmentQuestionDefinition>();

  for (const question of questions) {
    if (
      !question.id.trim() ||
      !Number.isFinite(question.points) ||
      question.points <= 0 ||
      questionById.has(question.id)
    ) {
      return null;
    }

    questionById.set(question.id, question);
  }

  const marksByQuestionId = new Map<string, AssessmentQuestionMark>();

  for (const mark of suppliedMarks) {
    const question = questionById.get(mark.questionId);

    if (
      !question ||
      marksByQuestionId.has(mark.questionId) ||
      !Number.isFinite(mark.pointsEarned) ||
      !Number.isFinite(mark.maximumPoints) ||
      mark.pointsEarned < 0 ||
      mark.pointsEarned > mark.maximumPoints ||
      mark.maximumPoints !== question.points
    ) {
      return null;
    }

    const expectedMethod = canAutomaticallyMarkQuestion(
      question.questionType,
    )
      ? "AUTOMATIC"
      : "MANUAL";

    if (mark.markingMethod !== expectedMethod) {
      return null;
    }

    marksByQuestionId.set(mark.questionId, mark);
  }

  const marks: AssessmentQuestionMark[] = [];
  let totalPointsEarned = 0;
  let totalMaximumPoints = 0;
  let requiresHumanReview = false;

  for (const question of questions) {
    const existingMark = marksByQuestionId.get(question.id);

    totalMaximumPoints += question.points;

    if (existingMark) {
      marks.push(existingMark);
      totalPointsEarned += existingMark.pointsEarned;
      continue;
    }

    if (!canAutomaticallyMarkQuestion(question.questionType)) {
      requiresHumanReview = true;
      continue;
    }

    const unansweredMark: AssessmentQuestionMark = {
      questionId: question.id,
      pointsEarned: 0,
      maximumPoints: question.points,
      markingMethod: "AUTOMATIC",
      feedback: "No response was submitted.",
    };

    marks.push(unansweredMark);
  }

  const percentage = requiresHumanReview
    ? null
    : calculateScorePercentage(
        totalPointsEarned,
        totalMaximumPoints,
      );

  return {
    marks,
    totalPointsEarned,
    totalMaximumPoints,
    percentage,
    requiresHumanReview,
  };
}


/**
 * Assessment-level pass configuration.
 *
 * This configuration belongs to an exact assessment version.
 * It does not determine competency achievement.
 */
export type AssessmentPassConfiguration = {
  assessmentVersionId: string;
  passPercentage: number;
};

/**
 * Assessment-level outcome.
 *
 * A passed assessment is not equivalent to an achieved competency.
 */
export type AssessmentPassOutcome =
  | "PASSED"
  | "NOT_PASSED"
  | "NEEDS_REVISION"
  | "PENDING_REVIEW";

/**
 * Validates the pass threshold configuration.
 */
export function validateAssessmentPassConfiguration(
  configuration: AssessmentPassConfiguration,
): string[] {
  const errors: string[] = [];

  if (!configuration.assessmentVersionId.trim()) {
    errors.push("An assessment version ID is required.");
  }

  if (
    !Number.isFinite(configuration.passPercentage) ||
    configuration.passPercentage < 0 ||
    configuration.passPercentage > 100
  ) {
    errors.push("The pass percentage must be between 0 and 100.");
  }

  return errors;
}

/**
 * Determines the assessment outcome from a completed marking result.
 *
 * No pass/fail decision is made while human marking is outstanding
 * or when the aggregate percentage is unavailable.
 */
export function determineAssessmentPassOutcome(
  result: AssessmentMarkingResult,
  configuration: AssessmentPassConfiguration,
): AssessmentPassOutcome {
  if (
    validateAssessmentPassConfiguration(configuration).length > 0 ||
    result.requiresHumanReview ||
    result.percentage === null
  ) {
    return "PENDING_REVIEW";
  }

  return result.percentage >= configuration.passPercentage
    ? "PASSED"
    : "NOT_PASSED";
}

/**
 * Checks that an aggregate marking result is consistent with
 * the questions and individual marks from which it was produced.
 *
 * This is a domain-level integrity check, not a replacement for
 * trusted backend validation.
 */
export function validateAssessmentMarkingResult(
  questions: AssessmentQuestionDefinition[],
  result: AssessmentMarkingResult,
): string[] {
  const errors: string[] = [];

  if (questions.length === 0) {
    return ["An assessment must contain at least one question."];
  }

  const questionById = new Map<string, AssessmentQuestionDefinition>();

  for (const question of questions) {
    if (
      !question.id.trim() ||
      !Number.isFinite(question.points) ||
      question.points <= 0 ||
      questionById.has(question.id)
    ) {
      errors.push("The assessment contains an invalid or duplicate question.");
      continue;
    }

    questionById.set(question.id, question);
  }

  const seenMarkIds = new Set<string>();
  let calculatedEarned = 0;
  let calculatedMaximum = 0;
  let missingManualMark = false;

  for (const mark of result.marks) {
    const question = questionById.get(mark.questionId);

    if (!question) {
      errors.push(`Mark ${mark.questionId} does not belong to this assessment.`);
      continue;
    }

    if (seenMarkIds.has(mark.questionId)) {
      errors.push(`Question ${mark.questionId} has duplicate marks.`);
      continue;
    }

    seenMarkIds.add(mark.questionId);

    if (
      !Number.isFinite(mark.pointsEarned) ||
      !Number.isFinite(mark.maximumPoints) ||
      mark.pointsEarned < 0 ||
      mark.pointsEarned > question.points ||
      mark.maximumPoints !== question.points
    ) {
      errors.push(`Question ${mark.questionId} has invalid marks.`);
      continue;
    }

    const expectedMethod = canAutomaticallyMarkQuestion(
      question.questionType,
    )
      ? "AUTOMATIC"
      : "MANUAL";

    if (mark.markingMethod !== expectedMethod) {
      errors.push(`Question ${mark.questionId} has an invalid marking method.`);
    }

    calculatedEarned += mark.pointsEarned;
  }

  for (const question of questions) {
    calculatedMaximum += question.points;

    if (!seenMarkIds.has(question.id)) {
      if (canAutomaticallyMarkQuestion(question.questionType)) {
        errors.push(
          `Objective question ${question.id} is missing its automatic mark.`,
        );
      } else {
        missingManualMark = true;
      }
    }
  }

  if (Math.abs(result.totalPointsEarned - calculatedEarned) > 0.001) {
    errors.push("The aggregate earned score does not match the individual marks.");
  }

  if (Math.abs(result.totalMaximumPoints - calculatedMaximum) > 0.001) {
    errors.push("The aggregate maximum score does not match the assessment.");
  }

  if (result.requiresHumanReview !== missingManualMark) {
    errors.push("The human-review status does not match the outstanding marks.");
  }

  if (missingManualMark && result.percentage !== null) {
    errors.push("A final percentage cannot be reported before all manual marking is complete.");
  }

  if (!missingManualMark) {
    const expectedPercentage = calculateScorePercentage(
      calculatedEarned,
      calculatedMaximum,
    );

    if (
      expectedPercentage === null ||
      result.percentage === null ||
      Math.abs(result.percentage - expectedPercentage) > 0.01
    ) {
      errors.push("The reported percentage does not match the aggregate score.");
    }
  }

  return errors;
}


/**
 * Assessment feedback may be generated automatically or
 * provided by an authorised human reviewer.
 */
export type AssessmentFeedbackSource =
  | "AUTOMATED"
  | "TRAINER"
  | "SYSTEM";

export type AssessmentFeedbackCategory =
  | "STRENGTH"
  | "IMPROVEMENT"
  | "GENERAL";

export type AssessmentFeedbackItem = {
  id: string;
  category: AssessmentFeedbackCategory;
  message: string;
  questionId: string | null;
};

export type AssessmentFeedback = {
  id: string;
  attemptId: string;
  source: AssessmentFeedbackSource;
  authorId: string | null;
  summary: string;
  items: AssessmentFeedbackItem[];
  createdAt: string;
};

/**
 * Validates an assessment feedback record.
 *
 * Trainer identity and permissions must be verified by the
 * trusted backend, not by this client-side validation.
 */
export function validateAssessmentFeedback(
  feedback: AssessmentFeedback,
  attempt: AssessmentAttempt,
  questions: AssessmentQuestionDefinition[],
): string[] {
  const errors: string[] = [];
  const questionIds = new Set(questions.map((question) => question.id));
  const feedbackIds = new Set<string>();

  if (feedback.attemptId !== attempt.id) {
    errors.push("Feedback does not belong to the supplied attempt.");
  }

  if (!feedback.id.trim()) {
    errors.push("A feedback ID is required.");
  }

  if (!feedback.summary.trim() && feedback.items.length === 0) {
    errors.push("Feedback must include a summary or at least one feedback item.");
  }

  if (!feedback.createdAt.trim()) {
    errors.push("A feedback creation timestamp is required.");
  }

  if (feedback.source === "TRAINER" && !feedback.authorId?.trim()) {
    errors.push("Trainer feedback must identify its author.");
  }

  if (feedback.source !== "TRAINER" && feedback.authorId !== null) {
    errors.push("Automated and system feedback must not identify a human author.");
  }

  for (const item of feedback.items) {
    if (!item.id.trim()) {
      errors.push("Every feedback item requires an ID.");
    } else if (feedbackIds.has(item.id)) {
      errors.push(`Feedback item ${item.id} is duplicated.`);
    }

    feedbackIds.add(item.id);

    if (!item.message.trim()) {
      errors.push(`Feedback item ${item.id} has no message.`);
    }

    if (
      item.questionId !== null &&
      !questionIds.has(item.questionId)
    ) {
      errors.push(
        `Feedback item ${item.id} references a question outside this assessment.`,
      );
    }
  }

  return errors;
}


/**
 * Safe learner-facing representation of an assessment result.
 *
 * Deliberately excludes:
 * - Correct answer keys
 * - Protected marking explanations
 * - Internal reviewer permissions
 * - Private assessment configuration
 */
export type LearnerAssessmentResult = {
  attemptId: string;
  assessmentVersionId: string;
  attemptStatus: AssessmentAttemptStatus;
  outcome: AssessmentPassOutcome;
  scorePercentage: number | null;
  pointsEarned: number;
  maximumPoints: number;
  feedback: AssessmentFeedback[];
  completedAt: string | null;
  requiresHumanReview: boolean;
  reviewDecision: AssessmentReviewDecision | null;
};

/**
 * Builds a learner-facing result from validated assessment records.
 *
 * Returns null when the attempt, marking result or feedback is
 * inconsistent with the supplied assessment.
 */
export function createLearnerAssessmentResult(
  attempt: AssessmentAttempt,
  markingResult: AssessmentMarkingResult,
  passConfiguration: AssessmentPassConfiguration,
  feedback: AssessmentFeedback[],
  questions: AssessmentQuestionDefinition[],
  review: AssessmentAttemptReview | null = null,
): LearnerAssessmentResult | null {
  if (
    !attempt.id.trim() ||
    !attempt.assessmentVersionId.trim() ||
    !["AUTO_GRADED", "REVIEWED"].includes(attempt.status) ||
    !questions.every(
      (question) =>
        question.assessmentVersionId === attempt.assessmentVersionId,
    )
  ) {
    return null;
  }

  if (
    attempt.status === "REVIEWED" &&
    (!review ||
    validateAssessmentReview(review, {
      ...attempt,
      status: "AWAITING_REVIEW",
    }).length > 0)
  ) {
    return null;
  }

  if (attempt.status !== "REVIEWED" && review !== null) {
    return null;
  }

  if (
    validateAssessmentMarkingResult(questions, markingResult).length > 0 ||
    feedback.some(
      (item) =>
        validateAssessmentFeedback(item, attempt, questions).length > 0,
    ) ||
    feedback.some(
      (item) => item.source === "TRAINER" && attempt.status !== "REVIEWED",
    )
  ) {
    return null;
  }

  if (
    passConfiguration.assessmentVersionId !== attempt.assessmentVersionId ||
    validateAssessmentPassConfiguration(passConfiguration).length > 0
  ) {
    return null;
  }

  const scoreOutcome = determineAssessmentPassOutcome(
    markingResult,
    passConfiguration,
  );

  const outcome =
    attempt.assessmentKind === "PRACTICAL"
      ? review?.decision ?? "PENDING_REVIEW"
      : scoreOutcome;

  return {
    attemptId: attempt.id,
    assessmentVersionId: attempt.assessmentVersionId,
    attemptStatus: attempt.status,
    outcome,
    scorePercentage: markingResult.percentage,
    pointsEarned: markingResult.totalPointsEarned,
    maximumPoints: markingResult.totalMaximumPoints,
    feedback,
    completedAt: attempt.completedAt,
    requiresHumanReview: markingResult.requiresHumanReview,
    reviewDecision: review?.decision ?? null,
  };
}
