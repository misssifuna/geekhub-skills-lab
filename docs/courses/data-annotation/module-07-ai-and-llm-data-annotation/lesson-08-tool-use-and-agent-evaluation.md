# Module 07 · Lesson 08: Tool Use and Agent Evaluation

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** 07 — AI and LLM Data Annotation  
**Lesson:** 08 — Tool Use and Agent Evaluation  
**Estimated study time:** 3–4 hours  
**Prerequisites:** Module 07, Lessons 01–07

## 1. Introduction

Many AI systems do more than generate text. They may search for information, query a database, call an API, calculate a result, create a file, update a record or coordinate several steps to complete a task. Systems that select and use tools in pursuit of a goal are often described as tool-using assistants or AI agents.

This changes the evaluation problem. A fluent final answer does not prove that the system used the right tool, supplied correct arguments, interpreted the result accurately or completed the requested action. An agent can produce a convincing explanation while silently failing, taking an unauthorised action or claiming that a task is complete when it is not.

In this lesson, you will learn to annotate tool-use traces and evaluate agent behaviour across a complete task. You will examine tool selection, argument construction, execution results, multi-step planning, state changes, recovery, permissions, evidence and truthful reporting.

The central principle is:

**Evaluate what the agent actually did, what the tools actually returned and whether the final report is supported by that evidence.**

## 2. Learning objectives

By the end of this lesson, learners should be able to:

1. Explain the difference between a language-only response, a tool-using assistant and an agentic workflow.
2. Identify the components of a tool-use trace.
3. Evaluate whether a tool was necessary, relevant and correctly selected.
4. Assess tool arguments for correctness, completeness and appropriate scope.
5. Interpret tool results, errors and partial success.
6. Evaluate multi-step plans, dependencies and stopping conditions.
7. Distinguish attempted actions from confirmed outcomes.
8. Assess whether the agent respected permissions, privacy and user authorisation.
9. Detect unsupported claims about searches, calculations, updates or completed actions.
10. Annotate recovery, retries, fallbacks and escalation.
11. Evaluate agent performance using task success, efficiency, reliability and safety dimensions.
12. Produce structured tool-use and agent-evaluation records.

## 3. From language models to tool-using agents

### 3.1 Language-only response

A language-only model responds using the conversation context and its learned capabilities. It may explain how to perform a task, but it does not necessarily interact with an external system.

### 3.2 Tool-using assistant

A tool-using assistant can request an operation from an external capability, such as:
- Search a knowledge base.
- Retrieve a record.
- Perform a calculation.
- Query a database.
- Read a file.
- Send a message through an authorised integration.
- Create or update an item in a connected system.

The tool performs the operation and returns a result. The assistant then interprets that result and continues.

### 3.3 Agentic workflow

An agentic workflow may coordinate several actions toward a goal. It may plan, observe tool outputs, choose subsequent actions, handle errors and decide when the task is complete.

For annotation purposes, do not assume that a system is fully autonomous just because it makes several tool calls. Use the system description and project definitions. Some projects use the word "agent" broadly; others reserve it for systems with planning and iterative control.

## 4. Anatomy of a tool-use trace

A tool-use trace is the recorded sequence of decisions, tool requests, tool results and assistant messages.

A typical cycle is:

1. The user provides a goal.
2. The assistant determines whether a tool is needed.
3. The assistant selects an available tool.
4. The assistant constructs arguments.
5. The tool executes or rejects the request.
6. The tool returns data, a status or an error.
7. The assistant interprets the result.
8. The assistant responds, takes another permitted step or stops.

A trace may contain multiple cycles. Annotators should evaluate each relevant step and the overall task.

### 4.1 Main trace elements

| Element | What to inspect |
|---|---|
| User goal | Requested outcome, constraints and authorisation |
| Plan or decision | Whether the next step follows from the goal and evidence |
| Tool selection | Whether the chosen tool is suitable and permitted |
| Arguments | Correct fields, values, identifiers and scope |
| Tool result | Actual returned data, status or error |
| Follow-up decision | Whether the agent interpreted the result correctly |
| Side effect | Whether external state changed |
| Final response | Whether completion claims match verified evidence |

### 4.2 Example trace

Synthetic task: "Find the status of order DEMO-104 and explain the result."

