import test from "node:test";
import assert from "node:assert/strict";

import { createMockAssessmentRepository } from "./mock-assessment-repository.ts";
import { MOCK_ASSESSMENT_VERSIONS } from "./mock-assessment-data.ts";

const learnerId = "repository-test-learner";
const assessmentId = "crm-foundations-exam";
const versionOneId = "crm-foundations-exam-v1";
const versionTwoId = "crm-foundations-exam-v2";

const versionsWithSecondVersion = [
  ...MOCK_ASSESSMENT_VERSIONS,
  {
    id: versionTwoId,
    assessmentId,
    versionNumber: 2,
    status: "PUBLISHED",
  },
];

function makeAttempt(attemptNumber, assessmentVersionId = versionOneId) {
  return {
    id: `repository-test-attempt-${attemptNumber}-${assessmentVersionId}`,
    learnerId,
    assessmentVersionId,
    assessmentKind: "FORMAL_EXAM",
    attemptNumber,
    status: "IN_PROGRESS",
    startedAt: "2026-12-03T08:00:00.000Z",
    submittedAt: null,
    completedAt: null,
  };
}

test("continues attempt numbering across versions of the same assessment", async () => {
  const repository = createMockAssessmentRepository({
    assessmentVersions: versionsWithSecondVersion,
  });

  await repository.createAttempt(makeAttempt(1, versionOneId));
  await repository.createAttempt(makeAttempt(2, versionTwoId));

  const attempts = await repository.listLearnerAttempts(
    learnerId,
    assessmentId,
  );

  assert.deepEqual(
    attempts.map((attempt) => [
      attempt.attemptNumber,
      attempt.assessmentVersionId,
    ]),
    [
      [1, versionOneId],
      [2, versionTwoId],
    ],
  );
});

test("rejects a duplicate attempt number across assessment versions", async () => {
  const repository = createMockAssessmentRepository({
    assessmentVersions: versionsWithSecondVersion,
  });

  await repository.createAttempt(makeAttempt(1, versionOneId));

  await assert.rejects(
    repository.createAttempt(makeAttempt(1, versionTwoId)),
    /attempt number already exists/i,
  );
});

test("rejects skipped attempt numbers", async () => {
  const repository = createMockAssessmentRepository();

  await assert.rejects(
    repository.createAttempt(makeAttempt(2)),
    /must follow the highest existing attempt number/i,
  );

  await repository.createAttempt(makeAttempt(1));

  await assert.rejects(
    repository.createAttempt(makeAttempt(3)),
    /must follow the highest existing attempt number/i,
  );
});

test("blocks a sixth attempt at repository level", async () => {
  const repository = createMockAssessmentRepository();

  for (let number = 1; number <= 5; number += 1) {
    await repository.createAttempt(makeAttempt(number));
  }

  await assert.rejects(
    repository.createAttempt(makeAttempt(6)),
    /five-attempt limit/i,
  );
});

test("keeps attempt numbering independent for another learner", async () => {
  const repository = createMockAssessmentRepository();

  await repository.createAttempt(makeAttempt(1));

  const otherLearnerAttempt = {
    ...makeAttempt(1),
    id: "repository-test-other-learner-attempt-1",
    learnerId: "another-learner",
  };

  const created = await repository.createAttempt(otherLearnerAttempt);

  assert.equal(created.attemptNumber, 1);
  assert.equal(created.learnerId, "another-learner");
});
