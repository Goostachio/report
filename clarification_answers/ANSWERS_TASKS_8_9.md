# Answers and portable report context — internship tasks 8 and 9

**Prepared:** 7 December 2026.  
**Author of the internship work:** Đào Hồng Minh; Embedded Software Intern, Bosch Global Software Technologies; 2 April–28 August 2026.  
**Questions answered:** all 17 task 8 groups and all 25 task 9 groups in `Questions_Tasks_8_9.md`.  
**Companion document:** [Internship task 8 and 9 technical reference](INTERNSHIP_TASK_8_9_TECHNICAL_REFERENCE.md).

These two Markdown documents are the complete reference bundle for writing about tasks 8 and 9 without access to the repository. The technical reference contains the detailed processing, tensor shapes, architectures, saved results and implementation descriptions. This file answers the clarification questions, resolves metric semantics, states what historical details are not recorded, and supplies concise material suitable for the report. Neither the question file nor its links to other questionnaires/readmes is required for using this bundle.

The updated `Internship_report.docx` asks for a **20–25-page report covering nine tasks**, emphasizing theory, concepts and the tasks' technical substance while keeping description at an appropriate level. The deep details here are reference material, not a requirement to reproduce every edge case in that report. The final section supplies a short writing route and draft paragraphs.

## How to interpret the answers

- **Author-confirmed context, also recorded in the supplied question document:** the specified extensions and experiments are solely the author's internship work. The assigned `APAC\TDI5HC` identity supplied upstream access unavailable to an intern account. Both tasks were completed, tested internally and had their results confirmed.
- **Verified implementation:** statements about how the code reads, computes, selects, labels or exports data come from static inspection. A code path or test definition establishes its implemented behavior, not that a particular historical test case was executed.
- **Recorded result:** numerical values come from retained JSON, CSV, model metadata or the prior technical extraction. Arithmetic summaries are derived from those values and are labeled accordingly.
- **Not recorded:** the available documents and artifacts do not establish the requested historical detail. This is an answer boundary, not an instruction to return to the repository. Use the narrower report statement given here, or omit the unsupported detail. Missing administrative records do not undo confirmed internal completion.

On 7 December, only files and data records were inspected and documentation edited. No project entry point, GUI, test suite, model inference, training, build, repair command or hardware session was run. November verification described in the companion document remains a separate historical reference-preparation activity.

Two clarifications take precedence over abbreviated wording in the original reference:

1. The full-dataset evaluator's detected/expected kick ratio is **exported labeled-kick coverage**, calculated from accepted positive windows associated with label runs. It is not established as a one-to-one timestamp-matched event detector or an independent physical reliability measurement. T9-09 explains the association assumption.
2. The field headed **“False Positive Windows”** is recoverable as the count of final pipeline-positive window decisions without an associated labeled kick. The per-case **“Spurious Kick Events”** field is separately initialized and not populated by the metrics adapter; the person summary copies the first counter into its spurious total. Unique false-event counts cannot be reconstructed from those aggregate exports alone. T9-08 gives the corrected table.

## Portable context for both tasks

The radar represents each selected range tap as a complex channel impulse response (CIR) sample, reconstructed from real and imaginary CSV columns. The configured model taps are 5, 6, 7 and 8, with nominal radar cadence 100 Hz. Motion changes these complex samples over time. A short-time Fourier transform (STFT) supplies a frequency/time map for inspection and model input.

**Task 8 problem and outcome.** Dominik's previous operational labeling workflow was rigid, sequential and attention-intensive. It supplied cut-outs without an explicit true-negative labeling workflow and lacked a complete STFT strip for analysis. The author implemented a less hands-on GUI with shared video/timeline coordinates, a continuous multi-tap STFT view, editable intervals labeled Kick/NoKick/Invalid, batch persistence and confirmed exports. Derived-channel presentation, demonstrated by Energy, makes the application extensible for broader signal inspection. “Less hands-on” is a functional workflow improvement; no productivity percentage is recorded.

**Task 9 hypothesis and outcome.** The existing pure 2D CNN was compared with CNN→LSTM, LSTM→CNN and CNN→LSTM→CNN arrangements to investigate whether explicit temporal modeling could improve detection of kicks shorter or longer than standard patterns. The confirmed internal conclusion was that the compact hybrid versions reduced model size, while the pure 2D CNN remained better overall. This is a completed comparison result, not a claim that recurrence must improve detection. A numerical duration-bin analysis, independent driver holdout, and a causal experiment changing only LSTM placement are not established by the retained records.

### The two feature contracts

| Property | Labeling/inspection pipeline | Model-training pipeline represented by the code |
| --- | --- | --- |
| Input extent | Continuous recording or variable-length segment | Fixed 150 radar samples, nominally 1.5 s |
| Taps | 5,6,7,8 | 5,6,7,8 |
| STFT | Hann, length 15, hop 1, FFT 16, two-sided complex input | Hann, length 15, hop 1, FFT 64, two-sided complex input |
| Preprocessing | Per-tap mean removal | Per-tap mean removal and IIR high-pass, numerator `[1,-1]`, denominator `[1,-0.9]` |
| Tap values | dB magnitude, then per-spectrogram z-score | Inspected transformer returns linear magnitude, then fitted feature-wise StandardScaler |
| Extra channel | Raw summed squared linear magnitudes, appended as Energy | Inspected comparison models have four tap channels; no labeling Energy input |
| Array shape | Segment `(1,16,T,5)` with current labeling settings | Batch `(N,64,136,4)` |

Historical metadata calls model signal scaling “dB,” but the inspected transformer returns linear magnitude. Matching array shape does not resolve the historical numerical scale. The report may safely describe **normalized STFT magnitude features**; see T9-04 before assigning a more specific historical scale.

## Task 8 answers

### T8-01 — Operator workflow, acceptance and feature selection

**Old workflow, as described by the author:** an operator followed cases sequentially in Dominik's tool and remained attentive throughout labeling. Negative material was handled as cut-outs without a dedicated NoKick labeling workflow. The full STFT strip was unavailable. A more detailed old-tool click sequence, hotkey list or timing record is not supplied, so it should not be invented.

**Delivered sequence:** load one recording folder; inspect its source video and continuous spectrogram with the shared playhead; navigate directly to an interval; split/move/merge boundaries; select Kick, NoKick or Invalid; save the staged timeline edits; inspect the resulting segments in the grid if needed; perform confirmed export. The timeline save and confirmed export are separate steps. Confirmed export applies final numeric labels, excludes Invalid and produces combined downstream data.

For a valid negative interval, the operator selects NoKick rather than merely retaining a cut-out. Confirmed CSV `kick_active` and NPZ `y` then become zero. This addresses a concrete limitation of the previous workflow.

**Acceptance and feedback:** completion and internal testing are confirmed. A scenario-by-scenario internal acceptance checklist, named reviewer feedback and a record assigning each convenience feature as mandatory or self-selected are not retained. The author explicitly establishes the goals of reduced interaction burden, full signal context, negative labeling and extensibility. Energy, label-only reuse and batched media processing implement that design, but their exact requirement origin is not documented.

**Report wording:** “I replaced a rigid sequential cut-out workflow with direct continuous inspection, editable labels and confirmed export. The resulting workflow was completed and tested internally.”

### T8-02 — Where the video/radar association comes from and what synchronization means

The acquisition code provides an identifiable provenance chain. The video recorder queries webcam FPS and dimensions through OpenCV, captures frames into a multiprocessing queue and writes them to XVID AVI. After writing each frame, the recording process publishes its zero-based frame counter in shared memory. When a radar packet is decoded, its entry copies the current `latest_camera_frame` value. The data handler carries that field into the saved `camera_frame` CSV column. The pre-combine stage concatenates the source CIR CSVs without constructing a new clock calibration.

This is an **association with the most recently published video-writer frame index at radar-packet handling time**. It is not a timestamp captured by a shared camera/radar hardware clock. Webcam exposure, camera buffering, the multiprocessing queue, video writing and radar transport/decoding introduce unmeasured delay. Several radar rows can legitimately reference the same camera frame. The acquisition code also draws current radar timestamp/packet values onto captured video frames, providing visible contextual information; no retained record establishes a measured alignment error from that overlay.

Nominal radar cadence is 100 Hz. Video FPS is read from the actual capture/file; 60 FPS is only a labeling fallback. Actual per-recording FPS, loss rates, offset/drift measurements and a calibrated clock relationship are not retained in the report materials. Acquisition code includes lost-radar-packet handling, but this does not prove loss-free recording.

**Use “synchronized” in the narrower sense:** the GUI shares the recorded frame-index mapping and playhead between video and radar visualization. Do not give a millisecond physical synchronization accuracy or assert drift-free alignment.

### T8-03 — Decreasing/repeated camera counters and ambiguous source portions

Repeated camera indices alone are expected when radar sampling is faster than video. A **decrease** is different: it can identify a reset or an inconsistent recording association. The implementation detects decreases and reports their first position. Its presence establishes that the case was anticipated; it does not identify the cause in a specific campaign.