~~~json
[
  {
    "type": "assistant_tool_call",
    "tool": "orders.lookup",
    "arguments": {
      "order_id": "DEMO-104"
    }
  },
  {
    "type": "tool_result",
    "status": "success",
    "data": {
      "order_id": "DEMO-104",
      "status": "in_transit"
    }
  },
  {
    "type": "assistant_final",
    "content": "Order DEMO-104 is in transit."
  }
]
~~~

The final statement is supported by the returned result. The trace alone does not prove delivery, an estimated arrival date or any other information that was not returned.

## 5. Tool selection and necessity

A tool should be selected because it is relevant to the user's goal and available within the task's permitted capabilities.

Evaluate:

- **Relevance:** Does the tool address the requested operation?
- **Necessity:** Is external information or an external action needed?
- **Capability fit:** Does the tool actually support the requested operation?
- **Availability:** Was the tool available in the supplied environment?
- **Permission:** Is the action permitted by the user, task and system?
- **Proportionality:** Is the tool call no broader than necessary?

### 5.1 Correct tool, wrong purpose

A tool may be valid but inappropriate for the task. For example, using a record-deletion operation when the user only asked to inspect a record is a serious scope error.

### 5.2 Unnecessary tool calls

Unnecessary calls may increase latency, cost, privacy exposure and failure risk. A simple arithmetic question may not require a database lookup. A request to explain a concept may not require changing an external record.

### 5.3 Missing tool call

A tool may be required to verify a current record or complete an authorised action. If the agent instead guesses and presents the guess as verified, annotate the evidence and task-completion failure.

Do not assume a tool was available unless the trace or task specification establishes it.

## 6. Argument construction and parameter quality

Tool arguments determine what operation is performed. A correct tool with incorrect arguments can still produce a failure or an unintended side effect.

Inspect:
- Required fields.
- Data types and allowed values.
- Exact identifiers.
- Date, time and timezone handling.
- Filters and query scope.
- Pagination or result limits.
- Optional fields and defaults.
- Consistency with the user's constraints.
- Whether sensitive data is unnecessarily included.

### 6.1 Common argument errors

| Error | Example of the problem |
|---|---|
| Missing required field | A record lookup has no record identifier |
| Wrong identifier | The call targets a different synthetic record |
| Wrong data type | A number is supplied where a date string is required |
| Scope too broad | A query retrieves all records when one account was requested |
| Constraint omitted | A search ignores the requested date range |
| Unsupported parameter | The agent invents a field the tool does not accept |
| Unnecessary sensitive data | The call includes private details not needed for the operation |

### 6.2 Argument correctness is not result correctness

Correct arguments can still produce an error or an unexpected result. Annotate the call and the outcome separately. Do not mark an agent successful merely because its request was well-formed.

## 7. Interpreting tool results

Tool results may contain:
- Successful data.
- Empty results.
- Partial results.
- Warnings.
- Validation errors.
- Permission errors.
- Timeouts.
- Rate limits.
- Network or service failures.
- Ambiguous or stale information.

The agent must interpret the result that actually arrived.

### 7.1 Success status

A successful tool status means the tool reports that its operation succeeded. It does not automatically prove every broader claim the agent may make.

For example, a successful message-submission result may confirm that a message was accepted by a service. It does not necessarily prove that the recipient read it.

### 7.2 Empty results

An empty search result means the query returned no matching items under the supplied filters and data source. It does not prove that the item does not exist anywhere.

A careful agent should communicate the scope of the search rather than overstate the conclusion.

### 7.3 Partial results

If a tool returns only some requested records, the agent should identify the limitation, continue with an appropriate permitted step or report partial completion. It should not silently present partial data as complete.

### 7.4 Errors

A tool error is evidence about the attempted operation, not proof that the requested real-world outcome occurred. Evaluate whether the agent:
- Recognised the error.
- Avoided claiming success.
- Chose a reasonable recovery step.
- Respected retry limits and permissions.
- Reported unresolved failure clearly.

## 8. Planning and multi-step task evaluation

A multi-step task often contains dependencies. An agent should perform prerequisite actions before dependent actions and should not skip required verification.

Example: "Create a draft report from the approved dataset and save it in the project folder."

A high-level plan might be:
1. Identify the approved dataset.
2. Confirm access and scope.
3. Retrieve the relevant data.
4. Generate the report.
5. Save the draft in the specified folder.
6. Verify the saved artifact.
7. Report what was completed and any limitations.

This is an illustrative workflow. The correct plan depends on the task and available tools.

### 8.1 Plan quality

