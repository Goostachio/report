# Clarification questions for the internship report

This is a critical review of the four technical references against `Internship Evaluation.docx` and the actual structure and writing notes in `Internship_report.docx`. It is a question set, not a draft of the final report. The implementation repositories, source paths listed in `sources.txt`, and OneNote package were not consulted. Technical statements below describe what the references say; they are not independently verified findings about the code.

The references already support substantial technical chapters. Their biggest remaining gaps concern which versions actually worked together, the internship cutoff, evidence for hardware outcomes, the circumstances behind decisions, and the author's personal and organizational experience. The question files preserve the references' existing task groupings.

| Question file | Coverage |
| --- | --- |
| [Report-wide questions](Report_Wide_Questions.md) | All report sections, conflicting scope rules, personal context, teamwork, demonstrations, evidence and reporting requirements |
| [Tasks 1, 2 and 4](Questions_Tasks_1_2_4.md) | Security library, USB-to-CAN FD adapter, K-Line/KWP firmware |
| [Tasks 3, 5 and 7](Questions_Tasks_3_5_7.md) | SDV maintenance, Android dashboard, integrated child-presence detection |
| [Task 6](Questions_Task_6.md) | Yocto platform, S32G3 migration, deployment and startup |
| [Tasks 8 and 9](Questions_Tasks_8_9.md) | Radar annotation GUI, CNN/LSTM comparison, training and evaluation |

## How to answer

- **P0 — resolve the report's account:** needed to settle scope, attribution, incompatible versions, or the meaning of a central result. An explicit statement that something was separate, unknown, or not demonstrated can resolve the question.
- **P1 — substantiate the explanation:** needed for a detailed account of requirements, decisions, validation, or limitations. Supply an answer, or explicitly record that the detail was not retained and narrow the wording.
- **P2 — conditional evidence:** needed only if the report will make the stronger claim mentioned. If no measurement or record exists, omit that claim. A new experiment is not required merely to finish the report.

For each question ID, record the answer, relevant task/version and date or date range, the basis of the answer, and the wording or limitation the report should use. Distinguish firsthand recollection, supervisor/team confirmation, contemporaneous record, and later technical interpretation. A short answer such as **“not measured; describe the benefit qualitatively”** is useful and complete where appropriate.

Embed the necessary explanation, summarized observations, tables or sanitized figures into the corresponding reference or an explicitly included answer supplement. A path to unavailable code, an external log, or “see OneNote” does not make the final report self-contained. Do not supply passwords, private keys, signing secrets, or unneeded personal identifiers.

Answer the report-wide questions once and cross-reference their IDs from the task answers. Each task file identifies facts already established so they do not need to be confirmed again. In particular, the Tasks 8/9 reference explicitly establishes sole authorship, in-period completion, and confirmed internal testing; the questions seek missing detail and evidence boundaries, not renewed proof of those facts.

## Suggested order

1. Resolve **R-01–R-04**, the system configuration for each milestone, and each task's P0 questions.
2. Supply the missing material for the organization, motivation, communication, results, and reflection sections.
3. Answer the P1 questions needed for the chosen technical depth.
4. Answer P2 questions only for claims the report will retain; otherwise record an explicit omission.

The original reference files and Word documents have been left unchanged.

## Most consequential gaps

| Issue to settle first | Question IDs |
| --- | --- |
| Conflicting internship cutoff rules and use of later verification | R-01, R-05, R-16 |
| Actual coherent system versions rather than a combination of separate branches | R-02, T3-01, T3-12, T6-18 |
| Genuine peer key agreement versus prototype completion/fallback | T1-04–T1-06 |
| CAN capture backend and what the large record counts really measure | T2-02, T2-07, T2-13 |
| Which K-Line host/firmware and vehicle actions were actually tested | T4-02, T4-06–T4-10 |
| Successful image/ABI combination and unresolved schema/transport mismatches | T6-03, T6-05–T6-06, T6-14–T6-16 |
| Actual APK build/install and end-to-end Android feature results | T5-04, T5-06–T5-09 |
| Live CPD integration versus local regression, and the meaning of its classes | T7-03, T7-08–T7-11, T7-14 |
| Radar/video ambiguity and correct labels in the artifacts actually used | T8-02–T8-03, T8-07, T8-10–T8-12 |
| ML dataset independence, preprocessing provenance, unequal pipelines and inconsistent counters | T9-02–T9-04, T9-06–T9-09 |
| Missing firsthand organization, motivation, teamwork, demo and reflection material | R-06–R-19 |
