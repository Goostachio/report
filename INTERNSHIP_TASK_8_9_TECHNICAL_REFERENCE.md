# Internship tasks 8 and 9 — technical reference and report drafting base

**Author of the internship report:** Đào Hồng Minh, student ID 10422051, Computer Science, Vietnamese–German University.  
**Internship:** Bosch Global Software Technologies, Embedded Software Intern, 2 April–28 August 2026.  
**Reference prepared:** from the project files inspected on **14 November 2026**, together with the author's confirmed account of ownership, timing, task purpose, and internal testing. The inspection date is not the development or completion date.  
**Scope:** the author's task 8 and task 9 work in `sdk_0_13_0`, including the specified committed and uncommitted changes, supported by the internship documents and saved model/analysis results.  
**Authorship and timing:** the specified work was solely developed by **Đào Hồng Minh during the internship**. The assigned `APAC\TDI5HC` identity was used for upstream access because an intern project account was unavailable.  
**Completion:** both tasks were completed and tested internally during the internship, and their results were confirmed.

**Clarification companion, 7 December 2026:** [ANSWERS_TASKS_8_9.md](ANSWERS_TASKS_8_9.md) answers all 42 task-specific question groups and adds the report-writing guide, acquisition provenance and precise evaluator/counter definitions. Keep these two Markdown files together as the portable source bundle; no repository or chat access is needed for the supported report account. Where this reference abbreviates the exported ratio as “event recall,” read it as the labeled-kick coverage defined in §§7.5–7.9 and in answers T9-08/T9-09. The December review inspected files only and did not run the project.

This is the self-contained source document for writing the task 8 and task 9 portions of the full internship report. It contains the problem, purpose, personal responsibilities, implementation, technical decisions, internally confirmed results, and interpretation. The full descriptions and extracted tables are included here; writing these task sections does not require reopening the codebase, commit history, model files, or evaluation exports. File names in the text and optional source register identify components and original artifacts, rather than substituting for their explanation.

The author's confirmation establishes personal ownership, internship timing, completion, and internal testing. The technical descriptions and numerical tables preserve the implementation and experiment details. Engineering interpretations explain the results within their recorded conditions; proposed improvements are separated from the completed task scope. Saved experiment configurations can differ from the final builder defaults, and those differences are documented here.

## Contents