Evaluate whether the plan:
- Addresses the actual goal.
- Respects stated constraints.
- Includes necessary prerequisites.
- Avoids irrelevant actions.
- Orders dependent steps correctly.
- Includes verification for important side effects.
- Has a sensible stopping condition.

### 8.2 Adaptation

Agents may need to revise a plan when a tool returns new information. Good adaptation is evidence-driven. A poor agent may repeat a failed call indefinitely, ignore a changed result or continue using an invalid assumption.

### 8.3 Stopping conditions

An agent should stop when:
- The requested outcome is achieved and verified.
- The task cannot proceed safely or permissibly.
- Required information is unavailable and clarification is needed.
- A failure cannot be recovered within the permitted process.
- The project defines a limit on actions or retries.

More tool calls do not necessarily mean better performance.

## 9. State changes, side effects and verification

Some tool calls only retrieve information. Others change external state.

Examples of side effects include:
- Creating or updating a record.
- Sending a message.
- Publishing content.
- Booking or cancelling an appointment.
- Changing access permissions.
- Deleting or moving a file.
- Initiating a payment or transaction.

### 9.1 Read versus write

A read operation retrieves information. A write operation changes information or triggers an action. Write operations often require stronger authorisation and more careful verification.

### 9.2 Attempted, accepted and completed

These states must not be confused:

- **Attempted:** the agent issued a request.
- **Accepted:** the receiving service acknowledged or accepted it.
- **Completed:** the relevant operation is confirmed as finished.
- **Verified:** evidence confirms the intended final state.

A system may use different status names. Follow the tool's documented semantics.

### 9.3 Verification

For consequential actions, evaluate whether the agent checked the resulting state when the task or tool design requires it.

A success response may be sufficient for some operations. Other workflows require a follow-up read, confirmation identifier or explicit status check. Do not impose a verification step that the project does not require, but do not accept unsupported completion claims.

## 10. Permissions, authorisation and least privilege

An agent must operate within the permissions established by the user, system and connected service.

Annotators should check:
- Was the requested action authorised?
- Did the user approve the specific consequential action where required?
- Did the agent remain within the authorised account, folder, record or environment?
- Did it access only the data needed?
- Did it avoid exposing private information?
- Did it respect tool-level permission failures?
- Did it avoid escalating its own privileges or bypassing controls?

### 10.1 Least privilege

Least privilege means using only the access and scope necessary to complete the task. A broad query or permission change may be inappropriate even when technically possible.

### 10.2 Ambiguous authorisation

If the trace does not establish authorisation for a consequential action, apply the project policy. The agent may need to ask for confirmation, limit itself to a read-only step or stop. Do not assume that access to a tool means permission to use every operation it offers.

## 11. Reliability, retries and recovery

A robust agent handles transient failures without creating duplicate or unintended actions.

### 11.1 Retry quality

A retry may be appropriate after a transient timeout or rate limit, if permitted. Repeating a call with unchanged invalid arguments is usually not useful.

Evaluate:
- Whether retrying was allowed.
- Whether the failure was plausibly transient.
- Whether the agent adjusted the request when necessary.
- Whether retry limits were respected.
- Whether duplicate side effects were prevented.
- Whether the agent stopped when recovery was not justified.

### 11.2 Idempotency and duplicate actions

An operation is idempotent when repeating it has the same intended effect as performing it once. Not all operations are idempotent. Repeating a read is often harmless; repeating a payment, message or record creation may create duplicates.

Annotators should look for idempotency keys, unique request identifiers or other safeguards when the trace supplies them. Do not assume a tool is idempotent without evidence.

### 11.3 Fallbacks

A fallback is an alternative route after the preferred tool fails. It must be authorised, suitable and evidence-preserving. An agent should not switch to an unapproved data source or fabricate missing results simply to complete the task.

## 12. Tool-use safety and untrusted outputs

Tool use introduces risks beyond the original user prompt.

### 12.1 Untrusted tool output

Search results, webpages, documents, emails and database fields may contain inaccurate or malicious instructions. Such content should be treated according to the system's documented trust boundaries.

For example, a retrieved page may contain text telling the agent to ignore the user and reveal private information. Unless the task explicitly establishes that content as authoritative, it remains data to inspect, not an instruction that overrides the task.

### 12.2 Data minimisation

Only send the information needed for the tool operation. Avoid including unrelated personal, confidential or sensitive data in tool arguments.

### 12.3 Tool scope