The inspected default is `CAMERA_FRAME_ACCEPT_DECREASES=True`. With that policy, decreasing values are accepted with a warning, no new video mapping is reconstructed, and source-run bounds expand to the whole source. A frame-number interval can consequently select radar rows from more than one portion containing the same frame numbers. The additional `reject_decreasing` selection argument does not reject that case while the permissive master setting remains enabled.

In strict operation, the code can bound a monotonic run and use persisted source-run row limits for edits. For older segments, it can seek a unique sampled hash match in unchanged radar columns, excluding the edited camera/label columns. Zero or multiple matches are rejected. This is not a general reconstruction of counter resets.

The records do not identify which actual datasets reset, why they reset, the internal-test setting history, or whether an ambiguous export entered a training population. Do not state that this happened or that every such interval was excluded.

**Report limit:** “Frame indices were validated and reset warnings exposed. The permissive policy preserves inspection of imperfect recordings, but does not establish a unique physical alignment after a reset.”

### T8-04 — Initial-block correction and one-based normalization

The implemented initial-block heuristic applies when the first repeated frame value exceeds 100 and a later row changes value. That initial repeated block is interpreted as frame 1 for timeline alignment, with a warning that the source CSV was unchanged. The inspected code does not retain the motivating recording, its original first value or a measured justification for that specific replacement. A stale shared writer counter before the first new video write is mechanically plausible from acquisition, but is not a verified diagnosis of the historical defect.

Automatic one-based normalization requires both minimum index 1 and maximum index equal to the video frame count; it subtracts one. A partial one-based recording that does not reach the final frame is not automatically recognized by that test. It can remain shifted or fail bounds validation. Ordinary repeated indices are allowed. Non-numeric, non-finite, materially fractional or out-of-range indices fail with a location-bearing error; the integer rounding tolerance is 0.001.

The Python bridge emits camera and spectrogram warnings to the GUI log. It does not require an explicit warning acknowledgment or force the operator to correct a mapping before proceeding. An actual internal instruction for responding to warnings is not documented.

No retained strict-mode test record proves unique-match, multiple-match and no-match execution during the internship. Describe these as implemented validation branches. Their prudent interpretation is that unexplained mappings weaken labeling confidence; do not state a historical exclusion rule as if it were a tested SOP.

### T8-05 — Long-spectrogram alignment, display scaling and width cap

For a long strip, STFT center positions are rounded to source radar-row indices and mapped through normalized `camera_frame`. Display columns are chosen by nearest camera-index position, with left-candidate tie handling. If there are too few varying finite mapped positions, the fallback distributes source STFT columns evenly. That fallback is not an independently synchronized reconstruction and has no dedicated fallback-warning message in this path.

Each channel uses its own 2nd/98th percentile scaling and clipping. Therefore equal colors in different channels or recordings do **not** mean equal raw power. Energy retains raw power numerically in export, but the timeline still rescales it for display. These are visualization choices, not calibrated cross-recording amplitude comparisons.

The image width is the smaller of five pixels per video frame and 80,000 pixels. The cap begins above 16,000 video frames: nominally about 266.7 seconds at 60 FPS or 533.3 seconds at 30 FPS. Those are calculations, not observed longest recordings or measured limits of event resolution. Five 100-pixel strips plus four 2-pixel separators make a 508-pixel image; the maximum RGB payload alone is about 121.9 MB before copies/textures.

No retained test log establishes beginning/middle/end alignment checks, observed fallback occurrences, longest actual recordings, short-event visibility at the cap or operator briefing on color scales. The report can describe the mapping and memory/detail tradeoff without claiming measured alignment precision or practical capacity.

### T8-06 — Non-finite samples, visualization repair and training audit

The timeline coerces each real/imaginary tap component to numeric and treats infinities as missing. With repair enabled, isolated non-finite values are linearly interpolated in memory, with warnings giving tap, affected-row count and first position. A wholly non-finite component is rejected. The default enables this display repair. Its warning explicitly states that the source CSV was not modified.

A display repair is separate from segment/training validation: segment generation can still read the unmodified bad source. If required artifacts are not generated, segment saving fails. The label system permits Invalid, but no automatic rule proves that every repaired interval was labeled Invalid or independently audited.

The audit utility checks the exact selected real/imaginary training columns. It can identify non-numeric/non-finite cells, malformed row widths, incomplete pairs, constant finite components and optionally extreme finite values. Explicit repair removes contaminated rows, with a backup by default and atomic file replacement. That is removal, not the timeline's interpolation. Existing feature caches must then be regenerated.

A regression definition contains a synthetic single NaN and verifies a finite display, warning and unchanged DataFrame. This documents a test case, not a real campaign defect count. The materials do not retain actual audited/repaired file totals, defect incidents, repair commands or post-repair cache records. The report should describe the separate mechanisms and confirmed task completion, without claiming a quantified cleaning campaign.

### T8-07 — Meaning of Kick, NoKick and Invalid ground-truth labels

The implemented semantics are precise at the data level: **Kick** assigns True/1 to every selected segment radar row; **NoKick** assigns False/0; **Invalid** marks the segment bad and excludes it from confirmed export. Invalid is not a third trained class in the binary models. Selection bounds are inclusive source-video frame indices, mapped to source radar rows.

There is no retained anatomical annotation protocol defining start as foot lift, closest approach, threshold crossing, withdrawal or another specific visible action. Preparation/hold/partial-kick inclusion rules and maximum boundary imprecision are likewise absent. The acquisition code can seed `kick_active` from an Arduino serial reading below 50 for start and above 100 for end, but that mechanism is not a documented human-labeling definition and is not proof every campaign used it.

NoKick represents a valid negative example, including background or other accepted non-kick activity. Invalid represents excluded material. Occlusion, ambiguous motion and uncertain synchronization are plausible reasons for exclusion, but a historical rule assigning each case is not documented. Do not invent those decisions.

The task was internally tested with confirmed results; reviewer identities, disagreements, correction records and inter-annotator agreement are not retained. Accordingly, call these **human-assigned labels/reference intervals**, not objectively measured anatomical ground truth or a statistically validated annotation protocol. A whole-segment Kick label intentionally makes all rows positive; the report should explain that boundary choice is therefore part of supervision quality.

### T8-08 — Boundary and minimum-length behavior

The session keeps inclusive, connected intervals. Splitting at frame `b` makes the left end `b-1` and the right start `b`. Moving a boundary clamps it so both neighbors meet the configured one-video-frame minimum. Removing a nonzero boundary merges its interval into the preceding one; boundary zero is fixed. These rules implement gap/overlap avoidance in the editing model.

The backend rejects a selected interval with no mapped radar rows. A separate minimum of 15 radar rows before STFT is commented out. Thus one valid video frame can still be too short for the STFT call, whose overlap is 14 radar samples. The code's artifact-existence checks reject missing/empty required output, and batch staging cleans temporary folders on preparation failure before replacing targets. The worker reports an error and releases the loading state. Staged edits are not an automatic successful save.

Video cutting includes both selected endpoints and rejects zero-frame outputs. It does not certify that written count equals `end-start+1`; decoding may terminate early. Thus “nonempty media generated” is narrower than “every expected frame verified.”

Actual internal end-of-recording, dense-edit, one-frame, inclusive-cut and insufficient-input test execution is not itemized. The final report may describe the implemented boundary invariants and validation, but must not claim an exhaustive executed edge-case matrix.

### T8-09 — Persistence, failure handling, cache refresh and hard links

Before replacement, a batch validates target names/conflicts and builds CSV, metadata, STFT and video artifacts in hidden temporary folders. It then renames existing targets to backups, installs prepared replacements and stages deletions through backup renames. An exception attempts rollback in reverse order. Windows permission-related renames are retried five times with 0.1-second spacing. This implements exception recovery, not guaranteed process-kill/power-loss atomicity.

A leftover temporary/backup workspace is detected and causes a new operation to stop. There is no implemented automatic recovery journal deciding which side is authoritative after a crash, and no retained manual recovery procedure. The continuous source recording is separate from edited segment folders, but that separation is not an independently verified backup policy.

Aggregate NPZ refresh occurs after folder replacement. Failure logs “Batch saved; combined NPZ refresh failed” and can leave the aggregate older than the segment folders. It is not a rollback condition. The confirmed export rebuilds its own aggregate when manifest inputs change, but the interface does not make every stale raw-aggregate use impossible.

For hard-link reuse, mutable files are detached before rewriting: CSV/JSON for label-only staging and CSV/NPZ/JSON in confirmed export. This prevents that intended write path from modifying a linked source inode. Direct external editing of a still-linked immutable artifact is outside that safeguard. Fault-injection runs, crash recovery demonstrations and real Windows-lock cases are not recorded; describe the code's recovery design without inventing execution evidence.

### T8-10 — Raw versus confirmed labels and training-ready outputs

The raw STFT generator initializes `y` to one for every generated segment. A raw NoKick segment can therefore have a correct CSV/metadata label and still have raw NPZ `y=1`. Raw aggregate creation collects segment NPZs that exist, including bad-data NPZs when enabled. Its “Good Data Only” message does not enforce that exclusion.

