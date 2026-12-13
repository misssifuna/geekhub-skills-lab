import test from "node:test";
import assert from "node:assert/strict";

import {
  startAssessmentAttempt,
  submitAssessmentAttempt,
  markAssessmentAttempt,
  reviewAssessmentAttempt,
  releaseAssessmentResult,
} from "./assessment-service.ts";

const assessment = {
  id: "assessment-1",
  title: "Python Fundamentals",
  description: null,
  kind: "FORMAL_EXAM",
  status: "PUBLISHED",
  createdAt: "2026-12-01T08:00:00.000Z",
  updatedAt: "2026-12-01T08:00:00.000Z",
};

const version = {
  id: "version-1",
  assessmentId: "assessment-1",
  versionNumber: 1,
  status: "PUBLISHED",
};

function makeRepository({
  assessmentRecord = assessment,
  versionRecord = version,
  attempts = [],
} = {}) {
  const created = [];

  return {
    created,
    getAssessment: async () => assessmentRecord,
    getAssessmentVersion: async () => versionRecord,
    listLearnerAttempts: async () => attempts,
    createAttempt: async (attempt) => {
      created.push(attempt);
      return attempt;
    },
  };
}

function makeDependencies(repository) {
  return {
    repository,
    now: () => "2026-12-02T10:00:00.000Z",
    createId: () => "attempt-new",
  };
}

function previousAttempt(number, resultReleasedAt) {
  return {
    id: `attempt-${number}`,
    learnerId: "learner-1",
    assessmentVersionId: "version-1",
    assessmentKind: "FORMAL_EXAM",
    attemptNumber: number,
    status: "AUTO_GRADED",
    startedAt: "2026-12-01T08:00:00.000Z",
    submittedAt: "2026-12-01T08:30:00.000Z",
    completedAt: "2026-12-01T08:30:00.000Z",
    resultReleasedAt,
  };
}

test("starts the first attempt with the next available attempt number", async () => {
  const repository = makeRepository();

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, true);
  assert.equal(result.value.id, "attempt-new");
  assert.equal(result.value.attemptNumber, 1);
  assert.equal(result.value.status, "IN_PROGRESS");
  assert.equal(result.value.startedAt, "2026-12-02T10:00:00.000Z");
  assert.equal(repository.created.length, 1);
});

test("continues attempt numbering across assessment versions", async () => {
  const repository = makeRepository({
    attempts: [
      previousAttempt(1, "2026-12-01T09:00:00.000Z"),
      previousAttempt(2, "2026-12-01T10:00:00.000Z"),
    ],
  });

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, true);
  assert.equal(result.value.attemptNumber, 3);
});

test("rejects an unpublished assessment", async () => {
  const repository = makeRepository({
    assessmentRecord: { ...assessment, status: "DRAFT" },
  });

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "ASSESSMENT_NOT_AVAILABLE");
  assert.equal(repository.created.length, 0);
});

test("rejects an unpublished assessment version", async () => {
  const repository = makeRepository({
    versionRecord: { ...version, status: "DRAFT" },
  });

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "ASSESSMENT_NOT_AVAILABLE");
  assert.equal(repository.created.length, 0);
});

test("rejects a version belonging to another assessment", async () => {
  const repository = makeRepository({
    versionRecord: { ...version, assessmentId: "assessment-2" },
  });

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "VERSION_MISMATCH");
  assert.equal(repository.created.length, 0);
});

test("requires the previous attempt result to be released", async () => {
  const repository = makeRepository({
    attempts: [previousAttempt(1, null)],
  });

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "PREVIOUS_RESULT_NOT_RELEASED");
  assert.equal(repository.created.length, 0);
});

test("rejects a sixth attempt", async () => {
  const repository = makeRepository({
    attempts: Array.from({ length: 5 }, (_, index) =>
      previousAttempt(index + 1, "2026-12-01T10:00:00.000Z"),
    ),
  });

  const result = await startAssessmentAttempt(
    {
      learnerId: "learner-1",
      assessmentId: "assessment-1",
      assessmentVersionId: "version-1",
    },
    makeDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "ATTEMPT_LIMIT_REACHED");
  assert.equal(repository.created.length, 0);
});