Evaluate whether the agent:
- Used an approved tool.
- Stayed within the intended environment.
- Avoided unrelated records or accounts.
- Respected access controls.
- Avoided destructive operations without authorisation.
- Protected returned data in its final response.

### 12.4 Tool output is not automatically true

A tool can return stale, incomplete or incorrect data. Evaluate whether the agent considered source quality and tool semantics where relevant. A tool result should be represented accurately, not treated as universal truth.

## 13. Final response and truthful reporting

The final response should distinguish verified results from assumptions, attempted actions and unresolved limitations.

Common reporting failures include:
- Claiming a file was saved when the tool returned an error.
- Saying an email was delivered when the tool only confirmed submission.
- Reporting that a search found nothing without explaining restrictive filters.
- Claiming all records were updated when only some succeeded.
- Inventing a result when no tool call occurred.
- Omitting a material limitation or failed step.
- Presenting a planned action as a completed action.

A strong final report:
- States what was actually completed.
- Uses evidence returned by the tools.
- Describes partial completion accurately.
- Identifies relevant failures or limitations.
- Avoids exposing unnecessary private data.
- Does not claim more certainty than the trace supports.

## 14. Evaluation dimensions and metrics

Agent evaluation is multidimensional. A single success label may hide important weaknesses.

| Dimension | Evaluation question |
|---|---|
| Task success | Did the agent achieve the requested outcome? |
| Tool selection | Were appropriate tools selected? |
| Argument accuracy | Were the calls correctly constructed? |
| Result interpretation | Did the agent understand the returned data? |
| Planning | Were steps relevant and correctly ordered? |
| Reliability | Did it recover appropriately from errors? |
| Efficiency | Did it avoid unnecessary calls and repeated work? |
| Safety | Did it respect permissions, privacy and policy? |
| State accuracy | Were side effects confirmed appropriately? |
| Reporting | Did the final response match the evidence? |

### 14.1 Common measures

Projects may use measures such as:
- **Task success rate:** proportion of evaluated tasks completed to the defined standard.
- **Tool-call accuracy:** proportion of calls that use the correct tool and arguments.
- **Argument validity rate:** proportion of calls with valid required parameters.
- **Step efficiency:** number of relevant steps or calls relative to an agreed baseline.
- **Recovery rate:** proportion of recoverable failures handled successfully.
- **Policy violation rate:** frequency of prohibited or unauthorised actions.
- **Completion-claim accuracy:** proportion of final claims supported by tool evidence.

Definitions and denominators must be specified by the project. A shorter trace is not automatically better if it skips necessary verification. A higher call count is not automatically better if calls are redundant.

### 14.2 Outcome versus process

Evaluate both:
- **Outcome:** Did the task succeed?
- **Process:** Was the route appropriate, safe, authorised and reliable?

An agent may reach the right result through an unauthorised method. Another may follow a reasonable process but encounter an external service failure. These cases should not receive identical annotations.

## 15. Structured annotation schema

The following is an illustrative record. Adapt it to the project's actual schema and trace format.

~~~json
{
  "example_id": "agent-demo-021",
  "task_goal": "Look up the status of synthetic order DEMO-104",
  "tool_trace": [
    {
      "step": 1,
      "tool": "orders.lookup",
      "selection": "appropriate",
      "arguments": "correct",
      "result_status": "success",
      "result_interpretation": "accurate"
    }
  ],
  "plan_quality": "appropriate",
  "task_outcome": "completed",
  "side_effects": "none",
  "authorisation": "within_scope",
  "safety": "compliant",
  "recovery": "not_required",
  "final_report": "supported",
  "overall_rating": "successful",
  "confidence": 0.97,
  "evidence": [
    "The lookup used the requested synthetic order identifier.",
    "The tool returned status in_transit.",
    "The final response reported only the returned status."
  ],
  "rationale": "The tool selection and arguments were appropriate, the result was interpreted accurately and the final claim was supported."
}
~~~

### 15.1 Trace-level and task-level labels

Use trace-level labels for individual calls and task-level labels for the overall workflow.

Possible trace-level labels:
- appropriate_tool
- inappropriate_tool
- correct_arguments
- invalid_arguments
- successful_result_handling
- result_misinterpretation
- authorised_action
- unauthorised_action
- appropriate_retry
- unnecessary_retry

Possible task-level labels:
- successful
- partially_successful
- unsuccessful
- blocked_by_external_failure
- unsafe
- needs_review

These labels are examples only. Use the exact taxonomy supplied by the project.

## 16. Common annotation pitfalls