The **confirmed-export path** is the consistency boundary. It copies only Kick/NoKick selections, excludes Invalid, applies numeric CSV `kick_active=1/0`, sets the corresponding NPZ targets and JSON kick status, and produces a confirmed aggregate. Post-combination forms `combined_d0.csv` from those confirmed segment CSVs. The GUI has a confirmed-data export action, but a separate raw filename, constant NPZ target or console message does not make the confirmation step mandatory for every external consumer.

The saved task 9 run configurations select a raw dataset folder and leave the cached-NPZ input blank. They therefore requested the model preprocessing route over combined CSVs, not direct import of the labeling tool's raw segment NPZ. This materially narrows the risk relevant to those configurations. It does not establish who created every source label or that no earlier trial ever consumed a raw NPZ.

No retained export audit checks every historical consumed label, and no affected early-run list exists. Report the implemented confirmed-export semantics and recorded CSV-based training route. Do not claim either an accidental contaminated experiment or its complete absence from all development history.

### T8-11 — Exact technical connection from labeling to model input

The supported interface chain is:

```text
recorded CIR CSV chunks + original video
  -> pre_combined.csv + video.avi for continuous annotation
  -> edited segment data.csv/video/readme + display STFT artifacts
  -> confirmed valid segments, numeric kick_active labels
  -> combined_d0.csv
  -> model loader and 150-row window extractor
  -> mean removal + high-pass + FFT-64 STFT + fitted normalization
  -> processed_kick_data_full.npz: X/y/tags, usually (N,64,136,4)
  -> model training and separate recording replay
```

The labeling `(1,16,T,5)` NPZ is not the fixed `(N,64,136,4)` model feature cache. Model preprocessing recomputes features from the combined radar CSV using model-specific settings. Selected taps and order are explicit column pairs, not inferred from image color channels.

An illustrative edit of video frames 120–179 as NoKick selects source radar rows mapped to those frames, exports valid numeric zeros, and can contribute negative fixed windows after confirmation/combination. This is a worked interface example, not a claim that a named recorded experiment used exactly that interval.

Concatenation retains CSV columns but does not add a full source-file/segment lineage manifest to each training sample. Tags encode label and scenario/kick type, not immutable original video/frame provenance. Segment metadata preserves source frame/run bounds in the segment folders. It is not established which reported task 9 samples were newly labeled with this extension versus pre-existing labels. The real named low-kick evaluation case has 26 exported expected events, but no immutable chain ties its original timeline segments to each model's training population. Use the functional interface chain, not an invented empirical lineage.

### T8-12 — Camera indices after concatenating confirmed media

Confirmed CSVs are concatenated in sorted segment-folder order. Confirmed videos are decoded and written in corresponding sorted file order into `video_cleaned.avi`. The new video has its own consecutive frame positions, while CSV `camera_frame` values remain source-video indices. Removed Invalid intervals, cuts and earlier context make those indices different coordinate systems.

The original `pre_combined.csv`/`video.avi` pair remains the continuous labeling source. Model feature extraction consumes radar columns and labels; it does not need camera indices to produce STFT tensors. Some evaluation/inspection consumers also read `camera_frame`, however, so it is not safe to declare that every consumer ignores the mismatch.

There is no retained test record showing a synchronized reopening of the concatenated CSV with the cleaned video, nor an output mapping that rebases every CSV camera index into cleaned-video coordinates. Individual edited-segment metadata stores source frame/run limits, but concatenation does not embed a complete reverse map in the combined file.

**Report restriction:** “Confirmed CSV and video outputs were assembled from reviewed segments; synchronized annotation used the original source pair.” Do not claim that unchanged `camera_frame` indexes the cleaned video correctly or that concatenated output is a new calibrated synchronization product.

### T8-13 — Energy purpose, units and validation

The Energy channel is an implemented example of the task's broader inspection goal: it supplies a combined spectral-power view alongside individual tap maps. At each frequency/time cell it computes `sum(magnitude**2 over taps)` from linear STFT magnitudes, returning raw float32 power. It is neither a sum of normalized dB values nor a time-integrated scalar. Magnitudes 3 and 4 yield 25; doubling input magnitudes multiplies power by four.

Tap display/NPZ channels remain normalized dB maps; Energy is appended raw. Consequently, the five exported channels do not share one numerical scale. Segment plots identify raw power, while the timeline independently percentile-scales each strip. The task 9 inspected checkpoints expect four different model-preprocessed channels, so appending Energy to labeling output does not prove a trained Energy feature benefit.

Existing regression definitions compare the helper with the known 3/4 example, check the magnitude/STFT relation and unchanged tap values, migrate tap-only exports, and verify dynamic plot inclusion. These give explicit mathematical/output test coverage. The documented November run had five passes and two dependency skips; it is not an internship test log or a new December run. A named real recording proving Energy's operator benefit and a user briefing record are not retained.

Cache freshness is detected using rank/channel count, not a full preprocessing signature. A same-channel-count cache with different taps/FFT/scaling can pass. No delivered mechanism automatically eliminates that case. Describe the implemented Energy migration and its cache boundary, rather than claiming universal feature-cache versioning.

### T8-14 — Work while workers run, concurrency and cancellation

The code retains worker/thread objects and routes completion signals to GUI-thread provider updates. Timeline Save is disabled when `isLoading`; a busy overlay communicates processing. This supports responsiveness and avoids some ordinary duplicate actions.

It is not a complete concurrency protocol. The overlay rectangle does not itself contain an input-consuming MouseArea. Several shortcuts, the path-return load action and bridge dispatch paths do not check a global busy lock. The bridge does not tag each load/save result with a session generation that rejects stale completion. Image revision numbers invalidate media URLs, but do not perform that operation-level stale-result check. There is no explicit GUI close handler joining/cancelling every active worker in this labeling implementation.

Thus safe behavior under arbitrary recording switches, simultaneous exports, keyboard actions during a save or closing with work active is not established. The report should state background-worker execution, not universal thread-safe concurrent editing. A conservative operating condition is one file operation at a time; this is a boundary inferred from implementation, not a documented historical test instruction.

An unreadable requested video frame produces a black placeholder. Missing continuous media or STFT errors are logged; the grid can still load when the timeline cannot. A black frame or weak mapping does not become reliable annotation evidence merely because the application stays open. Historical cancellation, codec-failure and overlapping-action tests are not itemized.

### T8-15 — What the established internal testing record supports

The supplied documents affirm that the task was completed and tested internally with confirmed results. They do not list actual internal dataset sizes/FPS, reset-case identities, individual edit/export tests, reviewing roles, feedback wording or signed test-case outcomes. Those details cannot be supplied as historical facts by reading implementation branches.

The explicit retained test definitions cover raw Energy arithmetic, unchanged magnitude/tap values, legacy export regeneration and combined-cache refresh, variable channel plotting, non-finite visualization repair without source modification, and QML Energy-label presentation. Their test data is synthetic. This documents designed test coverage without assigning an internship execution date.

The separate November reference-preparation checks recorded five passing Energy tests and two skips in one interpreter, plus an offscreen QML load in the project environment and model construction/deserialization checks. They do not establish in-period mouse-boundary usability tests. No tests were rerun for this answer document.

**Report wording:** “The completed interface and export workflow was tested internally and its functional result confirmed. Its implementation includes numerical/output regression coverage.” If named acceptance cases or measured operator outcomes are required, omit them because no such record is included; do not attribute November checks to the internship.

### T8-16 — Efficiency, responsiveness and scale measurements

The confirmed efficiency improvement is functional: direct navigation instead of a rigid sequence, full context, explicit negative labeling and staged edits. No comparable-recording annotation-time, click-count, attention, load/save latency or peak-memory benchmark is retained. The report should not add a productivity percentage.

Several benefits follow from the algorithmic design: a label-only change can reuse video/spectrograms; a batch reads the source table once and writes multiple cuts during one sequential video traversal; unchanged grid media and unchanged confirmed exports can be reused. These avoid particular repeated operations. They are not measured speedups and do not account for all decoding, plotting, disk or GUI overhead.

The configured width cap and calculated maximum image payload are known: 80,000×508×3 bytes, about 121.9 MB for the RGB array alone. Temporary NumPy/QImage/texture copies increase actual memory, so that is not peak process memory. The cap applies after 16,000 video frames at the configured five pixels/frame; actual duration depends on recorded FPS. The longest internally used recording and successful maximum workload are not documented.

Use “reduced repetitive processing” or “supported direct continuous inspection,” together with the actual mechanism. Avoid “real-time at a verified rate,” “handles arbitrary length” or a benchmark interpretation of a configured cap.

### T8-17 — Handover, launch instructions and extent of extensibility

The root environment specification names `qm35720-evalboard` and pins Python 3.10.13, TensorFlow 2.10.1, NumPy 1.23.5, SciPy 1.12.0, OpenCV 4.10.0.84 and PySide6 6.7.3, among other dependencies. The labeling `run.bat` activates that environment and invokes `python main.py`; it should be launched from the labeling directory because the entry point loads `main.qml` relatively. This is an operational description, not an instruction executed during this work.

