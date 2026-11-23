# Clarification questions — Tasks 8 and 9

**Primary source:** [Radar labeling and CNN–LSTM technical reference](../INTERNSHIP_TASK_8_9_TECHNICAL_REFERENCE.md). Section numbers refer to that document. **Report sections supported:** challenges; tools; tasks/responsibilities; teamwork; results; lessons. Common personal, organizational and demonstration questions are in [Report-wide questions](Report_Wide_Questions.md).

**Established facts that do not need reconfirmation:** Đào Hồng Minh solely developed the specified extensions and experiments, including the scoped local changes, during 2 April–28 August 2026. Submission under the assigned upstream identity does not change authorship. Both tasks were completed, tested internally, and their results confirmed. Task 8 addressed the rigid workflow of Dominik's tool; Task 9 tested a duration-related hybrid hypothesis and concluded that the compact hybrids were smaller while pure CNN performed better overall in the retained comparison.

The questions below ask for missing methodological detail, particular observations, decision context and limits of interpretation. They do not make completed status conditional on new experiments, customer release or production qualification. See [README.md](README.md) for priorities and answer conventions.

## Task 8 — Continuous annotation GUI and radar/video inspection

### T8-01 [P1] What concrete operator workflow and acceptance checks defined the improvement?

**Reference:** §§1.3, 4.1, 11.1. **Gap:** The operational problem and completed result are established, but there is no detailed before/after user example.

- How did an operator handle one recording and a true-negative case in the old tool?
- What sequence in the delivered timeline replaced that work, including review, editing, save and confirmed export?
- Which functional scenarios were checked internally, and what feedback influenced the final interaction design?
- Which convenience features were required versus self-selected additions, such as Energy or label-only reuse?

### T8-02 [P0] What makes the source video/radar association trustworthy in the recordings used?

**Reference:** §§3.2, 4.4–4.5. **Gap:** `camera_frame` is an explicit mapping, but its acquisition provenance and physical synchronization accuracy are not established.

- How was `camera_frame` originally generated, and what timing/latency relationship did it represent?
- What were the actual video FPS, radar cadence, frame-loss behavior and clock assumptions for the internally tested recordings?
- Was a visible physical event compared against radar response to check offset/drift, and what was observed?
- Does “synchronized” mean a shared index/mapping in the GUI or measured physical alignment within a stated error? Use the narrower meaning if no measurement exists.

### T8-03 [P0] What happened when camera-frame counters decreased or repeated?

**Reference:** §4.4. **Gap:** Acceptance of decreases returns the full source range and can select radar rows from multiple recording portions.

- Did the actual datasets contain resets, and were they camera restarts, combined runs, logging defects or another phenomenon?
- Which permissive/strict policy was used during internal testing and actual annotation?
- Were any ambiguous segments exported or used for training, and how were they reviewed or excluded?
- What limitation should accompany synchronized-selection claims if unique source-run association cannot be established?

### T8-04 [P1] What observations justify the index-normalization heuristics?

**Reference:** §4.4. **Gap:** Replacing an anomalous first repeated value with 1 and detecting one-based indexing only from full-range extrema are data-specific rules.

- Which real recording defect motivated the initial-block correction, and why was that correction judged appropriate?
- How were partial recordings with one-based indices, repeated frames, out-of-range values and nonnumeric values handled in practice?
- Were warnings visible and actionable for the operator, and what decision was expected when one appeared?
- Did strict-mode source-run matching have tested unique/ambiguous/no-match examples?

### T8-05 [P1] How was long-spectrogram alignment and display interpretation checked?

**Reference:** §4.5. **Gap:** Nearest-column mapping, an evenly spaced fallback, per-channel percentile scaling and a width cap have different accuracy/detail implications.

- Were known video boundaries/events checked against the selected STFT columns at the beginning, middle and end of a recording?
- Did the evenly spaced fallback occur in tested data, and was its weaker synchronization meaning shown to the user?
- What recording lengths triggered resampling to the width cap, and could short events still be inspected accurately?
- Were operators told that independent display scaling prevents interpreting color equality across channels/recordings as equal physical power?

### T8-06 [P1] How were non-finite data and display repair handled in the actual workflow?

**Reference:** §§4.6, 8.1. **Gap:** Timeline interpolation and training-data audit are separate; a visually repaired plot can conceal unusable source measurements.

