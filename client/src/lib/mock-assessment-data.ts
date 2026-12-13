/**
 * Stage 6 — Synthetic assessment fixtures.
 *
 * All records in this file are demonstration data.
 * Answer keys and marking configuration are kept separate from
 * learner-facing question definitions.
 */

import type {
  AssessmentDefinition,
  AssessmentVersion,
  AssessmentVersionMappingSet,
  AssessmentQuestionDefinition,
  AssessmentQuestionAnswerKey,
  AssessmentMarkingConfiguration,
  PracticalAssessmentTask,
} from "./assessments.ts";

export const MOCK_LEARNER_ID = "mock-learner-001";

export const MOCK_ASSESSMENTS: AssessmentDefinition[] = [
  {
    id: "crm-foundations-exam",
    title: "CRM Foundations Knowledge Examination",
    description: "A formal examination covering customer relationship management fundamentals.",
    kind: "FORMAL_EXAM",
    status: "PUBLISHED",
    createdAt: "2026-11-01T09:00:00.000Z",
    updatedAt: "2026-11-01T09:00:00.000Z",
  },
  {
    id: "crm-practical-assessment",
    title: "CRM Practical: Build a Prospect Pipeline",
    description: "Demonstrate practical ability to research, qualify and organise prospects.",
    kind: "PRACTICAL",
    status: "PUBLISHED",
    createdAt: "2026-11-01T09:00:00.000Z",
    updatedAt: "2026-11-01T09:00:00.000Z",
  },
];

export const MOCK_ASSESSMENT_VERSIONS: AssessmentVersion[] = [
  {
    id: "crm-foundations-exam-v1",
    assessmentId: "crm-foundations-exam",
    versionNumber: 1,
    status: "PUBLISHED",
  },
  {
    id: "crm-practical-assessment-v1",
    assessmentId: "crm-practical-assessment",
    versionNumber: 1,
    status: "PUBLISHED",
  },
];

export const MOCK_COMPETENCY_MAPPINGS: AssessmentVersionMappingSet[] = [
  {
    assessmentVersionId: "crm-foundations-exam-v1",
    mappings: [
      {
        id: "mapping-exam-crm-foundations",
        assessmentVersionId: "crm-foundations-exam-v1",
        competencyId: "crm-foundations",
        requirement: "REQUIRED",
        evidencePurpose: "Knowledge evidence for CRM Foundations.",
        createdAt: "2026-11-01T09:00:00.000Z",
      },
    ],
  },
  {
    assessmentVersionId: "crm-practical-assessment-v1",
    mappings: [
      {
        id: "mapping-practical-crm-foundations",
        assessmentVersionId: "crm-practical-assessment-v1",
        competencyId: "crm-foundations",
        requirement: "REQUIRED",
        evidencePurpose: "Practical evidence for CRM Foundations.",
        createdAt: "2026-11-01T09:00:00.000Z",
      },
      {
        id: "mapping-practical-sales-support",
        assessmentVersionId: "crm-practical-assessment-v1",
        competencyId: "sales-support",
        requirement: "OPTIONAL",
        evidencePurpose: "Supporting practical evidence for Sales Support.",
        createdAt: "2026-11-01T09:00:00.000Z",
      },
    ],
  },
];