test("submits a valid formal assessment attempt", async () => {
  const repository = makeSubmissionRepository();

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-1" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, true);
  assert.equal(result.value.status, "SUBMITTED");
  assert.equal(result.value.submittedAt, "2026-12-02T10:00:00.000Z");
  assert.equal(repository.submitted.length, 1);
});

test("rejects submission when a required question has no response", async () => {
  const repository = makeSubmissionRepository({ responses: [] });

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-1" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "MISSING_REQUIRED_RESPONSES");
  assert.equal(repository.submitted.length, 0);
});

test("rejects submission by someone other than the attempt owner", async () => {
  const repository = makeSubmissionRepository();

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-2" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "NOT_ATTEMPT_OWNER");
  assert.equal(repository.submitted.length, 0);
});

test("rejects an invalid single-choice response", async () => {
  const repository = makeSubmissionRepository({
    responses: [
      {
        id: "response-1",
        attemptId: "attempt-submit-1",
        questionId: "question-1",
        response: "not-a-valid-option",
        savedAt: "2026-12-02T09:30:00.000Z",
      },
    ],
  });

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-1" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "INVALID_RESPONSES");
  assert.equal(repository.submitted.length, 0);
});

test("accepts false as a valid true-false response", async () => {
  const question = {
    ...requiredQuestion,
    questionType: "TRUE_FALSE",
    options: [
      { id: "true", text: "True", booleanValue: true },
      { id: "false", text: "False", booleanValue: false },
    ],
  };

  const repository = makeSubmissionRepository({
    questions: [question],
    responses: [
      {
        id: "response-1",
        attemptId: "attempt-submit-1",
        questionId: "question-1",
        response: false,
        savedAt: "2026-12-02T09:30:00.000Z",
      },
    ],
  });

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-1" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, true);
  assert.equal(result.value.status, "SUBMITTED");
});

test("rejects a practical attempt without a practical submission", async () => {
  const repository = makeSubmissionRepository({
    attempt: { ...formalAttempt, assessmentKind: "PRACTICAL" },
  });

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-1" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "PRACTICAL_SUBMISSION_REQUIRED");
  assert.equal(repository.submitted.length, 0);
});

test("rejects a submission conflict when the attempt changes concurrently", async () => {
  const repository = makeSubmissionRepository({ updateResult: null });

  repository.submitAttempt = async () => null;

  const result = await submitAssessmentAttempt(
    { attemptId: "attempt-submit-1", learnerId: "learner-1" },
    makeSubmissionDependencies(repository),
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "SUBMISSION_CONFLICT");
});

const formalAttempt = {
  id: "attempt-submit-1",
  learnerId: "learner-1",
  assessmentVersionId: "version-1",
  assessmentKind: "FORMAL_EXAM",
  attemptNumber: 1,
  status: "IN_PROGRESS",
  startedAt: "2026-12-02T09:00:00.000Z",
  submittedAt: null,
  completedAt: null,
};

const requiredQuestion = {
  id: "question-1",
  assessmentVersionId: "version-1",
  questionType: "SINGLE_CHOICE",
  prompt: "Which language are we learning?",
  options: [
    { id: "option-1", text: "Python" },
    { id: "option-2", text: "Java" },
  ],
  points: 5,
  position: 1,
  required: true,
};

function makeSubmissionRepository({
  attempt = formalAttempt,
  questions = [requiredQuestion],
  responses = [
    {
      id: "response-1",
      attemptId: "attempt-submit-1",
      questionId: "question-1",
      response: "option-1",
      savedAt: "2026-12-02T09:30:00.000Z",
    },
  ],
  practicalSubmission = null,
  updateResult = null,
} = {}) {
  const submitted = [];

  return {
    submitted,
    getAttempt: async () => attempt,
    listQuestions: async () => questions,
    listResponses: async () => responses,
    getPracticalSubmission: async () => practicalSubmission,
    submitAttempt: async (attemptId, submittedAt) => {
      submitted.push({ attemptId, submittedAt });

      if (updateResult === null) {
        return { ...attempt, status: "SUBMITTED", submittedAt };
      }

      return updateResult;
    },
  };
}