- Which invalid-sample cases occurred, and were they isolated gaps, entire missing components or extreme finite values?
- Was repair enabled during annotation, and how did the operator distinguish repaired visualization from original data?
- Did affected segments become Invalid or pass a separate training-data audit before export?
- Were any original CSV rows actually repaired by the audit tool, and were downstream caches regenerated afterward?

### T8-07 [P0] What annotation semantics made the resulting labels valid ground truth?

**Reference:** §§4.8–4.9, 4.11. **Gap:** Connected intervals and label propagation are implemented, but event-boundary guidance and human review rules are not documented.

- What visible action marks kick start/end, and how are preparation, hold, withdrawal, partial kicks and background treated?
- Does marking an entire segment Kick intentionally label every radar row positive, and how tightly must boundaries be placed?
- When should an interval be NoKick versus Invalid, including occluded video, ambiguous activity and bad synchronization?
- Who reviewed labels, and how were disagreements or corrections handled? Inter-annotator statistics are needed only if the report claims measured annotation reliability.

### T8-08 [P1] Which boundary-editing and minimum-length edge cases were tested?

**Reference:** §§4.8–4.9. **Gap:** A one-video-frame segment can contain too few radar samples for STFT; the explicit 15-radar-frame guard is commented.

- Were split/move/merge operations tested at recording ends, adjacent one-frame segments and dense repeated edits?
- What did the user see when a valid video interval contained no radar rows or insufficient STFT input?
- Was the save plan rejected safely, or could it leave partial artifacts/edits?
- Were inclusive endpoints and one-frame minimums checked against actual cut length and selected radar rows?

### T8-09 [P1] What persistence and recovery behavior was actually verified?

**Reference:** §§4.10–4.11. **Gap:** Rollback-oriented renames do not guarantee crash recovery, and aggregate refresh can fail after segment replacement succeeds.

- Were failed generation, locked Windows files, conflicting folders, exceptions during replacement and interrupted saves exercised?
- How was an incomplete temporary/backup workspace identified and recovered without losing the original recording?
- How was aggregate-cache refresh failure communicated, and could users accidentally export stale aggregate data afterward?
- Were hard-linked mutable files checked to ensure later label edits did not alter the source or another export?

### T8-10 [P0] What prevented raw segment labels and aggregates from being mistaken for training-ready data?

**Reference:** §§4.9–4.11. **Gap:** Raw segment creation assigns `y=1` even to NoKick, and raw aggregates can include Invalid data; confirmed export corrects these.

- Which dataset artifacts were actually handed to training: raw NPZ, confirmed NPZ, confirmed CSV or combined CSV?
- Was it verified that NoKick became 0 and Invalid was excluded in every consumed output?
- Did any early experiment accidentally consume raw all-one or invalid-inclusive data, and if so which results are affected?
- What instructions/UI cues made the required confirmation stage clear rather than relying on a misleading raw-aggregate console message?

### T8-11 [P0] What exact path connects Task 8 outputs to Task 9 inputs?

**Reference:** §§3.3, 4.11–4.12, 6.1, 6.4. **Gap:** The five-channel `(16,T,5)` labeling export is different from four-channel `(64,136,4)` training features.

- Did the reported Task 9 experiments use labels created by this timeline extension, pre-existing labels, or both?
- Which CSVs were reprocessed into fixed training windows, and which NPZ files were never model inputs?
- How were numeric labels, tap identities/order, source recording identity and segment boundaries preserved through concatenation and preprocessing?
- Can the reference include one concrete lineage example from source recording through annotation, confirmed export, training population and evaluation case?

### T8-12 [P1] How was combined-video synchronization treated after confirmed export?

**Reference:** §4.11. **Gap:** Concatenated CSV keeps original `camera_frame`, whereas `video_cleaned.avi` has a new concatenated frame order.

- Was the combined output used only for training, or reopened for synchronized inspection?
- Did any consumer assume `camera_frame` indexed the cleaned video, and was this tested or documented as unsupported?
- Was separate source/run metadata retained to trace labels back to the original video?
- What restriction or mapping explanation is necessary so the report does not claim synchronized concatenated outputs without evidence?

### T8-13 [P1] What decision and validation justify the Energy channel's numerical/export contract?

**Reference:** §4.12. **Gap:** Raw summed squared magnitude is mixed with normalized dB taps, and legacy detection uses only shape/channel count.

- What operator question was Energy intended to answer, and what actual recording showed it was useful?
- Was its raw scale, tap sum and distinction from time-integrated energy explained to users?
- Were stored arrays/plots checked against a simple known numerical example and a real recording?
- Could an old cache with matching channel count but different FFT/tap/scaling settings be reused, and how was that risk managed in the delivered workflow?