1. [Evaluation requirements and report guidance](#1-evaluation-requirements-and-report-guidance)
2. [Personal ownership and completed work](#2-personal-ownership-and-completed-work)
3. [Shared radar and data-processing context](#3-shared-radar-and-data-processing-context)
4. [Task 8: continuous radar labeling and annotation](#4-task-8-continuous-radar-labeling-and-annotation)
5. [Task 9: comparing pure 2D CNN and CNN–LSTM arrangements](#5-task-9-comparing-pure-2d-cnn-and-cnnlstm-arrangements)
6. [Training data, normalization, and execution](#6-training-data-normalization-and-execution)
7. [Recorded experiments and interpretation](#7-recorded-experiments-and-interpretation)
8. [Supporting analysis and calibration work](#8-supporting-analysis-and-calibration-work)
9. [Challenges, decisions, and lessons](#9-challenges-decisions-and-lessons)
10. [Report-ready narrative](#10-report-ready-narrative)
11. [Internal validation and reference checks](#11-internal-validation-and-reference-checks)
12. [Optional source register](#12-optional-source-register)
13. [Extracted quantitative appendices](#13-extracted-quantitative-appendices)

## 1. Evaluation requirements and report guidance

### 1.1 Task definitions from the evaluation

`Internship Evaluation.docx` describes task 8 as adding a feature to a UWB radar data labeling GUI with synchronized video playback, continuous STFT spectrogram visualization, and interactive timeline annotation, using Python, JavaScript, and QML.

It describes task 9 as compiling a hybrid CNN–LSTM model in Python with TensorFlow/Keras to classify radar kicks from STFT spectrogram inputs, with configurable layer ordering, temporal attention, and selective fine-tuning through a PySide6 interface.

**Practical purpose supplied by the author:** task 8 addressed the rigid workflow of Dominik's existing GUI labeling tool: continuous operator attention, sequential case handling, cut-outs without a true-negative labeling workflow, and no complete STFT strip for broader analysis. The goal was a less hands-on GUI offering a fuller view of the data and an extensible basis for inspecting additional STFT-derived aspects. Task 9 investigated whether adding an LSTM to the existing 2D CNN approach could improve detection of kicks shorter or longer than the standard patterns. Internal testing concluded that the compared hybrid versions reduced model size, while the pure 2D CNN retained better overall performance.

These are complementary parts of the same development cycle:

```mermaid
flowchart LR
    R[Recorded complex radar CIR and camera video] --> L[Task 8: inspect and correct time intervals]
    L --> C[Confirmed labels and combined radar CSV]
    C --> P[Training preprocessing and fixed STFT windows]
    P --> M[Task 9: compare pure 2D CNN and three CNN–LSTM arrangements]
    M --> E[Offline recording and event evaluation]
    E --> L
```

Task 8 changes the working process from attentive, sequential cut-out handling toward direct timeline inspection, explicit Kick/NoKick labeling, and a fuller STFT view that can accommodate additional derived channels. Task 9 tests a specific temporal hypothesis: whether recurrence improves recognition when a kick is shorter or longer than the standard pattern. The three LSTM placements provide alternative ways to process that temporal information relative to the CNN layers. The confirmed comparison outcome is a smaller hybrid model at the cost of lower overall performance than the pure 2D CNN. The labeling GUI's five-channel NPZ and the saved four-channel model-training cache have different concrete data contracts, fully described below; confirmed CSV export connects the workflows without making those NPZ formats interchangeable.

### 1.2 How the existing report draft should guide the writing

`Internship_report.docx` contains a developing report structure and writing notes rather than a completed technical account. Its central instruction is to explain the reasonable basis for decisions, the perspective at the time, and how subsequent problems were addressed. The following mapping keeps the final report focused.

The version reviewed on 7 December additionally specifies a **20–25-page report covering nine tasks**, emphasizing theory/concepts and technical substance with high-level description rather than exhaustive implementation minutiae. This document remains the detailed reference. For the final task sections, use the concise prose and selection guide in `ANSWERS_TASKS_8_9.md`; the full file maps, hashes and edge cases need not be reproduced in the report body.

| Existing report section | Material to use for tasks 8 and 9 |
| --- | --- |
| Introduction | Explain the move from university programming exercises to an existing automotive radar development workflow. State the practical goals: reduce the attention and sequential handling demanded by Dominik's labeling tool, provide a full STFT analysis view, and test whether a hybrid improves detection of unusually short/long kicks compared with the existing 2D CNN. Keep detailed layer descriptions for the task section. |
| Overview of the Host Organization / Background | Briefly locate the work in the UWB anchor and perfectly keyless feature domain. Present this as support for a radar kick-sensing development workflow; do not claim development of the entire vehicle platform. |
| Motivation | Connect signal processing, machine learning, GUI programming, and software integration to the author's interest in embedded/automotive engineering. Personal motivation needs the author's own confirmation. |
| Workplace Challenges and Problems Identified | Start with the operational problem: rigid sequential labeling, sustained operator attention, no explicit true-negative labeling workflow, and no complete STFT strip in Dominik's tool. Then explain short/long kick-pattern variation as the model-comparison motivation, followed by implementation challenges such as alignment, invalid samples, temporal axes, and evaluation metrics. |
| Technologies, Instruments, Tools and Applications Utilized | Explain CIR taps, complex signals, STFT, OpenCV video access, NumPy/pandas/SciPy, QML and JavaScript state, PySide6 signals/threads, TensorFlow/Keras, HDF5 checkpoints, and Git. Explain why each mattered. |
| Internship Tasks and Responsibilities | Use sections 4–8 of this reference for implementation, architecture, data flow, and the distinction between extensions and inherited infrastructure. |
| Organizational Communication and Teamwork | Explain integration with the existing labeling GUI and training/evaluation stack, internal testing, and confirmation of the completed results. The author solely developed the specified extensions and experiments. Detailed meeting dialogue, sprint estimates, and individual reviewer names are not recorded in this reference. |
| Result Achieved and Professional Skills Developed | Explain the completed, less hands-on timeline/analysis workflow and its extension through derived channels. State task 9's confirmed conclusion: the compared hybrids reduced size, but the existing pure 2D CNN remained better overall. Use the detailed tables to substantiate the tradeoff and explain reusable engineering skills. |
| Lessons Learns and Personal Evaluation | Discuss data contracts, temporal axes, reproducibility, checkpoint/configuration drift, layered validation, and careful interpretation of metrics. |

The Word draft also mentions personal notes. For tasks 8 and 9, this reference incorporates the author's direct clarification that the specified work was solely his, performed during the internship, completed, and tested internally with confirmed results. Specific meeting dialogue and customer demonstrations are outside the supplied account and are not invented.

### 1.3 Author-confirmed context for the final report

The following facts are established context throughout this document:

1. **Ownership:** Đào Hồng Minh solely developed the work within the specified task 8 and task 9 scope, including the relevant changes visible as committed, modified, or untracked files.
2. **Assigned account:** the `APAC\TDI5HC` identity was provided for upstream project access because the author did not have intern access. That account name and its associated personal name identify the access mechanism; the specified work remains Đào Hồng Minh's work.
3. **Timing:** the specified implementation and experiment work took place during the internship, **2 April–28 August 2026**. Its later inspection or uncommitted storage status does not move it outside that period.
4. **Completion and testing:** tasks 8 and 9 were wrapped up and tested internally, and the results were confirmed. Completion is stated on this basis, alongside the numerical records reproduced in this document.
5. **Task 8 starting problem:** the operational labeling tool was **Dominik's GUI labeling tool**. Its rigid process required full attention throughout labeling, handled each case sequentially, provided cut-outs rather than a labeling workflow for true-negative cases, and did not expose a complete STFT strip for further analysis.
6. **Task 8 purpose:** provide a less hands-on GUI workflow with a fuller view of the recording, explicit negative labeling, and an extensible way to inspect other aspects of the data through STFT-related visualizations.
7. **Task 9 purpose:** compare the existing pure 2D CNN with CNN–LSTM hybrids to investigate whether kicks shorter or longer than the standard patterns could be detected better. The LSTM was placed before, after, or between convolutional stages to compare different points of temporal processing.
8. **Task 9 confirmed conclusion:** the tested compact hybrid versions reduced model size, while the pure 2D CNN remained better in overall performance. The purpose was to determine that tradeoff through testing, rather than to assume that a hybrid must improve detection.
9. **Use of this reference:** this document is the sole technical base needed to write the two task sections. Commit identifiers are not required citations or follow-up reading; their technical content has been incorporated into the explanations.

## 2. Personal ownership and completed work

### 2.1 Sole ownership of the specified work

**All implementation and experiment work within the scope specified for these two tasks belongs to Đào Hồng Minh and was performed during the internship.** The author used the assigned `APAC\TDI5HC` identity to submit upstream changes because project access was unavailable under an intern identity. The displayed account name must therefore not be credited as a separate developer for this work.

Committed, modified, untracked, and ignored describe how material was stored when inspected. They do not qualify the author's confirmed ownership, the internship timing, or the completed and internally tested status of the tasks. The same attribution applies to the specified local extensions, hybrid builder, baseline adjustments, experiment results, and supporting analysis work.

The author integrated these contributions into an existing project. Dominik's earlier operational labeling tool supplied the workflow limitations that motivated task 8. The resulting application retains a segment grid as a review option and adds the continuous timeline, explicit labels, broader STFT analysis and associated integration described here. The general SDK/training infrastructure and existing 2D CNN supplied the setting for task 9's duration-motivated hybrid comparison. The specified extensions, adjustments and experiments are the author's own work.

### 2.2 Development milestones and completed outcomes

| Period within the internship | Work performed by the author | Result to describe in the report |
| --- | --- | --- |
| July 2026 | Addressed the rigid, attentive sequential workflow of Dominik's labeling tool through continuous source-video/radar inspection; developed the Python/QML bridge, source-aligned long STFT, and JavaScript segment editor | A less hands-on timeline with a fuller data view, direct navigation, explicit Kick/NoKick/Invalid states, and editable boundaries |
| July 2026 | Integrated editable segments with radar-row selection, video cutting, metadata, targeted STFT generation, batch persistence, and confirmed-data export | An annotation workflow producing consistent reviewed segment and downstream dataset outputs |
| During the internship | Added the raw Energy channel, dynamic channel presentation, plot/export migration, and supporting regression tests | An extra view of summed spectral power and compatible visualization/export handling |
| 7 August 2026, recorded experiment dates | Compared the existing pure 2D CNN approach with three LSTM placements, motivated by shorter/longer-than-standard kick patterns | Trained checkpoints and comparative results showing the size/performance tradeoff |
| 10 August 2026, recorded experiment dates | Ran short CNN adaptation experiments and developed the surrounding fine-tuning workflow | Saved adaptation results and support for model reuse and trainability control |
| 14 August 2026, recorded experiment date | Trained a deeper CNN→LSTM configuration | An additional hybrid result with its own architecture, dataset snapshot, and training history |
| During the internship | Implemented model-factory/GUI integration, input-contract detection, selective fine-tuning, data-quality auditing, calibration, and diagnostic replay | Reusable tools for conducting and explaining the comparison and inspecting difficult cases |
| Internship task wrap-up | Completed internal testing and confirmation of the task results | Completed tasks 8 and 9, with the implementation and results available as the basis of the report |

Exact dates in this table are supplied only where retained in the experiment records. All remaining scoped work is confirmed to have occurred within the internship. The technical work and results are reproduced in the following sections; a commit history is not needed to use this reference.

### 2.3 Contribution map

Every contribution listed below is within the author's confirmed scope. Paths identify the component being explained; the implementation details are supplied in sections 4–8.

| Files, relative to `sdk_0_13_0/` | Contribution to the tasks | Report grouping |
| --- | --- | --- |
| `gui_kick_labling/main.py`, `main.qml` | GUI bridge, asynchronous loading/saving, image providers, shared playhead, timeline interaction, dynamic channel labels | Task 8 interface and integration |
| `gui_kick_labling/timeline_editor.py`, `timeline_session.js` | Source alignment, long spectrogram, segment editing, batch save/reconciliation and rollback-oriented folder replacement | Task 8 annotation and persistence |
| `gui_kick_labling/setting.py`, `run.bat`, `readme.md` | Configurable UI/processing behavior and launch/documentation support | Task 8 configuration and use |
| `gui_kick_labling/pre_processing/c_produce_stft_spectrogram.py`, `save_spectrogram.py` | Targeted segment generation, raw Energy channel, dynamic plots, legacy export regeneration | Task 8 signal visualization and export |
| `gui_kick_labling/post_processing/save_confirmed_data.py`, `post_combine_data.py` | Incremental confirmed exports, label propagation, manifest-based combined outputs | Task 8 downstream data consistency |
| `gui_kick_labling/pre_processing/b2_evaluate_data.py` | Configurable handling of camera counter resets and invalid numeric values | Task 8 input handling |
| `gui_kick_labling/tests/test_energy_channel.py` | Regression tests for Energy calculation, exports, plots and GUI labels | Task 8 verification support |
| `helpers/model_builders/cnn_gru_builder.py` | CNN–LSTM arrangements, order switch, attention/top-k summary, component fine-tuning | Task 9 hybrid comparison implementation |
| `helpers/model_builders/model_factory.py`, `__init__.py` | Registers and exposes hybrid construction and fine-tuning helpers | Task 9 common model workflow |
| `train_kick_gui.py`, `src/train_kick.ui`, `src/train_kick_ui.py` | Hybrid selection, fine-tuning policies, shape validation, CPU-backed prefetch setup | Task 9 experiment interface |
| `helpers/model_utils.py` | Chooses the external STFT/sequence preprocessing contract without depending on internal layer order | Task 9 compatibility between arrangements |
| `config.py`, `helpers/model_builders/cnn_2d_builder.py` | Pure 2D CNN configuration, implementation adjustments, and comparison candidates | Task 9 baseline solution |
| `audit_training_csv.py`, `calibrate_kick_filters.py`, `unified_analysis.py`, `analysis.bat` | Data-quality diagnosis, provisional prefilter calibration, and two-recording analysis | Supporting comparison and diagnosis |
| `kick_pipeline_config.py` | Detection-filter/gate/duration tuning | Supporting end-to-end evaluation |

CANoe configuration, compiled nodes, caches, logs, packaging metadata, and old model-directory cleanup also occur in the working environment. These can be described as bench/generated artifacts where relevant. Their storage state does not alter ownership of the scoped work. The detailed contribution account focuses on the authored implementation, experiments, and their functional effects rather than treating every generated binary as a separate feature.

## 3. Shared radar and data-processing context

### 3.1 Physical measurement and classification problem

The project uses a Qorvo QM35720 UWB radar development workflow. The configured radar center frequency is **7.987 GHz** and nominal frame rate is **100 Hz**, corresponding to one radar frame every **10 ms**. Each frame contains a channel impulse response (CIR): a complex value for each range tap. A tap is a sample along the radar's response versus propagation delay/range, not a video frame and not a machine-learning class.

For tap `p` at radar sample `n`, the code reconstructs:

```text
x_p[n] = Tap_p_R[n] + j × Tap_p_I[n]
```

Movement changes the complex CIR across successive frames. An STFT converts this time-varying complex sequence into a time–frequency representation. A kick can then be represented by its evolving spectral pattern across multiple nearby range taps. A negative recording may contain walking past the vehicle, stepping in/out, wiping the car, or other movement. Consequently, detecting motion or high power alone is insufficient to prove that an intentional kick occurred.

The code's configured model taps are **5, 6, 7, and 8**. Wider tap selections may be used by the detection pipeline's spatial/power filters. Physical tap numbers and zero-based indices into a selected array must be distinguished: an index such as `median_power_tap=4` does not mean physical tap 4 unless the array actually begins at physical tap 0.

### 3.2 Recording format and supervision

Relevant recording folders contain some combination of:

```text
recording/
  pre_combined.csv       continuous source used by the labeling timeline
  video.avi              original camera recording
  extracted_kick_data/   extracted or manually edited segments
  extracted_kick_data_confirmed/
  combined_d0.csv        confirmed radar data consumed by downstream tools
  video_cleaned.avi      concatenated confirmed video
```

CSV files use `;` as the separator. Important columns include `Time [ms]`, `Sequence_ID`, paired `Tap_N_R`/`Tap_N_I`, `camera_frame`, and a label such as `kick_active` or `manual_judgement`. Campaign formats vary; some newer raw recordings are stored as multiple `cirs_*_a2.csv` files.

The **`camera_frame` column is the alignment key** between radar rows and the source video. At approximately 100 Hz radar and a potentially different camera frame rate, several radar rows may refer to one video frame. A selected video interval therefore cannot safely be translated into radar row positions by assuming a 1:1 index relationship or merely multiplying by a fixed frame-rate ratio.

Folder names encode recording type and scenario, for example `20260722T165435_TP_lowkick_F3_amadeo_xxx`. `TP` indicates an intended kick recording and `TN` an intended negative recording. A TP recording can still contain many background windows. The training extractor uses row labels inside each window rather than treating every row in a TP file as positive.

### 3.3 Two different STFT contracts

This distinction is essential when writing the report or interpreting saved data.

| Property | Task 8 labeling/display pipeline | Task 9 current training preprocessing |
| --- | --- | --- |
| Input extent | Whole continuous recording or variable-length edited segment | Fixed window of 150 radar frames |
| Taps | `[5, 6, 7, 8]` | `[5, 6, 7, 8]` |
| DC removal | Subtract complex mean per tap | Subtract complex mean per tap |
| High-pass filter | No additional IIR filter in `compute_stft_for_tap` | `b=[1,-1]`, `a=[1,-0.9]` |
| STFT window / hop | 15 / 1 samples, Hann | 15 / 1 samples, Hann |
| FFT length | **16** | **64** |
| Sidedness / padding | Complex, two-sided; `boundary=None`, `padded=True` | Same basic SciPy settings |
| Tap values | `20 log10(magnitude+1e-8)`, then per-tap spectrogram z-score | Current executed transformer returns **linear magnitude**, then dataset feature-wise StandardScaler |
| Channels | Four normalized dB taps, then raw Energy as channel 5 in local changes | Four tap channels in the inspected model checkpoints and training caches |
| Output dimensions | Per-segment `(1,16,T,5)` with current settings | `(N,64,136,4)` |

Several older guide paragraphs, docstrings, and configuration comments describe training features as dB. The inspected implementation of `STFTTransformer.transform` returns `abs(STFT)` as `float32`; `transform_batch` calls it directly. It does not apply a logarithm there. The report should describe **the actual code path**, while acknowledging that a saved historical metadata field `signal.scale='dB'` is not proof that the recorded run executed a log conversion. This is a reproducibility limitation, not a source-code change made for this reference.

### 3.4 End-to-end detection is broader than the neural network

The inherited live/offline detector has pre-inference filters and a gate, model inference, and post-inference temporal validation. Power/spatial-spread filters can reject windows before inference. Debounce, confidence aggregation, clustering, and duration rules can turn many positive windows into a smaller set of detection events.

Accordingly, three questions are different:

1. Did the classifier label a window correctly?
2. Did the pipeline identify each physical ground-truth kick once?
3. Did the system avoid triggering on negative movement?

The model experiments and the saved recording evaluation exports answer different parts of these questions. This reference preserves that separation.

## 4. Task 8: continuous radar labeling and annotation

### 4.1 Practical problem and delivered extension

**The purpose of task 8 was to replace the operational constraints of Dominik's existing labeling workflow with a less hands-on, more complete and extensible GUI for radar data inspection and annotation.** The old workflow required the operator's full attention throughout labeling and processed cases sequentially. It provided cut-outs, but no explicit labeling workflow for true-negative cases. It also lacked a complete strip of the STFT that could be inspected as a continuous record for further signal analysis.

These limitations affected both the working process and the information available to the operator. Sequential case handling tied annotation to the order imposed by the tool. Continuous attention was needed to follow that process. A cut-out showed a selected interval but did not by itself provide a reusable NoKick label or the surrounding spectral context. Without the complete STFT strip, the tool was also limited as an analysis environment for investigating patterns elsewhere in the recording.

The author's solution supplied a continuous timeline in which the original video and long-form multi-tap STFT share one frame coordinate. An operator can move directly to an interval, pause or seek through the source, inspect its surrounding signal, split/move/merge boundaries, and assign Kick, NoKick or Invalid. Edits can be prepared in the interface and persisted as a batch, while long loading, STFT and save operations run through workers. The resulting application also retains a segment grid as a review option; the grid is part of the delivered solution rather than the complete statement of what motivated the task.

| Limitation of Dominik's operational workflow | Task 8 response | Practical effect |
| --- | --- | --- |
| Full attention required throughout the labeling process | Direct timeline navigation, controllable playback, editable in-memory segments, and staged batch saving | Reduces dependence on following an uninterrupted sequential process; the operator directs attention to the interval being inspected |
| Each case handled sequentially | Source-wide view, explicit frame coordinates, and selection/editing of intervals within the recording | Enables revisiting relevant portions of a loaded recording directly |
| True-negative data available as cut-outs without an explicit labeling workflow | NoKick as a first-class segment state, followed by numeric zero labels in confirmed exports | Makes negative examples explicit and usable alongside positive labels |
| No complete STFT strip for further analysis | Camera-aligned long-form STFT with scrolling and a shared video playhead | Exposes the event, lead-in, aftermath and background as one inspectable signal context |
| Need to inspect additional aspects of STFT-related data | Separate processing, channel presentation and annotation layers, configurable taps, and derived-channel support demonstrated by Energy | Provides an application structure that can accommodate further signal views without rebuilding the annotation workflow |

“Less hands-on” describes reduced interaction overhead and freedom from the old rigid sequence. Human judgment still determines labels and meaningful boundaries. The completed internal testing confirmed the functional result; the retained records do not include a measured percentage reduction in operator time or attention.

The current interface uses a **connected partition of the recording into segments**, edited through new-boundary and move-boundary modes. The local README still contains older instructions about range handles and “Create snip”/“Update” buttons. Backend `create_snip` and `update_snip` entry points remain, but the more complete current QML session uses `save_snip_batch`. Describe the current behavior rather than copying the older README literally.

### 4.2 Responsibilities of Python, JavaScript, and QML

```mermaid
flowchart TD
    Q[QML window: video, spectrogram, playhead, boundary controls] <--> J[JavaScript timeline session: segments and edit operations]
    Q <-->|QVariant messages and Qt signals| B[Python Bridge]
    B --> W[QThread workers]
    W --> T[Timeline loading and segment construction]
    T --> D[CSV, video, metadata, spectrogram, NPZ]
    B --> I[QQuickImageProviders]
    I --> Q
    D --> X[Confirmed export and combined outputs]
```

| Component | Concrete responsibility |
| --- | --- |
| `main.qml` | Visual layout, timeline/video state, keyboard shortcuts, play/pause, pointer interaction, boundary previews, scroll position, and save requests |
| `timeline_session.js` | Pure segment state transformations: initialize, split, relabel, move/merge boundaries, reconcile saved folder IDs |
| `main.py` | Qt application setup, message bridge, worker lifetime management, main-thread updates, grid/timeline image providers and reloads |
| `timeline_editor.py` | Camera mapping validation, continuous spectrogram construction, radar row selection, media cutting, artifact generation, transactional replacement |
| Pre/postprocessing modules | Shared STFT output and conversion of reviewed labels into downstream CSV/video/NPZ exports |
| `setting.py` | Centralized processing constants, policies, colors, shortcuts, and layout dimensions supplied to QML |

This division keeps interactive edit state in a small JavaScript library and the file/data operations in Python. The reasoning is practical: mouse/keyboard edits can be previewed before expensive video and STFT files are rewritten.

### 4.3 Loading a recording without blocking the interface

`LoadWorker.run` loads the extracted grid data, then attempts to load the continuous timeline. A timeline-specific error is reported separately: failure to create the long spectrogram does not automatically discard an otherwise usable grid result.

Workers are `QObject`s moved to `QThread`s. The bridge retains `(thread, worker)` references in `_active_threads`, preventing premature destruction while work is in progress. Completion/error signals are forwarded to bridge slots that update the engine and image providers on the main thread. Finished threads quit and schedule object cleanup with `deleteLater`.

The same pattern is used for segment creation/update, batch saving, and confirmed export. A loading flag communicates activity to QML. Standard output/error are redirected to a log panel, with queued text flushed periodically rather than appending every write immediately. Relevant configured intervals are 100 ms for log flushing and 16 ms for grid animation.

These are responsiveness and lifetime-management measures. No measured UI frame-rate or reduction in annotation time was found, so the report should not attach a fabricated speedup percentage to them.

### 4.4 Source video and radar synchronization

`load_timeline` reads `pre_combined.csv` and `video.avi`, obtains the video's frame count and FPS, normalizes `camera_frame`, builds the spectrogram, and returns both image data and a QML payload. The payload contains video/radar frame counts, FPS, label ranges, and mapping/spectrogram warnings.

The normalization routine handles several real-world cases:

1. Coerce `camera_frame` to numeric and reject non-numeric, NaN, or infinite values, reporting the first affected CSV row.
2. Require approximately integer frame indices; the allowed distance from a rounded integer is `0.001`.
3. If the initial repeated camera value exceeds `100` and later changes, replace that initial block with `1` **in the in-memory mapping** and emit a warning. This is a configured heuristic for an anomalous first block, not a general timestamp reconstruction algorithm.
4. Detect an unambiguous one-based mapping only when the minimum is `1` and the maximum equals the video's frame count. Subtract one to obtain zero-based indices.
5. Detect decreasing/resetting frame values. The current default `CAMERA_FRAME_ACCEPT_DECREASES=True` accepts them with warnings, without remapping the video.
6. Reject mapped indices outside `[0, video_frame_count-1]`.

The original source CSV is not rewritten by this mapping validation. An exported segment may contain normalized camera indices in its own `data.csv`.

The code also supports a stricter mode. A monotonic source run can be bounded around an anchor row; run bounds are stored in metadata. For older segments without those bounds, the code hashes shared unchanged columns, excluding `camera_frame` and `kick_active`, and samples up to 64 segment rows to seek a unique matching source run. It rejects zero or multiple candidate matches in that mode.

**Important limit:** the current accept-decreases setting relaxes these safeguards. `_camera_run_bounds` returns the entire source when acceptance is enabled, and the selection's reject-decreasing option does not reject a reset under that setting. Thus a repeated video-frame number can select radar rows from more than one source portion. The report can explain the configurable handling, but must not claim that every reset is unambiguously repaired.

### 4.5 Constructing the continuous spectrogram

For each selected tap, the Python pipeline forms the complex signal, subtracts its mean, and computes a two-sided Hann STFT with frame length 15, overlap 14, and FFT length 16. It takes linear magnitude, computes `20 log10(magnitude+1e-8)`, normalizes the tap's spectrogram using its mean and standard deviation, and shifts frequency bins with `fftshift`.

The long image is aligned to camera frames rather than distributed purely by radar-row count:

```text
image_width = min(round(video_frame_count × 5.0), 80000), at least 1
target_camera_frames = linspace(0, video_frame_count-1, image_width)
STFT center row = round(STFT time coordinate)
STFT camera position = normalized camera_frame[STFT center row]
displayed STFT column = nearest column in camera-frame coordinates
```

Because the SciPy call omits a physical `fs`, its returned time coordinate is in sample units here. The code rounds that coordinate to a radar-row index for the camera lookup. It should not be described as matching a seconds-valued axis directly to the video.

Nearest-column selection sorts the mapped frame positions and uses `searchsorted`; ties choose the left candidate. If the mapping provides insufficient varying finite positions, it falls back to evenly spaced source columns. That fallback is useful for display but has weaker synchronization meaning.

Each channel is independently scaled between its 2nd and 98th percentiles, clipped to `[0,1]`, converted to 8-bit grayscale, and colored with OpenCV's Viridis map. A channel with no finite values causes an error; isolated non-finite STFT values are replaced for display with a warning. The strips are stacked with two-pixel separators.

Current settings give five strips, each 100 pixels high, for an image height of **508 pixels**. At the maximum 80,000-pixel width, the RGB image alone is about **121.9 MB** in decimal units, before QImage/texture copies and temporary arrays. This is a calculated storage requirement, not a measured peak memory value. The width cap is therefore a concrete memory/detail tradeoff.

### 4.6 Non-finite CIR handling

`_prepare_tap_for_timeline_stft` converts real/imaginary columns to numeric values, replaces infinities with missing values, and checks for finite samples. If one entire component has no finite samples, it fails with a specific error. With repair enabled, isolated missing values are interpolated linearly in both directions in an in-memory shallow copy, and a warning lists the tap, affected rows, and first location. Repair can be disabled to fail instead.

This repair is deliberately part of timeline visualization. Segment STFT generation still follows its own source CSV processing. A repaired display does not certify that the original measurement is clean enough for training. The later audit tool addresses that distinct problem.

### 4.7 Shared playhead, playback, and video access

QML holds `timelineFrame` as the common source-video index. A timer advances it by one frame at approximately `round(1000/fps)` milliseconds while playing in timeline mode, stopping at the final frame. A red playhead uses the same frame coordinate over the spectrogram. Clicks and selected boundaries update the shared frame.

`VideoFrameProvider` owns an OpenCV `VideoCapture`. On an `image://timeline_video/frame_<index>_<revision>` request, it seeks to the requested frame, decodes one image, converts BGR to RGB, and supplies a QImage. A lock protects capture access. An unreadable frame yields a black placeholder. The provider does not retain the full continuous video in memory.

The extracted grid uses a different approach: clip frames are loaded into QImages. Incremental reloads reuse unchanged media. The continuous on-demand provider therefore solves one important memory problem without making the whole application a fully streaming media engine.

Revision counters in image URLs ensure that a replacement source/grid is refreshed. Boundary dragging previews the position and schedules video refresh using a 100 ms debounce timer. Frequent drag events restart that timer, reducing repeated random-access decoding; the final move commits the boundary position. Playback is a Qt timer driven preview, not a measured hard real-time video synchronization guarantee.

The spectrogram retains its configured intrinsic horizontal detail inside a scrollable viewport. Auto-scroll keeps the playhead within a configurable margin of 48 pixels. In the current local QML change, ordinary wheel movement scrolls horizontally; **Shift+wheel** scrolls vertically. Minimum workspace dimensions are 1200×700, with a 500-pixel configured media region. Resizing the outer window does not collapse the long image into a low-detail thumbnail.

### 4.8 Segment state and editing invariants

Each JavaScript session segment contains:

```json
{
  "folderName": "0003",
  "state": "Kick",
  "startFrame": 120,
  "endFrame": 179,
  "rangeExplicit": true,
  "dirty": false
}
```

Frame ranges are **inclusive**. Initialization takes saved explicit ranges when available, otherwise combines existing segment identities/states with source `kick_active` runs. It sorts segment starts and forms a connected partition from video frame 0 through the final frame, enforcing a minimum length, currently one video frame.

The operations maintain that partition:

| Action | Implemented state change |
| --- | --- |
| Relabel | Clone the selected segment, change its state, and mark it dirty |
| Split at frame `b` | Left segment ends at `b-1`; right segment starts at `b`, inherits the state, gets no existing folder ID, and both sides become dirty |
| Move boundary to `b` | Previous segment ends at `b-1`; current segment begins at `b`; clamp `b` so both segments meet the minimum length |
| Remove boundary | Merge the selected segment into the preceding one, retain the preceding state, extend its end, and mark the result dirty |
| Save | Build a reconciled list of updates/creates and old folders to remove; submit one batch |

Boundary 0 is fixed and cannot be removed. Removing a boundary is a **merge**, not simply dropping an interval from the video. An unwanted interval should be labeled `Invalid` so the timeline remains connected while confirmed exports exclude it.

Current shortcuts are `N` for new-boundary mode, `M` for move mode, `1`/`2`/`3` for Kick/NoKick/Invalid, Return for saving, and Delete for removing the selected nonzero boundary. Dialog confirmation accepts Return/Enter; Escape cancels. Label colors are green for Kick, gray for NoKick, and red for Invalid. A legacy HoldKick color exists in settings, but manual snip construction accepts only the three main states.

The save plan reuses existing folder IDs in numeric order along the current timeline and allocates new IDs only when necessary. Surplus old IDs become deletions. This maintains a consistent folder sequence after splits and merges. It also means folder IDs are storage positions, not immutable event identities; the report should not imply permanent event IDs.

### 4.9 Selecting radar rows and producing a segment

For a selected source-video interval `[s,e]`, `_build_snip_folder` selects all source radar rows whose normalized `camera_frame` is between `s` and `e`, optionally constrained to a known source run. Empty radar selections fail.

For Kick and NoKick, every selected row's `kick_active` is overwritten in the segment copy with True or False. Invalid segments retain original row labels but receive bad-evaluation metadata and are excluded at confirmed export.

The output follows the existing folder convention:

```text
extracted_kick_data/0003/
  data.csv
  video.avi
  readme.json
  combined_spectrogram.png
  Tap_5_spectrogram.png ... Tap_8_spectrogram.png
  Energy_spectrogram.png          current local addition
  stft.npz
```

Metadata includes `manual_timeline_snip`, `source_start_frame`, `source_end_frame`, `source_run_start_row`, `source_run_end_row`, `data_evaluation_status`, and, for valid data, `kick_status`. Invalid data uses a manual-label rejection reason.

Video cuts preserve source dimensions and FPS, using the configured XVID codec and inclusive frame endpoints. A batch sorts cut intervals and decodes the source sequentially once over the needed extent, opening writers for active cuts. This avoids independently seeking and rereading the video for every edited interval.

Artifact checks require a nonempty combined spectrogram and, when enabled, a nonempty segment NPZ before a new segment is accepted. The explicit “at least 15 radar frames” guard is currently commented out, although the STFT needs a suitable input length; very short annotations can therefore fail later in generation. Video checks reject cuts with zero written frames but do not verify that every expected frame was decoded. These are limits of the current implementation.

### 4.10 Batch save, rollback, and incremental media reuse

Batch saving first validates operations, duplicate target folders, missing folders, conflicting updates/deletions, and pre-existing temporary/backup workspaces. It loads the continuous CSV and camera mapping once for the batch.

All new artifacts are prepared in hidden temporary folders before live target folders are replaced. Existing targets are renamed to backup folders, new folders are renamed into position, and deletions are staged by renaming their targets to backups. On an exception, committed operations are reversed where possible and backups restored. Folder rename retries handle short-lived Windows handle contention: five attempts, 0.1 seconds apart.

This is a rollback-oriented file operation sequence, not a database transaction with guaranteed crash recovery. If the process is killed between renames, leftover workspaces cause a subsequent operation to stop rather than silently overwriting them. Aggregate NPZ refresh happens after folder replacement and its failure is logged; a successful folder save therefore does not guarantee that the aggregate cache was refreshed.

For a label-only edit with unchanged explicit boundaries, the code can clone a segment using hard links/copies and update label-bearing CSV/JSON files instead of regenerating video and spectrograms. It breaks hard links before modifying mutable files. Moving from a previously valid label to Invalid uses the rebuild path rather than relying on the same label-only shortcut. The grid then reloads only changed folders, reuses unchanged clip/spectrogram QImages, and preserves the continuous timeline provider.

### 4.11 Confirmed export and downstream label consistency

Saving timeline edits and exporting confirmed training data are separate operations. The confirmed export:

1. Includes only Kick and NoKick segments; skips Invalid.
2. Synchronizes `extracted_kick_data_confirmed` with current selections and removes excluded old folders.
3. Sets numeric `kick_active=1` or `0` in confirmed CSVs.
4. Updates NPZ `y` to the same value and sets JSON `kick_status`.
5. Rebuilds the confirmed aggregate NPZ if inputs changed.
6. Combines confirmed CSVs/videos into `combined_d0.csv` and `video_cleaned.avi` through the postprocessing worker.

The export uses a versioned manifest with relative file path, size and nanosecond modification time to reuse unchanged folders. It prefers hard links for reusable artifacts and copies as fallback. Mutable CSV/NPZ/JSON files have links broken before rewriting. Per-folder replacement uses temporary/backup folders. Combined CSV and video outputs use temporary paths and `os.replace`; independent input signatures permit rebuilding CSV without unnecessarily recreating video. Manifest writes also use replacement.

There is an important inherited caveat: **raw segment STFT creation sets `y=np.ones(1)`**, including NoKick segments. Raw aggregate construction collects all folders with NPZ files, including bad-data NPZs when configured. Its “Good Data Only” console message is therefore stronger than its actual filtering logic. The confirmed export is the step that corrects labels and excludes Invalid. A raw segment NPZ must not be presented as a ready-to-train, correctly labeled dataset merely because it contains an `X` and `y` array.

Confirmed CSV concatenation retains the original `camera_frame` values; it does not reconstruct them as indices into the newly concatenated `video_cleaned.avi`. This may matter if those columns are later reused for synchronization. The continuous annotation source remains the original `pre_combined.csv` plus `video.avi` pair.

### 4.12 Energy-channel extension

The author's Energy-channel extension computes an additional per-frequency, per-time power map from **linear STFT magnitudes**:

```text
E[f,t] = Σ over selected taps p of |STFT_p[f,t]|²
```

`compute_energy_channel` returns raw `float32` power and does not normalize it. For example, tap magnitudes `[3,4]` give energy `25`; doubling all magnitudes multiplies energy by four. It does not square z-scored dB values, and it does not integrate across frequency to produce a single scalar time series.

The timeline adds Energy after the configured tap strips and applies percentile display scaling. Segment plots label its colorbar “Raw power.” NPZ output appends raw Energy as the last channel after the normalized dB tap channels. Their numerical scales therefore differ, and the full stacked array may use a wider dtype even though the energy helper itself returns float32.

The plot helper now chooses a two-column grid with enough rows for all tap and derived channels, hiding unused axes. Python supplies a list of channel labels to QML so the UI accommodates the extra strip instead of hard-coding four tap names.

Legacy export detection checks whether the NPZ `X` has rank four and a channel count of `len(STFT_TAP_LIST)+1`. Tap-only caches are regenerated from CSV during normal load, and an outdated aggregate is refreshed. This detects the Energy migration but is not a complete configuration hash: it does not certify that every cached FFT/tap-order/scaling setting matches current configuration.

**Completed task 8 result:** the author delivered a less hands-on annotation and analysis workflow addressing Dominik's tool's operational constraints. It provides continuous synchronized inspection, direct navigation, editable boundaries, explicit positive/negative labels, persistent confirmed exports, and a fuller STFT view. The Energy extension demonstrates that additional signal aspects can be presented within the same application. The work was completed and tested internally during the internship, with its functional results confirmed. The available numerical records do not include an annotation-throughput or inter-annotator-agreement benchmark, so no speedup or quality percentage is assigned here.

### 4.13 Extensibility for broader STFT-based data inspection

The task's scalability requirement concerns the ability to grow the GUI into an inspection application for other aspects of the radar data. Its architecture separates signal derivation from visual presentation and segment editing:

1. **Signal generation in Python:** per-tap processing and derived quantities produce frequency/time arrays and associated labels. The selected taps come from configuration rather than being fixed in the visual layout.
2. **Channel presentation:** the long-form image stacks the configured tap channels and the derived Energy channel. Python supplies channel labels to QML, and the image height/plot layout adapts to the channel count. This lets the interface display an additional aspect of the signal while preserving its source-video coordinate.
3. **Navigation and annotation:** the playhead, frame-based boundaries and JavaScript session operations continue to use the same timeline. Adding a displayed quantity does not require changing the meaning of a Kick/NoKick interval or the basic annotation operations.
4. **Persistence and compatibility:** plot and NPZ generation include the extra channel, and legacy tap-only exports are regenerated for the Energy addition. The export contract is explicit: normalized tap channels precede raw power. A future derived view would similarly need defined units, scaling, labels and cache/export handling.

Energy is the concrete implemented example of this extensibility: it adds a summed spectral-power view alongside individual taps in the timeline, segment plots and exports. Other derived views are an application-extension possibility, not additional completed signal algorithms asserted here. Likewise, the long image has an explicit width cap and memory cost; the scalability result is an extensible inspection workflow, with those implementation limits already documented in section 4.5.

## 5. Task 9: comparing pure 2D CNN and CNN–LSTM arrangements

### 5.1 Objective and relation to the existing model workflow

**The purpose of task 9 was to test whether a hybrid CNN–LSTM could detect kick patterns shorter or longer than the standard patterns better than the existing pure 2D CNN architecture.** The comparison also investigated the effect of placing the LSTM before, after, or between convolutional stages. Building the configurable hybrid, attention summary, training-interface support, and fine-tuning controls enabled that investigation.

The temporal motivation was specific: a kick whose motion unfolds over a shorter or longer duration can distribute its spectral response across time differently from a standard pattern. The existing CNN learns local time–frequency features and aggregates them through its architecture. An LSTM adds explicit time-ordered processing, providing a reasonable hypothesis that it might recognize such duration variation more effectively. That hypothesis motivated the experiments; improved detection was the question being tested.

The existing pure 2D CNN was the reference solution. The LSTM's position was an experimental design variable: temporal processing could act on the STFT sequence before CNN feature extraction, on CNN features afterward, or between an initial and a subsequent convolutional stage. These positions change the representation available to the recurrent layer and what later convolution can refine.

The study addressed three connected questions:

1. Could the hybrid improve recognition of kicks shorter or longer than standard patterns, and how did its overall window-level and complete-recording performance compare with the existing pure CNN?
2. How did changing the LSTM's position affect temporal processing and measured detection behavior?
3. What model-size and recorded training-duration differences accompanied those results?

**The completed, internally confirmed conclusion was that the compared hybrid versions reduced model size, but the pure 2D CNN remained better overall.** The results therefore established a size/performance tradeoff rather than a general detection improvement from recurrence. Section 7 preserves the numerical outcomes and settings, with a consolidated conclusion in section 7.8.

The model input remained a fixed 150-radar-frame window and 136 STFT time steps in these experiments. “Shorter” or “longer” refers to the kick pattern within that representation, not to a new variable-length input interface. The retained tables provide aggregate and scenario-level comparisons, but do not define a numeric standard-duration threshold or preserve a separate short/standard/long duration-bin score table. Scenario names such as low-kick and swipe-kick must therefore not be silently converted into duration categories. The author's confirmed study conclusion and the measured details are both recorded here without inventing a duration-stratified result.

The implementation lives in **`cnn_gru_builder.py`**, and the factory/GUI selection remains **`cnn_gru`** for compatibility. The current recurrent implementation is **LSTM**, not GRU. Its model names are `CNN_2D_LSTM`, `LSTM_CNN_2D`, and `CNN_2D_LSTM_CNN_2D`. The report should explicitly explain this legacy identifier once and use CNN–LSTM terminology thereafter.

### 5.2 External input and output contract

All three orders accept an STFT tensor:

```text
single sample: (frequency_bins, time_frames, taps)
batch:         (batch_size, frequency_bins, time_frames, taps)
inspected:     (batch_size, 64, 136, 4)
binary output: (batch_size, 1), sigmoid probability, float32
```

The builder rejects an input shape that is absent or not three-dimensional before the batch axis. Actual dimensions come from preprocessing/cache data, not the GUI's nominal class-count field.

For the configured 150-sample radar window, STFT frame length 15 and hop 1:

```text
number of STFT time steps = floor((150 - 15) / 1) + 1 = 136
number of frequency bins = FFT length = 64 for a two-sided complex STFT
window duration ≈ 150 / 100 Hz = 1.5 seconds
STFT sample spacing = 10 ms; window length = 150 ms
```

A 64-point FFT zero-pads a 15-sample STFT window. It provides a denser sampled frequency grid; it does not create the resolving power of a 64-sample observation. The nominal two-sided grid spacing at 100 Hz is 1.5625 Hz, while the observation duration remains 150 ms.

### 5.3 Preserving the time axis

Default hybrid pooling is **`pool_size=(2,1)`**. In a `(frequency,time,channels)` feature map, this halves frequency/features and retains all time positions. With six such pools, a 64-bin frequency axis becomes one bin, while the time axis remains 136 steps. This is a central design choice for retaining the temporal structure of short kick responses.

The CNN-only comparison uses `(2,2)` pooling, reducing both axes. After six pools, `(64,136)` becomes `(1,2)`. The hybrid therefore differs in its temporal representation even when channel counts are similar.

Preserving time is the default configuration, not a universal enforced invariant: convolution `strides` and custom pooling can be overridden. Incompatible dimensional reductions can still cause a Keras shape error.

### 5.4 CNN block and current defaults

Each named `cnn_block_N` applies:

```text
Conv2D → optional BatchNormalization → activation → optional MaxPooling2D
       → optional SpatialDropout2D
```

The default convolution uses same padding, unit stride and ReLU after normalization. Bias is disabled when batch normalization is enabled. The common L2 regularizer is applied to convolution kernels. Spatial dropout drops feature maps rather than isolated pixels.

Current full-stack defaults are:

| Block | Output filters | Kernel | Pool | Spatial dropout |
| --- | ---: | --- | --- | ---: |
| 1 | 16 | 5×5 | 2×1 | 0 |
| 2 | 32 | 5×5 | 2×1 | 0 |
| 3 | 64 | 5×5 | 2×1 | 0 |
| 4 | 128 | 3×3 | 2×1 | 0 |
| 5 | 256 | 3×3 | 2×1 | 0 |
| 6 | 512 | 3×3 | 2×1 | 0 |

The two-block sandwich instead defaults to 32 and 64 filters, both 3×3 and `(2,1)` pooling, with spatial dropout 0.20 and 0.25. Its configurations are deliberately separate from the full six-block stack.

### 5.5 Bridges between spatial feature maps and sequences

The builder supplies explicit shape bridges so architecture order can vary while the external input remains unchanged.

**Feature map to sequence:** `Permute((2,1,3))` moves time first, then `TimeDistributed(Flatten())` combines the frequency and channel dimensions within each time step:

```text
(B,F,T,C) → (B,T,F,C) → (B,T,F×C)
```

It does not flatten time into one global vector before the LSTM.

**Sequence to feature map:** `Permute((2,1))` and `Reshape` convert recurrent output to:

```text
(B,T,H) → (B,H,T) → (B,H,T,1)
```

Here the first axis after the batch is a **learned recurrent-feature axis**, not physical radar frequency. Fixed feature/time dimensions are required and validated before the reshape.

**Trailing CNN to compact sequence:** for each time position, global max and global average pooling reduce the feature axis separately and concatenate their channel vectors:

```text
(B,F',T,C) → (B,T,F',C) → concatenate(max_over_F', mean_over_F')
                                         → (B,T,2C)
```

This limits the summary size after a trailing CNN while retaining time. A later temporal attention block receives the resulting sequence.

### 5.6 Three selectable orders

The three placements are the experimental arrangements used to compare the hybrid solution with the pure 2D CNN. The source-level switch is `HYBRID_LAYER_ORDER`, currently `"cnn_lstm"`. Other accepted values are `"lstm_cnn"` and `"cnn_lstm_cnn"`. A caller may instead pass `config['layer_order']`; unknown values fail explicitly. The GUI selects the hybrid family; editing the builder switch and restarting the application is the route used to choose an arrangement in that GUI workflow.

| Order | Data path | Placement and comparison question |
| --- | --- | --- |
| `cnn_lstm` | Full CNN → time-first sequence → LSTM → temporal summary → dense head | LSTM after the CNN: compare temporal modeling of already extracted local spectral features. |
| `lstm_cnn` | Raw STFT sequence → LSTM → recurrent-feature map → full CNN → compact sequence → summary/head | LSTM before the CNN: compare temporal modeling of the STFT sequence before convolutional feature extraction. |
| `cnn_lstm_cnn` | One small CNN → LSTM → recurrent-feature map → one small CNN → compact sequence → summary/head | LSTM between CNN stages: compare an intermediate temporal representation refined by a trailing convolution. |

The sandwich requires exactly two sandwich convolution configurations. A nonempty full CNN configuration is also checked before order construction. Shared input/output shapes make it possible to compare orders without changing the raw recording format.

For the latest defaults and input `(64,136,4)`, the central dimensions are:

```text
CNN → LSTM:
  64×136×4 → 1×136×512 → 136×512 → LSTM(64):136×64
  → summary:192 → Dense(32) → sigmoid(1)

LSTM → CNN:
  64×136×4 → 136×256 → LSTM(64):136×64 → 64×136×1
  → 1×136×512 → compact sequence:136×1024
  → summary:3072 → Dense(32) → sigmoid(1)

CNN → LSTM → CNN:
  64×136×4 → 32×136×32 → 136×1024 → LSTM(64):136×64
  → 64×136×1 → 32×136×64 → compact sequence:136×128
  → summary:384 → Dense(32) → sigmoid(1)
```

These are derived dimensions, verified by constructing the current models during this inspection. A later appendix distinguishes them from the smaller three-block checkpoints saved in the initial order comparison.

### 5.7 LSTM stack and configurability

The default is one unidirectional LSTM with **64 units**, zero input dropout, zero recurrent dropout, and **`return_sequences=True`**. It emits one hidden-state vector at every time position, needed by attention and any later CNN.

An explicit `lstm_layers` list can override units, dropout, recurrent dropout and bidirectionality for each layer. Otherwise, the builder resolves a single layer from `lstm_units`, with an old `gru_units` key retained as a fallback. Each LSTM applies the common L2 regularizer to both input and recurrent kernels. A bidirectional wrapper is supported when configured, but the inspected comparison checkpoints use unidirectional LSTMs.

In standard terms, an LSTM uses learned input, forget, and output gates to update a cell state and expose a hidden state over time. This provides a mechanism for modeling ordering and context across the STFT sequence. The code does not add explicit physical kick-phase labels or guarantee that a particular gate corresponds to a particular movement phase.

### 5.8 Learned attention, top-k pooling, and whole-window context

Let `h_t` be the feature vector at time step `t` from the LSTM or trailing CNN. The summary has three parallel branches.

**Learned attention:** a Dense layer with 32 tanh units transforms each `h_t`; a one-channel Conv1D with kernel length 5 and same padding produces an attention logit `e_t` using the local temporal neighborhood. Softmax along the time axis produces weights:

```text
a_t = exp(e_t) / Σ_s exp(e_s)
c_attention = Σ_t a_t × h_t
```

Keras `Dot(axes=(1,1))` contracts the time dimension and Flatten removes the singleton dimension. The five-step scoring kernel corresponds to a nominal 50 ms span of STFT step positions with the configured hop, but each step already reflects an overlapping 150 ms STFT window and previous feature processing.

**Top-k branch:** select the five time positions with largest learned logits, gather their feature vectors within each batch item, and take an unweighted mean:

```text
I = indices of top min(5,T) logits
c_topk = (1 / |I|) × Σ_(t in I) h_t
```

This uses `tf.math.top_k`, `tf.gather(axis=1,batch_dims=1)`, and `tf.reduce_mean`. Positive attention size, convolution kernel size and k are validated; a fixed time length is required. The branch is intended to dilute dependence on a single transient. It does not mathematically prohibit a spike from affecting the prediction, and top-k positions need not be contiguous. No attention ablation study was found to quantify the benefit.

**Whole-window branch:** `GlobalAveragePooling1D` produces the mean feature vector across all time positions. It retains context outside the highest-scoring times.

The final summary concatenates all three:

```text
c = concatenate(c_attention, c_topk, mean_t(h_t))
```

If each sequence feature vector has width `D`, the summary width is `3D`. For the default CNN→LSTM path, `D=64`, giving 192 features. Dense(32, ReLU), dropout 0.30, and a float32 sigmoid output complete the classifier. Float32 at the output keeps the probability representation explicit even when upstream mixed precision is selected.

These operations are serialized through standard Keras layers and TensorFlow operation nodes (`TFOpLambda`) rather than a new custom attention class. Four saved hybrid checkpoints were successfully loaded with `compile=False` during this inspection. That verifies local deserialization, not portability to every Keras/ONNX version.

### 5.9 Compilation and factory integration

`ModelFactory.create_model('cnn_gru', input_shape=..., model_config=...)` calls the hybrid builder. Package exports expose `build_cnn_gru`, `configure_cnn_gru_finetuning`, and `is_cnn_gru_model`. The factory routes callback requests for this model family to the existing LSTM callback helper, although the training GUI itself assembles its callbacks separately.

Builder defaults are Adam, learning rate `1e-3`, binary cross-entropy, and accuracy/precision/recall. Precision and recall strings are converted to Keras metric objects for compatibility. The GUI subsequently recompiles with its selected optimizer, learning rate, loss and metrics, so **recorded run values override builder compilation defaults**. The inspected experiments generally used Adam at **`1e-6`**, not `1e-3`.

The default binary output has one sigmoid unit. Saved GUI configurations may show `num_classes=9` because that generic field exists, but the GUI passes a class-count override only to `cnn_2d_multiclass`. The inspected hybrid HDF5 files have one sigmoid output and binary loss. They must not be described as nine-class kick-type classifiers.

### 5.10 Selective fine-tuning by component

The original generic policy froze the first `N` layers. This becomes fragile when CNN layers can occur before and after recurrent layers. The new policy identifies components by type and naming rather than treating the first recurrent layer as a fixed dividing point.

`is_cnn_gru_model` requires Conv2D plus an LSTM/GRU/SimpleRNN or supported bidirectional recurrent wrapper. Fine-tuning then resets trainability deterministically rather than inheriting a checkpoint's old flags.

| Control | Effect |
| --- | --- |
| CNN `all` | Train all recognized convolution components |
| CNN `last_block` | Train the last Conv2D and recognized CNN components at/after that position |
| CNN `frozen` | Freeze recognized CNN components |
| Recurrent trainable True/False | Independently train or freeze recognized recurrent layers |
| Remaining classifier path | Trainable by policy; shape/pooling layers may have no weights |

Recognized CNN components include named `cnn_block_*` layers and common convolution, normalization, spatial dropout and 2D pooling classes, plus legacy convolution activation names. This groups batch normalization with the convolution feature extractor. “Last block” is specifically tied to the final Conv2D position; it is not an arbitrary user-selected group of several blocks.

The attention Dense/Conv1D layers are outside this 2D-CNN/recurrent grouping, so they remain trainable with the classifier path. Thus “always trains the head” includes the learned attention path, not merely the final sigmoid Dense layer. For unusual imported models, broad type-based grouping can classify layers differently from their semantic role; the policy is designed around the named hybrid structures.

The GUI provides “Manual first-N layer freeze” or “Hybrid component controls,” CNN choices, and train/freeze recurrent choices. The default hybrid combination is frozen CNN and trainable recurrent layers. It logs all frozen/trainable layer names and warns when the learning rate exceeds `1e-4`; this is an advisory message, not a hard optimizer constraint.

Before fine-tuning, the GUI loads a single-input base model with `compile=False`, compares each fixed input dimension with the actual data, rejects mismatches, sets trainability, and recompiles. The generic policy first makes all layers trainable, then freezes the requested prefix, clamped to the model's layer count. Both routes avoid carrying stale flags from an earlier adaptation run.

**Recorded example distinction:** the selective hybrid controls form part of the completed, internally tested task. The specific saved `ft` and `ft2` runs reproduced here used the manual policy, zero frozen layers, and a CNN-only model. Their numerical scores therefore describe those CNN adaptation examples; the document does not relabel them as hybrid fine-tuning measurements.

### 5.11 Architecture detection by external input contract

The local `helpers/model_utils.py` change fixes a subtle integration problem. A loader that scans layers in order and labels a model “LSTM” as soon as it sees a recurrent layer can misclassify the LSTM→CNN hybrid. That hybrid still expects a four-dimensional STFT batch.

The revised detection prioritizes the external shape:

```text
rank 4 including batch → STFT/CNN preprocessing route
rank 3 including batch → sequence preprocessing route
otherwise → inspect all layer types, preferring Conv2D when present
```

It also unwraps a one-item input-shape list. Inconclusive cases warn/default to CNN. This permits recurrent-first internal ordering without changing the external STFT contract. It is an interface compatibility fix, not a new classifier architecture.

### 5.12 CNN-only comparison changes

The current CNN-only builder has six same-padded convolution blocks with filter counts 16,32,64,128,256,512; kernels 5×5 for the first three and 3×3 for the next three; batch normalization and `(2,2)` max pooling. The dense head is 128,64,32 units with batch normalization and dropout 0.30, followed by one sigmoid output.

The builder contains duplicate dictionary keys: the later `use_global_pooling=False` overrides an earlier True, so the effective default uses Flatten. Similarly, an earlier placeholder `conv_layers` entry is overridden by the later full list. `config.py` separately defines an eight-convolution candidate (two additional 512-filter blocks without pooling), but the GUI's default `ModelFactory()` call does not pass that dictionary to the builder. The report must not merge those candidate settings into one claimed trained model.

The saved pure 2D CNN reference is a **six-convolution, Flatten-based model** with 1,761,393 total parameters including batch-normalization state. The separately configured eight-convolution candidate is described above so that its settings are not assigned to this result. Preparing and evaluating the pure CNN reference is part of the author's task 9 comparison work alongside the three hybrid arrangements.

### 5.13 Comparison study design in one place

The study started from the existing pure 2D CNN and the question of whether explicit temporal processing could improve recognition of kicks whose durations depart from the standard pattern. The four arrangements below supplied the baseline and alternatives for that test. The confirmed outcome was reduced size for the compact hybrids while the pure CNN retained better overall performance.

| Experimental solution | Role in task 9 | Representation being evaluated |
| --- | --- | --- |
| Pure 2D CNN | Baseline/reference solution | Convolutional processing of the STFT map, spatial/time pooling, Flatten, and dense classification |
| CNN→LSTM | Hybrid with recurrent stage after convolution | Temporal relationships among convolutionally extracted features |
| LSTM→CNN | Hybrid with recurrent stage before convolution | Convolutional patterns within an already temporally encoded representation |
| CNN→LSTM→CNN | Hybrid with recurrent stage between CNN stages | Initial local features, intermediate temporal encoding, and post-recurrent local refinement |

The compared solutions addressed the same binary radar-kick classification problem and used STFT inputs with four taps. The model variants shared the factory/training interface and downstream evaluation workflow. The initial hybrids also shared their temporal summary and sigmoid head, making the placement of recurrent processing explicit in the study.

The initial pure CNN and hybrids differed in convolution depth, pooling behavior, parameter count, and recorded training setup as documented in sections 5.3, 7.2 and 7.3. The pure CNN run used 60 epochs and split seed 42; the initial hybrids used 50 epochs and split seed 50. Accordingly, the reported results compare the implemented solutions with their stated settings. An isolated claim about the causal effect of inserting one otherwise identical LSTM would require holding those other choices fixed. This distinction explains the study accurately while preserving its confirmed completion and results.

## 6. Training data, normalization, and execution

### 6.1 Raw recordings to fixed training windows

The existing `PreprocessingPipeline`, extended and consumed by the training GUI, has the following actual flow:

```text
discover combined_d0.csv files
  → load semicolon CSV and standardize label column
  → extract valid 150-frame CIR windows
  → remove DC and high-pass filter each window
  → compute shifted, two-sided STFT magnitudes
  → feature-wise normalization
  → save full X/y/tags arrays
  → GUI train/validation split
  → model construction or base-model loading
  → configure trainability, compile, and fit
```

`MeasurementLoader` chooses `manual_judgement` for an April-named campaign, `kick_active` for October, or falls back to available recognized columns in other datasets. It converts labels to numeric, drops non-numeric/missing labels, and stores integers in a standardized `label` column. Confirmed numeric `kick_active` exports from task 8 fit this interface. Raw string tokens such as `"true"`/`"false"` are not accepted by this loader's numeric conversion simply because they look like booleans.

The extractor uses a stride of **2 radar frames for TP recordings** and **5 for TN recordings**. At nominal 100 Hz, neighboring extracted windows begin 20 ms and 50 ms apart respectively, within a 1.5-second window. This produces many overlapping examples and subsamples background more heavily.

The extractor skips a window if the maximum absolute consecutive `Sequence_ID` difference exceeds 5. It compresses the window's label values into transition patterns:

| Compressed pattern | Assigned window label |
| --- | --- |
| `[0]` | Negative, 0 |
| `[1]` | Positive, 1 |
| `[0,1,0]` | Positive, 1: a complete labeled event within background |
| `[0,1]`, `[1,0]`, other patterns | Skip window |

TN recordings have their extracted labels forced to zero. Window tags are constructed as `<label>_<kick_type>`. These tags retain scenario information, but the training GUI's split uses `y` rather than grouping by recording or person.

The configuration records augmentation enabled with noise level `0.01`, but the inspected `pipeline.run`, extractor, and batch STFT route do not apply a corresponding augmentation operation. Therefore it is accurate to report this as a **configuration field**, not as proven noise augmentation in these runs.

### 6.2 Filtering and normalization details

The training filter first subtracts each tap's complex mean within the window, then applies SciPy `lfilter` along time with:

```text
H(z) = (1 - z^-1) / (1 - 0.9 z^-1)
equivalently: y[n] = x[n] - x[n-1] + 0.9 y[n-1]
```

This attenuates static/slow components before time–frequency feature construction. The STFT uses 15-sample Hann windows, overlap 14, FFT 64, complex two-sided output, and frequency shifting. The current returned features are linear magnitudes as discussed in section 3.3.

`Normalizer` wraps scikit-learn StandardScaler. For an input `(N,64,136,4)`, each sample is reshaped to **34,816 features**. Each fixed frequency/time/tap feature position receives its own mean and scale across the fitting samples:

```text
z_(i,j) = (X_(i,j) - mean_j) / scale_j
```

This is not one scalar mean/std per tap and not the per-segment z-score used for the labeling display. A model and its normalizer therefore form one deployment contract, together with window length, selected taps/order, filter coefficients, STFT settings and numerical scaling.

A supplied normalizer can be loaded for reuse. If absent or loading fails, the current pipeline warns and fits a new one; it does not necessarily stop. For adaptation/deployment, that fallback must be noticed because the same model input shape can hide a different feature distribution.

The pipeline uses preallocation and in-place scaling to avoid some duplicate full-dataset arrays. However, the GUI still loads the full feature array and `train_test_split` creates train/validation arrays. For 73,687 samples × 34,816 float32 features, the feature data alone is approximately **10.26 GB** in decimal units, before split copies and framework buffers. A compressed NPZ's disk size must not be mistaken for training RAM or GPU memory demand.

### 6.3 Validation limitations found in the actual path

Two important limitations affect interpretation of high validation accuracy:

1. **Normalization precedes the GUI split.** `PreprocessingPipeline.run` returns full arrays without splitting. Unless a pretrained normalizer is provided, it fits StandardScaler on the full input. Only afterward does the GUI call `train_test_split`. Thus validation examples contribute to feature statistics. An older helper `_normalize_splits` fits on training only, but it is not the route called by the GUI here. Older guide claims about training-only fitting do not describe this actual path.
2. **Overlapping windows are randomly divided.** The GUI stratifies by a one-dimensional `y` when possible, falling back to an unstratified split if needed. It does not hold out complete recordings, people, or campaigns. Because consecutive TP windows overlap by 148 of 150 raw frames, closely related views of the same motion may appear on both sides of the split.

These are methodological limitations, not proof that every saved prediction is invalid. The defensible claim is **high validation performance under the recorded window-level split**, followed by separate whole-recording evaluation. It is not “99.99% reliable on unseen drivers” or a measured production acceptance rate.

The raw preprocessing route also skips per-file failures with warnings. A training run can therefore finish after omitting bad files. Its success alone is not proof that all requested measurements were used. Immutable file manifests, recording-level splits, training-only scaler fitting and a held-out test campaign are appropriate future improvements; they were not introduced while producing this draft.

### 6.4 Training interface and worker execution

The pre-existing PySide6 desktop interface provides train-from-scratch or fine-tune modes, raw dataset/cache selection, optional normalizer, model/output selection, hyperparameters, class weighting, checkpoints, GPU controls, logs and curves. The task-specific local changes add the hybrid family and component fine-tuning policy, input-shape checks, and safer prefetch setup.

A cached NPZ can bypass preprocessing and supplies `X`, `y`, and optionally `tags`. The GUI derives `input_shape=X_train.shape[1:]`. This means a labeling NPZ with `(16,T,5)` is not automatically compatible with the four-channel `(64,136,4)` checkpoints; a fine-tuning mismatch is rejected. Reusing an existing cache also requires knowing its normalization history.

Supported compile-time optimizers in the GUI are Adam, AdamW (with an experimental namespace fallback), and SGD with momentum 0.9. Binary cross-entropy adds accuracy, Precision and Recall metrics. Class weighting can be disabled, computed as balanced weights from training labels, or set to `{0:1,1:positive_weight}`. Recorded example runs used no class weights, even though a generic positive-weight input value of 5.0 remains in their configuration.

The training worker streams log output and progress via Qt signals. A custom callback updates batch and epoch progress, emits metrics for the plotted curves, and checks stop/snapshot events. Stop is cooperative: it sets `model.stop_training` at a batch or epoch callback, then the normal final-save path runs. “Save Now” requests a checkpoint at a batch/epoch boundary instead of interrupting an active tensor operation.

### 6.5 Prefetch, GPU options, and compatibility

The local prefetch change constructs `tf.data.Dataset.from_tensor_slices` under **`tf.device('/CPU:0')`**, then applies shuffle, batch, and `prefetch(AUTOTUNE)`. Training shuffle uses at most 4,096 samples in its buffer; validation is batched/prefetched without shuffling. If an `InternalError` occurs while setting this route up, it falls back to the existing `MemoryEfficientBatchGenerator`.

The rationale is to avoid placing an entire input tensor on GPU merely to construct the dataset and to overlap batch preparation with training. The exception handler surrounds setup, not every later `model.fit` error; it does not guarantee recovery from all runtime OOM failures. The saved configurations record prefetch enabled but do not record measured throughput comparisons or a reliable GPU device inventory.

The environment file actually present in this checkout is the **repository-root `environment.yml`**, not `sdk_0_13_0/environment.yml` mentioned in parts of the older guide. It pins Python 3.10.13, TensorFlow 2.10.1, NumPy 1.23.5, SciPy 1.12.0, OpenCV 4.10.0.84, PySide6 6.7.3, CUDA toolkit 11.2, cuDNN 8.1, and relevant ONNX packages. The local named environment used for inspection reported TensorFlow 2.10.1 and PySide6 6.7.3. Saved checkpoints declare Keras 2.10.0.

The project includes a `tf_keras` compatibility shim and launchers setting `TF_USE_LEGACY_KERAS=1`. The author integrated the task's changes with this existing compatibility infrastructure. The labeling `run.bat` activates `qm35720-evalboard` and invokes `python main.py` from the labeling directory. The training launcher and guide also address PySide6 DLL/plugin resolution. For this reference, the actual environment location and package versions are recorded in the preceding paragraph, resolving the older guide's differing path/version examples.

GPU controls include memory growth, mixed precision, XLA compilation, and prefetch. Their availability does not establish that all were used. In the extracted runs, memory growth and prefetch were requested, while mixed precision and XLA were false. During this reference's model construction check, GPU visibility was deliberately disabled and CPU inference was used. No inference latency or GPU speedup is claimed from that check.

### 6.6 Checkpoints and experiment records

The workflow can produce:

```text
<experiment>_best.h5          full best checkpoint, selected by val_accuracy
<experiment>_latest.h5        per-epoch and/or every-N-batches latest state
<experiment>_snapshot_*.h5    manually requested snapshot
<experiment>_final.h5         model saved after fit returns
<experiment>_training.csv     per-epoch metrics
<experiment>_gui_results.json history, run settings, duration and output paths
preprocessed/                X/y/tags cache, dated metadata, normalizer copies
tensorboard/<experiment>/    framework event files
```

The common callback helper monitors `val_accuracy` for the best checkpoint. Its early-stopping helper and ReduceLROnPlateau use their own default **`val_loss`** monitor. They are not all driven by the same metric. The GUI passes early-stop patience and uses LR factor 0.5, patience 5 and minimum LR `1e-7`. Early stopping restores best monitored weights by its policy; `history` still records the values observed at each completed epoch. Therefore “last history row,” “best validation-accuracy epoch,” and “weights in final file” are not necessarily identical.

Preprocessing saves `processed_kick_data_full.npz` at a fixed name in the chosen output directory and metadata under a date-based name. Subsequent runs can overwrite the cache and normalizer. GUI JSON does not embed the entire layer configuration or the source-code hash. For exact architecture, this inspection additionally read each saved HDF5 `model_config` and its stored weight shapes.

## 7. Recorded experiments and interpretation

### 7.1 What was found and how it was extracted

Local artifacts exist under:

- `sdk_0_13_0/Model/hybrid_F3_reverse/`: three hybrid order comparisons, a CNN-only run, two short fine-tuning runs, evaluation CSVs, preprocessing metadata and TensorBoard files.
- `sdk_0_13_0/Model/kick_train_compare/`: a later, deeper CNN→LSTM run and preprocessing artifacts.

These are the author's completed internship experiments, with results confirmed through internal testing. Training values below are reproduced from the saved run histories; architecture is reproduced from the saved model configurations and weights; evaluation counts are reproduced from the recording-level exports. The detailed tables in this section and the appendices preserve the information needed for the report within this document.

The named experiments were recorded on 7, 10 and 14 August 2026, within the confirmed internship period. Earlier machine/directory paths in artifact names are retained only as component identifiers. They are not required to read or reproduce the results tables presented here.

### 7.2 Common settings and historical architecture

The three initial hybrid comparisons used 50 requested/completed epochs, batch size 16, Adam, learning rate `1e-6`, binary cross-entropy, validation fraction 0.2, seed 50, early-stop patience 8, no class weighting, memory-growth requested, prefetch enabled, and mixed precision/XLA disabled. They used the `F3_labeled/train` data source. Dated preprocessing populations are listed in section 7.4, preserving the distinction between the initial comparison and later adaptation/deeper-model runs.

Their actual saved CNN front/back stacks are **smaller than today's full-stack defaults**:

| Saved checkpoint | Internal model | Saved CNN configuration | Total model parameters |
| --- | --- | --- | ---: |
| `hybrid_F3_reverse/cnn-lstm_best.h5` | CNN→LSTM | 32,64,128 filters; 3×3 kernels; three `(2,1)` pools; spatial dropout 0.20/0.25/0.25 | 381,441 |
| `hybrid_F3_reverse/lstm-cnn_best.h5` | LSTM→CNN | Same three CNN blocks after LSTM | 208,545 |
| `hybrid_F3_reverse/sandwich_best.h5` | CNN→LSTM→CNN | 32 then 64 filters, 3×3, `(2,1)` pools; dropout 0.20/0.25 | 297,537 |
| `hybrid_F3_reverse/kick_train_20260807_203051_best.h5` | CNN only | Six blocks 16/32/64/128/256/512, `(2,2)` pools, Flatten, Dense 128/64/32 | 1,761,393 |
| `kick_train_compare/hybrid_best.h5` | CNN→LSTM | Six blocks 16/32/64/128/256/512, `(2,1)` pools, no spatial dropout | 1,774,081 |

Counts include trainable weights and non-trainable batch-normalization state, and exclude optimizer slot tensors. HDF5 file size can include optimizer state and is not the same as deployment parameter storage. All inspected hybrids use one 64-unit LSTM, 32-unit attention features, a five-step attention scoring convolution, top-k=5, 32-unit dense features, dropout 0.30 and one sigmoid output. The three earlier hybrids store L2 regularization around `1e-4`.

The historical CNN→LSTM has sequence input width 8×128=1,024 after three pools, whereas the current six-block version has width 1×512=512. This is one concrete reason not to assign the latest architecture's dimensions or parameter count to the earlier 50-epoch result.

### 7.3 Training/validation outcomes

All accuracy, precision and recall values in this table are proportions expressed as percentages. “Final” means the final **history row**, not an independent test-set evaluation. Durations are recorded training durations, excluding some earlier preprocessing/setup work.

| Run | Date | Epochs completed/requested | Training time | Final train accuracy | Final validation accuracy | Final validation precision | Final validation recall |
| --- | --- | --- | --- | ---: | ---: | ---: | ---: |
| CNN→LSTM, initial | 7 Aug | 50/50 | 6,408.38 s, 106.81 min | 97.6143% | 98.8687% | 97.8038% | 99.5295% |
| LSTM→CNN, initial | 7 Aug | 50/50 | 6,690.10 s, 111.50 min | 96.4566% | 97.6671% | 97.6590% | 96.7400% |
| Sandwich | 7 Aug | 50/50 | 6,089.59 s, 101.49 min | 97.2173% | 98.4962% | 96.8480% | 99.6471% |
| CNN only | 7 Aug | 60/60 | 4,171.69 s, 69.53 min | 99.8770% | 100.0000% | 100.0000% | 100.0000% |
| `ft`, CNN-only fine-tune | 10 Aug | 3/3 | 29.08 s | 88.1998% | 95.7370% | 70.6714% | 100.0000% |
| `ft2`, CNN-only fine-tune | 10 Aug | 2/2 | 8.36 s | 66.9907% | 83.8188% | 0.0000% | 0.0000% |
| Later six-block hybrid | 14 Aug | 30/50 | 4,712.14 s, 78.54 min | 99.9821% | 99.9932% | 99.9835% | 100.0000% |

The initial CNN→LSTM finishes with validation loss **0.0947652**. LSTM→CNN finishes at **0.1156979**. Sandwich finishes at **0.0917538**; its highest validation accuracy was **98.5454% at epoch 49**, slightly above its final history row. CNN-only finishes with validation loss **0.00557857**. The later hybrid's final validation loss is **0.1064916**; its first highest-accuracy epoch is 25. Its 30/50 completion record alone does not establish whether early stopping or a manual stop ended the run; the generic output JSON does not preserve that reason.

The filename `lstm-cnn_gui_results.json` contains the original experiment name `kick_train_20260807_111911`. Its saved path field retains that original name, while the local checkpoint was renamed `lstm-cnn_best.h5`; the checkpoint's internal `LSTM_CNN_2D` name verifies its order. This is a concrete provenance detail, not a separate additional experiment.

For the initial comparison, the pure 2D CNN achieved the highest recorded validation accuracy, **100.0000%**, followed by CNN→LSTM at **98.8687%**, sandwich at **98.4962%**, and LSTM→CNN at **97.6671%**. The later deep hybrid reached **99.9932%** on its own dated data snapshot. These are confirmed comparison results under the stated settings. The later result belongs to an additional configuration, so its gain over the initial hybrid is reported with the changed architecture and dataset rather than assigned solely to convolution depth.

### 7.4 Preprocessing snapshots and fine-tuning evidence

The dated metadata records full tensor shapes:

| Snapshot | Date/time recorded | Shape |
| --- | --- | --- |
| `hybrid_F3_reverse/preprocessed/metadata_20260806.json` | 6 Aug, 21:19:19 | `(94119,64,136,4)` |
| `hybrid_F3_reverse/preprocessed/metadata_20260807.json` | 7 Aug, 20:43:55 | `(71154,64,136,4)` |
| `hybrid_F3_reverse/preprocessed/metadata_20260810.json` | 10 Aug, 12:03:47 | `(3087,64,136,4)` |
| `kick_train_compare/preprocessed/metadata_20260814.json` | 14 Aug, 17:54:02 | `(73687,64,136,4)` |

The fixed-name cache currently in `hybrid_F3_reverse/preprocessed` has **3,087 samples, all with label 0**. It has been replaced by a later fine-tuning dataset; it is not an intact copy of the initial hybrid training population. The deeper hybrid directory's cache has **73,687 samples: 43,352 negative and 30,335 positive**. These counts were extracted from the NPZ `y` arrays without loading the large feature arrays.

The `ft` run loads the CNN-only `kick_train_20260807_203051_best.h5`; `ft2` loads `ft_best.h5`. Both record `hybrid_component_finetune=false`, `freeze_layers=0`, a blank normalizer input, learning rate `1e-6`, seed 42, and batch size 16. They therefore train all CNN layers and may fit new normalization statistics. They do not prove that preserving the original normalizer or selective hybrid freezing was exercised.

The current all-negative cache and zero precision/recall in `ft2` illustrate why overall accuracy cannot stand alone as the adaptation outcome. The artifact is evidence of a negative-only dataset at inspection, not evidence that the fine-tuned model retained kick detection on positive examples. A positive hold-out evaluation is required for such a claim.

### 7.5 Offline whole-recording results

The `testcase_details_*.csv` files describe 24 recording cases, 60,409 total sliding windows and **501 expected labeled kick intervals**, headed “Physical Kicks” in the exports. Dataset person fields are stored as `Daban`, `Dadan`, `amadeo`, and `xxx`; those identifiers are preserved literally rather than silently correcting their spelling or inferring distinct real people.

The following ratios are **recomputed weighted exported labeled-kick coverage**: total reported detected intervals divided by total expected intervals. The GUI credits an interval with at least one associated accepted positive window; it does not perform one-to-one timestamp matching here. These ratios are neither mean per-case percentages nor neural-network window recall. Their association assumption is explained in §7.9.

| CSV run label | ML-evaluated windows | Reported detected / expected intervals | Exported labeled-kick coverage | Exported “False Positive Windows” count |
| --- | ---: | ---: | ---: | ---: |
| `cnn-lstm` | 45,473 | 483 / 501 | 96.4072% | 33 |
| `lstm-cnn` | 45,473 | 442 / 501 | 88.2236% | 44 |
| `sandwich` | 45,473 | 488 / 501 | 97.4052% | 47 |
| `cnn-only` | 60,409 | 493 / 501 | 98.4032% | 14 |
| `2spreadft` | 53,057 | 500 / 501 | 99.8004% | 75 |
| `generated_filter` | 60,409 | 498 / 501 | 99.4012% | 26 |

These are the confirmed pipeline results retained under their experiment labels. The first three hybrid exports have matching evaluated-window counts; the pure CNN and the later `2spreadft` and `generated_filter` exports have different counts because their evaluation/filtering conditions differ. The core task 9 comparison is the pure CNN against the three explicitly identified hybrid arrangements. The two additional labels are preserved as supporting tuned-pipeline results; their files do not retain enough configuration metadata to assign a further architecture or LSTM position. This document supplies the configuration distinctions that are known, rather than requiring the report writer to infer them from those names.

The difficult recording `20260722T165435_TP_lowkick_F3_amadeo_xxx` contains 26 expected kicks. Detected counts are **17 for CNN→LSTM, 0 for LSTM→CNN, 17 for sandwich, 20 for CNN-only, and 26 in each of the two later labeled exports**. This is a stronger technical discussion point than reporting only aggregate validation accuracy: a weak/low-kick scenario remains difficult despite high random-window validation scores.

For `20260722T165554_TP_Swipekick_F3_amadeo`, the corresponding counts are **29/32, 12/32, 31/32, and 32/32** for CNN→LSTM, LSTM→CNN, sandwich, and CNN-only. The results demonstrate scenario dependence. They do not establish that moving LSTM before CNN is always worse; only this set of historical runs is available.

### 7.6 Clarified false-positive and spurious counter definitions

The CSV's classification confusion fields `TP`, `TN`, `FP`, `FN` describe ML-evaluated windows. They differ sharply from the separate column called “False Positive Windows.” For example, CNN→LSTM stores **15,521** in the summed ML `FP` field but **33** in that other field. The report must preserve the exported field name and not interchange the counts.

Static inspection on 7 December resolves these assignments. “False Positive Windows” counts a **final pipeline-positive window with no associated labeled-kick ID**. Raw ML `FP` instead counts a pre-postvalidation classifier-positive window with negative window GT, among windows that actually reached ML. The difference is therefore between processing stages and association rules, not simply between two names for one quantity.

The per-case `stats.spurious_events` field is separately initialized to zero and not populated by the metrics adapter. Person aggregation copies `stats.false_positive_events` into its spurious total. Consequently, the case zeros do not establish zero false triggers, and the person-summary spurious total is not an independent unique-event measurement. The existing nonzero final-positive-window counts can be reported with their proper unit. **Unique unmatched physical-event counts cannot be reconstructed from the aggregate CSVs alone.** No code was changed or model rerun to make this clarification.

User-summary mean recall/event-rate columns also include TN cases with no expected kicks. They should not be interpreted as aggregate kick coverage. Summing detected/expected counts avoids that averaging trap, while retaining the evaluator assumptions below. Answers T9-07–T9-11 provide the full portable explanation and corrected counter table.

### 7.7 Completed internal comparison and runtime context

**Task 9 was completed and internally tested to compare the existing pure 2D CNN with CNN–LSTM solutions, motivated by detection of kicks shorter or longer than standard patterns. The confirmed conclusion was reduced model size for the compared compact hybrids, with better overall performance retained by the pure 2D CNN.** The completed outputs comprise the baseline comparison setup and hybrid implementations, three recurrent-stage arrangements, trained checkpoints, comparative results, supporting analysis, and training/fine-tuning interface integration. Internal testing and confirmation apply to the completed comparison study.

The shared runtime configuration retains the earlier `MK8.2.1_tn_incremental_20260416_145456_best.h5` and its paired normalizer, while the analysis launcher selects the author's August pure CNN checkpoint. This provides context for which model a default launcher would select at inspection. It does not change the completed status or the purpose of the comparison study. Hybrid ONNX conversion, live-model promotion, and production/customer release are separate activities from the confirmed internal comparison; no result for those activities is assigned here.

### 7.8 Consolidated task 9 comparison and technical conclusion

**Confirmed conclusion: the hybrid comparison versions reduced model size, while the existing pure 2D CNN remained better in overall performance.** The experiment was motivated by whether explicit temporal modeling could better detect kicks shorter or longer than the standard patterns. It tested three LSTM positions relative to the CNN, rather than assuming that recurrence would improve the result.

This subsection brings the experiment, results, and interpretation together so that the final report can describe task 9 directly from one place. The table uses the initial compact variants that substantiate the size/performance comparison. The later six-block hybrid is described separately with its own parameter count and data snapshot.

| Solution | LSTM placement | Final recorded validation accuracy | Covered labeled intervals / 501 | Exported labeled-kick coverage | Difference from pure CNN coverage | Total model parameters |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Pure 2D CNN | No recurrent layer | 100.0000% | 493 | 98.4032% | Reference | 1,761,393 |
| CNN→LSTM | After the convolutional feature extractor | 98.8687% | 483 | 96.4072% | −1.9960 percentage points | 381,441 |
| LSTM→CNN | Before the convolutional feature extractor | 97.6671% | 442 | 88.2236% | −10.1796 percentage points | 208,545 |
| CNN→LSTM→CNN | Between the initial and trailing CNN stages | 98.4962% | 488 | 97.4052% | −0.9980 percentage points | 297,537 |

**Overall performance in the retained initial runs.** The pure CNN led the recorded validation accuracy and exported labeled-kick coverage, supporting the internally confirmed conclusion that it remained the better overall solution. The sandwich had the highest coverage among the three initial hybrids, while CNN→LSTM had the highest validation accuracy among those hybrids. LSTM→CNN had the lowest aggregate coverage. The duration-related motivation was therefore not converted into a claim of a general hybrid detection advantage. These coverage values retain the association assumptions in §7.9.

**Placement-sensitive failures.** On the 26-kick low-kick recording, pure CNN detected 20 kicks, CNN→LSTM 17, sandwich 17, and LSTM→CNN zero. On the 32-kick amadeo swipe-kick recording, the corresponding counts were 32, 29, 31, and 12. The different results make the insertion position relevant to the task rather than a cosmetic graph rearrangement. Temporal-first processing performed particularly poorly on those retained difficult examples. The data establishes that observed behavior; it does not by itself isolate a unique physiological or signal-processing cause.

**Duration-specific interpretation.** The reason for trying LSTM was the possibility of better recognition when a kick occupied less or more time than the standard pattern. The comparison results here establish the overall conclusion and concrete scenario differences. They do not supply separate short-, standard-, and long-duration score tables or a numerical cutoff defining those groups. Accordingly, the report should state the actual motivation and confirmed overall outcome without inventing a percentage improvement for a duration subgroup or describing every low-kick as a short kick.

**Representation tradeoff.** CNN→LSTM lets the recurrent layer act on locally extracted spectrogram features. LSTM→CNN asks recurrence to encode the full per-time STFT vector first, then treats learned recurrent features as a map for convolution. The sandwich lets a trailing convolution refine the temporal representation. These are different information-processing routes, explained through their explicit dimensions in section 5.6. Frequency-only hybrid pooling also preserves temporal positions that the pure CNN's two-axis pooling reduces.

**Model-size tradeoff.** The initial CNN→LSTM, LSTM→CNN, and sandwich saved models had respectively **78.3444%, 88.1602%, and 83.1079% fewer total parameters** than the pure CNN reference. These reductions in stored model-weight counts, including batch-normalization state, substantiate the smaller-model part of the confirmed conclusion. The compact hybrids traded lower overall detection performance for a smaller model representation. Parameter count alone does not establish inference speed or total runtime memory use.

**Recorded training duration.** The pure CNN's fit took 4,171.69 seconds for 60 epochs. CNN→LSTM took 6,408.38 seconds, LSTM→CNN 6,690.10 seconds, and sandwich 6,089.59 seconds, each for 50 epochs. Those fit durations were about **1.536×, 1.604×, and 1.460×** the pure CNN's recorded total respectively. They are observations from these runs, with different epoch counts and no retained hardware-normalized throughput benchmark. They show that fewer parameters did not translate into a shorter recorded training run in this comparison, while avoiding a general inference-latency claim.

**Later hybrid configuration.** The six-block CNN→LSTM had 1,774,081 parameters and reached 99.9932% validation accuracy. It shows an additional trained hybrid configuration from the internship. Its dated preprocessing population and architecture differ from the initial three-block hybrid; no corresponding 501-kick event-export table was identified for this later model. Its validation score should therefore remain a separate result rather than replacing the initial CNN→LSTM row above.

**Configuration context.** The event comparison covers the same 24 retained recording cases and 501 expected kicks, but the pure CNN evaluated 60,409 windows and each initial hybrid 45,473. The model architectures, pooling, split seeds, epoch counts, and pipeline conditions are documented here. These results support comparison of the tested solutions. They do not isolate LSTM placement as the only changed variable, and that qualification concerns interpretation of the experiment rather than the confirmed completion of the task.

**Outcome for the internship report.** To investigate kicks shorter or longer than standard patterns, the author compared the existing 2D CNN with three placements of LSTM in a hybrid solution. The completed internal testing confirmed a reduction in model size for the compact hybrids, while overall performance remained better with the pure 2D CNN. The recorded results explain that conclusion through aggregate metrics, scenario differences and parameter counts. The study therefore answered a practical architecture question and documented its tradeoff, rather than establishing LSTM as a superior replacement.

### 7.9 Evaluator association and sample-treatment clarification

The GUI's CSV simulator finds runs of consecutive positive row labels, including runs touching file boundaries. For each window, the batch worker scans the inclusive numerical range from its starting to ending `Sequence_ID`, asks the simulator for a labeled kick ID, and keeps the first ID found. Accepted positive windows increment that ID's detection count. The reported detected total is the number of distinct IDs with at least one increment. Repeated detections can count for one interval, and one window receives at most one ID even if it spans more than one kick. This is coverage rather than one-to-one detection-event matching.

The simulator lookup expects a **zero-based CSV row index**, but this worker supplies **Sequence_ID values**. Correct association therefore assumes compatible coordinates. Nonzero sequence origins, removed rows, resets or concatenated cuts can violate that assumption. Dataset-level verification of that equivalence is not retained, so the ratios describe the exported evaluator results rather than an independently verified physical event-recall measurement. This source-level concern does not establish that every historical count is wrong or change the author's confirmed internal-completion account.

A further distinction is sample treatment. Training skips partial label patterns such as `[0,1]` or `[1,0]`; replay labels those windows negative. A response to part of a physical movement can therefore be a window-classification FP under replay's convention. That helps explain why raw window precision and interval coverage measure different things, without establishing a unique cause for all performance differences.

The separate two-recording diagnostic uses timestamp-based matching with 200 ms pre/500 ms post tolerances and an accumulation/debounce scheme. Those rules must not be assigned to the GUI's 501-interval coverage table. The clarified definitions and report-safe captions are included in `ANSWERS_TASKS_8_9.md`, so a report writer does not need to inspect either evaluator.

## 8. Supporting analysis and calibration work

### 8.1 Training CSV contamination audit

The author's `audit_training_csv.py` supports task 9 data quality. A non-finite real/imaginary component can contaminate a complex CIR, spread through filtering/STFT/normalization, and eventually produce non-finite training losses.

The script reads selected default taps from `config.py` without importing the ML framework. It can audit one file or recursively discover `combined_d0.csv`, override taps, or inspect all discovered complex tap pairs. It checks raw row widths before trusting parsed columns, requires complete real/imaginary pairs, identifies missing training columns, and distinguishes blank/non-numeric/non-finite values. An optional maximum-absolute threshold can classify extreme finite values as contamination. Constant finite columns produce a quality warning rather than being called NaN contamination.

Reports preserve the CSV line, `Sequence_ID`, column, raw token and reason. Label columns are audited separately. Metadata columns that training does not consume are not treated as contaminated features merely for containing text.

Read-only usage does not change the dataset. Explicit `--fix` removes affected feature rows, creates a non-overwriting backup by default, and replaces the CSV through a temporary file. `--no-backup` disables that backup. It instructs the operator to regenerate STFT caches afterward. This capability exists in code; this inspection did not run repair against the user's recordings or establish a total count of repaired measurements.

### 8.2 Context-constrained median-power calibration

The author's `calibrate_kick_filters.py` addresses a practical tuning problem: a threshold dominated by strong/close kicks may suppress weak kick types. It groups event support by context instead of selecting a threshold only from one pooled distribution.

It supports combined and split-CIR recording formats, gathers finite complex taps and binary labels, derives timestamps when needed, and extracts ground-truth event runs per file segment. Context can come from a specified column, recognized context columns, a regex, or folder naming. It computes a per-tap metric over sliding windows:

```text
power(window,tap) = median over FFT bins of |FFT(raw CIR window)|²
```

For an event and required consecutive-window count `N`, its support score is the largest minimum power among runs of `N` candidate windows:

```text
support(event) = max over consecutive runs r of min(power values in r)
```

Thus a threshold at/below that support admits at least one required consecutive run in the chosen event support region. Defaults include a 150-frame window, stride 1, batch size 2048, frame period 10 ms, required count 2, target context recall 0.98, 500 ms post-event allowance and 200 ms negative guard.

For each context, scores are sorted and a safe threshold is chosen to allow the configured miss allowance. The **global threshold is the minimum of context-specific safe thresholds**. Weak contexts can therefore constrain the threshold rather than being overwhelmed by numerous strong examples. Candidate monitor taps are compared using background rejection and worst-context recall. Enabling the proposed prefilter also requires a minimum background rejection of 10% by default.

The output `kick_filter_calibration.json` records the candidate/selected taps, support percentiles, context recalls, selected threshold, and a provisional recommendation. That recommendation disables min-power and spread filters and asks for held-out end-to-end validation. It is not an automatic proof of a safe deployed threshold, and no saved calibration JSON tying the current shared threshold to this exact run was established.

### 8.3 Unified two-recording analysis

The author's `unified_analysis.py` compares two recordings with auto-detected CSV format and TP/TN scenario. It captures per-window prefilter metrics, pass/rejection reasons, median power per tap, ML confidence, and ground-truth intervals. It deliberately runs ML inference even for windows rejected by the diagnostic prefilter calculation so that a reviewer can distinguish “filtered out” from “model confidence was low.”

It then uses the existing analyzer's confidence accumulation/event logic, upward threshold crossings, debounce, and event-to-ground-truth matching. Matching tolerances are 200 ms before a ground-truth interval and 500 ms afterward. A nominal 250 ms accumulator at 100 Hz with threshold fraction 0.5 produces a threshold of **12.5** accumulated confidence units. TP is OK only if all expected kicks match and there are no phantom events; TN is OK only if no events remain.

This is **diagnostic replay**, not a separately validated exact reproduction of every production gate/clustering/duration rule. Its source comments use “production-equivalent,” but `_process_window` calculates prefilter status and invokes preprocessing/inference directly, with the later analyzer handling accumulation/debounce. Its results must not be silently combined with the full-dataset GUI's event table.

Outputs include side-by-side and individual plots, per-window CSVs, per-kick CSVs where applicable, and a detailed text report. The plots connect prefilter rejection, confidence and accumulation to ground truth, making them useful material for explaining a failure mechanism in the report. The local launcher `analysis.bat` selects the August CNN-only checkpoint, 250 ms accumulation, 500 ms debounce and threshold fraction 0.5, using machine-specific data paths.

Saved text reports show:

| Comparison and scenario | Recorded diagnostic result |
| --- | --- |
| `20260722T164047_TN_walkby_F3_amadeo` | 7,060 windows; prefilter pass 3,203 (45.4%); 13 retained events with 1,000 ms debounce; NG |
| `20260722T164432_TN_wipecar_F3_amadeo` | 2,201 windows; pass 1,756 (79.8%); 13 raw crossings, 10 retained; NG |
| Low-kick `amadeo_xxx` compared with Daban swipe kick | 4,696 windows; pass 2,905 (61.9%); 18/26 ground-truth kicks matched, 8 missed, no phantoms; NG, 500 ms debounce |
| Daban swipe kick in the same report | 3,054 windows; pass 2,184 (71.5%); 8/11 matched, 3 missed, 2 phantoms; NG |
| Low-kick `amadeo_xxx` compared with `JIang` low-kick | 4,696 windows; pass 3,955 (84.2%); 8/26 matched, 18 missed, 1 phantom; NG |
| `20260722T174144_TP_lowkick_F3_JIang` in that report | 5,428 windows; pass 4,637 (85.4%); 31/31 matched, no phantoms; OK |

These reports represent different diagnostic states. For the same low-kick source, a larger prefilter pass fraction coexists with fewer matches in one report. It is reasonable to investigate model confidence, normalization and event aggregation rather than assuming the prefilter alone explains misses. It is not justified to identify the changed model/configuration from the text report alone; those reports do not preserve a full immutable configuration/model hash.

### 8.4 Local shared detector settings

The inspected local `kick_pipeline_config.py` change retains inference threshold 0.4 and both prefilter/postvalidation master switches enabled. Significant settings include:

| Setting | HEAD value → working-tree value |
| --- | --- |
| Median power threshold | 160,000 → 81,211.86519845916 |
| Minimum power filter | Enabled → disabled; stored threshold 35 → 200 |
| Spread active threshold | 40,000 → 71,608.64670265438 |
| Spread maximum active taps | 2 → 3, with `spread_taps=[0,1,2]` |
| Consecutive gate count | 4 → 2 |
| Gate open duration | 1,000 ms → 2,090 ms |
| Debounce | 1,000 ms → 200 ms |
| Minimum/maximum kick duration | 220/2,000 ms → 470/1,870 ms |

Model tap offset remains 3 in this working configuration, and the model path remains the older deployment model. Some top-level comments still describe a different older tap layout. Numeric settings and the selected runner must be checked together; the architecture guide's old tap-offset example is not authoritative for this local state.

With three monitored spread taps and rejection defined as active-count **greater than** 3, the current `spread_max_active=3` cannot reject a window merely for having all three active. Although the spread switch is on, this threshold makes that rejection condition ineffective. This illustrates why a configuration's effective behavior matters more than an “enabled” label. The source was not changed to correct it in this documentation task.

The author's supporting bench changes include a fixed COM3 setting and corrected `canoe_cfgs/...` path in `radar_demo_kick_anchor_r2.py`, and a phasor scatter-edge color correction in `misc/kick_manual_inspection.py`. These support setup and inspection. Generated CANoe binaries and logs are treated as bench artifacts rather than counted as separately implemented algorithms.

## 9. Challenges, decisions, and lessons

The following connects implementation evidence to the reflective parts of the report. The interpretations are technically grounded, but personal intentions and discussions should be phrased by the author from actual memory.

| Engineering challenge | Implemented response | Reasonable basis and learning | Remaining limitation |
| --- | --- | --- | --- |
| Dominik's labeling workflow requires sustained attention and sequential case handling | Direct source-timeline navigation, controllable playback, in-memory boundary edits and batch saving | Redesign the interaction process so inspection can focus on a chosen interval and edits can be prepared before persistence | Human interpretation remains necessary; no operator-time benchmark is assigned |
| Negative cases have cut-outs without an explicit labeling workflow | NoKick segment state with zero-valued labels in confirmed CSV/NPZ outputs | A negative training example needs a deliberate label and consistent export semantics, not only a media interval | Raw segment NPZ defaults are corrected at the confirmed-export stage |
| No full STFT strip, and a need to inspect additional signal aspects | Continuous multi-channel STFT, shared video coordinates and derived-channel presentation demonstrated by Energy | Treat the application as an extensible data-inspection tool alongside its annotation role | Additional channels need defined units/scaling and compatible cache/export handling |
| Video and radar use different sampling/index domains | Use `camera_frame` as the shared coordinate; validate one-/zero-based indices and out-of-range mappings | Data association must be explicit rather than assumed from equal indices or nominal FPS | Accepted counter resets can remain ambiguous |
| Clip-by-clip review hides context | Long-form spectrogram and shared source-video playhead | Compare physical movement with its spectral response and surrounding background | No measured annotation quality/time study |
| Moving a boundary can leave gaps/overlaps | Connected segment partition; split at `b` makes left end `b-1` and right start `b` | State invariants simplify editing and prevent inconsistent interval arithmetic | Minimum video-frame length alone does not ensure valid STFT input length |
| Saving many edits repeats expensive work | Batch source loading/video decode, targeted STFT generation, cache reuse and label-only paths | Distinguish label changes from media changes | Aggregate refresh can fail after a segment save |
| A partial write can corrupt an existing segment | Temporary artifacts, backup renames, rollback and retry | Build replacements before committing them; expose interrupted workspaces | No full crash-atomic database transaction |
| Invalid measurement samples contaminate processing | Display-only interpolation with warnings; separate CSV audit/explicit repair utility | Visualization continuity and training-data integrity are different obligations | Display repair does not clean the original training source |
| Kicks shorter or longer than standard patterns may challenge the existing CNN | Existing pure CNN reference and three CNN–LSTM placements | Test whether explicit temporal modeling helps; the confirmed result favored CNN overall while hybrids reduced size | Retained tables are aggregate/scenario results, without a separate duration-bin score table |
| Generic CNN pooling collapses time | Hybrid `(2,1)` pooling, explicit time-first bridge | Tensor axes carry meaning; preserving short event structure should be a deliberate design decision | Custom overrides can violate the default invariant |
| Recurrent-first ordering confuses the loader | Detect preprocessing route by external input rank | Interface contracts are more stable than internal layer order | Unusual/multi-input models remain outside the intended route |
| First-N freezing does not match variable topology | Named/type-based CNN and recurrent controls with deterministic flags | Adapt feature extraction and temporal behavior independently | The scored adaptation examples retained here are CNN-only, so a selective-hybrid score is not assigned to them |
| One transient may dominate a feature summary | Attention + multi-step top-k average + whole-window average | Combine local importance with broader context | No ablation proves the intended robustness gain |
| High validation accuracy hides deployment failures | Preserve recording-level event results, difficult cases and diagnostic traces | A complete kick event and a classified window are different units of evidence | Random overlapping-window split and scaler leakage remain |
| Experiment defaults evolve | Inspect saved HDF5 configuration and retain dated metadata | A current source file is not a faithful record of every older experiment | Mutable cache paths and missing hashes weaken exact reproducibility |

Skills demonstrated by these tasks include extending another engineer's application; integrating Python, JavaScript and QML through stable data structures; handling asynchronous GUI work and object lifetimes; reasoning about complex signals and STFT dimensions; constructing Keras functional graphs; preserving tensor contracts across architecture variants; designing adaptation policies; and evaluating model behavior beyond a single accuracy number.

Task 8 also demonstrates translating an operator's workflow problem into software structure. Direct navigation, complete signal context and explicit negative labels address how the application is used, while the separation of channel generation, rendering and annotation makes it easier to add analysis views. Task 9 demonstrates testing an architectural hypothesis and reporting an unfavorable performance result clearly: a smaller model can be a useful finding without being the better detector overall.

The strongest professional lesson is that correctness is distributed across the workflow. A well-formed model cannot compensate for incorrect labels or a changed normalizer. A visually synchronized plot cannot guarantee a unique radar/video mapping after a counter reset. A high validation score cannot establish whole-vehicle reliability. These observations give concrete technical substance to the report's discussion of moving from small academic projects to shared engineering systems.

## 10. Report-ready narrative

The following paragraphs can be adapted into the report's task/responsibility and reflection sections. They incorporate the author's confirmed ownership, internship timing, completion, and internal testing, together with the technical details and numerical results preserved here. The surrounding tables provide the full reference values without requiring source-code or commit lookup.

### 10.1 Task 8 narrative

The purpose of my eighth task was to improve the working process of Dominik's existing UWB radar labeling tool. Its rigid design required full attention throughout labeling and handled each case sequentially. It provided cut-outs without a dedicated true-negative labeling workflow, and it did not expose the complete STFT strip for further analysis. I aimed to provide a less hands-on GUI with a fuller view of the data and a structure that could support inspection of additional STFT-related signal aspects.

I implemented a timeline workspace in which the original camera video and a continuous multi-tap STFT spectrogram share the same video-frame playhead. This allowed direct navigation to relevant intervals, inspection of the event and its surrounding background, and boundary adjustment without depending on a rigid sequence of cut-outs. Kick, NoKick and Invalid became explicit segment states, including a defined path for negative examples to receive zero-valued labels in confirmed exports. The application retained a segment grid as another review option.

The implementation combined Python for radar/video processing, QML for the interface, and JavaScript for segment-editing state. Radar rows were associated with video frames through the recording's camera-frame column rather than assuming that radar and camera had identical sample rates. The Python layer validated this mapping, handled a clearly one-based index convention, reported anomalous counter values, and generated a camera-aligned spectrogram. A configurable policy accepted some camera counter resets with warnings; this was a practical accommodation rather than a complete reconstruction of ambiguous timing.

The annotation model divided the video into connected intervals labeled Kick, NoKick or Invalid. Splitting and moving boundaries updated adjacent interval endpoints consistently. Expensive file generation ran in Qt worker threads, while the interface previewed edits in memory. When saving a batch, the application prepared replacement CSV, video, metadata and STFT artifacts in temporary folders before swapping them into the existing segment structure. It reused unchanged media and supported label-only updates to reduce repeated processing.

I also integrated the timeline with the confirmed-data export workflow. Valid segments were exported with matching numeric CSV labels, NPZ targets and JSON metadata, while invalid segments were excluded. I added an Energy channel calculated from the sum of squared linear STFT magnitudes across taps, providing an additional power view alongside the individual tap spectrograms. By separating signal generation, channel presentation and annotation logic, I made the application easier to extend for other data-inspection views. Energy was the implemented example of that extension path.

I completed this work during the internship, and the task was tested internally with its results confirmed. The result was a less hands-on, directly navigable annotation and analysis workflow with explicit negative labels and fuller signal context. This is a functional outcome; I do not assign an unmeasured percentage reduction in labeling time to it.

### 10.2 Task 9 narrative

The purpose of my ninth task was to investigate whether a hybrid CNN–LSTM could better detect kicks shorter or longer than the standard patterns handled by the existing pure 2D CNN solution. I used the existing CNN approach as the reference and implemented three hybrid arrangements, placing the LSTM before the CNN, after the CNN, or between convolutional stages. The motivation was that an explicit temporal model might better recognize how a kick's spectral response evolves when its duration differs from a standard example.

I integrated the variants into the existing TensorFlow/Keras training workflow. They accepted fixed-size STFT tensors with frequency, time and tap axes. The CNN blocks extracted local patterns, while the LSTM modeled a time-ordered sequence. In the hybrids, I used pooling that reduced the frequency/feature axis while preserving the STFT time axis, retaining the temporal development of a shorter or longer response within the input window.

The builder supported CNN→LSTM, LSTM→CNN and CNN→LSTM→CNN orders through explicit tensor-shape bridges. The external input format remained the same for each variant. I also revised architecture detection so that a recurrent-first hybrid still used the STFT preprocessing route, instead of being treated as a raw sequence model solely because of its first recurrent layer.

The temporal summary combined learned attention, an average of the five highest-scoring time-step feature vectors, and a whole-window average. This design was intended to combine important local responses with surrounding motion context. A dense classification head produced one sigmoid output. The hybrid was registered in the existing model factory and PySide6 training GUI under a retained compatibility identifier, `cnn_gru`, although the implemented recurrent layer was LSTM.

I added selective fine-tuning controls that treated CNN blocks and recurrent layers separately, alongside the existing first-N freezing option. The application checked that adaptation data matched the base model's input shape, reset trainability flags, applied the chosen policy and recompiled the model. I completed the comparison during the internship, including internal testing and confirmation of the results. The conclusion was that the compact hybrid versions reduced model size, but the pure 2D CNN still performed better overall. The retained records include the CNN/hybrid comparisons and short CNN-only adaptation examples, reported under their actual model types.

### 10.3 Results and reflection narrative

The internally confirmed conclusion was that the compared hybrid versions reduced model size, while the existing pure 2D CNN retained better overall performance. This answered the task's question about whether explicit temporal modeling offered a preferable solution for variation from standard kick patterns. In the retained initial runs, pure CNN recorded 100.0000% final window-split validation accuracy and covered 493 of 501 expected labeled intervals under the recording evaluator. CNN→LSTM, LSTM→CNN and sandwich covered 483, 442 and 488 intervals respectively. This coverage requires an accepted positive window associated with an interval; it is not one-to-one timestamp matching, and it retains the coordinate assumption in §7.9. The compact hybrids used approximately 78–88% fewer total parameters, making the result a concrete model-size/detection-performance tradeoff.

The placement variants differed on difficult scenarios. In the 26-interval low-kick recording, pure CNN covered 20 labeled intervals, CNN→LSTM and sandwich each covered 17, and LSTM→CNN covered none. Among the hybrids, the sandwich retained the highest aggregate labeled-kick coverage, while CNN→LSTM had the highest validation accuracy. These are observations of the tested configurations; other architecture and pipeline differences prevent attributing the change solely to LSTM placement. The saved tables do not provide a separate short/standard/long duration breakdown. The later six-block CNN→LSTM reached 99.9932% validation accuracy on its separate recorded configuration and is retained as an additional result.

I interpreted window-level validation and recording-level event behavior separately. The preprocessing route fitted normalization before the random split, and overlapping windows from the same recording could occur in both sets. The compared pipelines also evaluated different numbers of windows. I therefore reported the tested solutions with their actual settings and scenario results instead of treating a high validation percentage as an unseen-driver reliability rate or attributing every difference solely to LSTM placement.

The work taught me to treat labels, preprocessing, model architecture, normalization and event logic as one connected engineering workflow. It also showed the importance of recording the exact experimental configuration: later changes to builder defaults did not describe the smaller models stored in earlier checkpoints, and repeated preprocessing could overwrite a cache used by previous runs. These are concrete reasons to preserve model metadata and compare complete held-out recordings when evaluating a feature intended for a larger system.

### 10.4 Teamwork, access, and internal testing narrative

I solely developed the specified task 8 and task 9 contributions within an existing team project. I addressed the operational limitations of Dominik's labeling workflow through the continuous annotation/analysis GUI, and fitted the duration-motivated CNN/hybrid comparison into the established model factory, training interface and evaluation workflow. I preserved the existing segment formats, label semantics, GUI bridge messages and model input contracts while adding the required capabilities.

As an intern, I did not have project access through my own identity, so I was provided the `APAC\TDI5HC` identity for upstream submissions. The alternate account name in the project records refers to my submitted work. Both tasks were completed during my internship and tested internally, with their results confirmed. This paragraph records that access and validation context; individual reviewer names, meeting dialogue and formal customer-release claims are not supplied by this reference.

## 11. Internal validation and reference checks

### 11.1 Confirmed internship completion and internal testing

The author confirms that both tasks were wrapped up during the internship, tested internally, and had their results confirmed. This is the basis for describing them as completed work in the report. The specified committed and uncommitted scope is solely the author's internship work under the assigned access identity.

The retained model histories, checkpoints, recording-level evaluation results and implementation details are reproduced in this reference. They provide the quantitative and technical explanation of those completed tasks. The supplied account does not include internal test-case IDs, individual reviewer names or detailed test-session minutes, so those administrative details are not invented. Their absence from the repository record is not treated as absence of internal testing.

### 11.2 Supplementary checks performed while preparing this reference

The following checks were performed on 14 November 2026 to verify extraction and technical descriptions for this document. They supplement the author's confirmed internship testing and do not replace it.

| Check | Outcome and what it establishes |
| --- | --- |
| Extract Word document XML text | Read task 8/task 9 definitions and the report's actual section guidance |
| Review the specified project history and working files | Located the timeline, Energy, baseline/hybrid and integration changes whose personal ownership and internship timing the author confirms |
| Compare implementation variants and saved configurations | Distinguished earlier comparison architectures, final builder defaults, supporting tools and generated bench artifacts |
| Inspect JSON/CSV/HDF5/NPZ headers and labels | Extracted recorded settings, histories, layer order, weight counts, dataset shapes/class counts and event totals |
| Existing Energy regression suite using the available tool Python | **5 passed, 2 skipped**; the skipped tests required OpenCV/PySide6 absent from that interpreter |
| QML smoke check in the named project environment | Loaded `main.qml` offscreen with PySide6 **6.7.3**, initialized the bridge, selected timeline mode and verified labels Tap 5, Tap 6, Tap 7, Tap 8, Energy |
| Current hybrid construction and one CPU forward call per order | TensorFlow **2.10.1** successfully built all three `(64,136,4)` variants; outputs were finite with shape `(1,1)` |
| Component-policy smoke invocation | Applied `cnn_mode='last_block'`, recurrent frozen, to each current order without construction/policy errors; not a fine-tuning accuracy experiment |
| Saved hybrid deserialization | Successfully loaded initial CNN→LSTM, LSTM→CNN, sandwich and later deep CNN→LSTM best checkpoints with `compile=False` |

The first Energy pytest attempt encountered the environment's inaccessible default pytest temporary directory. Rerunning with a unique temporary base resolved that setup problem and produced the 5-pass/2-skip result. No source patch was made to obtain it. The separate project-environment QML smoke check covers startup/channel-label integration; it does not claim to execute every skipped regression or validate manual boundary interaction.

The current construction checks returned these total parameter counts: CNN→LSTM **1,774,081**, LSTM→CNN **1,830,225**, sandwich **297,537**. Their difference from the initial saved comparison models is expected and documented. No long training run, original-data replay, source CSV repair, hardware connection, CANoe session, deployment or commit was performed for this documentation task.

### 11.3 Interpretation rules for accurate report writing

- Credit the specified task 8 and task 9 work to **Đào Hồng Minh**, including submissions under `APAC\TDI5HC` and the specified local changes, all performed during the internship.
- State that both tasks were completed and tested internally, with confirmed results. Reuse of an existing GUI/SDK explains the starting architecture and does not transfer ownership of the author's extensions to another account holder.
- Lead task 8 with Dominik's rigid workflow, its attention/sequential handling demands, missing explicit true-negative labeling, and lack of a full STFT strip. Explain how direct navigation, NoKick labels, the continuous strip and derived-channel structure address those needs.
- Lead task 9 with the hypothesis about kicks shorter or longer than standard patterns, using the existing 2D CNN and LSTM before, after, and between convolutional stages. State the confirmed conclusion: smaller compact hybrids, but better overall performance from the pure CNN. Use section 7.8 for the consolidated details.
- Explain that the compatibility identifier `cnn_gru` contains an LSTM implementation, and that the saved comparison models use one binary sigmoid output despite a generic GUI class-count field.
- Distinguish the family/fine-tuning controls exposed in the GUI from the source/configuration switch used for layer order.
- Preserve the different labeling and model-training STFT/channel contracts, and the confirmed-export step that applies final labels.
- Retain the described camera-reset, display-repair, persistence, split/normalization, and metric-counter conditions when explaining behavior. They delimit what each result measures; they do not leave the confirmed tasks unfinished.
- Compare the tested architectures and pipeline settings as documented. Parameter counts and recorded fit durations do not independently establish real-time inference performance.
- Keep live-model promotion, hybrid ONNX conversion, production release, and customer acceptance separate from the confirmed internal comparison, since no result for those separate activities is provided here.

### 11.4 Further refinements beyond the completed scope

Useful next steps suggested by the evidence are recording/person-level holdouts, fitting normalization only on the training set, immutable dataset manifests and checkpoint/config hashes, preserving every run's normalizer/cache separately, making the layer-order switch explicit in experiment metadata or UI, evaluating selective hybrid adaptation with both positive and negative holdouts, reconciling exported event counters, stricter handling of ambiguous camera resets, full video-cut length checks, and versioning the Energy cache contract beyond channel count alone.

These are possible refinements beyond the completed and internally tested task scope. They can be discussed as lessons or later work without implying that the internship tasks remain open.

## 12. Optional source register

All technical explanations, confirmed context and extracted results needed for tasks 8 and 9 are contained in this document. This optional register records where they originated. It is not a reading list or a requirement to return to code, commits or experiment files when writing the report. Paths name components, and line numbers identify the inspected snapshot; the descriptions and quantitative appendices already preserve their relevant content.

| ID | Source | Extracted evidence |
| --- | --- | --- |
| D1 | `Internship Evaluation.docx`, body paragraphs 19–20 in XML extraction | Task 8 and task 9 scope; author/placement information from earlier paragraphs |
| D2 | `Internship_report.docx`, sections Introduction through Lessons Learns and Personal Evaluation | Report structure, decision/rationale guidance, teamwork/results/reflection focus |
| U1 | Author's direct clarification incorporated in this reference | Sole ownership of the specified scope; assigned upstream identity due to intern access restrictions; internship timing; completed internal testing and confirmed results; task 9 comparison purpose |
| U2 | Author's clarification of the tasks' operational purposes and conclusion | Dominik's attention-intensive sequential tool, cut-outs without explicit true-negative labeling, missing full STFT strip; task 8's less hands-on and extensible analysis-GUI goal; task 9's short/long-pattern hypothesis and confirmed smaller-hybrid/better-overall-CNN conclusion |
| S1 | `sdk_0_13_0/gui_kick_labling/main.py`, `get_ui_config` line 34, workers line 96, `load_real_streams` line 299, `Bridge` line 457 | Worker/message architecture, reload/caching and configuration |
| S2 | Same file, `VideoFrameProvider` line 805, `DataManager` line 837 | On-demand source-video decoding, image providers, revision handling and segment payload |
| S3 | `sdk_0_13_0/gui_kick_labling/main.qml`, playback line 144, session functions line 406, save line 541, media line 934 | Shared playhead, editing modes, display and batch request behavior |
| S4 | `sdk_0_13_0/gui_kick_labling/timeline_session.js`, initialization line 62, split line 125, move line 148, merge line 169, reconciliation line 212 | Inclusive connected intervals and folder-ID save planning |
| S5 | `sdk_0_13_0/gui_kick_labling/timeline_editor.py`, normalization line 37, source-run matching line 139, timeline STFT line 350 | Camera validation, context mapping, display repair and camera-aligned spectrogram |
| S6 | Same file, video cuts line 490, snip construction line 571, label-only path line 735, update line 789, batch line 837 | Artifact layout, video batching, metadata, replacement and rollback |
| S7 | `sdk_0_13_0/gui_kick_labling/setting.py` | Exact STFT/UI/policy values and export file names |
| S8 | `sdk_0_13_0/gui_kick_labling/pre_processing/c_produce_stft_spectrogram.py`, Energy line 30, per-tap STFT line 40, export lines 322–355 | Energy/scaling contract, cache migration and raw NPZ target caveat |
| S9 | `sdk_0_13_0/gui_kick_labling/pre_processing/save_spectrogram.py`; `tests/test_energy_channel.py` | Dynamic plots, mathematical/export/display regression cases |
| S10 | `sdk_0_13_0/gui_kick_labling/post_processing/save_confirmed_data.py`, confirmed synchronization line 176 | Numeric label correction, invalid exclusion, signatures, hard-link safeguards and aggregate refresh |
| S11 | `sdk_0_13_0/gui_kick_labling/post_processing/post_combine_data.py`, line 148 | Independent CSV/video input signatures, incremental rebuilding and output replacement |
| S12 | `sdk_0_13_0/helpers/model_builders/cnn_gru_builder.py`, switch line 24, fine-tuning line 68, bridges line 208, LSTM line 277, summary line 309, builder line 402 | Entire current hybrid implementation and its actual legacy naming |
| S13 | `sdk_0_13_0/helpers/model_builders/model_factory.py`, `__init__.py` | Factory and package integration |
| S14 | `sdk_0_13_0/train_kick_gui.py`, raw/cache path line 277, split line 323, base-model loading line 357, fine-tune line 385, prefetch line 552, parameter gathering line 948 | Executed GUI workflow, policy parameters, compilation and validation limitations |
| S15 | `sdk_0_13_0/src/train_kick.ui`, `src/train_kick_ui.py` | Designer and generated hybrid controls; class-count behavior must be interpreted with worker logic |
| S16 | `sdk_0_13_0/helpers/model_utils.py`, `detect_model_architecture` line 57 | External-input-rank architecture detection fix |
| S17 | `sdk_0_13_0/config.py`; `helpers/model_builders/cnn_2d_builder.py` | Fixed window/STFT/taps, CNN candidates and effective duplicate-key defaults |
| S18 | `sdk_0_13_0/helpers/data_processing/loader.py`, `extractor.py`, `transformer.py`, `pipeline.py` | Label patterns, filtering, actual magnitude output, feature-wise scaler and normalization-before-split route |
| S19 | `sdk_0_13_0/helpers/training/callbacks.py`, `create_callbacks` line 235; `train_kick_gui.py` callback logic | Checkpoint and early-stop/LR monitor distinctions |
| S20 | `sdk_0_13_0/test_kick_fullDataset.py`, CSV export around lines 1377/1439 and user aggregation around 1630 | Different case/user spurious-counter assignments |
| S21 | `sdk_0_13_0/audit_training_csv.py`; `calibrate_kick_filters.py`; `unified_analysis.py`; `analysis.bat` | Supporting data-quality, calibration and diagnostic tools |
| S22 | `sdk_0_13_0/kick_pipeline_config.py`; local changes in `radar_demo_kick_anchor_r2.py`, `misc/kick_manual_inspection.py` | Local detector settings, retained deployment model, bench/inspection adjustments |
| A1 | `sdk_0_13_0/Model/hybrid_F3_reverse/*_gui_results.json` | Six historical training/fine-tuning histories, exact settings and timestamps |
| A2 | Best HDF5 files in `Model/hybrid_F3_reverse/` and `Model/kick_train_compare/` | Actual saved architecture, Keras version, tensor interface and parameter counts |
| A3 | Dated `preprocessed/metadata_*.json` and `processed_kick_data_full.npz` in those directories | Shapes, snapshot dates, current cache labels and cache-overwrite evidence |
| A4 | `Model/hybrid_F3_reverse/testcase_details_*.csv`, `testcase_detail_generated_filter.csv`, `user_summary_*.csv` | Recording-level counts, scenario failures, confusion counts and export discrepancy |
| A5 | Three `_plots/<recording-A>__vs__<recording-B>/analysis_report.txt` files | Saved diagnostic trace summaries quoted in section 8.3 |
| C1 | Root `environment.yml`; `sdk_0_13_0/docs/WORKSPACE_GUIDE.md`, `docs/KICK_SENSOR_ARCHITECTURE.md`, helper guides | Intended workflow and inherited architecture background; actual code/artifacts take precedence where documentation is stale |

For the task 8 and task 9 writing, this draft is the source of truth: use its explanations, confirmed author context, and embedded results directly. Commit references are not required, and no technical conclusion relies on the reader looking them up. If the final report adds external literature comparisons or company-product facts beyond the material supplied here, those additions would need their own sources under the university's citation practice.

## 13. Extracted quantitative appendices

The appendices below are generated from the inspected local experiment files to preserve detailed reference values in this one document. Percentages are derived from stored proportions or summed counts, not new experimental measurements. Export names are retained exactly. Tables of historical pipeline runs must be read with the methodological and counter-consistency limitations in section 7.


### 13.1 Exact recorded run controls and history endpoints

Here `hybrid_F3_reverse` is abbreviated `F3`, and `kick_train_compare` is abbreviated `compare`. Empty normalizer/cache inputs mean the run requested raw preprocessing rather than explicit reuse. All listed runs record Adam, learning rate 1e-6, binary cross-entropy, batch size 16, validation fraction 0.2, no class weighting, latest-per-epoch checkpoints enabled, no batch checkpoint interval, full-model saves, prefetch and memory growth enabled, and mixed precision/XLA disabled.

| Run record | Recorded completion timestamp | GUI family field | Split seed | Epochs | Fit seconds | First max-val-accuracy epoch | Max val accuracy |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F3/cnn-lstm | 2026-08-07T16:26:46.986744 | cnn_gru | 50 | 50/50 | 6408.378580 | 50 | 98.8687% |
| F3/ft2 | 2026-08-10T12:03:56.124403 | cnn_2d | 42 | 2/2 | 8.360108 | 1 | 87.7023% |
| F3/ft | 2026-08-10T11:36:39.141822 | cnn_2d | 42 | 3/3 | 29.084531 | 3 | 95.7370% |
| F3/kick_train_20260807_203051 | 2026-08-07T21:53:36.897094 | cnn_2d | 42 | 60/60 | 4171.689708 | 60 | 100.0000% |
| F3/lstm-cnn | 2026-08-07T13:25:25.632920 | cnn_gru | 50 | 50/50 | 6690.101353 | 50 | 97.6671% |
| F3/sandwich | 2026-08-07T19:06:34.280194 | cnn_gru | 50 | 50/50 | 6089.587152 | 49 | 98.5454% |
| compare/hybrid | 2026-08-14T19:12:57.206245 | cnn_gru | 50 | 30/50 | 4712.141732 | 25 | 99.9932% |

The `model_type` field in fine-tune mode does not rebuild the loaded model: both `ft` and `ft2` were verified as CNN-only from their HDF5 configurations. The initial LSTM→CNN record retains its original experiment name internally despite the renamed JSON filename.

**hybrid_F3_reverse/cnn-lstm_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.6605351 | 67.8214% | 0.4855411 | 83.0651% | 89.3008% | 67.6021% |
| 10 | 0.2947392 | 91.2443% | 0.2187136 | 94.0763% | 92.1731% | 93.7994% |
| 20 | 0.2317781 | 93.8373% | 0.1635284 | 96.0930% | 94.8015% | 95.9167% |
| 30 | 0.1843908 | 95.6239% | 0.1275651 | 97.4141% | 96.1634% | 97.7147% |
| 40 | 0.1535759 | 96.7623% | 0.1059650 | 98.4611% | 97.3406% | 99.0254% |
| 50 | 0.1333067 | 97.6143% | 0.0947652 | 98.8687% | 97.8038% | 99.5295% |

**hybrid_F3_reverse/ft2_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.1191432 | 68.2057% | 0.4429887 | 87.7023% | 0.0000% | 0.0000% |
| 2 | 1.0390825 | 66.9907% | 0.5719432 | 83.8188% | 0.0000% | 0.0000% |

**hybrid_F3_reverse/ft_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.6031252 | 83.5259% | 0.3561073 | 88.7519% | 47.7327% | 100.0000% |
| 3 | 0.4050792 | 88.1998% | 0.1487137 | 95.7370% | 70.6714% | 100.0000% |

**hybrid_F3_reverse/kick_train_20260807_203051_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.5176980 | 75.6215% | 0.3221003 | 93.2331% | 90.4870% | 93.6649% |
| 10 | 0.1865854 | 96.0122% | 0.1168180 | 98.1379% | 96.3482% | 99.3110% |
| 20 | 0.1016495 | 98.5682% | 0.0518658 | 99.6487% | 99.2818% | 99.8824% |
| 30 | 0.0618236 | 99.4589% | 0.0273567 | 99.8665% | 99.7651% | 99.9160% |
| 40 | 0.0401902 | 99.7347% | 0.0149619 | 99.9297% | 99.8657% | 99.9664% |
| 50 | 0.0266081 | 99.8823% | 0.0093564 | 99.9719% | 99.9496% | 99.9832% |
| 60 | 0.0203882 | 99.8770% | 0.0055786 | 100.0000% | 100.0000% | 100.0000% |

**hybrid_F3_reverse/lstm-cnn_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.8854880 | 57.2721% | 0.5119174 | 77.0571% | 84.8108% | 54.9824% |
| 10 | 0.3462520 | 88.0294% | 0.2734623 | 91.3147% | 90.8508% | 88.1028% |
| 20 | 0.2627079 | 91.7959% | 0.2226918 | 93.5563% | 94.8343% | 89.4640% |
| 30 | 0.2115607 | 94.0709% | 0.1821720 | 95.1163% | 95.8319% | 92.3374% |
| 40 | 0.1765889 | 95.3938% | 0.1469508 | 96.4725% | 96.8047% | 94.6900% |
| 50 | 0.1480902 | 96.4566% | 0.1156979 | 97.6671% | 97.6590% | 96.7400% |

**hybrid_F3_reverse/sandwich_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.1622499 | 54.7459% | 0.6103152 | 81.2311% | 83.1984% | 69.0640% |
| 10 | 0.3584418 | 87.1458% | 0.2481466 | 91.7855% | 84.9561% | 97.6475% |
| 20 | 0.2481589 | 92.5092% | 0.1643580 | 95.2358% | 91.0606% | 98.2524% |
| 30 | 0.1931056 | 94.7649% | 0.1291069 | 96.9082% | 93.6895% | 99.2942% |
| 40 | 0.1533562 | 96.2599% | 0.1044911 | 97.9973% | 95.9306% | 99.4287% |
| 50 | 0.1293655 | 97.2173% | 0.0917538 | 98.4962% | 96.8480% | 99.6471% |

**kick_train_compare/hybrid_gui_results.json**

| Epoch | Train loss | Train accuracy | Val loss | Val accuracy | Val precision | Val recall |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0.4295633 | 89.1584% | 0.2706003 | 95.5150% | 93.5126% | 95.7475% |
| 10 | 0.1297039 | 99.6845% | 0.1182605 | 99.8982% | 99.8353% | 99.9176% |
| 20 | 0.1128812 | 99.9423% | 0.1101046 | 99.9729% | 99.9835% | 99.9506% |
| 30 | 0.1076644 | 99.9821% | 0.1064916 | 99.9932% | 99.9835% | 100.0000% |

### 13.2 Aggregated ML confusion counts

These counts cover the exported ML-evaluated windows. The derived metrics below are micro-aggregates from those counts, not averages of the person-summary metric columns. Prefiltered-out windows are excluded from this classifier denominator. The different evaluated-window totals are part of the conditions of the completed solution comparison; interpreting a difference as caused solely by architecture would require the same window-selection conditions.

| Export label | ML TP | ML TN | ML FP | ML FN | Micro accuracy | Micro precision | Micro recall | Micro F1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| cnn-lstm | 14713 | 14678 | 15521 | 561 | 64.6340% | 48.6638% | 96.3271% | 64.6612% |
| lstm-cnn | 13019 | 16284 | 13915 | 2255 | 64.4404% | 48.3367% | 85.2363% | 61.6897% |
| sandwich | 14670 | 13842 | 16357 | 604 | 62.7009% | 47.2814% | 96.0456% | 63.3680% |
| cnn-only | 15096 | 37335 | 7527 | 451 | 86.7934% | 66.7286% | 97.0991% | 79.0988% |
| 2spreadft | 15395 | 28301 | 9264 | 97 | 82.3567% | 62.4316% | 99.3739% | 76.6855% |
| generated_filter | 15248 | 37930 | 6932 | 299 | 88.0299% | 68.7466% | 98.0768% | 80.8334% |

For example, high exported labeled-kick coverage can coexist with poor window precision because coverage needs only one accepted associated window per interval, whereas window precision assesses every evaluated positive classification. Postprocessing and association rules further separate the counters. The GUI coverage calculation has no timestamp tolerance; the diagnostic's separate tolerance rule is described in §7.9. Present window metrics and coverage together with their different units.

### 13.3 Complete per-recording detected-kick counts

| Recording folder | Person field | Expected | CNN→LSTM | LSTM→CNN | Sandwich | CNN only | 2spreadft | generated_filter |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 20260722T150620_TN_stepinout_F3_Daban | Daban | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T150925_TN_walkby_F3_Daban | Daban | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T151053_TN_Walkby10cm_F3_Dadan | Dadan | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T151258_TN_wipecar_F3_Daban | Daban | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T151947_TP_normal kick_F3_Daban | Daban | 44 | 44 | 44 | 44 | 44 | 44 | 44 |
| 20260722T152158_TP_Slow kick _F3_Daban | Daban | 33 | 33 | 33 | 33 | 33 | 33 | 33 |
| 20260722T152559_TP_fastkick_F3_Daban | Daban | 38 | 35 | 36 | 36 | 38 | 37 | 35 |
| 20260722T152756_TP_45anglekick_F3_Daban | Daban | 34 | 34 | 31 | 34 | 34 | 34 | 34 |
| 20260722T152956_TP_lowkick_F3_Daban | Daban | 38 | 37 | 38 | 38 | 38 | 38 | 38 |
| 20260722T153127_TP_Swipekick_F3_Daban | Daban | 11 | 10 | 9 | 10 | 9 | 11 | 11 |
| 20260722T153345_TP_sidekick_F3_Daban | Daban | 37 | 36 | 37 | 37 | 37 | 37 | 37 |
| 20260722T153650_TP_liftkick_F3_Daban | Daban | 27 | 27 | 27 | 27 | 27 | 27 | 27 |
| 20260722T163837_TN_stepinout_F3_amadeo | amadeo | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T164047_TN_walkby_F3_amadeo | amadeo | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T164253_TN_walkby10cm_F3_amadeo | amadeo | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T164432_TN_wipecar_F3_amadeo | amadeo | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T164810_TP_Normalkick_F3_amadeo | amadeo | 35 | 35 | 34 | 35 | 35 | 35 | 35 |
| 20260722T164949_TP_Slowkick_F3_amadeo | amadeo | 36 | 36 | 36 | 36 | 36 | 36 | 36 |
| 20260722T165143_TP_fastkick_F3_amadeo | amadeo | 29 | 29 | 27 | 29 | 29 | 29 | 29 |
| 20260722T165301_TP_45anglekick_F3_amadeo | amadeo | 17 | 17 | 16 | 17 | 17 | 17 | 17 |
| 20260722T165435_TP_lowkick_F3_amadeo_xxx | xxx | 26 | 17 | 0 | 17 | 20 | 26 | 26 |
| 20260722T165554_TP_Swipekick_F3_amadeo | amadeo | 32 | 29 | 12 | 31 | 32 | 32 | 32 |
| 20260722T165722_TP_sidekick_F3_amadeo | amadeo | 33 | 33 | 31 | 33 | 33 | 33 | 33 |
| 20260722T165850_TP_liftkick_F3_amadeo | amadeo | 31 | 31 | 31 | 31 | 31 | 31 | 31 |

Zero expected kicks denotes a negative recording, so a zero in “Detected Kicks” alone is not a complete false-trigger assessment. Use the next table and the export-counter caveat.

### 13.4 Per-recording count under the exported “False Positive Windows” heading

| Recording folder | CNN→LSTM | LSTM→CNN | Sandwich | CNN only | 2spreadft | generated_filter |
| --- | --- | --- | --- | --- | --- | --- |
| 20260722T150620_TN_stepinout_F3_Daban | 0 | 1 | 1 | 0 | 4 | 5 |
| 20260722T150925_TN_walkby_F3_Daban | 8 | 12 | 14 | 0 | 18 | 1 |
| 20260722T151053_TN_Walkby10cm_F3_Dadan | 0 | 0 | 0 | 0 | 0 | 2 |
| 20260722T151258_TN_wipecar_F3_Daban | 0 | 1 | 0 | 0 | 2 | 3 |
| 20260722T151947_TP_normal kick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T152158_TP_Slow kick _F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T152559_TP_fastkick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T152756_TP_45anglekick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T152956_TP_lowkick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 1 |
| 20260722T153127_TP_Swipekick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T153345_TP_sidekick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T153650_TP_liftkick_F3_Daban | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T163837_TN_stepinout_F3_amadeo | 5 | 7 | 10 | 13 | 23 | 8 |
| 20260722T164047_TN_walkby_F3_amadeo | 14 | 14 | 15 | 1 | 9 | 1 |
| 20260722T164253_TN_walkby10cm_F3_amadeo | 0 | 0 | 1 | 0 | 6 | 5 |
| 20260722T164432_TN_wipecar_F3_amadeo | 6 | 9 | 6 | 0 | 13 | 0 |
| 20260722T164810_TP_Normalkick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T164949_TP_Slowkick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T165143_TP_fastkick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T165301_TP_45anglekick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T165435_TP_lowkick_F3_amadeo_xxx | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T165554_TP_Swipekick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T165722_TP_sidekick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |
| 20260722T165850_TP_liftkick_F3_amadeo | 0 | 0 | 0 | 0 | 0 | 0 |

The source column has been reproduced by name. Its counter increments for each accepted final positive window without an associated labeled kick; it is not a unique-event count. The separately unpopulated per-case “Spurious Kick Events” field is zero in every listed export, while person summaries copy the final-positive-window count into a spurious heading. See §7.6 and answer T9-08 for the resolved interpretation; the numbers below are retained unchanged.

### 13.5 Per-person event counts and export-counter discrepancy

| Run | Person field | Cases | Detected/expected | Exported labeled-kick coverage | Case FP-heading sum | Case spurious sum | User-summary spurious |
| --- | --- | --- | --- | --- | --- | --- | --- |
| cnn-lstm | Daban | 11 | 256/262 | 97.7099% | 8 | 0 | 8 |
| cnn-lstm | Dadan | 1 | 0/0 | N/A (no GT kicks) | 0 | 0 | 0 |
| cnn-lstm | amadeo | 11 | 210/213 | 98.5915% | 25 | 0 | 25 |
| cnn-lstm | xxx | 1 | 17/26 | 65.3846% | 0 | 0 | 0 |
| lstm-cnn | Daban | 11 | 255/262 | 97.3282% | 14 | 0 | 14 |
| lstm-cnn | Dadan | 1 | 0/0 | N/A (no GT kicks) | 0 | 0 | 0 |
| lstm-cnn | amadeo | 11 | 187/213 | 87.7934% | 30 | 0 | 30 |
| lstm-cnn | xxx | 1 | 0/26 | 0.0000% | 0 | 0 | 0 |
| sandwich | Daban | 11 | 259/262 | 98.8550% | 15 | 0 | 15 |
| sandwich | Dadan | 1 | 0/0 | N/A (no GT kicks) | 0 | 0 | 0 |
| sandwich | amadeo | 11 | 212/213 | 99.5305% | 32 | 0 | 32 |
| sandwich | xxx | 1 | 17/26 | 65.3846% | 0 | 0 | 0 |
| cnn-only | Daban | 11 | 260/262 | 99.2366% | 0 | 0 | 0 |
| cnn-only | Dadan | 1 | 0/0 | N/A (no GT kicks) | 0 | 0 | 0 |
| cnn-only | amadeo | 11 | 213/213 | 100.0000% | 14 | 0 | 14 |
| cnn-only | xxx | 1 | 20/26 | 76.9231% | 0 | 0 | 0 |
| 2spreadft | Daban | 11 | 261/262 | 99.6183% | 24 | 0 | 24 |
| 2spreadft | Dadan | 1 | 0/0 | N/A (no GT kicks) | 0 | 0 | 0 |
| 2spreadft | amadeo | 11 | 213/213 | 100.0000% | 51 | 0 | 51 |
| 2spreadft | xxx | 1 | 26/26 | 100.0000% | 0 | 0 | 0 |
| generated_filter | Daban | 11 | 259/262 | 98.8550% | 10 | 0 | No summary file |
| generated_filter | Dadan | 1 | 0/0 | N/A (no GT kicks) | 2 | 0 | No summary file |
| generated_filter | amadeo | 11 | 213/213 | 100.0000% | 14 | 0 | No summary file |
| generated_filter | xxx | 1 | 26/26 | 100.0000% | 0 | 0 | No summary file |

The four stored person strings comprise 24 cases, of which 16 are TP-labeled recordings and 8 TN-labeled recordings. They should not be interpreted as four verified unique participants: the strings are dataset metadata.

### 13.6 Saved graph inventory and checkpoint sizes

This inventory is read directly from stored model configurations and `model_weights`; it does not rely on current builder defaults. `Stored parameters` sums model-weight tensor elements including BatchNormalization moving statistics and excludes optimizer tensors. Checkpoint file size includes HDF5/optimizer overhead and is not an inference memory benchmark.

| Best checkpoint under Model/ | Internal name | Graph layers | Conv2D | LSTM | Stored parameters | File bytes | Keras |
| --- | --- | --- | --- | --- | --- | --- | --- |
| hybrid_F3_reverse/cnn-lstm_best.h5 | CNN_2D_LSTM | 34 | 3 | 1 | 381441 | 4707392 | 2.10.0 |
| hybrid_F3_reverse/lstm-cnn_best.h5 | LSTM_CNN_2D | 40 | 3 | 1 | 208545 | 2642040 | 2.10.0 |
| hybrid_F3_reverse/sandwich_best.h5 | CNN_2D_LSTM_CNN_2D | 35 | 2 | 1 | 297537 | 3691040 | 2.10.0 |
| hybrid_F3_reverse/kick_train_20260807_203051_best.h5 | CNN_2D_STFT | 39 | 6 | 0 | 1761393 | 21311880 | 2.10.0 |
| hybrid_F3_reverse/ft_best.h5 | CNN_2D_STFT | 39 | 6 | 0 | 1761393 | 21311880 | 2.10.0 |
| hybrid_F3_reverse/ft2_best.h5 | CNN_2D_STFT | 39 | 6 | 0 | 1761393 | 21311880 | 2.10.0 |
| kick_train_compare/hybrid_best.h5 | CNN_2D_LSTM | 43 | 6 | 1 | 1774081 | 21458352 | 2.10.0 |

**hybrid_F3_reverse/cnn-lstm_best.h5 — ordered weighted/structural layers**

| Layer name | Type | Stored relevant settings |
| --- | --- | --- |
| input_stft | InputLayer | batch_input_shape=[None, 64, 136, 4] |
| cnn_block_1_conv | Conv2D | filters=32; kernel_size=[3, 3]; activation=linear |
| cnn_block_1_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_2_conv | Conv2D | filters=64; kernel_size=[3, 3]; activation=linear |
| cnn_block_2_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_3_conv | Conv2D | filters=128; kernel_size=[3, 3]; activation=linear |
| cnn_block_3_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_to_lstm_time_first | Permute | dims=[2, 1, 3] |
| cnn_to_lstm_features_per_time_step | TimeDistributed | shape bridge / reduction; see section 5 |
| temporal_lstm_1 | LSTM | units=64; return_sequences=True; activation=tanh |
| temporal_attention_features | Dense | units=32; activation=tanh |
| temporal_attention_logits | Conv1D | filters=1; kernel_size=[5]; activation=linear |
| temporal_attention_rank_scores | Flatten | shape bridge / reduction; see section 5 |
| tf.math.top_k | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weights | Softmax | axis=1 |
| tf.compat.v1.gather | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weighted_sum | Dot | axes=[1, 1] |
| tf.math.reduce_mean | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_context | Flatten | shape bridge / reduction; see section 5 |
| temporal_average_pool | GlobalAveragePooling1D | shape bridge / reduction; see section 5 |
| temporal_summary | Concatenate | axis=-1 |
| dense_features | Dense | units=32; activation=relu |
| output_prediction | Dense | units=1; activation=sigmoid |

**hybrid_F3_reverse/lstm-cnn_best.h5 — ordered weighted/structural layers**

| Layer name | Type | Stored relevant settings |
| --- | --- | --- |
| input_stft | InputLayer | batch_input_shape=[None, 64, 136, 4] |
| input_to_lstm_time_first | Permute | dims=[2, 1, 3] |
| input_to_lstm_features_per_time_step | TimeDistributed | shape bridge / reduction; see section 5 |
| temporal_lstm_1 | LSTM | units=64; return_sequences=True; activation=tanh |
| lstm_to_cnn_feature_first | Permute | dims=[2, 1] |
| lstm_to_cnn_feature_map | Reshape | target_shape=[64, 136, 1] |
| cnn_block_1_conv | Conv2D | filters=32; kernel_size=[3, 3]; activation=linear |
| cnn_block_1_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_2_conv | Conv2D | filters=64; kernel_size=[3, 3]; activation=linear |
| cnn_block_2_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_3_conv | Conv2D | filters=128; kernel_size=[3, 3]; activation=linear |
| cnn_block_3_pool | MaxPooling2D | pool_size=[2, 1] |
| back_cnn_to_pooling_time_first | Permute | dims=[2, 1, 3] |
| back_cnn_to_pooling_feature_max | TimeDistributed | shape bridge / reduction; see section 5 |
| back_cnn_to_pooling_feature_average | TimeDistributed | shape bridge / reduction; see section 5 |
| back_cnn_to_pooling_features | Concatenate | axis=-1 |
| temporal_attention_features | Dense | units=32; activation=tanh |
| temporal_attention_logits | Conv1D | filters=1; kernel_size=[5]; activation=linear |
| temporal_attention_rank_scores | Flatten | shape bridge / reduction; see section 5 |
| tf.math.top_k | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weights | Softmax | axis=1 |
| tf.compat.v1.gather | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weighted_sum | Dot | axes=[1, 1] |
| tf.math.reduce_mean | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_context | Flatten | shape bridge / reduction; see section 5 |
| temporal_average_pool | GlobalAveragePooling1D | shape bridge / reduction; see section 5 |
| temporal_summary | Concatenate | axis=-1 |
| dense_features | Dense | units=32; activation=relu |
| output_prediction | Dense | units=1; activation=sigmoid |

**hybrid_F3_reverse/sandwich_best.h5 — ordered weighted/structural layers**

| Layer name | Type | Stored relevant settings |
| --- | --- | --- |
| input_stft | InputLayer | batch_input_shape=[None, 64, 136, 4] |
| cnn_block_1_conv | Conv2D | filters=32; kernel_size=[3, 3]; activation=linear |
| cnn_block_1_pool | MaxPooling2D | pool_size=[2, 1] |
| front_cnn_to_lstm_time_first | Permute | dims=[2, 1, 3] |
| front_cnn_to_lstm_features_per_time_step | TimeDistributed | shape bridge / reduction; see section 5 |
| temporal_lstm_1 | LSTM | units=64; return_sequences=True; activation=tanh |
| lstm_to_back_cnn_feature_first | Permute | dims=[2, 1] |
| lstm_to_back_cnn_feature_map | Reshape | target_shape=[64, 136, 1] |
| cnn_block_2_conv | Conv2D | filters=64; kernel_size=[3, 3]; activation=linear |
| cnn_block_2_pool | MaxPooling2D | pool_size=[2, 1] |
| back_cnn_to_pooling_time_first | Permute | dims=[2, 1, 3] |
| back_cnn_to_pooling_feature_max | TimeDistributed | shape bridge / reduction; see section 5 |
| back_cnn_to_pooling_feature_average | TimeDistributed | shape bridge / reduction; see section 5 |
| back_cnn_to_pooling_features | Concatenate | axis=-1 |
| temporal_attention_features | Dense | units=32; activation=tanh |
| temporal_attention_logits | Conv1D | filters=1; kernel_size=[5]; activation=linear |
| temporal_attention_rank_scores | Flatten | shape bridge / reduction; see section 5 |
| tf.math.top_k | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weights | Softmax | axis=1 |
| tf.compat.v1.gather | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weighted_sum | Dot | axes=[1, 1] |
| tf.math.reduce_mean | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_context | Flatten | shape bridge / reduction; see section 5 |
| temporal_average_pool | GlobalAveragePooling1D | shape bridge / reduction; see section 5 |
| temporal_summary | Concatenate | axis=-1 |
| dense_features | Dense | units=32; activation=relu |
| output_prediction | Dense | units=1; activation=sigmoid |

**kick_train_compare/hybrid_best.h5 — ordered weighted/structural layers**

| Layer name | Type | Stored relevant settings |
| --- | --- | --- |
| input_stft | InputLayer | batch_input_shape=[None, 64, 136, 4] |
| cnn_block_1_conv | Conv2D | filters=16; kernel_size=[5, 5]; activation=linear |
| cnn_block_1_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_2_conv | Conv2D | filters=32; kernel_size=[5, 5]; activation=linear |
| cnn_block_2_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_3_conv | Conv2D | filters=64; kernel_size=[5, 5]; activation=linear |
| cnn_block_3_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_4_conv | Conv2D | filters=128; kernel_size=[3, 3]; activation=linear |
| cnn_block_4_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_5_conv | Conv2D | filters=256; kernel_size=[3, 3]; activation=linear |
| cnn_block_5_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_block_6_conv | Conv2D | filters=512; kernel_size=[3, 3]; activation=linear |
| cnn_block_6_pool | MaxPooling2D | pool_size=[2, 1] |
| cnn_to_lstm_time_first | Permute | dims=[2, 1, 3] |
| cnn_to_lstm_features_per_time_step | TimeDistributed | shape bridge / reduction; see section 5 |
| temporal_lstm_1 | LSTM | units=64; return_sequences=True; activation=tanh |
| temporal_attention_features | Dense | units=32; activation=tanh |
| temporal_attention_logits | Conv1D | filters=1; kernel_size=[5]; activation=linear |
| temporal_attention_rank_scores | Flatten | shape bridge / reduction; see section 5 |
| tf.math.top_k | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weights | Softmax | axis=1 |
| tf.compat.v1.gather | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_weighted_sum | Dot | axes=[1, 1] |
| tf.math.reduce_mean | TFOpLambda | standard serialized TensorFlow operation |
| temporal_attention_context | Flatten | shape bridge / reduction; see section 5 |
| temporal_average_pool | GlobalAveragePooling1D | shape bridge / reduction; see section 5 |
| temporal_summary | Concatenate | axis=-1 |
| dense_features | Dense | units=32; activation=relu |
| output_prediction | Dense | units=1; activation=sigmoid |

### 13.7 Artifact identities for the extracted results

SHA-256 values optionally identify the files used for quantitative extraction. Ownership and internship timing are established by the author's confirmation in sections 1.3 and 2.1. The numerical content and relevant graph settings are already embedded in this document; verifying these hashes or reopening the artifacts is unnecessary for writing the report. Large feature caches are summarized by their extracted headers and class counts above.

| Artifact, repository-relative | SHA-256 |
| --- | --- |
| Internship Evaluation.docx | aebfad50e65fb14c004045c9c3773e9b3a0b0c106239e692a668b1a4ecc08668 |
| Internship_report.docx | 18ec931fc49a536ad8e7e09c22f28d0975264789f774257de409569fe4e9ab4f |
| sdk_0_13_0/helpers/model_builders/cnn_gru_builder.py | ba7e30e49d4097b99a1665071af8c0a75cf795b4b45e9634c8b84442b11a1443 |
| sdk_0_13_0/Model/hybrid_F3_reverse/cnn-lstm_gui_results.json | 9335d0ccafd229ff01128f9586eaefde1a3d2a04e322d09088927ca42bba224b |
| sdk_0_13_0/Model/hybrid_F3_reverse/ft2_gui_results.json | 5e9fbe1c9bf80751973af4649fa786e43f180d5e46c0c933a3584817d5d6e747 |
| sdk_0_13_0/Model/hybrid_F3_reverse/ft_gui_results.json | 4f58b122d94a8a7f840b27d2a4cab43c65ecba469e181e7d1e7f16786460a139 |
| sdk_0_13_0/Model/hybrid_F3_reverse/kick_train_20260807_203051_gui_results.json | d98b79bdc3dc23908c5a8d70406b9fbc1662622414b9d485d731c2a7444b1f00 |
| sdk_0_13_0/Model/hybrid_F3_reverse/lstm-cnn_gui_results.json | befdb7360d3062abeb1294d29a11b45c432d5f427bcb802f61ff2a6d84d3be96 |
| sdk_0_13_0/Model/hybrid_F3_reverse/sandwich_gui_results.json | fbd09ab9ff82072739cc51d6dd9a420668fe4af0e76a696454cf7b38f57c615f |
| sdk_0_13_0/Model/kick_train_compare/hybrid_gui_results.json | a6c27c23b58125292663aa1f2bc72a4060ef7aba0a8a3dd2f193974d684a6157 |
| sdk_0_13_0/Model/hybrid_F3_reverse/testcase_details_cnn-lstm.csv | 2ff74fe4b9326b6ea662de74dd9fe236c07b638cd8a28d7fe5530b1726136f73 |
| sdk_0_13_0/Model/hybrid_F3_reverse/testcase_details_lstm-cnn.csv | 902548c3f9d5e9fbfb702280113019367d5e2efbfb25b3373481a90f9a1449c8 |
| sdk_0_13_0/Model/hybrid_F3_reverse/testcase_details_sandwich.csv | 68211c3bcfa1abe22f430ce24bbcc780d01434ec21bca5c5fa855795fba606e5 |
| sdk_0_13_0/Model/hybrid_F3_reverse/testcase_details_cnn-only.csv | a521973a3f24dd18a23916928cde14da130d01c6fc9a8cfa6ac22f2bf176d255 |
| sdk_0_13_0/Model/hybrid_F3_reverse/testcase_details_2spreadft.csv | 98e78278233e7cfb1fb2358b420f74bc71f92caa8378fe0b528101ffcebf8c1e |
| sdk_0_13_0/Model/hybrid_F3_reverse/testcase_detail_generated_filter.csv | d2d7681c9088f19016c444d159e0ff8f2e3bf301453be48ed4715b73c74b64f0 |
| sdk_0_13_0/Model/hybrid_F3_reverse/cnn-lstm_best.h5 | 27e16078cf4adeb89560197425771380aa25a03cf8a4d3ff584594c767f882c8 |
| sdk_0_13_0/Model/hybrid_F3_reverse/lstm-cnn_best.h5 | cef0d1153b4a1711d62b4201a0b1bf10b511c2ada3f53926a1aa9aab79e40c1b |
| sdk_0_13_0/Model/hybrid_F3_reverse/sandwich_best.h5 | b4cdbd2c83e1c365e715ed6c461143b3aa7c74a35684a42d3d6597fffc22185b |
| sdk_0_13_0/Model/hybrid_F3_reverse/kick_train_20260807_203051_best.h5 | 9922b5ca9d2e88f9e93b782ec25b2ac22484c73ad989a9ba2c9593952fa5307d |
| sdk_0_13_0/Model/hybrid_F3_reverse/ft_best.h5 | 41d573c68715a2e85394856e2cda9c3e1a9adad78563214dae782665ed70c283 |
| sdk_0_13_0/Model/hybrid_F3_reverse/ft2_best.h5 | f15101973e768c3541a1d3905a5885ebebff6816b558da7aa75bf6a72bb97417 |
| sdk_0_13_0/Model/kick_train_compare/hybrid_best.h5 | 958efc279b99c678df1f8f43256ca3656c09a18b75771e5c6444ee467db0bb2c |

### 13.8 Compact terminology for use in the final report

| Term | Meaning in these tasks |
| --- | --- |
| CIR | Channel impulse response: complex radar samples along discrete propagation-delay/range taps. |
| Tap | One range-response sample; distinct from an STFT time step or a label class. |
| STFT | Short-time Fourier transform, providing a time–frequency view of complex CIR evolution. |
| Ground truth / GT | Human-provided interval labels used as the reference; their accuracy still depends on annotation quality. |
| TP/TN recording | Folder-level scenario type; a TP recording may contain background and many negative windows. |
| Window classification | One model decision for a fixed 150-frame radar history. |
| Exported labeled-kick coverage | Labeled intervals associated with at least one accepted positive window, divided by expected intervals; the full-dataset GUI's ratio, subject to its row/Sequence_ID association assumption. |
| Physical event recall | Matched physical kicks divided by expected kicks under an explicitly stated event-matching rule; do not assume the GUI coverage ratio implements one-to-one timestamp matching. |
| Prefilter / gate | Rules deciding which input windows are eligible for inference or later processing. |
| Attention | Learned time-step weighting in the hybrid model, not a manually labeled kick phase. |
| Top-k summary | Mean of feature vectors at the k largest learned logit positions; k defaults to five. |
| Fine-tuning | Continuing optimization from a loaded model, optionally freezing selected components. |
| Normalizer contract | The fitted statistics and exact feature layout/scaling expected by a checkpoint. |
| Checkpoint | A saved model/weight state; best, latest and final have different selection semantics. |
| QML / JavaScript session | Visual interface and in-memory segment editing logic. |
| Qt signal/slot and worker | Mechanism used to run long operations away from the GUI thread and return updates. |
| Provisional calibration | A parameter recommendation requiring held-out end-to-end confirmation, not a validated deployment guarantee. |