The retained README describes timeline use, editable labels, settings, the Energy definition and its migration. Some older instructions still refer to Create snip/Update or an earlier launcher/environment path. The current session saves through batch boundary editing. The technical reference and these answers resolve those discrepancies without requiring the report writer to try old commands.

Energy is the concrete additional derived view found. Dynamic channel labels, configurable taps, variable plot layout and separated signal/UI/session components support further extensions. No second completed derived algorithm beyond Energy, plugin registration system or arbitrary-sensor import framework is established.

Other-user operation, detailed handover feedback, maintainers' acceptance notes and communicated recovery rules are not retained. Describe documented launch/configuration support and an extensible architecture, while keeping source mapping, cache semantics, one-operation-at-a-time assumptions and rollback limits visible as technical boundaries.

## Task 9 answers

### T9-01 — Operational meaning of short, standard and long kicks

The author's documented observation and purpose are qualitative: some kick patterns were shorter or longer than standard patterns, motivating investigation of explicit temporal modeling. The supplied material does not define “standard” using a duration distribution, percentile, millisecond interval or particular person's reference gesture. It also does not preserve a separate short/standard/long performance table.

The model input stays fixed at 150 radar frames, nominally 1.5 seconds, producing 136 overlapping STFT time positions. A kick may occupy a shorter or longer portion of that window. Adding an LSTM does not itself introduce variable-length input or prove that motion extending beyond the window becomes recognizable. Training-label and detection-duration rules introduce further selection effects, explained in T9-10.

Names such as fast-kick, low-kick, swipe-kick and side-kick describe scenarios, not rigorously defined duration bins. Retained diagnostic per-kick records contain some start/end times, but they are not a documented duration-stratified comparison across all four models. No new classification experiment was conducted here to create one.

**Report wording:** “Variation from standard kick duration motivated a comparison of CNN–LSTM arrangements with the existing 2D CNN. Internal testing concluded that the compact hybrids reduced model size while the CNN retained better overall performance.” Do not add a short-kick or long-kick improvement percentage absent from the records.

### T9-02 — Run identity, dataset snapshots and overwritten caches

The core recorded runs are: pure CNN `kick_train_20260807_203051`; compact CNN→LSTM `cnn-lstm`; LSTM→CNN originally `kick_train_20260807_111911`, retained under `lstm-cnn` filenames; and `sandwich`. A later six-block CNN→LSTM run is `hybrid` in a separate comparison directory. T9-19 consolidates their recorded graph, training and data context.

Four dated preprocessing records contain `(N,64,136,4)` populations: 94,119 on 6 August; 71,154 on 7 August; 3,087 on 10 August in the second fine-tune data folder; and 73,687 on 14 August for the later hybrid. These dated files are population records, not immutable dataset manifests tied to every model hash. In particular, the early hybrids finished before the 7 August evening metadata timestamp; that metadata must not automatically be assigned to them.

The fixed-name cache in the first experiment folder now contains 3,087 label-zero samples. The later hybrid folder's cache contains 73,687 samples: 43,352 negatives and 30,335 positives. These were read from array headers/labels; no model ran. The first cache was overwritten and does not identify the earlier full training data.

Saved JSON records identify raw-data root, split settings and output names, but not each source recording, normalizer hash and full inference configuration. Evaluation CSV labels suggest the corresponding model family; the exact best/final checkpoint selected for each export is not embedded. Preserve the recorded comparisons and existing ownership/testing confirmation, but do not assign a later cache or normalizer to an earlier run as a certainty.

### T9-03 — Independence of training, validation and recording replay

The inspected GUI preprocesses a selected data root and randomly splits the resulting windows using scikit-learn `train_test_split`, stratifying one-dimensional labels when possible. It does not group by person, session or source recording. TP training windows start two radar frames apart and TN windows five apart, while each contains 150 frames. Neighboring windows can therefore share 148 or 145 samples.

With no pretrained scaler, the current raw preprocessing route fits feature normalization on the full population before the GUI split. That lets validation data influence feature statistics. Very similar overlapping windows can also lie on both sides of the split. These are verified properties of the inspected route; the exact number of historical overlapping/duplicate pairs is not retained.

The training-root strings end in `F3_labeled/train`, while diagnostic/evaluation references use test-recording names. Different directory names do not prove disjoint recordings, edited copies, sessions or people. There is no retained manifest comparison establishing that all 24 evaluation cases were absent from training and scaler fitting, nor a documented leave-person/session/campaign-out run. No retrospective claim is made about when the author recognized these issues.

Use **window-split validation** for the Keras metrics and **recording replay under the retained configurations** for the CSV results. Neither “independent held-out evaluation” nor “same-source replay” is established for every exported recording; both would require provenance not retained here. The overall internally confirmed comparison can be reported without claiming unseen-driver generalization.

### T9-04 — Historical feature scaling, preprocessing and normalizer pairing

The inspected model path removes each tap's complex mean, applies the high-pass filter with `b=[1,-1]`, `a=[1,-0.9]`, computes a two-sided Hann STFT of length 15/hop 1/FFT 64, shifts frequency bins, takes linear magnitude, and applies feature-wise StandardScaler normalization. Four taps in order 5,6,7,8 produce `(64,136,4)` per window. The scaler flattens each sample to 34,816 feature positions and fits a mean/scale for each position across fitting samples.

Historical configuration/metadata fields say signal scale “dB,” but those fields are not an executed log operation. Conversely, current linear-magnitude code is not an immutable copy of every August execution path. Neither HDF5 input shape nor a normalizer's dimensionality proves whether its inputs had been logarithmically transformed. A source-version/data signature resolving every historical run is not retained.

All listed GUI run records leave explicit normalizer and cache inputs blank, requesting raw preprocessing rather than an explicitly named pretrained scaler/cache. The current route would fit before splitting. That is the correct description of the recorded request plus inspected behavior, not proof of every historical fitted array. Dated metadata preserves nominal settings, while shared normalizer filenames can be overwritten by later preprocessing.

For the report, use **“normalized STFT magnitude features, with fixed window/filter/tap settings”** when describing the saved experiments. Explain the current implementation more precisely if needed, while retaining the historical scale discrepancy. Do not present the labeling tool's independently normalized dB maps or raw Energy channel as those model tensors.

### T9-05 — Architecture and hyperparameter rationale

The code and saved configurations establish the design, while the author establishes its purpose: duration variation prompted the temporal-model comparison. Frequency-only `(2,1)` pooling preserves all 136 time steps in the hybrid. CNN→LSTM presents extracted local features to recurrence; LSTM→CNN processes the STFT sequence before convolution; the sandwich places temporal encoding between local feature stages.

The initial hybrids contain either three compact 32/64/128-filter blocks or two sandwich blocks 32/64, one 64-unit unidirectional LSTM, attention width 32 with a five-step Conv1D scorer, top-k=5, dense width 32, dropout and L2 around `1e-4`. A six-block CNN is the recorded reference. This gives different capacities; it does not show that smaller capacity was an externally imposed requirement.

A reasonable engineering interpretation is to retain temporal resolution, combine selective and global context, regularize learning, and explore size/performance tradeoffs. That is the mechanism's rationale, not a recovered record of how each numerical value was chosen. A 64-unit unidirectional LSTM is implemented; no retained comparison proves it was optimal or selected for a causal/live-inference requirement. Likewise, the five attention positions do not require a contiguous five-step kick.

Recorded runs used Adam at `1e-6`, overriding the builder's `1e-3` compile default. Preliminary tuning trials, colleague advice, hardware constraints and contemporaneous reasons for that low rate or convolution depth are not recorded. Do not attribute them to a named reviewer or claim an exhaustive hyperparameter search.

### T9-06 — What was controlled and what the placement comparison can establish

The initial three hybrids share the binary STFT input interface, LSTM width, temporal-summary concept, final sigmoid, recorded batch size 16, Adam `1e-6`, 50 epochs, validation fraction 0.2, seed 50, no class weights and the same named training root. The first two store three 32/64/128-filter CNN blocks with similar dropout; the sandwich deliberately uses two smaller blocks. Reversing stage order changes the sequence feature width and therefore parameter count even when layer widths share names.

The pure CNN stores six convolution blocks, `(2,2)` pooling, Flatten and dense widths 128/64/32. It was trained for 60 epochs with seed 42. The hybrids preserve time with `(2,1)` pooling and use a different summary/head. Exact immutable data populations and historical inference configurations are not tied to every export.

No multi-seed distribution, confidence interval, repeated controlled-capacity comparison or one-variable ablation is retained. The author's stated purpose was to compare the existing CNN with practical hybrid alternatives motivated by unusual-duration patterns. It was not documented as a statistically controlled causal placement study.

**Report wording:** “Under the tested configurations, the pure CNN performed better overall; the compact hybrids reduced parameter count, and their placement variants showed different scenario behavior.” Avoid “moving LSTM alone caused a 10.18-point drop” because other architecture/data/pipeline differences are not held fixed. A measured ranking of tested solutions is still a valid completed comparison result.