### T8-14 [P1] What interaction/concurrency behavior was tested while workers were active?

**Reference:** §§4.2–4.3, 4.7, 4.10. **Gap:** Moving work to threads establishes a design, not safe behavior for every overlapping UI/file action.

- Could users change recordings, close the app, edit boundaries or request another save/export while a worker was running?
- What prevented stale worker results from updating a newer session or concurrent operations from editing the same folders?
- Were load/save failure, cancellation, unreadable video frames and missing codecs exercised?
- Did black-frame placeholders or warnings affect the ability to make a reliable annotation?

### T8-15 [P1] What detail can be added about the established internal functional testing?

**Reference:** §§1.3, 11.1–11.2. **Gap:** Internal completion is confirmed, but scenarios, environment and observations are not recorded in detail.

- Which actual dataset sizes, video formats, reset cases, label edits and exports were checked internally?
- Which role reviewed the functional result, and what feedback or accepted limitation can be summarized?
- What verifies the manual timeline interactions beyond the later QML startup smoke check?
- Which internship tests differ from November's 5-pass/2-skip Energy regression run and offscreen startup checks? Do not count the latter as in-period execution.

### T8-16 [P2] Are there measurements supporting efficiency or scale claims beyond functional improvement?

**Reference:** §§4.1, 4.3, 4.5, 4.10. **Gap:** Less hands-on workflow is confirmed, but speed, responsiveness and memory limits are not benchmarked.

- Are annotation-time, click-count, save/load-time or operator-attention comparisons available for comparable recordings?
- What longest recording, peak memory or practical image-width limit was actually observed?
- Were label-only reuse and batched sequential video cutting measured, or are their benefits algorithmic expectations?
- If unmeasured, retain functional workflow and calculated memory descriptions without a numerical productivity claim.

### T8-17 [P1] What was handed over, and how far was extensibility actually exercised?

**Reference:** §§4.12–4.13, 10.4. **Gap:** Energy is a concrete extension example; other views remain possibilities.

- What launch/environment instructions and operator/developer documentation accompanied the delivered tool?
- Did another user annotate/export with it, and was feedback incorporated?
- Was any additional derived view implemented beyond Energy, or should broader inspection capability be described only as an extension design?
- Which remaining limitations and recovery rules were explicitly communicated to the next maintainer?

## Task 9 — CNN/LSTM comparison and training integration

### T9-01 [P0] What did “shorter or longer than standard kicks” mean operationally?

**Reference:** §§1.3, 5.1, 7.8. **Gap:** The motivation is explicit, but numerical duration definitions and duration-stratified results are missing.

- What observation led to the hypothesis, and what counted as a standard pattern at the time?
- Were duration groups defined numerically or only informally from difficult recordings?
- Do any retained labels/results permit a short/standard/long breakdown? Scenario names alone do not establish duration.
- If not, should the report state that duration variation motivated the study but only aggregate/scenario outcomes were retained?

### T9-02 [P0] Which dataset snapshot and model artifact belong to each reported run?

**Reference:** §§6.6, 7.1–7.4, 13.1, 13.6. **Gap:** Cache paths were overwritten; metadata populations differ at 94,119, 71,154, 3,087 and 73,687 samples.

- Which population, class balance, recording list and preprocessing state were actually used for the three initial hybrids, pure CNN and later deep hybrid?
- Can each run be tied to its specific checkpoint, normalizer, dataset snapshot and evaluation export rather than only a mutable filename?
- Were models evaluated at best-checkpoint, final or another saved state?
- Where exact linkage is lost, what limited comparison remains supported without assigning a later cache to an earlier run?

### T9-03 [P0] How independent were training, validation and whole-recording evaluation data?

**Reference:** §§6.1–6.3, 7.5. **Gap:** Overlapping windows are randomly split, normalization precedes the split, and evaluation-recording overlap with training is unspecified.

- Were any of the 24 evaluation recordings or their edited/combined copies included in training or normalizer fitting?
- Were people, sessions, campaigns or recordings held out anywhere in the retained study?
- Were highly overlapping windows or duplicate segments shared across train/validation sets, and was this recognized during the internship or later?
- Which reported metrics should be called window-split validation, same-source replay or independent held-out evaluation?

### T9-04 [P0] What preprocessing/scaling actually produced the saved experimental tensors?

**Reference:** §§3.3, 6.2, 7.4. **Gap:** Current execution returns linear magnitude, while historical metadata/comments say dB; matching shape does not resolve this.