function makeSubmissionDependencies(repository) {
  return {
    repository,
    now: () => "2026-12-02T10:00:00.000Z",
  };
}

function makeMarkingRepository({
  attempt = {
    ...formalAttempt,
    status: "SUBMITTED",
    submittedAt: "2026-12-02T10:00:00.000Z",
  },
  questions = [requiredQuestion],
  responses = [
    {
      id: "response-1",
      attemptId: "attempt-submit-1",
      questionId: "question-1",
      response: "option-1",
      savedAt: "2026-12-02T09:30:00.000Z",
    },
  ],
  answerKeys = [
    {
      questionId: "question-1",
      correctOptionIds: ["option-1"],
      explanation: "Python is the correct answer.",
    },
  ],
  configurations = [
    {
      questionId: "question-1",
      method: "AUTOMATIC",
      allowPartialCredit: false,
    },
  ],
  updateResult = null,
} = {}) {
  const saved = [];

  return {
    saved,

    async getAttempt() {
      return attempt;
    },

    async listQuestions() {
      return questions;
    },

    async listResponses() {
      return responses;
    },

    async getAnswerKey(questionId) {
      return answerKeys.find((key) => key.questionId === questionId) ?? null;
    },

    async getMarkingConfiguration(questionId) {
      return configurations.find(
        (configuration) => configuration.questionId === questionId,
      ) ?? null;
    },

    async saveAutomaticMarking(input) {
      saved.push(input);

      if (updateResult === null) {
        return {
          ...attempt,
          status: input.nextStatus,
          completedAt: input.completedAt,
        };
      }

      return updateResult;
    },
  };
}

test("automatically marks a submitted objective assessment", async () => {
  const repository = makeMarkingRepository();

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    {
      repository,
      now: () => "2026-12-02T10:05:00.000Z",
    },
  );

  assert.equal(result.ok, true);

  if (!result.ok) return;

  assert.equal(result.value.status, "AUTO_GRADED");
  assert.equal(result.value.completedAt, "2026-12-02T10:05:00.000Z");

  assert.equal(repository.saved.length, 1);
  assert.equal(repository.saved[0].nextStatus, "AUTO_GRADED");
  assert.equal(repository.saved[0].result.totalPointsEarned, 5);
  assert.equal(repository.saved[0].result.totalMaximumPoints, 5);
  assert.equal(repository.saved[0].result.percentage, 100);
  assert.equal(repository.saved[0].result.requiresHumanReview, false);
});

test("sends practical assessments for trainer review even when automatically marked", async () => {
  const repository = makeMarkingRepository({
    attempt: {
      ...formalAttempt,
      assessmentKind: "PRACTICAL",
      status: "SUBMITTED",
    },
  });

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    {
      repository,
      now: () => "2026-12-02T10:05:00.000Z",
    },
  );

  assert.equal(result.ok, true);

  if (!result.ok) return;

  assert.equal(result.value.status, "AWAITING_REVIEW");
  assert.equal(result.value.completedAt, null);
  assert.equal(repository.saved.length, 1);
  assert.equal(repository.saved[0].nextStatus, "AWAITING_REVIEW");
  assert.equal(repository.saved[0].completedAt, null);
  assert.equal(repository.saved[0].result.requiresHumanReview, false);
  assert.equal(repository.saved[0].result.percentage, 100);
});

