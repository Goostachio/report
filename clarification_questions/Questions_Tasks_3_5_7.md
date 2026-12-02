
# Clarification questions — Tasks 3, 5 and 7

**Primary source:** [SDV maintenance, Android dashboard and CPD reference](Internship_Tasks_3_5_7_Technical_Reference.md). Section numbers refer to that document unless otherwise stated. **Report sections supported:** challenges; technologies; tasks/responsibilities; teamwork; results; lessons. Resolve the date-boundary conflict through **R-01** and the system milestone table through **R-02** in [Report-wide questions](Report_Wide_Questions.md).

**Evidence review — 2 December 2026:** This device review covers [Task 3](Answers_Tasks_3_7_and_Report_Wide.md#answers-to-task-3-questions) and [Task 7](Answers_Tasks_3_7_and_Report_Wide.md#answers-to-task-7-questions) only. Task 3 uses `feature/adapt_emc_version` (`834b7fd9`); Task 7 uses `with_SecOC_turned_on` (`548e6293`). The author confirms that Task 5 was not performed on this device, so no Task 5 answers or APK/build validation are inferred from its local files. Original questions remain as the checklist; their gap statements must be read alongside the separate answers, which distinguish implementation, retained output, author confirmation, assumptions and unavailable evidence.

The reference distinguishes inherited functionality, implemented adaptations, inferred rationale and validation. It describes multiple branches rather than one combined release. The questions retain those distinctions. Priority labels remain in the checklist; use the [evidence rules](Answers_Tasks_3_7_and_Report_Wide.md#review-scope-and-evidence-rules) when turning an answer into a report claim.

## Task 3 — Maintaining compatibility across the evolving SDV system

**Already established:** this is adaptation and maintenance of an inherited PoC, including WebSocket/JSON routing, networking, localization/action logic, build/deployment work, K-Line host integration and diagnostic recovery. Reconstructed UI progress is not a CAN transaction log; later authenticated-ranging experiments were removed from the final CPD branch.

### T3-01 [P0] What was the actual baseline and final supported configuration for this maintenance task?

**Reference:** §§1.2–1.3, 2.3–2.4, 3.9, 7. **Gap:** The CPD checkout, K-Line branch, later CAN-stack line and September consolidation are not a single superset.

- Which baseline was inherited when maintenance began, and which interfaces already worked?
- Which branch/version was used for each important in-period demo and for handover?
- Were the STM32 K-Line integration and final direct-CAN CPD ever merged and tested together?
- Which later maintenance changes belong outside the evaluated internship account?

### T3-02 [P1] What requirements and constraints made the legacy router necessary?

**Reference:** §§2.3, 3.1–3.2. **Gap:** Another team's control of the original head-unit build is confirmed, but the specific maintenance agreement is not.

- Could the team modify configuration, install APKs, obtain UI sources or request changes from the owning team at that point?
- Which existing message fields/service names and behaviors had to remain compatible?
- Why was a bridge preferable to changing the legacy app or immediately replacing it with the later controlled client?
- Who supplied or confirmed the contract, and what real request/response was used to accept the router?

### T3-03 [P1] How was command/status translation verified beyond inspecting representative messages?

**Reference:** §3.2. **Gap:** Examples establish the contract, but not actual end-to-end results or failure coverage.

- Were start/stop/reset for key exchange, ranging and localization exercised through the legacy UI and observed at backend/vehicle level?
- Were malformed fields, unknown commands, missing clients, disconnects and duplicate registrations tested?
- How were a forwarded command, broker publication and completed vehicle operation distinguished?
- What trace or result table can show one complete command path and one failure path?

### T3-04 [P1] What was the intended meaning of reconstructed progress and completion displays?

**Reference:** §3.2, especially latest-value gap filling and STOP-to-completed mapping.

- Did users understand that intermediate labels were inferred display steps rather than recorded diagnostic replies?
- Could STOP or a partial failure appear completed, and was that observed or accepted for legacy compatibility?
- How were resets, anchor changes, failures and newer state-enum values handled in the actually used UI version?
- Was any displayed success used as validation evidence that should instead be qualified?

### T3-05 [P1] What real network failures motivated the routing/alias/NAT work, and how was recovery checked?

**Reference:** §3.3. **Gap:** Script behavior is detailed, but the actual failure/recovery record is missing.

- What addresses/interfaces did the head unit and backend actually use when the problem occurred?
- What observation showed Android policy routing, host routing, firewall or hardcoded endpoint mismatch to be the cause?
- Were cold boot, Wi-Fi loss/reconnect and host address changes tested after the dispatcher/watcher changes?
- Which manual/root/ADB steps remained necessary, and when did the later direct-LAN client supersede this path?

### T3-06 [P0] What localization units, geometry and action policy were actually deployed?

**Reference:** §§3.2, 3.4; Task 6 §§7.19, 16.2. **Gap:** JSON geometry, launcher overrides, schema unit descriptions and display/control thresholds differ.

- What were the units/scaling of raw distance, VSS distance and proximity in the demonstrated setup?
- Which geometry and threshold values were active, and how were they calibrated to the actual arrangement?
- Why does the inspected policy request a lock in part of the welcome region when already unlocked; was that intentional and demonstrated?
- Were the legacy display hysteresis and the vehicle-action thresholds meant to differ, and was that distinction explained to users?

### T3-07 [P1] What did the localization fixes prove about missing, stale and noisy measurements?

**Reference:** §§3.2, 3.4. **Gap:** Nonzero caching, invalid sentinels, averaged history and bypassed Kalman output have different semantics.

- Were missing anchors, all-invalid input, sentinel values, zero readings and repeated/stale distances exercised?
- Could the router retain old per-anchor distances indefinitely, and was an age limit required or implemented elsewhere?
- Which filtering behavior was actually active in the tested build, rather than just present in configuration?
- What incorrect action/display occurred before the change and what observation showed improvement afterward?

### T3-08 [P0] What evidence distinguishes requested door state from actual door state?

**Reference:** §§3.4–3.5. **Gap:** Bounded requests and gateway success checks improve behavior but do not establish an independent door sensor.

- Where did `DoorsStatus` come from in the demonstrated setup: physical feedback, an ECU response or a service assumption?
- Were lock/unlock/light outcomes observed on the vehicle or only through broker/status changes?
- Were the four-request/800-ms retry policy and error path tested when the gateway/vehicle did not respond?
- What exact wording can the report use for vehicle-action validation without treating a requested state as measured state?

### T3-09 [P1] What integration evidence supports the STM32 K-Line host adaptation?

**Reference:** §3.5; Tasks 1/2/4 §§6.8, 6.14, 6.18. **Gap:** The host client is detailed, but matching firmware and live results are not identified.

- Which host, serial route, firmware revision and vehicle setup were used together?
- Which session/action/error cases completed with correlated final events and continuing keepalive?
- Were reconnect after error and simultaneous caller serialization exercised?
- How do the client results reconcile with the firmware manual's narrower observed unlock-only run and missing host utility?

### T3-10 [P1] Which build/deployment fixes solved actual failures, and where is Task 6 the primary owner?

**Reference:** §3.6; Task 6 §§7.15–7.20. **Gap:** The same deployment work appears in two task accounts.

- Which maintenance changes were required to preserve existing build variants versus bring up the new S32G platform?
- Give one real failure caused by build-directory selection or generated protobuf/gRPC mismatch, including versions and resolution.
- Which components were actually built and executed after the fix, as opposed to orchestration tests with stubbed tools?
- Which explanation/result should be described once under Task 6 and cross-referenced here to avoid double counting?

### T3-11 [P1] What diagnostic failure cases validate the timeout and retry corrections?

**Reference:** §3.7. **Gap:** Legacy and September helpers bound waits differently; code inspection alone does not establish recovery on a real anchor.

- What original hang/reset symptom was seen, on which transport and peer?
- Were silence, partial multi-frame replies, payloads above 255 bytes, wrong responses and repeated NRC `0x78` exercised?
- Did the three-attempt shared-key flow recover on a later attempt, and how was fresh-key generation verified without exposing material?
- Which changes were completed before 28 August and which were later adaptation to `CanTpManager`?

### T3-12 [P0] What shared-backbone and ranging profile was actually validated on hardware?

**Reference:** §3.8. **Gap:** Shared ownership is implemented, but simultaneous profile acceptance is not established, and removed secured-ranging text survives in history.

- Why was secured ranging removed: demonstrated incompatibility, missing credentials, schedule, regression or another reason?
- Which anchor/firmware accepted the restored ranging payloads and which accepted the CPD prerequisites?
- Were ranging and CPD operated together under one backbone, and were counter/mode/timing conflicts observed?
- Did the delivered startup deploy `master_backbone`, or was it run manually? Reconcile with Task 6's earlier deployment inventory.

### T3-13 [P1] What maintenance outcome and handover can be substantiated?

**Reference:** §§3.9, 6, 8.7–8.9. **Gap:** Local tests and manuals do not establish end-user adoption or an end-to-end supported release.

- Which configurations could another engineer reliably launch and diagnose after handover?
- What instructions/review feedback or real demo outcome demonstrates improved maintainability?
- Which regressions, branch incompatibilities and manual interventions remained?
- Which professional lesson came from an actual incident, rather than being a plausible lesson inferred from the implementation?

## Task 5 — Independently buildable Android Qt dashboard

**Outside this device review:** Task 5 was not performed here, as clarified by the author. These questions are retained for use with records from the device used for that work; this review supplies no Task 5 answers.

**Already established:** the dashboard is an inherited Qt Widgets application adapted into a remote Android client. It does not package the whole vehicle-control backend. Host generators and Android libraries are different build products. APK build, signing, installation, network communication and working feature behavior are separate milestones.

### T5-01 [P0] What did the original platform-dependency problem permit, and what exactly did the author deliver?

**Reference:** §§4.1–4.3. **Gap:** The target is clear, but the original handoff and final user-ready boundary are not fully recorded.

- What usable UI source/build instructions were available from the other team?
- Was the accepted deliverable a build pipeline, an installable APK, an installed working client, or all three?
- Which client, CMake, packaging and compatibility changes were personally made, distinct from inherited UI features?
- Who could build/modify the application afterward, and what demonstrated that the original dependency was reduced?

### T5-02 [P1] What head-unit and Android configuration was the actual compatibility target?

**Reference:** §§4.5, 4.8, 4.11. **Gap:** SDK/NDK defaults do not identify the tested device environment.

- What head-unit model or suitable generic identifier, CPU ABI, Android/API version and screen configuration were used?
- Was this ordinary Android, an automotive/vendor variant, or Android Automotive OS? Do not infer the latter from the word “automotive.”
- What device-owner/ADB/installation restrictions affected the port?
- Were any other Android devices or versions tested, or is compatibility limited to this head unit?

### T5-03 [P1] Why was the remote-client split chosen, and what behavior did it preserve?

**Reference:** §§4.2–4.3, 4.14. **Gap:** Architectural benefits are reasoned but the actual selection and acceptance context are missing.

- Which local-service/hardware dependencies had to be removed from the Android build graph?
- Why was direct KUKSA communication selected instead of retaining the legacy WebSocket bridge?
- Which existing UI behaviors had to remain unchanged, and which were allowed to adapt for Android?
- Were alternative approaches considered at the time, and what constraints settled the choice?

### T5-04 [P0] Which exact toolchain/dependency set produced the successful in-period APK?

**Reference:** §§4.4–4.7. **Gap:** Current manifest constraints, installer defaults and later scripts may not describe the first successful May build.

- Record the successful build host, Qt host/Android kits, SDK/platform, NDK, Java, Gradle/plugin, compiler and vcpkg baseline or equivalent resolved versions.
- Which host `protoc`/gRPC plugin and Android protobuf/gRPC libraries matched that build?
- Are current Qt 6.11.1 and modern manifest defaults in-period settings or later maintenance?
- Which generated-source snapshot matched each platform, and was Linux rebuilt after regeneration?

### T5-05 [P1] What concrete build failures and decisions best explain the engineering work?

**Reference:** §§4.4, 4.6–4.7, 4.10. **Gap:** General host/target and proxy explanations should not become invented incidents.

- Which wrong-architecture library, generator/runtime mismatch, cache/toolchain conflict or network-download failure actually occurred?
- What error or observation identified the cause, and what change resolved it?
- Did package-discovery hints, environment resolution or proxy handling originate from those failures?
- What residual machine-local dependency or manual setup remained after automation?

### T5-06 [P0] What APK artifact and installation result substantiate the outcome?

**Reference:** §§4.11–4.12, 6.2. **Gap:** A built-APK commit and documented procedures do not identify the installed binary or observed runtime.

- Which source/configuration produced the APK that was actually installed, and approximately when?
- Was it signed using a development/release procedure, and did update installation work? No keystore or password is needed.
- What startup/logcat evidence or firsthand observation confirms it launched on the target head unit?
- If a current signed artifact is unavailable, what in-period result can be stated confidently from retained records or firsthand confirmation?

### T5-07 [P1] Which backend features were verified through the Android client?

**Reference:** §§4.9, 4.14. **Gap:** UI handlers and polling code do not prove end-to-end feature operation.

- Which key-exchange, ranging, localization, K-Line and CPD interactions were tested on Orin and/or S32G3?
- For each, what distinguishes widget updates, broker traffic, backend completion and physical/sensor behavior?
- Were start/stop/reset, repeated clicks, page changes and application shutdown tested while work was active?
- Which screens or features were unsupported, stale, inherited-only or not demonstrated?

### T5-08 [P1] What failure motivated the accessibility/autofill workaround, and what was verified afterward?

**Reference:** §4.8. **Gap:** The source shows broad suppression but no crash trace establishing a precise root cause.

- What exact symptom occurred on the head unit, and under which Android/Qt combination?
- Was there a stack trace, reproducible action or platform diagnosis linking it to accessibility/autofill?
- Why were both Java traversal suppression and repeated Qt-backend disabling used?
- What stopped failing afterward, and were touch/input/navigation/accessibility effects checked? Describe observed compatibility rather than asserting an unproven framework root cause.

### T5-09 [P1] How were network selection and disconnection handled in the installed workflow?

**Reference:** §§4.9, 4.14. **Gap:** The baked-in endpoint is clear; runtime settings and robust recovery are not established.

- Which actual address/subnet was embedded in the demonstrated APK, and which broker binding matched it?
- Did switching Orin/S32G3 require rebuilding/reinstalling, and was that operationally acceptable?
- What happened on Wi-Fi loss, broker restart, unreachable endpoint or a blocking RPC?
- What information did users see, and did any nominal UI polling rate hide a stalled call?

### T5-10 [P1] What packaging/update and display behavior was tested beyond a first launch?

**Reference:** §§4.8, 4.11, 4.14. **Gap:** Screen presets and manifest entries are not a full usability or deployment evaluation.

- Were relevant orientations, display density/resolution, text/touch targets and suspend/resume tested on the actual head unit?
- Were repeated installs, cold starts, process death and focus changes exercised?
- Did the package include all required Qt/native libraries without depending on a developer workstation?
- What practical limitations remained, including accessibility suppression and the absence of an endpoint settings screen?

### T5-11 [P1] How reproducible was the build for another user and for the existing Linux targets?

**Reference:** §§4.6–4.7, 4.10–4.12. **Gap:** Automated preparation and logged settings do not establish clean-machine reproducibility or cross-target isolation.

- Was a clean build attempted on another machine or from a fresh environment?
- What manual downloads, credentials-free package prerequisites or local tool paths were still needed?
- Was the Linux dashboard/backend rebuilt and checked after the Android changes?
- What handover instructions covered shared generated files, signing, endpoint selection, installation and diagnostics?

### T5-12 [P2] What operational benefit of owning the APK build was observed?

**Reference:** §§4.1, 4.12. **Gap:** Team control is an architectural outcome; iteration speed and user adoption are unmeasured.

- Was a later UI/backend change delivered without the previous team's build assistance?
- Who used the pipeline or APK after handover, and what feedback was received?
- Is there a real turnaround-time or support-dependency comparison? Otherwise keep the benefit qualitative.

## Task 7 — UWB radar integration and child-presence processing

**Already established:** this task integrates a classical C++ signal-processing detector, not Task 9's kick classifier. Default diagnostic mode does not authenticate the A2 stream; secured service mode is separate. Single-anchor/single-RX input does not measure seat location or infer biological age. Historical synthetic tests are recorded, and the selected B7 algorithm/pipeline suites passed during the 2 December review; recorded-reference fixtures remain absent and real-cabin detection performance is unestablished.

### T7-01 [P0] What exact hardware and processing responsibility changed from the inherited CPD arrangement?

**Reference:** §§2.1, 5.1–5.2. **Gap:** The original board context is author-supplied, and several radar generations/workflows appear.

- What physical devices performed acquisition, Python processing and SDV result consumption before the task?
- What exact new radar/anchor generation, firmware and connection replaced or supplemented that setup?
- Which roles moved to Orin, which to S32G3, and which stayed on the anchor?
- Were these changes all realized on hardware or partly architectural/in-progress integration at the cutoff?

### T7-02 [P0] What supplied algorithm/specification was the author adapting, and what was personally changed?

**Reference:** §§5.2, 5.12–5.18. **Gap:** The evaluation calls it a MATLAB-modeled Python algorithm, while the reference also discusses an embedded single-anchor core and inherited Simulink-generated code.

- What was the actual supplied reference: MATLAB model, Python implementation, embedded C/C++, recordings, or a combination?
- Who supplied it, at what stage, and which version/assumptions were authoritative?
- Which filters/statistics/classification rules were preserved, and which were new SDV lifecycle, transport, buffering or demonstration choices?
- How should the report describe the progression without crediting the author with the original algorithm or treating all variants as separate inventions?

### T7-03 [P0] What is the strongest actual end-to-end CPD result during the internship?

**Reference:** §§5.19–5.22, 6. **Gap:** Source, synthetic tests, working-direct-CAN commit descriptions and numerical oracles do not establish one complete demonstrated target result.

- Was the full chain from UI request to radar start, live CIR, C++ detector and published result operated on Orin, S32G3, or both?
- Identify the date/range, application/backbone/feeder versions, sensor firmware, CAN interface and control mode.
- Which outputs were observed and which were expected from source inspection only?
- What unresolved integration or calibration work remained at handover, without understating completed implementation?

### T7-04 [P1] What evidence diagnosed the broker transport problem and justified direct SocketCAN?

**Reference:** §§5.6, 5.9. **Gap:** Latest-value overwriting and partial-frame publication are credible mechanisms, but quantified causal evidence is absent.

- What missing/mixed-fragment symptom was observed, and how was it distinguished from bus loss, decoder errors or sensor pauses?
- Were before/after captures, sensor indices, reassembly failures or queue statistics retained?
- What benefit was actually observed after direct CAN, and what remained unmeasured?
- Were the atomic feeder changes still necessary for other services or a retained transport mode, and were they tested separately?

### T7-05 [P0] Which physical CAN path carried the actual measurements?

**Reference:** §§3.6, 5.5–5.7; Task 6 §§7.9, 7.21; Tasks 1/2/4 §5.

- Was the source bound to native S32G CAN, a Linux-supported USB adapter, a Vector interface, or Task 2's custom device through another bridge?
- What controller/transceiver and actual bus timing/DLC/BRS profile were used?
- Did the installed unit use the intended interface despite CPD's `can0` default and other launcher overrides?
- Which independent receiver/trace established correct request, FlowControl and measurement exchange?

### T7-06 [P1] How were diagnostic startup, shutdown and security prerequisites verified?

**Reference:** §5.5. **Gap:** FE80 bytes and accepted responses are specified, but real peer acceptance and recovery coverage are not identified.

- Were session entry, `61/62` unlock, pre-start Stop, Start, cyclic activation and final Stop observed on the actual anchor?
- Who supplied the FE80 precondition, and is any further field interpretation necessary for the report?
- Was tolerated `7F 2E 24` observed and confirmed as appropriate, rather than merely accepted by code?
- Were startup failure, stale prior session, stopped radar and disabled TesterPresent tested, and what recovery was required?

### T7-07 [P1] What bounds actually apply to startup and pending-response handling?

**Reference:** §5.5 diagnostic timing; §5.20. **Gap:** Repeated NRC `0x78` restarts the five-second CPD wait, and the CIR watchdog is armed only after startup.

- Was repeated pending response encountered on hardware or tested synthetically?
- Could source startup remain pending indefinitely in the delivered default path, and was an external cancel/stop mechanism effective?
- What actual startup timeout behavior should be described, distinguishing it from Task 3's later first-pending-only extension?
- Were timeouts/retries part of acceptance, or a documented prototype limitation?

### T7-08 [P0] What is known about secured service mode's real interoperability?

**Reference:** §§5.5, 5.10, 6. **Gap:** Local crypto/freshness tests passed, but compatible physical provisioning and accepted secure commands are not established.

- Was secured mode used with the actual anchor, or retained as software support validated only locally?
- Did the anchor accept a protected A0/A5 and return authenticated A1/A6/A2 in any test?
- Was Task 1's provisioning used, or were compatible development keys supplied separately?
- What report wording preserves the difference between diagnostic unlock, application-message authentication and actual secure-mode interoperability?

### T7-09 [P0] How were CIR byte layout, scaling and sensor time established for the real hardware?

**Reference:** §§5.8, 5.12, 5.15. **Gap:** Big-endian planar decoding and 1.2-MHz timestamps are described, but the authority and live calibration evidence are incomplete.

- What specification or capture established real/imaginary order, signedness, sequence/timestamp fields and tap count?
- How were 100-Hz nominal cadence and 1,200,000 ticks/s verified, including gaps, wrap and resets?
- What numeric scaling/AGC behavior applied, and why were thresholds calibrated in those input units transferable?
- Why does Task 2's viewer use native-endian sample interpretation; are these different formats/hardware or a discrepancy requiring qualification?

### T7-10 [P1] What validation supports the intentional numerical departures from conventional formulas?

**Reference:** §§5.13–5.18. **Gap:** Natural-log motion scoring and the 114-versus-78 CFAR scaling are reference-compatibility choices, not ordinary textbook parameterizations.

- Did the algorithm owner confirm these expressions as intentional, or were they reproduced to match an available implementation?
- Were indexing, chunk initialization, boundary taps, normalization, both frequency signs and filter coefficients compared against reference outputs?
- Was the difference between named “dB” motion score and true log10-based breathing score understood during implementation or found later?
- What concise worked comparison or tolerance summary can demonstrate faithful adaptation without claiming independent detector validation?

### T7-11 [P0] What do the five recorded-reference cases actually establish?

**Reference:** §5.18 and §§6.1–6.2. **Gap:** Expected values are embedded, but external recordings were absent during review; one simulator case expects no detection.

- Were the recordings replayed during the internship, using which C++/reference versions and with what observed numerical differences?
- Were the expected values independently produced by the supplied algorithm or derived from the same implementation under test?
- Which physical scenario/ground truth did each case represent, and how should the missed 22-BPM simulator example be discussed?
- If original replay logs cannot be supplied, distinguish historical reported alignment, inspected oracle and later synthetic passes explicitly.

### T7-12 [P1] How were queue freshness, sequence gaps and history reset tested under realistic conditions?

**Reference:** §5.11. **Gap:** Broad tolerated forward gaps and a 500-ms age limit are design choices whose physical consequences are not measured.

- Were burst loss, duplicated/out-of-order frames, sensor counter reset, session restart, stale backlog and overflow exercised?
- Why was the broad missing-sequence tolerance appropriate for this sensor's acquisition-counter behavior?
- Did reset publish NA promptly and prevent a previous result from remaining visible during recovery?
- What transport/pipeline statistics were observed during actual capture, distinct from synthetic test assertions?

### T7-13 [P1] What liveness and application-recovery outcomes were observed?

**Reference:** §§5.19–5.20. **Gap:** Ingress watchdog and pipeline freshness protect different layers; neither guarantees a new trustworthy classification.

- Were no-first-frame, inter-frame stall, disconnected sensor and blocked/slow algorithm scenarios tested?
- Did the UI/public state clear to NA/STOP and did source/pipeline shutdown finish cleanly?
- Could repeated accepted frames keep ingress healthy while processing/results became stale, and was that assessed?
- Was restarting manual or automatic, and what did the operator have to do after a watchdog stop?

### T7-14 [P0] What claims are justified for Child, Adult, NoPassenger and the fixed seat display?

**Reference:** §§4.14, 5.17, 5.19. **Gap:** These are inherited demonstration categories, with strong-motion Adult and fixed front-passenger mapping, not validated age/seat inference.

- What user-facing meaning was agreed for each class, and was the Adult threshold added only to preserve demo behavior?
- Which actual scenarios, participants/simulators, positions and empty-cabin recordings were tested?
- Was a seat overlay ever presented as measured occupant location, and should the report correct that impression?
- What wording separates motion/breathing evidence, demonstration class mapping and real occupant-detection accuracy?

### T7-15 [P1] Which warning/intervention behaviors were actually connected and demonstrated?

**Reference:** §5.19. **Gap:** Policy code predates the new integration, buzzer calls are commented, and compliance comments do not establish compliance.

- Which scene-activation inputs came from real vehicle signals and which were simulated or manually published?
- Which warning, lock/light or other intervention actually occurred through a connected output?
- Were the actual accelerated timers used in a demo, and what did the 60-second condition represent operationally?
- Which parts were inherited policy versus this task's new integration, and what must be omitted about Euro NCAP or safety qualification?

### T7-16 [P2] What real-cabin performance or target-resource evidence exists?

**Reference:** §§5.21–5.22, 6.3. **Gap:** Buffer sizes, NUDFT complexity and nominal windows are estimates, not measured throughput or accuracy.

- Are CPU/RAM, queue-age/drop, sustained frame-rate and first-result latency observations available on Orin or S32G3?
- Are labeled cabin tests available with sensitivity, false alarms and conditions such as motion, posture, interference and empty cabin?
- What actual observation duration followed from irregular samples rather than the nominal 7/14-second calculation?
- If unavailable, explicitly retain target-capacity and detection-performance validation as future work without claiming a production safety result.

### T7-17 [P1] What reproducible handover and acceptance boundary accompanied the integration?

**Reference:** §§5.22, 6, 8.7–8.9, 9.5–9.7. **Gap:** The technical flow is self-contained, but operational acceptance and unresolved dependencies are not.

- What exact startup/configuration procedure was handed over for the diagnostic bench path, including shared-backbone prerequisites?
- Who exercised it, what feedback was received, and which functions were accepted as complete?
- Were missing recorded fixtures, unavailable `cantools` feeder assertions, constructor-only mode selection and lack of automatic reconnect documented?
- Which lesson about hardware contracts, numerical fidelity or validation came from a real discussion or failure the author can recount?