- Were the initial and later checkpoints trained on linear magnitude or log magnitude, and what retained evidence establishes that?
- Which high-pass/STFT/tap-order settings and normalizer were paired with each checkpoint?
- Was the scaler fitted on all data as the current GUI route indicates, or did any run use a different path/pretrained scaler?
- If historical execution cannot be recovered, retain that uncertainty rather than describing current transformer behavior as proof of every saved run's numerical input.

### T9-05 [P1] What justified the selected architectures and experimental hyperparameters?

**Reference:** §§5.3–5.8, 5.12–5.13, 7.2. **Gap:** The designs are fully explained, but contemporaneous selection rationale is not.

- Why were three-block compact hybrids compared with the six-block baseline, and what constrained model size/training budget?
- Why preserve all 136 time positions in the hybrids, and why use a 64-unit unidirectional LSTM?
- What justified attention width/kernel, top-k=5, dense head, regularization and the low recorded learning rate `1e-6`?
- Were choices inherited, based on preliminary trials, suggested by colleagues or selected experimentally by the author?

### T9-06 [P0] Which differences prevent a causal claim about LSTM placement alone?

**Reference:** §§5.13, 7.2–7.3, 7.8. **Gap:** Convolution depth, pooling, dropout, split seed, epochs and potentially populations differ.

- Which settings were actually held constant across the three initial hybrid orders and against pure CNN?
- Were multiple seeds/runs or a controlled same-capacity comparison performed but not retained in the reference?
- Did the comparison intentionally assess complete practical solutions rather than isolate recurrence as one variable?
- What wording preserves the observed ranking while avoiding a general claim that inserting or moving an LSTM caused the measured difference by itself?

### T9-07 [P0] What exact pipeline settings explain the different evaluated-window counts?

**Reference:** §§3.4, 7.5, 7.8, 13.2. **Gap:** Hybrids evaluated 45,473 windows, pure CNN 60,409, and other exports 53,057 or 60,409.

- Which prefilters, gate, stride, tap selection, confidence threshold and postvalidation settings applied to each export?
- Which raw candidate windows were skipped or filtered, and were these decisions identical across the initial hybrids?
- Were filtered-out windows excluded from ML confusion counts but included in event misses or another denominator?
- Is there a same-window/same-pipeline comparison? If not, describe the table as results of the recorded complete configurations.

### T9-08 [P0] What do the false-positive and spurious-event counters actually count?

**Reference:** §§7.6, 13.2–13.5. **Gap:** ML FP, “False Positive Windows,” per-case spurious and person-summary spurious values have different or inconsistent meanings.

- Define each field's unit and increment rule: window, threshold crossing, clustered event, unmatched event or another quantity.
- Why do case-level spurious totals equal zero while user summaries contain nonzero totals from `false_positive_events`?
- Can a corrected explanatory table be reconstructed from retained records without rerunning the models?
- If reconciliation is impossible, which columns should be excluded or shown with explicit unresolved semantics? Zero false-trigger claims are not supported by the case column alone.

### T9-09 [P0] What event-matching rules produced the 501-kick recall figures?

**Reference:** §§7.5–7.6, 8.3. **Gap:** Diagnostic replay supplies matching tolerances, but they are not established as the exact full-dataset GUI evaluator settings.

- How were ground-truth events formed, and what onset/offset/tolerance rule matched a detected event to a kick?
- Was matching one-to-one; could multiple detections match one kick or one detection cover multiple kicks?
- How were debounce, clustering, confidence accumulation, overlapping intervals and negative recordings handled?
- Were event timestamps checked manually for difficult cases, and should the two-recording diagnostic replay remain a separate evaluation contract?

### T9-10 [P1] What label and window-selection effects matter for the duration hypothesis?

**Reference:** §§5.1, 6.1, 8.4. **Gap:** Fixed 150-frame windows skip partial transition patterns; event-duration filters may exclude some of the very cases motivating recurrence.

- How many short/long or boundary-crossing kicks generated no accepted positive window under the label-pattern rule?
- How were sequence gaps, TP/TN forced labels and dropped bad files accounted for in the final populations?
- Were the 470–1,870-ms local duration limits active in the compared runs, and how do they interact with a 1.5-second model window?
- Is there evidence separating a window-extraction/filter exclusion from a model classification failure?

### T9-11 [P1] How should the gap between near-perfect validation and lower recording-level precision be explained?