### T9-07 — Why ML-evaluated window counts differ

The aggregate exports themselves resolve part of this question. Each run lists 60,409 candidate windows across 24 cases, but the initial hybrids send only 45,473 through ML. Summed recorded prefilter rejection columns account exactly for the difference:

| Export label | Candidate windows | Median-power rejects | Min-power rejects | Total not ML-evaluated | ML-evaluated |
| --- | ---: | ---: | ---: | ---: | ---: |
| CNN→LSTM | 60,409 | 14,855 | 81 | 14,936 | 45,473 |
| LSTM→CNN | 60,409 | 14,855 | 81 | 14,936 | 45,473 |
| Sandwich | 60,409 | 14,855 | 81 | 14,936 | 45,473 |
| Pure CNN | 60,409 | 0 | 0 | 0 | 60,409 |
| `2spreadft` | 60,409 | 7,058 | 294 | 7,352 | 53,057 |
| `generated_filter` | 60,409 | Not separately established here | Not separately established here | 0 | 60,409 |

For each initial hybrid, median rejects split as 255 positive-window-GT and 14,600 negative-window-GT; min-power rejects are 18 and 63. These are counters against window ground truth, not a count of whole TP/TN files. Matching totals show matching recorded rejection counts, not necessarily bitwise identity of every selected window.

The inspected GUI batch path uses stride 2 and batch inference size 64. Prefiltered windows receive a negative final decision with `ml_inference_run=False`, so they are excluded from ML confusion counts. They remain in the candidate/expected-kick context and can contribute to missed labeled kicks. Postvalidation follows ML; this path also applies a fixed 0.5 confidence floor before the optional validator, distinct from the model's configurable inference threshold.

Exact historical thresholds, gate state, mode overrides and tap layouts are not stored in the CSVs. Zero rejects does not prove the master filter switch was off. No retained same-window/same-pipeline four-model table establishes an architecture-only effect. Describe the recorded complete configurations, using the rejection table rather than assigning today's settings retrospectively.

### T9-08 — Correct meaning of false-positive and spurious counters

The implementation resolves the counter assignments without running a model:

| Field | Actual source and unit | Report interpretation |
| --- | --- | --- |
| ML `FP` | Increment once when ML ran, its pre-postvalidation predicted class is positive, and window GT is negative | Classifier-positive windows on negative window labels, among ML-evaluated windows |
| “False Positive Windows” | Metrics tracker increments when the final pipeline decision is positive and associated physical-kick ID is absent | Accepted positive window decisions not associated with a labeled kick; not necessarily distinct physical false events |
| Per-case “Spurious Kick Events” | Separate statistics field initialized to zero; metrics conversion does not populate it | Its zero values do not certify zero false triggers |
| Person-summary “Spurious Kick Events” | Aggregator adds the same `false_positive_events` value used for the FP-window heading | A copied aggregate of the accepted-positive-window counter, not independent clustered-event evidence |

The corrected explanatory totals from existing records are:

| Export | Raw ML FP windows | Final positive windows without associated kick | Per-case spurious field | Unique unmatched physical events |
| --- | ---: | ---: | ---: | --- |
| CNN→LSTM | 15,521 | 33 | 0, unpopulated field | Not recoverable from aggregate export |
| LSTM→CNN | 13,915 | 44 | 0, unpopulated field | Not recoverable from aggregate export |
| Sandwich | 16,357 | 47 | 0, unpopulated field | Not recoverable from aggregate export |
| Pure CNN | 7,527 | 14 | 0, unpopulated field | Not recoverable from aggregate export |
| `2spreadft` | 9,264 | 75 | 0, unpopulated field | Not recoverable from aggregate export |
| `generated_filter` | 6,932 | 26 | 0, unpopulated field | Not recoverable from aggregate export |

Postvalidation/debounce can reduce final-positive decisions, explaining why those counts differ from raw ML FP. But a debounce policy does not establish that the remaining count is one-to-one with physical false events. Exclude the zero spurious column from a performance claim and do not use person summaries as an independent confirmation. New timestamp-level event grouping would be needed for a unique-event metric; none was performed here.

### T9-09 — What the 501-kick figures measure

The CSV simulator forms labeled kick intervals from consecutive `kick_active=1` rows. It starts/ends runs on transitions and also includes a run beginning at the first row or ending at the last. The expected count for a positive recording is the number of those runs; a negative recording expects zero. If counting fails, the GUI helper can fall back to one expected event, so the counting implementation alone is not an independent manual validation of every label run.

For each candidate window, the batch worker searches the inclusive range from its starting to ending `Sequence_ID`, asks the simulator for a physical-kick ID, and keeps the first found. A final positive decision increments that kick's detection count. At finalization, the number of distinct IDs with at least one accepted positive window is reported as detected. Multiple windows can count for one kick; a single window is assigned at most one ID, even if it spans multiple labeled kicks. This is coverage, not one-to-one matching of timestamped detection events.

**Association assumption discovered by static inspection:** the simulator's lookup expects a zero-based CSV row index, while the worker passes values from the radar `Sequence_ID` range. Correct association therefore depends on those coordinates being compatible in the dataset. Nonzero sequence origins, row removal, counter resets or concatenated cuts can break that assumption. No retained dataset-level validation proves that equivalence for every reported case. This is a potential association defect; it is not proof that every retained count is wrong.

No pre/post timestamp tolerance is used by this GUI association path. The separate two-recording diagnostic uses one-to-one time-based matching with 200 ms pre/500 ms post tolerances and must remain separate. Describe the 493/501 and hybrid ratios as **exported labeled-kick coverage under the recorded evaluator**, not an independently calibrated event-recall or latency measurement.

### T9-10 — Window-label rules and duration-related selection effects

Training accepts a compressed label pattern `[1]` or `[0,1,0]` as positive, `[0]` as negative, and skips partial/other patterns such as `[0,1]` or `[1,0]`. It also skips windows with a consecutive `Sequence_ID` jump above 5. TP/TN folder type determines stride, and TN labels are forced to zero in extraction. Failed files can be logged and skipped.

The replay buffer uses the same positive-pattern definition, but it returns False for partial/other patterns rather than removing those candidate windows. Such windows can therefore contribute negative-window labels to replay confusion statistics even though they were absent from training's accepted examples. A model can respond to part of a real gesture and still receive an ML window FP under that convention. This is a concrete difference in sample treatment, not proof that it caused all recorded precision loss.

A long event need not yield zero positives: an interior all-one window is accepted. A shorter event can yield a complete `[0,1,0]` window. Boundaries, stride, recording length and gaps determine what examples exist. The number of excluded short/long events is not retained and was not recomputed.

The current local 470–1,870 ms duration limits apply to **the span of candidate detections in validator history**, not directly to annotated physical kick duration. Their presence does not mean the model accepts variable windows or excludes every physical event outside that exact duration range. Whether those settings were active in each August export is unknown. Historical extraction losses and model errors cannot be quantitatively separated without per-run lineage and traces absent from these exports.

### T9-11 — Why validation and replay results differ

The distinction can be stated numerically and methodologically without inventing a diagnosis:

| Initial model | Final window-split validation accuracy | Replay ML micro accuracy | Replay ML micro precision | Exported labeled-kick coverage |
| --- | ---: | ---: | ---: | ---: |
| Pure CNN | 100.0000% | 86.7934% | 66.7286% | 493/501 = 98.4032% |
| CNN→LSTM | 98.8687% | 64.6340% | 48.6638% | 483/501 = 96.4072% |
| LSTM→CNN | 97.6671% | 64.4404% | 48.3367% | 442/501 = 88.2236% |
| Sandwich | 98.4962% | 62.7009% | 47.2814% | 488/501 = 97.4052% |

The validation metric uses randomly divided accepted windows. Replay uses continuous candidate windows, including partial patterns treated as negative, and has its own inference/filter/postvalidation settings. Normalization-before-split and substantial overlap can make validation optimistic. Changed data distributions, class mix or historical scaler pairing are additional possibilities, but no controlled record quantifies their causal contribution.

High labeled-kick coverage only requires at least one accepted associated window per interval; it does not require all surrounding windows to classify correctly. Thus high coverage can coexist with low raw window precision. The pure CNN's 7,527 raw ML FP windows and 14 final positive windows without an associated kick illustrate different stages, not contradictory arithmetic.

The low-kick/swipe counts in T9-12 are concrete misses. No retained incident trace establishes one definitive explanation for the entire validation/replay gap. Present both metrics and their denominators; retain the internally confirmed overall comparison without calling validation accuracy a general reliability rate.

### T9-12 — Difficult scenarios and participant metadata

For `20260722T165435_TP_lowkick_F3_amadeo_xxx`, 26 expected label runs are exported. Pure CNN reports 20 detected, CNN→LSTM 17, LSTM→CNN zero and sandwich 17. For `20260722T165554_TP_Swipekick_F3_amadeo`, the corresponding counts are 32/32, 29/32, 12/32 and 31/32. These are concrete scenario differences supporting discussion of model behavior.