export const MOCK_QUESTIONS: AssessmentQuestionDefinition[] = [
  {
    id: "crm-exam-q1",
    assessmentVersionId: "crm-foundations-exam-v1",
    questionType: "SINGLE_CHOICE",
    prompt: "What is the primary purpose of a CRM system?",
    options: [
      { id: "crm-exam-q1-a", text: "To manage customer relationships and interactions" },
      { id: "crm-exam-q1-b", text: "To replace every business department" },
      { id: "crm-exam-q1-c", text: "To store unrelated personal files" },
      { id: "crm-exam-q1-d", text: "To eliminate the need for customer service" },
    ],
    points: 2,
    position: 1,
    required: true,
  },
  {
    id: "crm-exam-q2",
    assessmentVersionId: "crm-foundations-exam-v1",
    questionType: "MULTIPLE_CHOICE",
    prompt: "Which activities belong in a structured prospect qualification process?",
    options: [
      { id: "crm-exam-q2-a", text: "Verifying the organisation and its needs" },
      { id: "crm-exam-q2-b", text: "Identifying relevant decision-makers" },
      { id: "crm-exam-q2-c", text: "Inventing missing contact information" },
      { id: "crm-exam-q2-d", text: "Recording evidence and research sources" },
    ],
    points: 3,
    position: 2,
    required: true,
  },
  {
    id: "crm-exam-q3",
    assessmentVersionId: "crm-foundations-exam-v1",
    questionType: "TRUE_FALSE",
    prompt: "A CRM record should be updated when verified customer information changes.",
    options: [
      { id: "crm-exam-q3-true", text: "True", booleanValue: true },
      { id: "crm-exam-q3-false", text: "False", booleanValue: false },
    ],
    points: 1,
    position: 3,
    required: true,
  },
  {
    id: "crm-practical-q1",
    assessmentVersionId: "crm-practical-assessment-v1",
    questionType: "SHORT_ANSWER",
    prompt: "Describe how you would verify a prospect's organisation and identify a relevant decision-maker.",
    options: [],
    points: 5,
    position: 1,
    required: true,
  },
  {
    id: "crm-practical-q2",
    assessmentVersionId: "crm-practical-assessment-v1",
    questionType: "SHORT_ANSWER",
    prompt: "Explain how you would record research evidence and qualify the prospect.",
    options: [],
    points: 5,
    position: 2,
    required: true,
  },
];

export const MOCK_ANSWER_KEYS: AssessmentQuestionAnswerKey[] = [
  {
    questionId: "crm-exam-q1",
    correctOptionIds: ["crm-exam-q1-a"],
    explanation: "A CRM system helps an organisation manage customer information, relationships and interactions.",
  },
  {
    questionId: "crm-exam-q2",
    correctOptionIds: ["crm-exam-q2-a", "crm-exam-q2-b", "crm-exam-q2-d"],
    explanation: "Sound qualification relies on verified organisational information, relevant contacts and traceable research evidence.",
  },
  {
    questionId: "crm-exam-q3",
    correctOptionIds: ["crm-exam-q3-true"],
    explanation: "Accurate CRM records should reflect verified changes.",
  },
  {
    questionId: "crm-practical-q1",
    explanation: "This response requires assessment against the practical marking criteria.",
  },
  {
    questionId: "crm-practical-q2",
    explanation: "This response requires assessment against the practical marking criteria.",
  },
];

export const MOCK_MARKING_CONFIGURATIONS: AssessmentMarkingConfiguration[] = [
  {
    questionId: "crm-exam-q1",
    method: "AUTOMATIC",
    allowPartialCredit: false,
  },
  {
    questionId: "crm-exam-q2",
    method: "AUTOMATIC",
    allowPartialCredit: true,
  },
  {
    questionId: "crm-exam-q3",
    method: "AUTOMATIC",
    allowPartialCredit: false,
  },
  {
    questionId: "crm-practical-q1",
    method: "MANUAL",
    allowPartialCredit: false,
  },
  {
    questionId: "crm-practical-q2",
    method: "MANUAL",
    allowPartialCredit: false,
  },
];

export const MOCK_PRACTICAL_TASKS: PracticalAssessmentTask[] = [
  {
    id: "crm-practical-task-1",
    assessmentVersionId: "crm-practical-assessment-v1",
    title: "Build a verified prospect record",
    instructions: "Research a suitable fictional or approved sample organisation. Record its identity, website, location and a credible source for each important detail.",
    expectedDeliverables: [
      "Organisation name and website",
      "Verified business description",
      "Research sources",
      "Relevant decision-maker or contact role",
    ],
    position: 1,
    required: true,
  },
  {
    id: "crm-practical-task-2",
    assessmentVersionId: "crm-practical-assessment-v1",
    title: "Qualify and organise the prospect",
    instructions: "Explain the prospect's likely needs, qualification status and recommended next action. Distinguish verified facts from assumptions.",
    expectedDeliverables: [
      "Qualification rating",
      "Evidence supporting the rating",
      "Research date and source",
      "Recommended next action",
    ],
    position: 2,
    required: true,
  },
];

export const MOCK_FORMAL_PASS_PERCENTAGE = 60;