**Reference:** §§6.3, 7.3, 13.2. **Gap:** Pure CNN has 100% final validation accuracy but 86.7934% exported window accuracy/66.7286% precision; hybrid exported precision is about 47–49%.

- Were the differences due to dataset shift, overlap/leakage, different class balance, filtering, normalization, thresholds or several known factors?
- Which explanations were investigated, and which remain hypotheses?
- What difficult false-positive/false-negative examples best support the explanation?
- Can both window and physical-event metrics be presented with their proper denominators rather than using validation accuracy as overall reliability?

### T9-12 [P1] What supports the interpretation of difficult scenarios and metadata identities?

**Reference:** §§7.5, 13.3–13.5. **Gap:** Low-kick/swipe cases expose failures, but person strings such as `Dadan` and `xxx` are not verified participant identities.

- What physical differences characterize the low-kick and swipe recordings: amplitude, position, duration, motion style or sensor setup?
- Are there actual diagnoses for the LSTM→CNN failures, or only observed counts?
- Which person/session labels refer to the same participant, and which are typos/placeholders? Do not infer four unique people from four strings.
- Were ground-truth counts for these difficult recordings reviewed independently of model output?

### T9-13 [P1] Which checkpoint and metric represent each training result?

**Reference:** §§6.6, 7.3, 13.1. **Gap:** Best validation accuracy, early-stopping/restored weights, final history row and saved final model can differ.

- Which file was used for the full-recording evaluation, and how was it selected?
- Did early stopping or manual stop end the later 30/50-epoch run, if known?
- Were reported validation metrics measured for the actual evaluated checkpoint or simply copied from the last history row?
- If the distinction cannot be recovered, how should the result table label these values to avoid implying they all describe the same model state?

### T9-14 [P2] Can training-duration or resource comparisons be made beyond the retained fit times?

**Reference:** §§6.5, 7.3, 7.8. **Gap:** Parameter reductions did not shorten recorded fit times, and the hardware/software workload is not controlled.

- What CPU/GPU, memory, device visibility and concurrent workload were used for each timed run?
- Did the timers include preprocessing, data transfer, checkpointing and setup, or only `fit`?
- Are per-epoch/per-sample throughput or memory measurements available under comparable conditions?
- If not, present the retained durations as run observations, with different epoch/population conditions, rather than a general architecture speed comparison.

### T9-15 [P2] What evidence supports benefits attributed specifically to attention, top-k or time-preserving pooling?

**Reference:** §§5.3, 5.8, 9. **Gap:** These mechanisms have clear intended roles, but no ablation is retained.

- Was any comparison run without attention, without top-k, with different pooling or with a simpler summary?
- Were attention positions inspected against visible kick intervals, and what was observed?
- Did any result actually demonstrate robustness to a transient spike, rather than merely motivate the design?
- If absent, describe these as design hypotheses/mechanisms and list ablation as future work rather than claiming measured benefit.

### T9-16 [P1] Which fine-tuning behaviors were functionally exercised for the hybrid controls?

**Reference:** §§5.10–5.11, 11.2. **Gap:** Internal testing is confirmed, but retained scored `ft`/`ft2` runs are CNN-only and the November policy smoke call is not a training result.

- Which CNN all/last-block/frozen and recurrent train/freeze combinations were tried during internal testing?
- Were actual trainable-weight changes checked, including BatchNormalization and attention/head parameters?
- Were all three layer orders, imported legacy models and input-shape mismatches exercised?
- Are there any retained selective-hybrid adaptation scores, or should the result be described as completed functional control/integration without a scored adaptation gain?

### T9-17 [P0] What do the two CNN-only adaptation experiments actually show?

**Reference:** §§7.3–7.4, 13.1. **Gap:** The current cache is all negative, normalizer inputs are blank, and `ft2` has zero precision/recall.

- What population and class balance did each adaptation run actually use, as distinct from the overwritten cache observed later?
- Was fitting a new normalizer intentional, and which normalizer was used for any subsequent evaluation?
- Was the purpose negative-case suppression, a workflow check or improving overall detection?
- Was positive kick retention measured afterward? If not, avoid describing accuracy on this adaptation population as successful overall kick detection.

### T9-18 [P0] Which model identities underlie the supporting `2spreadft` and `generated_filter` exports?

**Reference:** §7.5. **Gap:** These labels retain high event recalls, but architecture, checkpoint and exact tuning provenance are not recorded.