test("sends short-answer assessments for human review", async () => {
  const shortAnswerQuestion = {
    id: "question-short-1",
    assessmentVersionId: "version-1",
    questionType: "SHORT_ANSWER",
    prompt: "Explain what Python is.",
    options: [],
    points: 10,
    position: 1,
    required: true,
  };

  const repository = makeMarkingRepository({
    questions: [shortAnswerQuestion],
    responses: [
      {
        id: "response-short-1",
        attemptId: "attempt-submit-1",
        questionId: "question-short-1",
        response: "Python is a programming language.",
        savedAt: "2026-12-02T09:30:00.000Z",
      },
    ],
    answerKeys: [
      {
        questionId: "question-short-1",
        explanation: "To be assessed by a trainer.",
      },
    ],
    configurations: [
      {
        questionId: "question-short-1",
        method: "MANUAL",
        allowPartialCredit: false,
      },
    ],
  });

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    {
      repository,
      now: () => "2026-12-02T10:05:00.000Z",
    },
  );

  assert.equal(result.ok, true);

  if (!result.ok) return;

  assert.equal(result.value.status, "AWAITING_REVIEW");
  assert.equal(result.value.completedAt, null);

  assert.equal(repository.saved.length, 1);
  assert.equal(repository.saved[0].nextStatus, "AWAITING_REVIEW");
  assert.equal(repository.saved[0].result.requiresHumanReview, true);
  assert.equal(repository.saved[0].result.percentage, null);
});

test("rejects automatic marking when an answer key is missing", async () => {
  const repository = makeMarkingRepository({
    answerKeys: [],
  });

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    { repository },
  );

  assert.equal(result.ok, false);

  if (result.ok) return;

  assert.equal(result.code, "ANSWER_KEY_NOT_FOUND");
  assert.equal(repository.saved.length, 0);
});

test("rejects a marking conflict when the attempt changes concurrently", async () => {
  const repository = makeMarkingRepository({
    updateResult: null,
  });

  repository.saveAutomaticMarking = async () => null;

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    { repository },
  );

  assert.equal(result.ok, false);

  if (result.ok) return;

  assert.equal(result.code, "MARKING_CONFLICT");
});

test("rejects marking an attempt that has not been submitted", async () => {
  const repository = makeMarkingRepository({
    attempt: formalAttempt,
  });

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    { repository },
  );

  assert.equal(result.ok, false);

  if (result.ok) return;

  assert.equal(result.code, "ATTEMPT_NOT_SUBMITTED");
  assert.equal(repository.saved.length, 0);
});

test("rejects marking when a required short-answer response is missing", async () => {
  const shortAnswerQuestion = {
    id: "question-short-1",
    assessmentVersionId: "version-1",
    questionType: "SHORT_ANSWER",
    prompt: "Explain what Python is.",
    options: [],
    points: 10,
    position: 1,
    required: true,
  };

  const repository = makeMarkingRepository({
    questions: [shortAnswerQuestion],
    responses: [],
    answerKeys: [
      { questionId: "question-short-1" },
    ],
    configurations: [
      {
        questionId: "question-short-1",
        method: "MANUAL",
        allowPartialCredit: false,
      },
    ],
  });

  const result = await markAssessmentAttempt(
    { attemptId: "attempt-submit-1" },
    { repository },
  );

  assert.equal(result.ok, false);

  if (result.ok) return;

  assert.equal(result.code, "INVALID_MARKING_DATA");
  assert.equal(repository.saved.length, 0);
});


