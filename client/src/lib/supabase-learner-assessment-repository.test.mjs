import test from "node:test";
import assert from "node:assert/strict";

import {
  SupabaseLearnerAssessmentRepository,
} from "./supabase-learner-assessment-repository.ts";

const assessmentRow = {
  id: "assessment-1",
  title: "Python Fundamentals",
  description: "A formal assessment.",
  assessment_type: "FORMAL",
  status: "ACTIVE",
  current_published_version_id: "version-1",
  created_at: "2026-12-01T08:00:00.000Z",
  updated_at: "2026-12-01T08:00:00.000Z",
};

const versionRow = {
  id: "version-1",
  assessment_id: "assessment-1",
  version_number: 1,
  status: "PUBLISHED",
  instructions: "Answer all required questions.",
  duration_minutes: 30,
  pass_percentage: "70.00",
  maximum_score: "10.00",
};

const questionRows = [
  {
    id: "question-1",
    assessment_version_id: "version-1",
    question_type: "SINGLE_CHOICE",
    prompt: "Which language are we learning?",
    points: "5.00",
    position: 1,
    is_required: true,
  },
];

const optionRows = [
  {
    id: "option-1",
    question_id: "question-1",
    option_text: "Python",
    boolean_value: null,
    position: 1,
  },
  {
    id: "option-2",
    question_id: "question-1",
    option_text: "Java",
    boolean_value: null,
    position: 2,
  },
];

const attemptRow = {
  attempt_id: "attempt-1",
  assessment_id: "assessment-1",
  assessment_version_id: "version-1",
  learner_id: "learner-1",
  assessment_type: "FORMAL",
  attempt_number: 1,
  attempt_status: "IN_PROGRESS",
  started_at: "2026-12-02T09:00:00.000Z",
  submitted_at: null,
  completed_at: null,
};

class FakeQuery {
  constructor(client, table) {
    this.client = client;
    this.table = table;
    this.selectedColumns = "";
  }

  select(columns) {
    this.selectedColumns = columns;
    this.client.selects.push({ table: this.table, columns });
    return this;
  }

  eq() {
    return this;
  }

  in() {
    return this;
  }

  order() {
    return this;
  }

  rows() {
    return this.client.tables[this.table] ?? [];
  }

  maybeSingle() {
    return Promise.resolve({
      data: this.rows()[0] ?? null,
      error: null,
    });
  }

  then(resolve, reject) {
    return Promise.resolve({
      data: this.rows(),
      error: null,
    }).then(resolve, reject);
  }
}

class FakeSupabaseClient {
  constructor({ practical = false } = {}) {
    this.practical = practical;
    this.rpcCalls = [];
    this.attempt = { ...attemptRow };
  }

  from(table) {
    return new FakeQuery(this, table);
  }

  async rpc(name, args) {
    this.rpcCalls.push({ name, args });

    if (name === "get_my_available_assessments") {
      return {
        data: [{
          assessment_id: "assessment-1",
          title: assessmentRow.title,
          description: assessmentRow.description,
          assessment_type: this.practical ? "PRACTICAL" : "FORMAL",
          assessment_version_id: "version-1",
          version_number: 1,
          instructions: versionRow.instructions,
          duration_minutes: 30,
          pass_percentage: "70.00",
          maximum_score: "10.00",
        }],
        error: null,
      };
    }

    if (name === "get_published_assessment_for_learner") {
      return {
        data: {
          assessment: {
            ...assessmentRow,
            assessment_type: this.practical ? "PRACTICAL" : "FORMAL",
          },
          version: versionRow,
          questions: questionRows.map((question) => ({
            ...question,
            options: optionRows,
          })),
        },
        error: null,
      };
    }

    if (name === "start_assessment_attempt") {
      return { data: "attempt-1", error: null };
    }

    if (name === "get_my_assessment_attempt") {
      return { data: [{ ...this.attempt }], error: null };
    }

    if (name === "get_assessment_attempt_responses") {
      return {
        data: [
          {
            question_id: "question-1",
            response_value: "option-1",
            saved_at: "2026-12-02T09:15:00.000Z",
            updated_at: "2026-12-02T09:20:00.000Z",
          },
        ],
        error: null,
      };
    }

    if (name === "submit_assessment_attempt") {
      this.attempt = {
        ...this.attempt,
        attempt_status: "SUBMITTED",
        submitted_at: "2026-12-02T09:30:00.000Z",
      };
      return { data: null, error: null };
    }

    return { data: null, error: null };
  }
}

