/**
 * Stage 6 — In-memory mock assessment repository.
 *
 * Implements the existing start, submission and marking repository
 * contracts using synthetic data only.
 *
 * This adapter is not durable storage and is not a production security
 * boundary. State resets when the application process restarts.
 */

import type {
  AssessmentAttempt,
  AssessmentAttemptResponse,
  AssessmentMarkingResult,
  AssessmentQuestionMark,
  PracticalAssessmentSubmission,
  AssessmentAttemptReview,
  AssessmentFeedback,
  LearnerAssessmentResult,
  AssessmentVersion,
} from "./assessments.ts";

import type {
  AssessmentStartRepository,
  AssessmentSubmissionRepository,
  AssessmentMarkingRepository,
  AssessmentTrainerReviewRepository,
  AssessmentResultReleaseRepository,
  StoredAssessmentAttempt,
} from "./assessment-service.ts";

import {
  MOCK_ASSESSMENTS,
  MOCK_ASSESSMENT_VERSIONS,
  MOCK_QUESTIONS,
  MOCK_ANSWER_KEYS,
  MOCK_MARKING_CONFIGURATIONS,
} from "./mock-assessment-data.ts";

export type MockAssessmentRepository = AssessmentStartRepository &
  AssessmentSubmissionRepository &
  AssessmentMarkingRepository &
  AssessmentTrainerReviewRepository &
  AssessmentResultReleaseRepository & {
    saveResponse(response: AssessmentAttemptResponse): Promise<AssessmentAttemptResponse>;
    savePracticalSubmission(
      submission: PracticalAssessmentSubmission,
    ): Promise<PracticalAssessmentSubmission>;
    listLearnerResponses(attemptId: string): Promise<AssessmentAttemptResponse[]>;
    listLearnerPracticalSubmission(
      attemptId: string,
    ): Promise<PracticalAssessmentSubmission | null>;
    getMarkingResult(attemptId: string): Promise<AssessmentMarkingResult | null>;
    listMarks(attemptId: string): Promise<AssessmentQuestionMark[]>;
    releaseResult(
      attemptId: string,
      releasedAt: string,
      result: LearnerAssessmentResult,
    ): Promise<StoredAssessmentAttempt | null>;
    getReleasedResult(attemptId: string): Promise<LearnerAssessmentResult | null>;
  };