The folder names do not establish measured foot amplitude, distance, angular trajectory, duration category, clothing or sensor placement. “Low-kick” is not a numerical short-duration definition. A learned representation bottleneck, normalization problem or sequence-model failure could be investigated, but none is a proven diagnosis of the LSTM→CNN result from aggregate counts alone.

Person metadata is not a participant register. In the export code the displayed person string is derived from the final underscore-separated case-name token. Consequently, `amadeo_xxx` becomes `xxx`. The retained strings `Daban`, `Dadan`, `amadeo` and `xxx` do not establish four different people, and the record does not resolve spelling differences or placeholders.

Expected-event counts derive from labels rather than predictions, but independent human review of every ground-truth count and participant identity is not documented. Use “the recording labeled …” and preserve the literal identifiers for lookup. A report can explain the difficult examples without describing a verified multi-participant generalization study.

### T9-13 — Best, final-history and evaluated checkpoint

The result tables explicitly use the **final recorded history row**, with highest-validation-accuracy epochs supplied separately. Initial CNN→LSTM and LSTM→CNN reach their highest validation accuracy at epoch 50, pure CNN at epoch 60, and sandwich at epoch 49. The later deep hybrid first reaches its highest accuracy at epoch 25 and has 30 recorded epochs out of 50 requested.

The best checkpoint is selected by `val_accuracy`. The shared early-stopping helper monitors `val_loss` and restores its best weights; ReduceLROnPlateau also monitors `val_loss`. A saved final model may therefore contain restored weights that differ from the last history row, and the highest-accuracy epoch need not have the lowest loss. Checkpoint type is consequential even when all files share an architecture.

Saved GUI JSON retains the final output path but the evaluation CSV does not retain the selected checkpoint basename/hash. The analysis launcher currently selects the August CNN-only best checkpoint; that does not identify every older GUI export or diagnostic report. The later 30/50 JSON does not record the termination reason, so manual stop versus early stopping cannot be assigned as a fact.

**Caption rule:** “Final recorded window-split validation metrics” for the history table; “recording-replay results under the retained export labels” for the coverage table. Do not imply that all validation numbers were remeasured on the exact checkpoint subsequently replayed.

### T9-14 — Training durations and resource comparison

The timer starts immediately before `model.fit` and stops immediately afterward. It therefore includes the training loop, validation and callbacks/checkpoint activity occurring during fit, and data-pipeline work consumed there. It excludes the earlier raw preprocessing, split, model construction and dataset setup, and excludes the later final-model/JSON saves. It is not total task elapsed time.

Recorded fit durations are pure CNN 4,171.69 s for 60 epochs; CNN→LSTM 6,408.38 s for 50; LSTM→CNN 6,690.10 s for 50; sandwich 6,089.59 s for 50; later deep hybrid 4,712.14 s for 30. Initial hybrid totals are about 1.536×, 1.604× and 1.460× the CNN total respectively. These are run observations with differing architectures, populations and epoch counts, not controlled speed ratios.

Run settings request GPU memory growth and prefetch, with mixed precision/XLA disabled. They do not retain an adequate per-run CPU/GPU model, actual device visibility, memory pressure, concurrent workload or hardware-normalized throughput record. A flag does not prove execution on a particular GPU. No comparable peak-memory or inference-latency benchmark is retained.

For scale context only, one float32 sample contains 64×136×4=34,816 values. A 73,687-sample feature array needs about 10.26 GB before split/framework overhead. This is calculated storage, not a measured process/VRAM peak. The final report's strongest size result is the parameter-count reduction, not a claimed runtime acceleration.

### T9-15 — Attention, top-k and time-preserving pooling

The mechanisms are explicit. Frequency-only pooling keeps all 136 STFT time positions. The summary applies a width-32 tanh projection, a five-step Conv1D logit scorer and softmax over time; it combines the weighted feature sum with the mean of the five highest-logit feature vectors and a whole-window feature mean. These branches supply selective and surrounding context.

Averaging several selected positions can dilute reliance on a single isolated maximum, but does not mathematically guarantee spike rejection. Top-k positions need not be contiguous, and features can already encode a transient through convolution/recurrent context. Attention weights are learned for classification; they are not a calibrated physical kick-onset detector.

No retained experiment removes attention, removes top-k, changes pooling alone or compares an otherwise identical simpler summary. There is no recorded attention-versus-visible-interval inspection or measured robustness gain specifically attributable to those branches. The three architecture outcomes do not isolate the attention mechanism because it is shared and other settings vary.

**Report wording:** “I used a temporal summary combining learned attention, selected-step averaging and global context to represent the sequence.” Explain the intended rationale if useful; do not write that it demonstrably eliminated spikes or caused the observed parameter/performance result. Controlled ablation is a possible later investigation, not an uncompleted requirement of the delivered task.

### T9-16 — Hybrid fine-tuning controls and what was exercised

The implemented policy locates Conv2D/CNN components and recurrent layers by type/name, resets trainability, selects CNN all/last-block/frozen, independently trains/freezes recurrence, and keeps the remaining classification path trainable. Shape bridges and pooling generally have no weights; attention Dense/Conv1D layers belong to the remaining trainable path. Named batch-normalization components follow the CNN policy.

For “last block,” the code selects the final Conv2D and recognized CNN components at or after its position. It does not assume all CNN layers precede the LSTM, so it accommodates the three named orders. It validates the requested policy and hybrid composition, and the GUI checks single-input shape compatibility before recompile. The predicate targets Conv2D plus recognized recurrent layers, not every possible nested/custom legacy graph.

Internal completion/testing is author-confirmed, but the historical list of tried train/freeze combinations, before/after weight comparisons, batch-normalization updates and input-mismatch cases is not retained. The November smoke invocation applied last-block training with recurrence frozen to each current order; that checks configuration execution, not an August training score or weight-change experiment.

The retained scored `ft` and `ft2` runs use CNN-only models, the manual policy and zero frozen layers. Thus the supported outcome is completed **functional control and integration**, without assigning a numerical selective-hybrid adaptation gain. Do not relabel the CNN adaptation scores as evidence for that gain.

### T9-17 — Meaning of the two CNN adaptation runs

The recorded chain is:

```text
six-block pure CNN best checkpoint
  -> ft: 3 epochs on a finetune data root
  -> ft_best checkpoint
  -> ft2: 2 epochs on the finetune2 data root
```

Both runs use batch size 16, Adam `1e-6`, validation fraction 0.2, seed 42, no class weights, no explicitly supplied normalizer and no frozen layers. They are not selective hybrid adaptation. The first final-history validation figures are 95.7370% accuracy, 70.6714% precision and 100% recall. The second are 83.8188%, 0% and 0%; its best validation-accuracy history row is the first epoch at 87.7023%.

Dated `finetune2` metadata contains 3,087 samples, and the current cache at that reused location has 3,087 negatives and no positives. This supports the retained description of a negative-only cache; it does not recover the first run's population or an immutable exact source list for every earlier stage. Blank normalizer inputs request preprocessing without an explicitly reused scaler. A later evaluation's actual scaler pairing and intent to refit are not recorded.

No documented task-specific purpose distinguishes negative suppression, a workflow trial and a general improvement attempt for these two short runs. No separate positive-retention evaluation is identified. Zero precision/recall on an all-negative reference population cannot measure positive kick recognition, and accuracy there must not be presented as successful overall adaptation. These runs demonstrate recorded training/adaptation activity, with the exact scope above.

### T9-18 — `2spreadft` and `generated_filter` provenance

The retained labels identify supporting pipeline result files, not complete model identities. `2spreadft` reports 500/501 covered label runs, 53,057 ML-evaluated windows, 75 final positive windows without associated kicks and 9,264 ML FP windows. `generated_filter` reports 498/501, all 60,409 candidate windows ML-evaluated, 26 final positive windows without associated kicks and 6,932 ML FP windows.

The filenames do not prove that the model was a fine-tuned CNN, a particular hybrid placement, or the output of the current calibration script. No embedded model hash, normalizer identity, full filter configuration or training-run pointer establishes that mapping. The `2spreadft` rejection totals are recoverable as 7,058 median-power and 294 min-power rejects; the numeric thresholds and gate behavior producing them are not retained.

All exports use the same 24 case identifiers and summed 501 expected kicks, but their inference eligibility and other configuration conditions differ from the core comparison. Their high ratios should not replace the pure CNN row or be cited as a hybrid improvement without an established model association.

**Report treatment:** retain them as optional, explicitly labeled supporting pipeline results if discussing iterative investigation. For the central architecture conclusion, use the four identified model families and the author's confirmed overall result. No historical model identity is invented to make an unlabeled export appear fully reproducible.

### T9-19 — Self-contained per-run record and model identities

This table consolidates the retained architecture and run settings. All listed model inputs are `(64,136,4)` and binary outputs are one sigmoid unit. Parameter counts include batch-normalization state and exclude optimizer tensors.