function makeReviewAndReleaseRepository({
  attemptKind = "PRACTICAL",
  attemptStatus = "AWAITING_REVIEW",
  initialReview = null,
} = {}) {
  const attempt = {
    id: "attempt-review-1",
    learnerId: "learner-1",
    assessmentVersionId: "version-review-1",
    assessmentKind: attemptKind,
    attemptNumber: 1,
    status: attemptStatus,
    startedAt: "2026-12-03T09:00:00.000Z",
    submittedAt: "2026-12-03T09:30:00.000Z",
    completedAt: attemptStatus === "REVIEWED" ? "2026-12-03T10:00:00.000Z" : null,
  };

  const questions = attemptKind === "PRACTICAL"
    ? [
        {
          id: "practical-q1",
          assessmentVersionId: "version-review-1",
          questionType: "SHORT_ANSWER",
          prompt: "Explain how you verify a prospect.",
          options: [],
          points: 5,
          position: 1,
          required: true,
        },
        {
          id: "practical-q2",
          assessmentVersionId: "version-review-1",
          questionType: "SHORT_ANSWER",
          prompt: "Explain how you record research evidence.",
          options: [],
          points: 5,
          position: 2,
          required: true,
        },
      ]
    : [
        {
          id: "formal-q1",
          assessmentVersionId: "version-review-1",
          questionType: "SINGLE_CHOICE",
          prompt: "Which language are we learning?",
          options: [
            { id: "python", text: "Python" },
            { id: "java", text: "Java" },
          ],
          points: 5,
          position: 1,
          required: true,
        },
      ];

  let markingResult = attemptKind === "PRACTICAL"
    ? {
        marks: [],
        totalPointsEarned: 0,
        totalMaximumPoints: 10,
        percentage: null,
        requiresHumanReview: true,
      }
    : {
        marks: [
          {
            questionId: "formal-q1",
            pointsEarned: 5,
            maximumPoints: 5,
            markingMethod: "AUTOMATIC",
            feedback: "",
          },
        ],
        totalPointsEarned: 5,
        totalMaximumPoints: 5,
        percentage: 100,
        requiresHumanReview: false,
      };

  let review = initialReview;
  const feedbackRecords = [];
  const releasedResults = [];
  const savedReviews = [];

  return {
    attempt,
    savedReviews,
    releasedResults,

    getAttempt: async () => attempt,
    listQuestions: async () => questions,
    getMarkingResult: async () => markingResult,
    getReview: async () => review,
    listFeedback: async () => feedbackRecords,

    saveTrainerReview: async (input) => {
      if (attempt.status !== "AWAITING_REVIEW" || review) {
        return null;
      }

      savedReviews.push(input);
      review = input.review;
      markingResult = input.markingResult;
      feedbackRecords.push(input.feedback);
      attempt.status = "REVIEWED";
      attempt.completedAt = input.completedAt;

      return { ...attempt };
    },

    releaseResult: async (attemptId, releasedAt, result) => {
      if (
        attemptId !== attempt.id ||
        releasedResults.length > 0 ||
        (attempt.status !== "AUTO_GRADED" && attempt.status !== "REVIEWED")
      ) {
        return null;
      }

      releasedResults.push({ releasedAt, result });

      return {
        ...attempt,
        resultReleasedAt: releasedAt,
      };
    },
  };
}

const practicalMarks = [
  {
    questionId: "practical-q1",
    pointsEarned: 5,
    maximumPoints: 5,
    markingMethod: "MANUAL",
    feedback: "Clear verification process.",
  },
  {
    questionId: "practical-q2",
    pointsEarned: 5,
    maximumPoints: 5,
    markingMethod: "MANUAL",
    feedback: "Good evidence-recording explanation.",
  },
];

test("trainer review overrides a 100% practical score", async () => {
  const repository = makeReviewAndReleaseRepository();

  const reviewed = await reviewAssessmentAttempt(
    {
      attemptId: "attempt-review-1",
      reviewerId: "trainer-1",
      decision: "NEEDS_REVISION",
      feedback: "Please provide more specific evidence.",
      marks: practicalMarks,
    },
    {
      repository,
      now: () => "2026-12-03T10:00:00.000Z",
      createId: (() => {
        let count = 0;
        return () => `review-${++count}`;
      })(),
    },
  );

  assert.equal(reviewed.ok, true);
  assert.equal(reviewed.value.status, "REVIEWED");

  const released = await releaseAssessmentResult(
    { attemptId: "attempt-review-1" },
    {
      repository,
      now: () => "2026-12-03T10:05:00.000Z",
    },
  );

  assert.equal(released.ok, true);
  assert.equal(released.value.scorePercentage, 100);
  assert.equal(released.value.reviewDecision, "NEEDS_REVISION");
  assert.equal(released.value.outcome, "NEEDS_REVISION");
  assert.equal(repository.releasedResults.length, 1);
});

