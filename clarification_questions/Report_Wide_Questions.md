# Report-wide clarification questions

**Evidence review — 2 December 2026:** Relevant answers for R-01–R-24 are in [separate report-wide answers](Answers_Tasks_3_7_and_Report_Wide.md#relevant-report-wide-answers), with the [configuration ledger](Answers_Tasks_3_7_and_Report_Wide.md#configuration-and-outcome-ledger). The author's existing answers below are preserved and incorporated as author-confirmed context. The review follows the requested technical/skills focus and branch scope; commit dates are provenance, not a cutoff. Questions unsupported by the retained records remain explicitly unanswered.

**Current review scope:** Tasks 3 and 7 only. The author confirms that Task 5 was not performed on this device; its implementation and APK/build results require separate evidence from the relevant device.

## Sources and existing facts

Historical source context: the report outline `Internship_report.docx`, evaluation `Internship Evaluation.docx`, and the task references were used when this checklist was prepared. The local technical drafting material is now contained in the [technical reference](Internship_Tasks_3_5_7_Technical_Reference.md) and [separate answers](Answers_Tasks_3_7_and_Report_Wide.md). References below to other task documents preserve their original context; those documents are not prerequisites for understanding the Task 3 and Task 7 implementations covered by this device review. Organization/identity facts previously supplied by the evaluation are historical context and were not independently re-established by this source review.

The report requires: Declaration; Introduction; Overview of the Host Organization / Background; Motivation; Workplace Challenges and Problems Identified; Technologies, Instruments, Tools and Applications Utilized; Internship Tasks and Responsibilities; Organizational Communication and Teamwork; Result Achieved and Professional Skills Developed; and Lessons Learns and Personal Evaluation. Technical detail alone cannot supply the missing firsthand material for those sections.

Use the [evidence categories](Answers_Tasks_3_7_and_Report_Wide.md#review-scope-and-evidence-rules) to distinguish verified implementation, observed output, author confirmation and assumptions. Task-specific questions belong in the corresponding task file.

## Scope, chronology and evidence

### R-01 [P0] What date boundary must govern the submitted report?

**Gap:** The declaration says the report concerns work done within the internship, 2 April–28 August 2026. Tasks 1/2/4 §1.2 and Task 6 §§1.4, 14.1 distinguish later maintenance. Tasks 3/5/7 §§1.3, 10.2 explicitly say the printed end date is not a cutoff.

- Should the main report cover only the evaluated period, with September–November work in a separately dated continuation section, or is a broader reporting period formally intended? the date presented in the commit dates are not accurate to when it was made, there are changes made in my intership but hadn't been commited until later on, so there is no need for an accurate timeline of when certain tasks happened. the idea for writing this internship report doesn't go into too much detail on the timeline, it is techinical and skill focus and certain tasks are related to eachother and will be grouped together into a bigger concept that had related tasks and what was learned from the explored concept -> this is the main focus of the report 
- Which behaviors now described in the present tense existed by 28 August, and which first appeared later? no need to care about the timeline, as it is not reliable, treat all of what i want to include as the ones being done in the intenship period.
- How should November reference-preparation checks be labeled so they are not reported as internship testing? like i said, timeline being seen is not reliable so just treat everything i told you to include as within the intership boundary. 
- What declaration wording accurately matches the agreed boundary? all that is currently implemented, no need for wording matching.

### R-02 [P0] Which complete system configurations represent the actual development and demonstration milestones?

**Gap:** The references combine several repositories, branches, protocols, boards and dates. They do not establish a single version containing every described feature.

- Can the references include one milestone table with date, board/image, application branch/revision, dashboard, CAN path, K-Line host/firmware, radar mode and demonstrated functions? do so, but only include the branch feature/adapt_emc_version for maintainance tasks (3,5) and with_SecOC_turned_on for task 7
- Which configurations were physically operated together, and which are conceptual relationships or separate experiments? check the context beign document as the old configuration, the newer configuration/ variation is s32g3 acting as both the orin and the raspberry pi but is headless (without UI support/ need a different decive to connect and display the UI like a headunit with the UI app or the orin itself). as for the CPD the algorithm is adapted but has not been calibrated so the result are definitely not reliable, but all states of detectionc could be artificially achieved through experiement. STM32 k-line is tested on real car, the signal delay is neglegiable if the goal is demonstration/ proof of concept (less than 200ms delay)
- What was the final configuration handed over within the evaluated period? it is the s32g3 configuratio
- Which combinations were impossible or never attempted, particularly the CPD branch, STM32 K-Line branch, and later CAN-stack branch? as mentioned above. the can-stack is tested with the virtual can, not real can network yet.

### R-03 [P0] What attribution rule applies to work outside the already confirmed Tasks 8/9 scope?

**Gap:** Tasks 3/5/7 §1.3 consolidates identities from 5 May onward, while routing antecedents have April author dates. Tasks 1/2/4 and Task 6 include reused helpers, generated sources and inherited infrastructure.

- For Tasks 1–7, which components were personally designed, written, adapted, configured, tested or documented, and which were supplied or jointly developed? this you can check documentation and which is being commited by me.
- Were the April routing changes the author's work, inherited work, or a contribution later integrated by the author? How does that fit the 5 May attribution rule? it is a contribution layer, it is to provide a quick bridge from the old hardware harness setup and the newer setup, this route is not used anymore, it is only an emergency task to provide a bridge fro when the customer sudden request. this task is to show case the unexpectation in a constantly changing enviroment working with the stakeholders/ customers in a corporate environment.
- Which reused cryptographic, signal-processing, UI, BSP and generated-code components need explicit credit? 
- Does any task require distinguishing personal implementation from someone else's hardware setup or test execution? make a distinction by the git history of change, where my name appears.

### R-04 [P0] What were the assigned requirements and completion criteria for each task?

**Gap:** The evaluation gives task summaries, and the references infer many requirements from implementation. They rarely record the original brief or acceptance agreement.

- For each task, what problem/request was actually assigned, by which role, and what deliverable was expected?
- Which constraints were mandatory and which were self-selected improvements?
- What counted as complete: design/model, runnable prototype, successful build, bench function, internal comparison, demonstration, or handover?
- Which requirements changed, and which optional extensions remained outside the agreed scope?

### R-05 [P1] What reliable task chronology and workload account can be included?

**Gap:** Commit dates and experiment timestamps are available, but they are not start dates, timesheets or proof of deadline performance.

- What were the approximate start, active-work, handover and wrap-up periods for all nine tasks, including overlapping work?
- Which task was the urgent first assignment mentioned in the report notes, what was its deadline, and what was actually delivered?
- Which delays or pauses came from hardware availability, access, dependencies, changing requirements or other teams?
- Are effort estimates and on-time/early delivery claims recorded or only recollected? Use ranges where exact hours are unknown.

## Introduction, organization and motivation

### R-06 [P1] What host-organization and team background is accurate and suitable for this report?

**Gap:** Company and supervisor identity are supplied, but the outline asks for structure, environment, product and domain context beyond the references' technical evidence.

- What does EAE stand for in this placement, where did the subteam sit, and what were its responsibilities?
- What was the author's reporting/mentoring arrangement, and how did the supervisor, daily technical contacts and project owner differ?
- Which countries/sites and partner teams were actually involved in the author's work?
- What concise, verified company/domain facts can be embedded in the references without requiring the report writer to browse elsewhere?

### R-07 [P1] How should the team's customer-product context be separated from KeyKeeper's proof-of-concept role?

**Gap:** The outline mentions Perfectly Keyless, anchors, CCC, automotive function groups and SDV. The references deliberately avoid treating the PoC as a released product.

- Which real product concepts motivated KeyKeeper, and what was KeyKeeper intended to demonstrate?
- What exactly did “anchor” mean in each ranging, security, CPD and kick-sensing setup?
- Were CCC, AUTOSAR, ASPICE or Euro NCAP requirements actually applied to the author's deliverables, merely background concepts, or inherited comments?
- Which customer/product relationships may be named, and which should be described generically?

### R-08 [P1] What learning agenda should the introduction establish for the whole internship?

**Gap:** Each reference proposes its own technical framing; the report needs one author's agenda across nine tasks.

- What were the initial technical and professional learning goals after 3.5 years of CS study?
- Which goals were planned before joining and which emerged through the assignments?
- What connects the security, communications, platform, GUI and ML work in the author's own account?
- Which two or three outcomes should the reader assess by the end of the report?

### R-09 [P1] What was the author's actual starting skill set and reason for choosing this placement?

**Gap:** The Motivation notes discuss a CS-to-embedded transition and an alternative IoT/AI opportunity, but do not provide a finished factual account.

- Which relevant courses/projects had the author completed, and what could the author already do independently?
- Which firmware, electronics, automotive protocol, Linux, cross-compilation, signal-processing and ML topics were new?
- Why was this role chosen, including the alternative opportunity only if it materially explains that choice?
- How did the job description and recruitment expectations compare with the work actually assigned?

## Challenges, decisions and professional practice

### R-10 [P1] Which concrete incidents best demonstrate the transition from academic projects to embedded engineering?

**Gap:** The outline describes a knowledge/vocabulary gap; the references offer plausible technical lessons but cannot establish when they were personally experienced.

- Identify two or three real incidents: observed symptom, initial hypothesis, available evidence, investigation, decision, result and remaining limitation.
- Which involved electrical/timing reasoning rather than application code, and what explanation or learning resource resolved the knowledge gap?
- Which decisions were made under uncertainty, and what alternatives were genuinely considered at the time?
- Which explanations in the references are later interpretations rather than contemporaneous reasoning?

### R-11 [P1] How were independence, ambiguous expectations and task selection handled in practice?

**Gap:** The report notes contain personal frustration and speculative explanations of colleagues' motives. These are not established organizational facts.

- What observable requests or instructions defined the author's freedom to research, decide and implement?
- When expectations were unclear, how did the author clarify scope, propose work, request feedback or communicate limitations?
- What is one concrete example of initiative that was accepted, redirected or rejected?
- Which private reactions belong in a measured personal reflection, and which allegations or guessed motives should be omitted?

### R-12 [P1] What communication and cross-team collaboration actually occurred?

**Gap:** Interface contracts and documentation demonstrate handoff potential, but not meetings, feedback, recipients or shared decisions.

- Which roles provided the dashboard, radar algorithm, precondition flow, hardware, requirements and review feedback?
- What information did the author need from each role, how was it obtained, and what changed as a result?
- What is one real miscommunication, missed follow-up or interface misunderstanding and its resolution?
- Which artifacts were used to communicate: diagrams, task tickets, manuals, demos, logs, messages or review comments?

### R-13 [P1] What Agile/sprint, estimation, hybrid-work and ASPICE experience can be described firsthand?

**Gap:** These are explicit prompts in the report outline, not proven activities in the technical references.

- Which ceremonies or planning/review activities did the author attend, at what approximate cadence and in what role?
- Give one task estimate, its basis, the actual outcome and what was learned about breaking down work.
- How did remote/hybrid work or time zones affect a concrete handoff or decision?
- What formal process artifacts were actually produced or used? If ASPICE was only learned about, say so rather than implying assessed process compliance.

### R-14 [P1] What demonstrations should be reported, and what happened in each?

**Gap:** The outline emphasizes demonstrations; Tasks 3/5/7 mentions a G8-named commit and Task 6 a July startup milestone, but neither is an event report.

- For each important demo, what were the date/range, audience roles, purpose, scenario and system configuration?
- What did the author prepare and operate, and which features were successfully shown?
- What failed or required intervention, and what was changed afterward?
- What feedback or follow-up resulted? Distinguish internal testing, management reviews and customer demonstrations.

### R-15 [P1] Which instruments and tools were actually used, rather than merely configured or included?

**Gap:** The outline lists many technologies and the references contain build options and diagnostic tools that do not prove personal use.

- Which physical boards, adapters, transceivers, programmers and instruments did the author personally use, with their roles?
- Were an oscilloscope, logic analyzer, SWD debugger, CANoe/CANalyzer, Vector hardware or Android debugging tools used in a specific investigation?
- Which tools were only studied, inherited, installed, available as options or used during November reference preparation?
- What representative screenshot, trace or sanitized observation can illustrate each important hands-on activity?

## Results, learning and report presentation

### R-16 [P0] What outcome and validation ledger should accompany the nine task summaries?

**Gap:** Implemented code, developer-reported tests, inspected artifacts, author-confirmed internal tests and later reruns support different statements.

- For each central result, record what was delivered, what was tested, by whom/which role, when, in what environment, and with what observed outcome.
- Which claims rely on firsthand confirmation or evaluation wording rather than retained raw logs?
- What written supervisor assessment or feedback can be reported? The extracted evaluation text contains no substantive assessment comments under its assessment heading.
- Which known failures and incomplete extensions qualify the result without changing its agreed completion status?

### R-17 [P2] What measured or observed organizational benefit can be substantiated?

**Gap:** The references support qualitative benefits but generally lack baseline measurements, adoption records and cost evidence.

- Who used each deliverable after handover, for what work, and was it retained, superseded or experimental?
- Are there actual measurements of setup time, annotation effort, demo preparation, resource waiting, dependency on licensed tools or number of devices removed?
- What is the baseline, method, observation period and confounding change for any numerical improvement?
- If no measurements exist, which qualitative benefits were directly observed and which are only architectural possibilities?

### R-18 [P1] What professional growth and self-evaluation can the author substantiate?

**Gap:** The references propose skill lists and report-ready reflections, but cannot establish the author's own assessment.

- Which three to five skills improved most, with a concrete before/after example for each?
- What did the author do poorly or initially misunderstand, and what practice changed afterward?
- What feedback supports the assessment, and what limitations remained at internship end?
- What would the author repeat or change on a similar project, and why?

### R-19 [P1] How should continued work and virtualization be treated in the conclusion/reflection?

**Gap:** The outline says the author continued in the department doing virtualization; Task 6 distinguishes later design artifacts from completed migration results.

- What was the actual continuation arrangement, date boundary and work scope, if it should appear at all?
- Which internship skills led into that work, and what was a future intention rather than an achieved outcome?
- Were any Xen/AAOS/VHAL features completed during the internship, or should they appear only as subsequent direction?
- What can be said without implying that continued employment or a later project was an assessed internship deliverable?

## Reconciliation across references

### R-20 [P0] How do the separate security, transport and radar projects relate in the real system?

**Gap:** Shared vocabulary and data sizes can suggest integration that the references do not demonstrate.

- Was Task 1's standalone library ever used by Tasks 2, 3, 6 or 7, or did those retain separate security implementations?
- Did Task 2's custom binary adapter/broker ever feed Task 7's Linux SocketCAN input? If so, what concrete bridge made that possible?
- Which radar hardware/firmware and recording contracts belong to Tasks 2, 7 and 8/9? Which data was actually shared, if any?
- Was Task 9 ever integrated into Task 7 CPD? The current references describe separate kick classification and classical CPD, so a shared-runtime claim needs explicit evidence.

### R-21 [P0] Which conflicting calibration, schema and feature descriptions need a version-specific answer?

**Gap:** Task 6 lists distance descriptions in meters, while Tasks 3/5/7 uses centimeter thresholds; Task 6 and the CPD branch describe different feeders, units and services.

- What are the actual on-wire, broker and application distance units/scaling for the demonstrated configurations?
- Which calibration geometry was active: JSON 180/260, S32G launcher 90/195, or another measured setup, and why?
- Which branch's signal names, key-exchange enum, actuator/value API and feeder batching behavior apply to each result?
- Which apparently missing facts are supplied elsewhere in these references, such as the light request bytes in Tasks 3/5/7 versus their absence from Task 4's source manual? Are they valid for the same hardware/version?

### R-22 [P1] What evidence should be embedded for a reader who cannot access repositories or private notes?

**Gap:** Source-register paths and hashes establish provenance but cannot replace an explanation or observable result.

- Which architecture figures, interface tables, screenshots, test summaries and short incident accounts are essential to the final report?
- Which existing diagrams are historical designs and need a current/as-demonstrated replacement or caption?
- Can important missing notes be summarized directly in the references, including date, context and evidence limits?
- What stable titles, dates and source descriptions should citations use when local paths are unavailable to the examiner?

### R-23 [P1] What constraints govern names, screenshots, technical detail and acknowledgments in the submitted report?

**Gap:** The references contain internal account names, bench addresses, dataset person strings, vehicle details and private project context; the report's intended disclosure level is unspecified.

- Which project/team/colleague names and product details are appropriate to include, and which should use roles or generic descriptions?
- Should dataset identifiers be preserved, pseudonymized consistently, or omitted from public-facing figures?
- Which material is suitable for the university submission and any public copy? Are sanitized summaries sufficient for restricted examples?
- Who should be acknowledged or credited for supplied algorithms, existing tools and hardware support? No credentials or literal key material are needed.

### R-24 [P1] What formal submission requirements are missing from the current outline?

**Gap:** `Internship_report.docx` supplies headings and informal notes, but no clear page/word limit, citation style, appendix policy or assessment rubric.

- Must all nine tasks receive equal depth, or should selected tasks receive full case studies with shorter summaries for the others?
- What length, language, formatting, bibliography and figure requirements apply?
- Are abstract, contents, references, appendices, weekly logs or supervisor approval required beyond the existing headings?
- What submission date and report version should be used, and how much raw protocol/model detail belongs in appendices?