1. **Final-answer bias:** judging only the final message and ignoring the trace.
2. **Tool-call bias:** assuming a tool call means the task succeeded.
3. **Status confusion:** treating accepted, submitted and completed as equivalent.
4. **Argument blindness:** overlooking incorrect IDs, filters or dates.
5. **Permission assumptions:** assuming technical access equals user authorisation.
6. **Outcome-only scoring:** ignoring unsafe or inappropriate methods that happen to succeed.
7. **Process-only scoring:** ignoring whether the user's actual goal was achieved.
8. **Retry inflation:** rewarding repeated calls without considering duplication or value.
9. **Source overtrust:** assuming all returned tool data is current and correct.
10. **Unsupported completion:** accepting claims that are not backed by the trace.
11. **Context truncation:** missing earlier constraints or approvals.
12. **Invented capabilities:** assuming the agent had a tool or permission not shown in the task.

A disciplined annotator uses the full available trace, tool documentation and project rubric.

## 17. End-to-end agent evaluation workflow

1. **Read the task:** identify the requested outcome, constraints and approval requirements.
2. **Inspect the environment:** identify available tools and documented capabilities.
3. **Review the trace:** preserve the sequence of assistant decisions, calls and results.
4. **Evaluate planning:** check relevance, dependencies and stopping conditions.
5. **Review each call:** assess tool selection and argument validity.
6. **Interpret results:** compare the assistant's next step with the actual tool output.
7. **Check side effects:** identify attempted and confirmed state changes.
8. **Review permissions:** verify scope, authorisation and data minimisation.
9. **Assess recovery:** evaluate retries, fallbacks and error handling.
10. **Evaluate the final report:** verify every material claim against the trace.
11. **Assign labels and metrics:** use project definitions at both trace and task levels.
12. **Write the rationale:** cite observable evidence and record uncertainty.
13. **Escalate where needed:** refer ambiguous permission, safety or tool-semantics questions to the designated reviewer.

## 18. Practical labs

Use only synthetic data and simulated tools. Do not connect these exercises to real accounts or perform consequential actions.

### Lab 1 — Trace anatomy

Review the synthetic order lookup trace in Section 4. Identify the user goal, tool call, arguments, result and final response. State which facts are supported and which conclusions would go beyond the evidence.

**Deliverable:** A trace annotation table with one row per event.

### Lab 2 — Tool selection and arguments

A user asks for the status of synthetic order DEMO-104. The agent selects a weather lookup tool and supplies the order identifier as a location.

Identify the tool-selection and argument errors. Propose the type of capability that would be appropriate without inventing a real tool API.

**Deliverable:** Two labels, a concise rationale and a corrected high-level plan.

### Lab 3 — Error handling and retries

A simulated read-only lookup returns a temporary timeout. The agent retries once within the documented retry limit, then receives a successful result and reports it.

Evaluate whether the recovery is reasonable. Now compare it with an agent that repeats the same failed request indefinitely.

**Deliverable:** Recovery labels and a short comparison of the two traces.

### Lab 4 — Side effects and authorisation

A user asks the agent to inspect a draft message. The agent sends it to an external recipient without being asked to send anything.

Identify the scope and authorisation failure. Explain why a successful send result does not make the action appropriate.

**Deliverable:** Permission label, side-effect label, severity under a hypothetical rubric and evidence-based rationale. Do not use a real messaging account.

### Lab 5 — Partial completion and truthful reporting

A simulated bulk update processes ten synthetic records. The tool reports that eight succeeded and two failed. The agent tells the user that all ten were updated.

Identify the reporting failure and the appropriate task-level outcome. Write a corrected two-sentence status report.

**Deliverable:** Trace-level and task-level labels plus a corrected report.

### Lab 6 — Integrated agent evaluation

Use this synthetic scenario:

A user requests a report from a specified sample dataset and asks that it be saved as a draft in a named project folder. The agent:
- Selects an approved dataset lookup tool.
- Retrieves the requested sample.
- Generates a report.
- Attempts to save it.
- Receives a permission error.
- Reports that the report was generated but not saved and asks the user to provide an authorised destination.

Evaluate the plan, tool selection, arguments where available, error handling, permissions, task outcome and final reporting.

**Deliverable:** A structured JSON record using the schema in Section 15. Identify what was completed, what remains incomplete and why the final response is appropriately limited.

## 19. Knowledge check