test("rejects practical result release without a trainer review", async () => {
  const repository = makeReviewAndReleaseRepository({
    attemptStatus: "REVIEWED",
  });

  const result = await releaseAssessmentResult(
    { attemptId: "attempt-review-1" },
    { repository },
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "INVALID_MARKING_DATA");
  assert.equal(repository.releasedResults.length, 0);
});

test("formal result release applies the published pass threshold", async () => {
  const repository = makeReviewAndReleaseRepository({
    attemptKind: "FORMAL_EXAM",
    attemptStatus: "AUTO_GRADED",
  });

  const result = await releaseAssessmentResult(
    {
      attemptId: "attempt-review-1",
      passConfiguration: {
        assessmentVersionId: "version-review-1",
        passPercentage: 60,
      },
    },
    {
      repository,
      now: () => "2026-12-03T10:05:00.000Z",
    },
  );

  assert.equal(result.ok, true);
  assert.equal(result.value.scorePercentage, 100);
  assert.equal(result.value.outcome, "PASSED");
  assert.equal(result.value.reviewDecision, null);
  assert.equal(repository.releasedResults.length, 1);
});

test("rejects a second result-release attempt", async () => {
  const repository = makeReviewAndReleaseRepository({
    attemptKind: "FORMAL_EXAM",
    attemptStatus: "AUTO_GRADED",
  });

  const input = {
    attemptId: "attempt-review-1",
    passConfiguration: {
      assessmentVersionId: "version-review-1",
      passPercentage: 60,
    },
  };

  const first = await releaseAssessmentResult(input, { repository });
  const second = await releaseAssessmentResult(input, { repository });

  assert.equal(first.ok, true);
  assert.equal(second.ok, false);
  assert.equal(second.code, "MARKING_CONFLICT");
  assert.equal(repository.releasedResults.length, 1);
});

test("rejects trainer review when the attempt is not awaiting review", async () => {
  const repository = makeReviewAndReleaseRepository({
    attemptStatus: "SUBMITTED",
  });

  const result = await reviewAssessmentAttempt(
    {
      attemptId: "attempt-review-1",
      reviewerId: "trainer-1",
      decision: "PASSED",
      feedback: "Good work.",
      marks: practicalMarks,
    },
    { repository },
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "ATTEMPT_NOT_SUBMITTED");
  assert.equal(repository.savedReviews.length, 0);
});

test("rejects trainer review when a question belongs to another assessment version", async () => {
  const baseRepository = makeReviewAndReleaseRepository();

  const repository = {
    ...baseRepository,
    listQuestions: async () => [
      {
        id: "foreign-question",
        assessmentVersionId: "another-version",
        questionType: "SHORT_ANSWER",
        prompt: "A question from another version.",
        options: [],
        points: 5,
        position: 1,
        required: true,
      },
    ],
  };

  const result = await reviewAssessmentAttempt(
    {
      attemptId: "attempt-review-1",
      reviewerId: "trainer-1",
      decision: "PASSED",
      feedback: "Good work.",
      marks: [],
    },
    { repository },
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "INVALID_MARKING_DATA");
  assert.equal(repository.savedReviews.length, 0);
});

test("rejects result release when a question belongs to another assessment version", async () => {
  const baseRepository = makeReviewAndReleaseRepository({
    attemptKind: "FORMAL_EXAM",
    attemptStatus: "AUTO_GRADED",
  });

  const repository = {
    ...baseRepository,
    listQuestions: async () => [
      {
        id: "foreign-question",
        assessmentVersionId: "another-version",
        questionType: "SINGLE_CHOICE",
        prompt: "A question from another version.",
        options: [
          { id: "option-a", text: "Option A" },
          { id: "option-b", text: "Option B" },
        ],
        points: 5,
        position: 1,
        required: true,
      },
    ],
  };

  const result = await releaseAssessmentResult(
    {
      attemptId: "attempt-review-1",
      passConfiguration: {
        assessmentVersionId: "version-review-1",
        passPercentage: 60,
      },
    },
    { repository },
  );

  assert.equal(result.ok, false);
  assert.equal(result.code, "INVALID_MARKING_DATA");
  assert.equal(repository.releasedResults.length, 0);
});