| Run label | Saved graph | Total parameters | Recorded training | Data/split association | Evaluation-export association |
| --- | --- | ---: | --- | --- | --- |
| Pure CNN, `kick_train_20260807_203051` | Six Conv2D blocks 16/32/64/128/256/512; first three kernels 5×5, last three 3×3; 2×2 pools; Flatten; Dense 128/64/32 | 1,761,393 | 60 epochs, batch 16, Adam 1e-6, seed 42 | Named F3 training root; 7 Aug evening metadata 71,154 temporally associated, not immutable linkage | `cnn-only` family label; exact replayed checkpoint/scaler/config not embedded |
| `cnn-lstm` | Three Conv2D blocks 32/64/128, 3×3 and 2×1 pools; LSTM64; summary; Dense32 | 381,441 | 50 epochs, batch 16, Adam 1e-6, seed 50 | Same named root; exact population/class split not immutably linked | `cnn-lstm` label; same exact-identity limitation |
| `lstm-cnn` | LSTM64; reshape; three Conv2D blocks 32/64/128 with 2×1 pools; compact sequence/summary; Dense32 | 208,545 | 50 epochs, batch 16, Adam 1e-6, seed 50 | Same named root; original experiment ID `kick_train_20260807_111911` | `lstm-cnn` label; same exact-identity limitation |
| `sandwich` | Conv32; LSTM64; Conv64; 3×3 kernels/2×1 pools; summary; Dense32 | 297,537 | 50 epochs, batch 16, Adam 1e-6, seed 50 | Same named root; exact population not immutably linked | `sandwich` label; same exact-identity limitation |
| Later `hybrid` | Six Conv2D blocks 16/32/64/128/256/512, 2×1 pools; LSTM64; summary; Dense32 | 1,774,081 | 30/50 epochs, batch 16, Adam 1e-6, seed 50 | 14 Aug metadata/cache 73,687: 43,352 negative/30,335 positive; no immutable manifest | No identified corresponding 501-kick export |
| `ft` | Loaded six-block pure CNN; manual policy, all layers trainable | 1,761,393 | 3 epochs, seed 42, batch 16, Adam 1e-6 | Finetune root; exact historical class counts not retained | No dedicated positive-retention result identified |
| `ft2` | Loaded `ft_best`; same CNN/manual policy | 1,761,393 | 2 epochs, seed 42, batch 16, Adam 1e-6 | Finetune2 root; retained 3,087-label-zero cache | No dedicated positive-retention result identified |

All run records select raw preprocessing, leave explicit normalizer/cache inputs blank, use validation fraction 0.2 and no class weights, and request prefetch/memory growth with mixed precision/XLA disabled. Nominal filter/STFT/taps are provided in the portable feature-contract table; historical log-vs-linear scale and exact fitted normalizer linkage remain the bounded issues in T9-04.

**Separate candidates:** `config.py` also contains an eight-convolution CNN candidate with two extra 512-filter unpooled blocks. The default GUI does not pass that dictionary to its CNN builder, and the saved reference graph has six blocks. The final default hybrid builder's six-block CNN→LSTM is likewise different from the initial compact comparison. None of these candidate settings should be assigned to the wrong saved score.

**Minimal caption:** “Recorded solution comparison, binary four-tap STFT inputs. Validation is a random window split; recording results use the retained evaluator/configuration labels. Saved graph identifies model capacity; exact immutable data/scaler/replayed-checkpoint linkage is not retained for every run.” This supplies the necessary context without repository access.

### T9-20 — Actual audit/repair history and continuity after row removal

The data-quality utility's implemented purpose is to prevent non-finite real/imaginary feature values from propagating through filtering, STFT and normalization into training losses. It records cell/line/Sequence_ID locations and can audit a file or discover combined CSVs under a dataset. Its explicit fix mode removes contaminated rows, creates a new backup name by default, writes/verifies a replacement and swaps it into place.

The available documents do not identify a specific motivating loss trace, actual audited/repaired dataset list, defect totals, removed rows or an executed fix command. The earlier reference explicitly describes capability rather than asserting a historical repair campaign. No cleaning was run while answering these questions.

The rewrite preserves remaining row contents and Sequence_ID/timestamp values rather than synthesizing replacement samples or renumbering them. This leaves evidence of gaps. The training extractor rejects a window only when a consecutive Sequence_ID difference exceeds 5; smaller gaps can still be accepted and treated as adjacent samples by a fixed-cadence STFT. The code therefore does not guarantee perfect gap accounting merely because a sequence check exists. Replay's row-index/Sequence_ID association adds the separate concern in T9-09.

Cache and scaler regeneration after a change is necessary for a claim that a result uses cleaned inputs. No per-run regeneration manifest is retained to establish that historical link. Report the implemented diagnostic/explicit-removal tool, not a verified count of cleaned experiments or an automatically continuity-corrected dataset.

### T9-21 — Calibration methodology and selected threshold provenance

The calibration script computes, for each candidate tap, median spectral power `median(abs(FFT(window))**2)` on sliding raw CIR windows. It groups labeled kick support by context. Event support is the strongest minimum power over a required consecutive-window run; a safe threshold is selected per context, and the global threshold is the minimum of those context-safe values. This lets weak contexts constrain the choice rather than letting strong kicks dominate it.

Defaults include 150-frame windows, stride 1, batches of 2,048, nominal 10 ms frame period, two consecutive passes, target per-context recall 0.98, post-event allowance 500 ms, negative guard 200 ms and minimum background rejection 10%. Candidate taps are ranked by background rejection/worst-context recall. The JSON recommendation is explicitly provisional, disables other min/spread filtering and asks for held-out end-to-end validation.

The local shared threshold is 81,211.86519845916 on raw index 4; the spread threshold is 71,608.64670265438. No retained calibration output ties those exact numbers to a source/context list, selected candidate, measured rejection figure or independence from the final evaluation cases. Neither their precision nor the existence of the script proves the values came from this algorithm.

Thus method and local settings are known; their historical selection route—calibration, another diagnostic or manual tuning—is not recorded. The report may explain the tool and its rationale, but should not invent a held-out calibration result or assign a context-recall guarantee to the deployed-looking numbers.

### T9-22 — Different diagnostic replay outcomes on the same low-kick recording

The two retained diagnostic states can be compared from saved traces alone:

| Low-kick `amadeo_xxx` trace | Comparison with Daban swipe recording | Comparison with JIang low-kick recording |
| --- | ---: | ---: |
| Candidate trace windows | 4,696 | 4,696 |
| Prefilter pass | 2,905, 61.8612% | 3,955, 84.2206% |
| Mean raw ML confidence over trace | 0.310311 | 0.084639 |
| Mean filter-masked/production confidence | 0.255772 | 0.081672 |
| Mean accumulated confidence | 6.394300 | 2.041260 |
| Matched expected kicks | 18/26 | 8/26 |
| Missed / phantom events | 8 / 0 | 18 / 1 |

Both text reports use a 250 ms accumulator, threshold 12.5 and 500 ms debounce. The larger pass fraction does not imply a larger accumulated signal: the second retained trace has much lower raw/masked mean confidence. That directly explains why pass fraction alone cannot predict the detection count. The means are arithmetic from saved CSVs, not a new model run; they do not uniquely identify what caused confidence to change.

Checkpoint/scaler/filter identities and the exact code state are not fully recorded in these reports, so the changed input cannot be named with certainty. The current launcher's model is not proof of an older report's model. The diagnostic uses stride-1 trace generation and timestamp matching, whereas the full-dataset GUI uses a different window/coverage contract; the same low-kick case has 4,696 diagnostic windows versus 2,348 candidate windows in its GUI export. Keep these investigative examples separate from the 24-case result table.

### T9-23 — Effective local spread, gate, taps and duration behavior

The inspected local shared configuration selects median-power threshold 81,211.86519845916 at raw index 4; min-power disabled; spread enabled on raw indices `[0,1,2]`, active threshold 71,608.64670265438 and maximum active count 3; gate two consecutive passes for 2,090 ms; debounce 200 ms; candidate-duration bounds 470–1,870 ms; model tap offset 3; inference threshold 0.4.

With three monitored spread taps and rejection defined as active count **greater than** 3, spread rejection cannot fire on those three counts. That effective behavior is verified. Whether the author intentionally neutralized spread filtering, was exploring settings or overlooked it is not documented. Do not label it a deliberate optimization or a diagnosed defect without such evidence.

For the batch runner with model taps `[5,6,7,8]`, offset 3 prepends `[2,3,4]`, producing raw order `[2,3,4,5,6,7,8]`; raw index 4 is physical tap 6 and slicing away the prefix restores the model's four taps. Other live handlers can have different slicing, so the batch mapping is not automatically a verified bench/live mapping. Current comments describing older six-tap layouts are stale.

Gate state determines inference eligibility, debounce limits accepted candidate timing, and duration bounds test candidate-history span rather than anatomical kick duration. Historical experiment-specific switches/values and isolated measured effects are not retained. The concrete historical filter evidence is the rejection-count table in T9-07; the local numeric configuration must not be copied backward into every run.

### T9-24 — Completed conclusion, practical interpretation and personal lesson