- Which actual model/normalizer and filtering configuration produced each export, if recoverable from real records or firsthand knowledge?
- Were these fine-tuned CNNs, different gates/filters, or another pipeline variation?
- Were they evaluated under comparable conditions to the core four-model comparison?
- If provenance is unavailable, retain them only as labeled supporting pipeline results and do not assign them to a hybrid placement or a particular training run.

### T9-19 [P1] What experiment record can make the comparison self-contained despite mutable caches/defaults?

**Reference:** §§5.12, 6.6, 7.2–7.4, 13.6–13.7. **Gap:** Saved graphs resolve architecture, but do not encode the whole data and inference workflow.

- Can one per-run table include actual graph identity, preprocessing, dataset/class counts, split, normalizer, checkpoint criterion and evaluation configuration?
- Which fields are known from artifacts, which author-confirmed and which genuinely unrecoverable?
- Are the six-block baseline, eight-block configured candidate, compact hybrids and later deep hybrid clearly separate in the answer?
- What minimal provenance/caption should accompany each result so current builder defaults are never assigned to an older checkpoint?

### T9-20 [P1] What data-quality audit or repair was actually performed during the study?

**Reference:** §8.1. **Gap:** The utility's capabilities are documented, but actual audited/repaired dataset counts and affected runs are not.

- Which datasets were audited, what defects were found, and what specific incident motivated the tool?
- Were repairs executed or was the tool used read-only? Which rows/files were excluded or corrected?
- Were sequence/time gaps introduced by row removal accounted for by extraction rules?
- Were caches and normalizers regenerated before any result claimed to use cleaned data?

### T9-21 [P1] What calibration run, evidence and decision produced the selected prefilter thresholds?

**Reference:** §§8.2, 8.4. **Gap:** The calibration method is explicit, but no saved JSON links the current shared threshold to a particular run.

- Which recordings/contexts and labels were used, and were they independent of the model's final evaluation cases?
- What candidate tap, threshold, background rejection and worst-context support were actually obtained?
- Were the local numeric thresholds entered from this calibration, another analysis or manual tuning?
- Were recommendations tested on held-out end-to-end data, or do they remain provisional recommendations?

### T9-22 [P1] How should the diagnostic replay reports with differing outcomes be interpreted?

**Reference:** §8.3. **Gap:** The same low-kick source has 18/26 and 8/26 matches under different diagnostic states without immutable model/configuration identities.

- What was actually changed between those reports, if known: checkpoint, normalizer, filters, debounce or event logic?
- Why could a larger prefilter-pass fraction coexist with fewer matched kicks in the observed case?
- Which failure was diagnosed from the plots/confidence traces, and which explanations remain untested?
- Which replay results belong in the narrative as investigative examples, separate from the 24-case GUI results?

### T9-23 [P1] What was the intended effective behavior of the local gate/spread/duration configuration?

**Reference:** §8.4. **Gap:** With three monitored taps and rejection only above three active taps, the enabled spread setting cannot reject all-three-active windows.

- Was this an intentional way to neutralize spread rejection while retaining the switch, or an unnoticed configuration defect?
- Which of these settings were active during each comparison versus later diagnostic tuning?
- Were the tap offset and monitored indices checked against the physical taps and model input ordering?
- What effect was observed for gate count, open duration, debounce and duration limits, rather than inferred from “enabled” flags?

### T9-24 [P1] What internal conclusion and practical recommendation followed the completed comparison?

**Reference:** §§1.3, 7.7–7.8, 10.3–10.4. **Gap:** The overall result is confirmed, but the operational selection criteria and resulting team decision are not detailed.

- What priority made pure CNN the preferred overall solution: event recall, negative-trigger behavior, difficult cases, runtime constraints or a combination?
- Was a compact hybrid considered useful for a size-constrained target despite lower performance, or only an experimental finding?
- What recommendation was actually communicated, to which role, and what follow-up was accepted?
- What was the author's personal lesson from a hypothesis that did not produce the hoped-for overall improvement?

### T9-25 [P2] What deployment or generalization claims, if any, have evidence beyond the internal comparison?

**Reference:** §§7.7, 11.3–11.4. **Gap:** Default runtime still selects an older model; ONNX conversion, live promotion and production/customer release are separate activities.

- Was any compared model run live on radar input, exported successfully, or promoted into the operational detector?
- Was inference latency/memory measured on an intended deployment target, as distinct from parameter counts or HDF5 bytes?
- Were unseen recording/person/campaign holdouts or a selective-hybrid positive/negative adaptation evaluation performed elsewhere?
- If no such evidence exists, keep these as future work and retain the completed deliverable as the internally tested architecture comparison and its integrated tooling.