export function createMockAssessmentRepository(
  options: { assessmentVersions?: AssessmentVersion[] } = {},
): MockAssessmentRepository {
  const assessments = structuredClone(MOCK_ASSESSMENTS);
  const versions = structuredClone(
    options.assessmentVersions ?? MOCK_ASSESSMENT_VERSIONS,
  );
  const questions = structuredClone(MOCK_QUESTIONS);
  const answerKeys = structuredClone(MOCK_ANSWER_KEYS);
  const markingConfigurations = structuredClone(MOCK_MARKING_CONFIGURATIONS);

  const attempts = new Map<string, StoredAssessmentAttempt>();
  const responses = new Map<string, AssessmentAttemptResponse[]>();
  const practicalSubmissions = new Map<string, PracticalAssessmentSubmission>();
  const marks = new Map<string, AssessmentQuestionMark[]>();
  const markingResults = new Map<string, AssessmentMarkingResult>();
  const reviews = new Map<string, AssessmentAttemptReview>();
  const feedbackRecords = new Map<string, AssessmentFeedback[]>();
  const releasedResults = new Map<string, LearnerAssessmentResult>();

  const clone = <T>(value: T): T => structuredClone(value);

  const getAttempt = async (attemptId: string): Promise<AssessmentAttempt | null> => {
    const attempt = attempts.get(attemptId);
    return attempt ? clone(attempt) : null;
  };

  return {
    async getAssessment(assessmentId) {
      const assessment = assessments.find((item) => item.id === assessmentId);
      return assessment ? clone(assessment) : null;
    },

    async getAssessmentVersion(assessmentVersionId) {
      const version = versions.find((item) => item.id === assessmentVersionId);
      return version ? clone(version) : null;
    },

    async listLearnerAttempts(learnerId, assessmentId) {
      return clone(
        [...attempts.values()].filter((attempt) => {
          const version = versions.find((item) => item.id === attempt.assessmentVersionId);
          return attempt.learnerId === learnerId && version?.assessmentId === assessmentId;
        }),
      );
    },

    async createAttempt(attempt) {
      if (attempts.has(attempt.id)) {
        throw new Error("An attempt with this ID already exists.");
      }

      const version = versions.find(
        (item) => item.id === attempt.assessmentVersionId,
      );

      if (!version) {
        throw new Error("The assessment version does not exist.");
      }

      const learnerAssessmentAttempts = [...attempts.values()].filter(
        (item) => {
          const itemVersion = versions.find(
            (candidate) => candidate.id === item.assessmentVersionId,
          );

          return (
            item.learnerId === attempt.learnerId &&
            itemVersion?.assessmentId === version.assessmentId
          );
        },
      );

      if (learnerAssessmentAttempts.length >= 5) {
        throw new Error("The learner has reached the five-attempt limit.");
      }

      const duplicateNumber = learnerAssessmentAttempts.some(
        (item) => item.attemptNumber === attempt.attemptNumber,
      );

      if (duplicateNumber) {
        throw new Error("This attempt number already exists for the learner and assessment.");
      }

      const highestAttemptNumber = learnerAssessmentAttempts.reduce(
        (highest, item) => Math.max(highest, item.attemptNumber),
        0,
      );

      if (attempt.attemptNumber !== highestAttemptNumber + 1) {
        throw new Error("The new attempt number must follow the highest existing attempt number.");
      }

      const stored: StoredAssessmentAttempt = {
        ...clone(attempt),
        resultReleasedAt: null,
      };

      attempts.set(attempt.id, stored);
      return clone(stored);
    },

    getAttempt,

    async listQuestions(assessmentVersionId) {
      return clone(
        questions
          .filter((question) => question.assessmentVersionId === assessmentVersionId)
          .sort((left, right) => left.position - right.position),
      );
    },

    async listResponses(attemptId) {
      return clone(responses.get(attemptId) ?? []);
    },

    async getPracticalSubmission(attemptId) {
      const submission = practicalSubmissions.get(attemptId);
      return submission ? clone(submission) : null;
    },

    async submitAttempt(attemptId, submittedAt) {
      const current = attempts.get(attemptId);
      if (!current || current.status !== "IN_PROGRESS") {
        return null;
      }

      const updated: StoredAssessmentAttempt = {
        ...current,
        status: "SUBMITTED",
        submittedAt,
      };

      attempts.set(attemptId, updated);
      return clone(updated);
    },

    async getAnswerKey(questionId) {
      const key = answerKeys.find((item) => item.questionId === questionId);
      return key ? clone(key) : null;
    },

    async getMarkingConfiguration(questionId) {
      const configuration = markingConfigurations.find(
        (item) => item.questionId === questionId,
      );
      return configuration ? clone(configuration) : null;
    },

    async saveAutomaticMarking(input) {
      const current = attempts.get(input.attemptId);
      if (!current || current.status !== "SUBMITTED") {
        return null;
      }

      marks.set(input.attemptId, clone(input.marks));
      markingResults.set(input.attemptId, clone(input.result));

      const updated: StoredAssessmentAttempt = {
        ...current,
        status: input.nextStatus,
        completedAt: input.completedAt,
      };

      attempts.set(input.attemptId, updated);
      return clone(updated);
    },

    async saveResponse(response) {
      const attempt = attempts.get(response.attemptId);
      if (!attempt || attempt.status !== "IN_PROGRESS") {
        throw new Error("Responses can only be saved while an attempt is in progress.");
      }

      const versionQuestions = questions.filter(
        (question) => question.assessmentVersionId === attempt.assessmentVersionId,
      );

      if (!versionQuestions.some((question) => question.id === response.questionId)) {
        throw new Error("The question does not belong to this attempt's assessment version.");
      }

      const existing = responses.get(response.attemptId) ?? [];
      const updated = [
        ...existing.filter((item) => item.questionId !== response.questionId),
        clone(response),
      ];

      responses.set(response.attemptId, updated);
      return clone(response);
    },

    async savePracticalSubmission(submission) {
      const attempt = attempts.get(submission.attemptId);
      if (!attempt || attempt.status !== "IN_PROGRESS" || attempt.assessmentKind !== "PRACTICAL") {
        throw new Error("A practical submission requires an in-progress practical attempt.");
      }

      const updated = clone(submission);
      practicalSubmissions.set(submission.attemptId, updated);
      return clone(updated);
    },

    async listLearnerResponses(attemptId) {
      return clone(responses.get(attemptId) ?? []);
    },

    async listLearnerPracticalSubmission(attemptId) {
      const submission = practicalSubmissions.get(attemptId);
      return submission ? clone(submission) : null;
    },

    async getMarkingResult(attemptId) {
      const result = markingResults.get(attemptId);
      return result ? clone(result) : null;
    },

    async getReview(attemptId) {
      const review = reviews.get(attemptId);
      return review ? clone(review) : null;
    },

    async listFeedback(attemptId) {
      return clone(feedbackRecords.get(attemptId) ?? []);
    },

    async saveTrainerReview(input) {
      const current = attempts.get(input.attemptId);
      if (
        !current ||
        current.status !== "AWAITING_REVIEW" ||
        reviews.has(input.attemptId)
      ) {
        return null;
      }

      const updated: StoredAssessmentAttempt = {
        ...current,
        status: "REVIEWED",
        completedAt: input.completedAt,
      };

      marks.set(input.attemptId, clone(input.marks));
      markingResults.set(input.attemptId, clone(input.markingResult));
      reviews.set(input.attemptId, clone(input.review));
      feedbackRecords.set(input.attemptId, [
        ...(feedbackRecords.get(input.attemptId) ?? []),
        clone(input.feedback),
      ]);
      attempts.set(input.attemptId, updated);
      return clone(updated);
    },

    async listMarks(attemptId) {
      return clone(marks.get(attemptId) ?? []);
    },

    async releaseResult(attemptId, releasedAt, result) {
      const current = attempts.get(attemptId);
      if (
        !current ||
        current.resultReleasedAt !== null ||
        (current.status !== "AUTO_GRADED" && current.status !== "REVIEWED") ||
        result.attemptId !== attemptId ||
        result.assessmentVersionId !== current.assessmentVersionId
      ) {
        return null;
      }

      const updated: StoredAssessmentAttempt = {
        ...current,
        resultReleasedAt: releasedAt,
      };

      releasedResults.set(attemptId, clone(result));
      attempts.set(attemptId, updated);
      return clone(updated);
    },

    async getReleasedResult(attemptId) {
      const result = releasedResults.get(attemptId);
      return result ? clone(result) : null;
    },
  };
}