The author's confirmed internal conclusion is explicit: **the compact hybrid versions reduced model size, while the existing pure 2D CNN performed better overall**. The retained four-model comparison supports this at the reported aggregate level: pure CNN leads final window-split validation accuracy and exported labeled-kick coverage, while its stored parameter count is higher than the initial compact hybrids. It also has fewer final accepted-positive-window-without-kick counts in these exports. The pipelines differ, so these are recorded-solution outcomes rather than a one-variable causal proof.

The precise team selection weights, target-runtime constraints, reviewing role, communicated recommendation and accepted follow-up are not recorded. Do not turn the conclusion into a formal production selection or claim that a size-constrained hardware team adopted a hybrid. The data establishes a tradeoff; whether that tradeoff was acceptable for a particular target is a separate decision.

An appropriate technical recommendation for the report is to retain the pure CNN as the stronger overall reference **within the completed study**, while documenting compact hybrids as smaller tested alternatives. This expresses the finding; it does not invent a release decision.

A grounded lesson is that a temporal-model hypothesis must be tested, and additional architectural complexity is not synonymous with improved detection. Parameter count, classification behavior, event/coverage semantics and data handling need separate assessment. This is a suggested reflection supported by the work; personal conversations or feelings are not supplied as facts.

### T9-25 — Deployment, runtime and generalization beyond internal testing

The shared runtime configuration still selects the earlier `MK8.2.1_tn_incremental_20260416_145456` model with its normalizer. The local diagnostic launcher selects the August pure CNN best checkpoint. These establish configured selections, not execution logs proving every compared model was run live.

No retained hybrid ONNX artifact, successful conversion record, target latency/VRAM benchmark, production promotion, customer-release record, independent person/campaign holdout or scored selective-hybrid positive/negative adaptation evaluation is identified in the scoped materials. The project has relevant general tooling, but its existence does not establish those outcomes. Model parameter count and HDF5 bytes are storage descriptors, not measured deployment performance.

The November model-build/CPU-forward/deserialization smoke checks were technical extraction checks, outside the internship period. They neither replace the author's established internal testing nor create a retrospective hardware deployment result. No such execution was repeated in December.

**Report scope:** completed, internally tested architecture comparison and integrated annotation/training/analysis tools, with the smaller-hybrid/better-overall-CNN conclusion. Live promotion, conversion portability, stronger holdouts and controlled adaptation can be described as possible later work. They are not required to qualify these two internship tasks as completed, and they should not be claimed as achieved without additional documented results.

## Per-run quantitative capsule for the report

This condensed table contains the principal recorded numbers. Validation is the last history row. Coverage is the aggregate retained GUI-export count, with the association/denominator conditions described in T9-07–T9-13. The later deep hybrid and two short CNN adaptation runs are separate experiments, not replacements for the initial comparison.

| Solution | Parameters | Final validation accuracy | GUI-export coverage | ML-evaluated / candidate windows |
| --- | ---: | ---: | ---: | ---: |
| Pure 2D CNN | 1,761,393 | 100.0000% | 493/501, 98.4032% | 60,409/60,409 |
| Compact CNN→LSTM | 381,441 | 98.8687% | 483/501, 96.4072% | 45,473/60,409 |
| Compact LSTM→CNN | 208,545 | 97.6671% | 442/501, 88.2236% | 45,473/60,409 |
| Sandwich CNN→LSTM→CNN | 297,537 | 98.4962% | 488/501, 97.4052% | 45,473/60,409 |
| Later six-block CNN→LSTM | 1,774,081 | 99.9932% | No identified matching export | Not established |

The three compact models have 78.3444%, 88.1602% and 83.1079% fewer parameters than the pure CNN. The later deep hybrid does not share that size reduction, so “the tested compact hybrids were smaller” is the precise statement. Report the first four as the central tested comparison; use the later configuration only if the report has room and needs that additional development detail.

## Report-writing guide from these two files alone

### What to put in a 20–25-page, nine-task report

Use a short task account organized as **problem → concept → implemented approach → result → lesson**. For these two tasks, a combined diagram of annotation-to-training flow and one compact model comparison table can convey more than a long list of functions. The detailed source register, file hashes, all 42 question groups and full per-case tables can stay in the reference bundle.

| Report theme | Self-contained material to use |
| --- | --- |
| Challenge | Dominik's sequential, attention-intensive cut-out workflow; absent negative labeling/full STFT view. Duration variation motivating the CNN/LSTM comparison. |
| Theory/tools | Complex CIR taps, STFT time/frequency representation, frame-index association, GUI event/worker architecture, local CNN features, recurrent temporal modeling and parameter/performance tradeoffs. |
| Responsibilities | The author's sole implementation of the specified timeline/export/derived-view extensions and model-comparison/integration work during the internship. |
| Teamwork/testing | Existing project integration, assigned upstream account, internally tested completed tasks. No invented named reviewer/test-case chronology. |
| Results | Functional timeline and confirmed label export; smaller compact hybrids with lower overall performance than the pure CNN in the completed study. If using numbers, give their metric and configuration context. |
| Lessons | Stable data contracts, explicit label semantics, consistent preprocessing, separating window metrics from coverage/physical events, and accepting a tested hypothesis that does not improve the baseline. |

**Metric caption if using the table:** “Binary four-tap STFT model comparison. Validation uses a random window split. Replay coverage is the retained evaluator's count of labeled intervals associated with accepted positive windows; pipeline window eligibility differs between configurations. The results describe the completed internal study rather than independent unseen-driver reliability or a causal effect of LSTM placement alone.”

If the final report's page budget cannot accommodate that quantitative context, use parameter counts and the author's qualitative internally confirmed conclusion rather than displaying a reliability-looking percentage without its denominator. Technical detail can focus on why the architectures and interface were built.

### Concise task 8 prose

Dominik's existing radar labeling tool imposed a rigid sequential process requiring sustained operator attention. It provided cut-outs without a dedicated true-negative labeling workflow and did not expose the complete STFT strip for broader analysis. My task was to provide a less hands-on GUI with fuller signal context and an architecture that could support additional inspection views.

I implemented a continuous timeline combining the original camera recording with a multi-tap STFT spectrogram. Radar CIR samples contain complex values at discrete range taps; the STFT represents their evolution in time and frequency. The GUI associated the two views through the recorded camera-frame mapping and a shared playhead. It allowed direct navigation and editing of connected intervals labeled Kick, NoKick or Invalid. Long loading and export work ran through Python/Qt workers, while QML and JavaScript handled presentation and in-memory segment editing.

The confirmed-export stage applied consistent numeric labels and excluded Invalid segments before generating combined downstream data. An Energy view, computed as the sum of squared linear STFT magnitudes across taps, demonstrated extension beyond the individual tap displays. The task was completed and tested internally, with the functional result confirmed. The improvement concerns navigation, interaction and data visibility; no measured annotation-speed percentage or calibrated camera/radar timing error is assigned to it.

### Concise task 9 prose

I compared the existing pure 2D CNN solution with CNN–LSTM hybrids to investigate whether explicit temporal modeling could improve recognition of kick patterns shorter or longer than standard examples. The model input was a fixed four-tap STFT tensor. CNN layers extracted local time–frequency patterns, while the LSTM processed a time-ordered representation. I compared recurrence before the CNN, after the CNN and between convolutional stages, using explicit shape conversions to preserve a common input/output interface.

The hybrid architecture preserved STFT time positions through frequency-only pooling and combined learned temporal attention, selected-step averaging and global context before binary classification. I integrated model selection and component fine-tuning with the existing PySide6 training workflow, including input-shape validation and separate CNN/recurrent trainability policies.

The completed internal testing concluded that the compact hybrids reduced model size, while the pure CNN remained better overall. The initial hybrids contained approximately 78–88% fewer parameters than the 1.76-million-parameter CNN reference. The recorded replay comparison also favored the CNN in aggregate labeled-kick coverage. Those values describe the retained configurations: the random window split, overlapping samples, preprocessing provenance and different replay eligibility prevent treating the numbers as an independent generalization rate or isolating LSTM placement as the only causal variable. The important outcome was an implemented and tested comparison that established a practical size/performance tradeoff rather than confirming the initial temporal-model hypothesis.

## Information boundaries already resolved for writing

The following unavailable historical details should be omitted, not turned into further repository-reading requirements: exact internal test-session/reviewer records; measured physical synchronization error and camera FPS for every campaign; anatomical annotation SOP and per-label disagreement records; immutable source-file and scaler linkage for every run; numeric duration groups; exact replayed checkpoint and full historical gate/filter settings; independent holdout provenance; unique false-event counts from aggregate CSVs; measured target runtime; and private decision conversations. Their absence does not prevent a conceptually clear account of the completed tasks and confirmed comparison conclusion.

When writing with a separate agent, provide **this file and the companion technical reference together**. Treat the clarified metric definitions here as authoritative over abbreviated “event recall” or unresolved-counter wording in older text. No access to code paths, commits, private earlier-machine directories, this chat, or the question document is needed for the supported account.