function repositoryFor(client) {
  return new SupabaseLearnerAssessmentRepository(client);
}

test("loads only published learner-visible assessment content", async () => {
  const client = new FakeSupabaseClient();
  const repository = repositoryFor(client);

  const result = await repository.getLearnerAssessment("assessment-1");

  assert.equal(result.assessment.status, "PUBLISHED");
  assert.equal(result.assessment.kind, "FORMAL_EXAM");
  assert.equal(result.version.maximumScore, 10);
  assert.equal(result.version.passPercentage, 70);
  assert.equal(result.questions.length, 1);
  assert.equal(result.questions[0].options[0].text, "Python");
  assert.equal(
    client.rpcCalls[0].name,
    "get_published_assessment_for_learner",
  );
  assert.equal(client.rpcCalls.length, 1);
});

test("starts an attempt through the database and retrieves its owned record", async () => {
  const client = new FakeSupabaseClient();
  const repository = repositoryFor(client);

  const attempt = await repository.startAttempt("assessment-1");

  assert.equal(attempt.id, "attempt-1");
  assert.equal(attempt.learnerId, "learner-1");
  assert.equal(attempt.status, "IN_PROGRESS");
  assert.deepEqual(client.rpcCalls[1], {
    name: "start_assessment_attempt",
    args: { p_assessment_id: "assessment-1" },
  });
  assert.equal(
    client.rpcCalls.some(({ name }) => name === "get_my_assessment_attempt"),
    true,
  );
});

test("retrieves saved responses through the learner RPC", async () => {
  const client = new FakeSupabaseClient();
  const repository = repositoryFor(client);

  const responses = await repository.getResponses("attempt-1");

  assert.equal(responses.length, 1);
  assert.equal(responses[0].questionId, "question-1");
  assert.equal(responses[0].response, "option-1");
  assert.equal(
    client.rpcCalls[0].name,
    "get_assessment_attempt_responses",
  );
});

test("saves responses only through the protected RPC", async () => {
  const client = new FakeSupabaseClient();
  const repository = repositoryFor(client);

  await repository.saveResponse("attempt-1", "question-1", "option-2");

  const saveCall = client.rpcCalls.find(
    ({ name }) => name === "save_assessment_attempt_response",
  );
  assert.deepEqual(saveCall.args, {
    p_attempt_id: "attempt-1",
    p_question_id: "question-1",
    p_response_value: "option-2",
  });
  assert.equal(
    client.rpcCalls.some(({ name }) => name === "save_assessment_attempt_response"),
    true,
  );
});

test("submits atomically and retrieves the updated attempt", async () => {
  const client = new FakeSupabaseClient();
  const repository = repositoryFor(client);

  const updated = await repository.submitAttempt("attempt-1");

  assert.equal(updated.status, "SUBMITTED");
  assert.equal(updated.submittedAt, "2026-12-02T09:30:00.000Z");
  assert.equal(
    client.rpcCalls.some(({ name }) => name === "submit_assessment_attempt"),
    true,
  );
  assert.equal(
    client.rpcCalls.filter(({ name }) => name === "get_my_assessment_attempt").length,
    2,
  );
});

test("does not start a practical attempt through the formal-only workflow", async () => {
  const client = new FakeSupabaseClient({ practical: true });
  const repository = repositoryFor(client);

  await assert.rejects(
    () => repository.startAttempt("assessment-1"),
    /Practical assessments are not enabled/,
  );
  assert.deepEqual(client.rpcCalls, [
    { name: "get_my_available_assessments", args: undefined },
  ]);
});