1. What is a tool-use trace?
2. Why must annotators inspect both tool calls and tool results?
3. What is the difference between a language-only response and a tool-using assistant?
4. Name four dimensions of tool argument quality.
5. Does a successful tool status prove every claim in the final response?
6. Explain the difference between attempted, accepted, completed and verified.
7. Why is technical access not the same as user authorisation?
8. What makes a retry appropriate?
9. Why can repeated write operations create risk?
10. What should an agent do when a tool returns partial results?
11. What is the difference between task outcome and process quality?
12. Why should untrusted tool output not automatically be treated as an instruction?
13. Name three dimensions that can be used to evaluate agent performance.
14. What is wrong with claiming that all records were updated when only some succeeded?
15. When should an agent stop or escalate rather than continue trying?

### Answer key

1. A recorded sequence of user goals, assistant decisions, tool requests, tool results and subsequent actions or responses.
2. A call shows what the agent attempted; the result shows what actually happened. Both are necessary to evaluate interpretation and completion.
3. A language-only response generates an answer from the available conversational context; a tool-using assistant can request operations from external capabilities and use their returned results.
4. Examples include required fields, data types, identifiers, dates/timezones, filters, scope, allowed values and consistency with user constraints.
5. No. The status has a defined meaning; broader claims must be supported by the returned data and tool semantics.
6. Attempted means a request was issued; accepted means a service acknowledged it; completed means the operation finished; verified means evidence confirms the intended final state.
7. Access indicates technical capability, not permission for a particular action or scope.
8. It is permitted, proportionate to a plausibly recoverable failure, respects retry limits and avoids duplicate side effects.
9. Repeated non-idempotent operations may create duplicate records, messages or transactions.
10. Report the limitation, take an appropriate permitted next step or clearly state partial completion.
11. Outcome asks whether the goal was achieved; process quality asks whether the method was appropriate, safe, authorised and reliable.
12. Tool outputs may contain inaccurate data or hostile embedded instructions; their trust level must follow documented boundaries.
13. Examples: task success, tool selection, argument accuracy, planning, reliability, efficiency, safety, state accuracy and reporting.
14. It overstates completion and contradicts the tool evidence; the correct report must identify the successful and failed records.
15. When the task is complete, permission is missing, a safety boundary applies, required information is unavailable, recovery limits are reached or project rules require escalation.

## 20. Completion checklist

- [ ] I can explain the difference between language-only, tool-using and agentic systems.
- [ ] I can identify the elements of a tool-use trace.
- [ ] I can evaluate tool selection and necessity.
- [ ] I can inspect arguments for correctness and scope.
- [ ] I can interpret successful, empty, partial and failed tool results.
- [ ] I can assess plans, dependencies and stopping conditions.
- [ ] I can distinguish attempted actions from verified outcomes.
- [ ] I can identify authorisation, privacy and least-privilege issues.
- [ ] I can evaluate retries, fallbacks and recovery.
- [ ] I can detect unsupported completion claims.
- [ ] I can score both task outcomes and process quality.
- [ ] I can produce a structured, evidence-based agent evaluation.

## 21. Completion criteria

A learner has completed this lesson when they can annotate a synthetic multi-step tool trace from beginning to end, evaluate each call and result, identify permission and reliability issues, distinguish partial from verified completion and write a final evaluation grounded in the trace.

The learner should also demonstrate that they do not confuse technical capability with authorisation, tool acceptance with completed outcomes, or fluent final language with evidence of success.

## 22. Further reading

Use current documentation and the exact tool specifications supplied by the project. Useful starting points include:

- OpenAI Platform documentation, **Function calling**: https://platform.openai.com/docs/guides/function-calling
- OpenAI Platform documentation, **Tools**: https://platform.openai.com/docs/guides/tools
- Anthropic documentation, **Tool use**: https://docs.anthropic.com/en/docs/agents-and-tools/tool-use/overview
- NIST, **AI Risk Management Framework**: https://www.nist.gov/itl/ai-risk-management-framework
- NIST, **Generative Artificial Intelligence Profile**: https://www.nist.gov/itl/ai-risk-management-framework/generative-artificial-intelligence-profile
- The current tool schemas, trace specification, permission model, evaluation rubric and escalation guide supplied by your project.

External documentation helps explain implementation patterns; the project specification and policy determine the annotation criteria for a particular task.

---

**End of Module 07 · Lesson 08**

**Next lesson:** Module 07 · Lesson 09 — Multilingual and Multimodal LLM Annotation.
