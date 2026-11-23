# Clarification questions — Tasks 1, 2 and 4

**Primary source:** [Internship technical reference: Tasks 1, 2 and 4](../Internship_Report_Tasks_1_2_4_Technical_Reference.md). Section numbers in this file refer to that document unless another source is named. **Report sections supported:** challenges; technologies; tasks/responsibilities; teamwork; results; lessons. Answer common chronology, collaboration and reporting questions once in [Report-wide questions](Report_Wide_Questions.md).

The reference already explains the APIs, packet layouts, state machines, build structure and many limitations. Questions below seek missing project facts, decision context, actual validation and version reconciliation. They do not request a repeat of the existing implementation description. See [README.md](README.md) for priorities and the answer format.

## Task 1 — Python-accessible C++ security setup library

**Already established:** the final binding uses a C ABI and `ctypes`; Python owns UDS transport over CAN/ISO-TP; the prototype uses OpenSSL-backed P-256 operations and AES-128-CBC. This automates security prerequisites rather than removing ECU security checks. It is not the complete SecOC stack, and its real-hardware success rate is not established by the reference.

### T1-01 [P1] What concrete workflow and users defined the library's requirements?

**Reference:** §§4.1–4.3. **Gap:** The inconvenience of repeated security setup is explained, but the real baseline workflow and acceptance requirement are missing.

- What did engineers do before this library: manual diagnostic commands, existing SDV services, copied scripts, or another tool?
- Which operations needed to become reusable, and what particular feature test depended on them?
- What usability, supported-platform, adapter, timeout or packaging requirements were actually requested?
- What representative before/after operator sequence can be described without inventing a measured time saving?

### T1-02 [P0] What was authored versus extracted or reused from the original system?

**Reference:** §§4.2–4.4, especially the bundled `third_party/cryptography` helpers.

- Which state-machine, crypto, logging, wrapper and client components were newly written, adapted from team code, or supplied unchanged?
- Did the author design the underlying key-provisioning procedure, or implement an existing ECU/team protocol?
- Who supplied the protocol expectations and test material, described by role rather than secret values?
- Which diagrams were reverse-engineering work and which were proposals that changed before implementation?

### T1-03 [P1] Why was a native C++ core with a C ABI selected over the explored alternatives?

**Reference:** §§4.2, 4.4–4.5. **Gap:** The experiments are recorded, but not the actual selection decision.

- Why were pure Python, the Python C API and `pybind11` not retained for the final boundary?
- Did existing C++ reuse, build constraints, interpreter compatibility, portability or deployment needs drive the choice?
- Which design changes followed an actual failed prototype or review, and which tradeoffs were inferred later?
- Who was expected to build and maintain the native library after handover?

### T1-04 [P0] What evidence establishes a valid end-to-end exchange with the intended peer?

**Reference:** §§4.6–4.7, 4.11. **Gap:** State-machine completion does not establish genuine ECDH agreement or successful use of the delivered keys.

- Was a real anchor/ECU exchange completed during the internship? Identify date/range, board/firmware, adapter and library/client version.
- What was actually observed: positive diagnostic responses, matching derived material on both sides, accepted encrypted provisioning, or a subsequent authenticated feature operation?
- How was success distinguished from a mocked response or the derivation fallback?
- What sanitized sequence/result summary can be embedded, including any failures and the number of attempts if known?

### T1-05 [P0] What was the simulation fallback's status in the delivered prototype?

**Reference:** §4.7. **Gap:** Failed ECDH can produce a hash-based substitute or fixed bytes in the ordinary derivation function.

- Was this behavior inherited, intentionally retained for simulation, or discovered only in the later review?
- Is there evidence that the fallback was never reached in the reported real-peer run, such as a valid-key check or peer verification?
- Did any result rely only on nonempty output or a completed state, making genuine cryptographic success uncertain?
- What precise limitation and intended follow-up should the report state? Do not describe a fix as implemented unless it actually was.

### T1-06 [P1] What agreement with the peer defined the key bundle, IV and serialization choices?

**Reference:** §§4.6–4.7, 4.10. **Gap:** The raw coordinates, signature, zero-IV path, 96-byte bundle and disabled padding are documented, but their external contract and rationale are not fully established.

- Which formats and lengths were mandated by the peer, and which were development conveniences?
- Does Task 1's 96-byte material follow the six-key order described in Tasks 3/5/7 §5.10, or is that relationship unverified?
- How was the IV agreed with the peer when it was not sent in the delivery payload?
- Were byte order, invalid public points, wrong scalar lengths and block alignment checked against known examples? Summarize outcomes without exposing key material.

### T1-07 [P1] Which real timing and negative-response cases were exercised?

**Reference:** §§4.8–4.9. **Gap:** Poll-count limits and outer deadlines are specified, but behavior under delayed/blocking transport is not demonstrated.

- What pacing, callback blocking behavior and overall timeout were used in the actual tested client?
- Were repeated NRC `0x78`, NRC `0x37`, silence, interrupted multi-frame replies and late responses tested? What happened?
- Could a blocking callback exceed the nominal ten-second deadline in the delivered workflow, and was that limitation encountered?
- Was failure followed by a reset/retry, and did the peer recover without restarting the entire application or device?

### T1-08 [P1] How much response correlation and ISO-TP compatibility was required and validated?

**Reference:** §§4.6, 4.8–4.9. **Gap:** Positive-SID checks are permissive, the scratch buffer is bounded, and the small transport does not fully honor peer block size/STmin.

- Did the actual peer always use the compatible flow-control profile assumed by this sender?
- Were wrong subfunctions/routine IDs, truncated or oversized responses, unrelated CAN traffic and partial-send returns exercised?
- What prevents a late or unrelated positive response from advancing the wrong exchange step in the supported workflow?
- Were these accepted prototype limits documented to users, and what compatibility claim is justified?

### T1-09 [P0] Which wrapper and transport path was the delivered user-facing workflow?

**Reference:** §§4.8, 4.10. **Gap:** The real-bus runner and package differ in wakeup, generated versus fixed material, and plaintext versus ciphertext output.

- Was the intended deliverable the low-level library, `RealAnchorKeyExchangeRunner`, `AnchorKeyExchangeClient`, or several separately documented entry points?
- Which was actually used and handed over, with what wakeup/session prerequisites supplied externally?
- Was multi-anchor execution implemented in the caller or only modeled? Which anchor IDs were actually exercised?
- Was the library integrated with any SDV or Task 2 application, or should those relationships remain conceptual?

### T1-10 [P1] What host platforms and build/package combinations actually worked?

**Reference:** §§4.5, 4.11. **Gap:** Filename support and packaged binaries do not establish a tested platform matrix.

- Which OS, CPU architecture, Python, compiler and OpenSSL versions produced and loaded a working build?
- Were Linux/macOS builds tested, or were only Windows artifacts delivered?
- Was installation tried on a clean second environment, including required native/OpenSSL dependencies?
- How was the built library copied/selected for the Python package, and which source revision matched the shipped binary?

### T1-11 [P1] How should the broken/missing examples and tests be represented?

**Reference:** §4.11. **Gap:** Registered CTest sources are missing, and an example uses a 96-byte factory blob where the signing helper expects a 32-byte scalar.

- Did these examples/tests ever run in another in-period snapshot, or were they unverified scaffolding?
- Which actual mock, pending-response, callback-lifetime, cleanup and error-path checks were performed during development?
- Was the example discrepancy known and communicated at handover?
- What minimal verified usage example can be embedded instead, or should the report explicitly describe the examples as illustrative?

### T1-12 [P1] What operating assumptions accompanied callback ownership, concurrency and test-material handling?

**Reference:** §§4.4–4.5, 4.9–4.10. **Gap:** Per-handle state, global callback fallback, plaintext outputs and fixed test material create important boundaries.

- Was one exchange per caller/thread the intended model, and was concurrent use of multiple handles tested?
- Were close/reset, callback exceptions, transport cleanup and object lifetime exercised through Python?
- How were generated output files consumed and managed in the development workflow, without claiming production key custody?
- What instructions made these assumptions clear to the next engineer?

### T1-13 [P2] What demonstrated benefit or adoption can be reported?

**Reference:** §§4.1, 4.11, 7.1. **Gap:** Architecture supports reuse, but saved time and team adoption are not measured.

- Which person/role or test application used the library after delivery?
- Did it replace duplicated setup code or a manual operation in a real workflow?
- Are baseline and repeated setup-time observations available? If not, can the result remain a qualitative reuse/automation outcome?

## Task 2 — STM32 USB-to-CAN FD adapter and shared capture tools

**Already established:** the final firmware uses binary USB framing; the SLCAN path is historical rather than simultaneously active. The generic TCP CAN-frame broker, earlier JSON broker, and complete-CIR hub are different protocols/architectures. The stored 100,247 payload records and developer-reported 120k-frame test are different evidence and do not prove losslessness.

### T2-01 [P1] What exact development-resource constraint was the adapter intended to solve?

**Reference:** §§1.1, 5.1. **Gap:** Limited Vector resources are established context, but their operational effect is not described.

- Was the bottleneck physical interfaces, available workstations, application licenses, reservations or another constraint?
- Which selected CAN tasks needed an alternative, and which Vector capabilities were deliberately outside scope?
- Who requested the adapter and what counted as adequate compatibility for those workflows?
- Is a concrete example of blocked/waiting development available without inventing cost or license details?

### T2-02 [P0] Which firmware/host combination was final, and which was actually used on hardware?

**Reference:** §§5.2–5.3, 5.6, 5.14. **Gap:** Current folders include binary STM32 paths and factories that now select Vector.

- Identify the in-period delivered firmware revision, host directory, broker protocol and launch arrangement.
- Which historical ASCII, direct binary, JSON broker, hub and final binary broker variants were run successfully, and when?
- Which backend generated the saved June capture, and can that be established? If not, keep its backend unspecified.
- Does the evaluation's mention of both SLCAN and binary describe stages of development rather than simultaneous final support?

### T2-03 [P1] What was the actual adapter hardware and physical test setup?

**Reference:** §§5.4–5.5. **Gap:** MCU family, pins and clocks are documented, but full board/transceiver identity and wiring are not.

- What exact STM32 board/part and CAN FD transceiver were used, and what was personally designed versus pre-existing hardware?
- What supply, transceiver enable, termination, cable length and other bus nodes formed the bench?
- Was the PB8/BOOT0 issue actually encountered and resolved, or only documented as an integration precaution?
- Which physical measurements or hardware checks were made, and by whom?

### T2-04 [P1] What evidence and constraints drove the successive architecture changes?

**Reference:** §§5.3, 5.6, 5.10–5.11, 5.14. **Gap:** The design benefits are explained, but not all are linked to observed failures or contemporary decisions.

- What symptom motivated ASCII-to-binary conversion, the COM owner, per-client writers and separate direct configuration?
- Why was generic frame fan-out retained instead of the complete-payload hub?
- Were alternatives benchmarked, tried informally, or chosen from format/resource reasoning alone?
- Which problems were diagnosed and which remained unreproduced, especially the 22 June receive issue?

### T2-05 [P1] Which CAN/CAN FD functions were actually verified against independent nodes?

**Reference:** §§5.5, 5.7–5.8. **Gap:** Validation rules and configuration options are visible, but hardware coverage is unspecified.

- Which standard/extended IDs, classic/FD lengths, BRS settings, operating modes and both traffic directions were exercised?
- Were 500 kbit/s nominal and 2 Mbit/s data timing verified with an independent receiver or trace?
- Were listen-only, loopback, invalid DLC, bus-off, missing ACK and reconnect behavior tested?
- For each result, did success mean queued by HAL, observed on the bus, or received by the intended peer?

### T2-06 [P1] What malformed-input and stream-recovery checks were performed?

**Reference:** §§5.7–5.8. **Gap:** Parser logic is described, but parser presence is not evidence of fault-injection coverage.

- Were partial/coalesced USB packets, bad CRC, oversized lengths, random bytes and queue-full conditions exercised?
- Did the parser recover to the next valid packet without a reset, and what diagnostics were visible?
- Was a silent pre-dispatch discard distinguishable from an application command failure?
- Which checks occurred during internship development versus later offline serialization checks?

### T2-07 [P0] What precisely do the large-capture results demonstrate?

**Reference:** §§5.3, 5.14, 7.1. **Gap:** Raw CAN frames, complete CIR payloads and pattern counts are easy to conflate.

- What did “120k frames” count: transmitted CAN frames, received CAN frames, logged rows, or reassembled radar payloads?
- What test duration, traffic source and settings accompanied that developer-reported test?
- What explains the saved capture's short records and sequence reset/repeat, if known?
- Was there independent transmitted ground truth or sensor-sequence comparison? If not, explicitly restrict the result to reported/stored scale rather than zero loss.

### T2-08 [P2] Are throughput, delay, loss and host-memory claims supported by measurements?

**Reference:** §§5.6, 5.8, 5.10, 5.16. **Gap:** The 79-versus-139-byte calculation and queue choices are not end-to-end performance results.

- Are frame-rate, bus-load, latency, runtime duration, queue high-water, drop-counter and CPU/RAM observations available for a named setup?
- Were a slow client, paused host and multiple simultaneous consumers tested?
- Did unbounded Python queues accumulate delay/memory in any run?
- If no controlled measurements exist, which claims should remain format-size comparisons and architectural rationale only?

### T2-09 [P1] What persistence behavior was actually checked on the board?

**Reference:** §5.9. **Gap:** The code implements CRC-protected Flash storage but does not prove all apply/save/erase/reboot outcomes.

- Were configure/readback/save/power-cycle/reload, erased record, bad record and default fallback verified?
- What did the operator observe when apply succeeded but saving failed, if this case was exercised?
- Did the tests distinguish applying defaults, erasing persistence and rebooting into an older saved configuration?
- What configuration and firmware revision were used, and what concise result table can be embedded?

### T2-10 [P1] How was the reserved Flash page protected in the delivered build?

**Reference:** §§3.5, 5.9, 7.4. **Gap:** The last-page address is computed but the linker exposes the full program Flash region.

- Was a separate linker reservation or verified placement policy used outside the reviewed snapshot?
- Was the actual device Flash size/page layout checked against the assumptions?
- Was code/storage non-overlap checked for the delivered image, beyond the later ELF-size inspection?
- Were power interruption or endurance assessed? If not, describe them as unvalidated persistence limits, not completed features.

### T2-11 [P1] How were live-transmission failures and connection health made visible to users?

**Reference:** §§5.8, 5.10. **Gap:** The minimal live path discards firmware status/ACK/error records and has no TCP transmit acknowledgment or automatic reconnect.

- How could an operator detect a closed channel, rejected TX, bus-off, serial loss or exited reader thread?
- Was a separate diagnostic/configuration utility used alongside captures, or were failures inferred from missing application responses?
- Were unplug/replug, broker restart and client restart tried, and what manual recovery was required?
- What operating limit should accompany a successful Python `send()` call in the report?

### T2-12 [P1] How was shared receive/FlowControl ownership validated under realistic startup and failure conditions?

**Reference:** §§5.10–5.12. **Gap:** Single COM and FlowControl ownership are clear designs, but robustness of the whole multi-process workflow is not established.

- Were trigger, logger and viewer used together, and what showed that each saw the intended stream?
- What happens if a passive logger/viewer joins after the trigger starts, given no replay or history snapshot?
- Was termination of the sole FlowControl owner detected and recovered?
- Did early unlock/configuration failure leave workers alive, and was that known at handover?

### T2-13 [P0] What is the actual relationship to the other security and radar tasks?

**Reference:** §§3.1, 5.12–5.13; Tasks 3/5/7 §§5.5, 5.8.

- Why does this capture use Anchor 8 and diagnostic `61/62`, while Task 7 uses Anchor 1 and Task 1 uses `65/66`? Identify hardware/security-level differences rather than assuming interchangeability.
- Do the Task 2 CIR arrays use the same payload generation and byte order as Task 7's big-endian planar decoder? The Task 2 viewer uses native `int16` on a little-endian PC.
- Was this adapter/capture path ever connected to the Qorvo recording/labeling workflow of Tasks 8/9?
- Which common security/control helpers were reused, and which remained independently implemented?

### T2-14 [P1] What can be said about radar-control and capture-data validity?

**Reference:** §§5.12–5.14. **Gap:** FE80 field semantics are unavailable, the viewer skips the trailing MAC, and host timestamps are not sensor-time validation.

- Who supplied the FE80 record, and what tested operating mode did it select? A complete byte-field specification is needed only if the report interprets those fields.
- Were sensor timestamps and acquisition indices checked for rate, gaps, duplicates or wrap?
- Was the mean-centered magnitude display compared against an independent interpretation or known pattern?
- How should the report qualify unauthenticated capture, host-generated timing, and the fact that this viewer is not an STFT spectrogram?

### T2-15 [P1] What reproducible handover was delivered and used?

**Reference:** §§5.15–5.16. **Gap:** Current launch/import layouts and requirements are not a polished single installation path.

- What exact host OS/environment and launch instructions were tested by the author or another user?
- Were missing `pyserial`, Tk requirements, working-directory imports and conflicting port-29537 protocols resolved or documented?
- Which firmware, scripts, manual and configuration files were handed over together?
- What feedback showed another engineer could configure, capture and stop the adapter without undocumented assistance?

### T2-16 [P2] Did the adapter reduce reliance on the original tools in actual team use?

**Reference:** §§1.1, 5.1, 7.1. **Gap:** Intended resource benefit is not the same as demonstrated replacement coverage.

- Which real workflows switched to the STM32 path, for how long and with how many users/devices?
- Which workflows still needed Vector hardware/software and why?
- Are waiting-time, resource-availability or cost observations recorded? Otherwise retain a qualitative “additional communication path” result.

## Task 4 — Layered STM32 K-Line/KWP diagnostic module

**Already established:** the module moves timing and transaction handling into firmware, while hosts choose vehicle-function requests. USB/UART share a COBS/CRC protocol; accepted commands can complete asynchronously. The current project has basic classic CAN, disabled FD and several unimplemented extensions. September ownership cleanup and November UART changes are later maintenance.

### T4-01 [P1] What limitations of the previous interface became the new module's actual requirements?

**Reference:** §§6.1, 6.12. **Gap:** The old board's transparent role is supplied, but its observed problems and the requested improvement are not fully recorded.

- What exact previous board/host SDK and host platform were used?
- Which timing, configuration, portability, reliability or extensibility problem prompted the firmware task?
- Who requested the work, and what functions had to work for acceptance?
- Was a configurable diagnostic product the original brief or a later design direction?

### T4-02 [P0] Which behaviors belong to the in-period delivered firmware?

**Reference:** §§6.2, 6.15–6.16, 6.19. **Gap:** Current version `0.1.1` spans multiple revisions, and the local v1.1 manual includes later behavior and undated tests.

- What exact August firmware/source revision and build were delivered?
- Which manual examples, error formats, ownership rules and hardware observations apply to that version?
- When were the manual's bench/session/communication/unlock tests actually performed?
- Should later fixes appear only as separately dated maintenance rather than evidence of August reliability?

### T4-03 [P1] What physical K-Line hardware and vehicle setup were used?

**Reference:** §§6.3, 6.14. **Gap:** Transceiver identity, board revision, vehicle/controller details and raw observations are not established.

- Identify the MCU board, K-Line transceiver, supply/protection arrangement and relevant wiring revision.
- What Honda/body-controller or simulator setup was used, at an appropriate disclosure level?
- Was the approximately 510-ohm pull-up physically added during development, by whom, and what before/after behavior was observed?
- Were scope/logic/UART traces captured, or is the result based only on observed echo/response bytes?

### T4-04 [P1] Why were the layered superloop and protocol boundaries selected?

**Reference:** §§6.4–6.8. **Gap:** Modularity is explained technically; the constraints and contemporaneous choices are missing.

- Why were no RTOS, COBS framing, CRC-16 and separate transport/driver/service layers appropriate for the actual resources and host requirements?
- Which earlier design was replaced or rejected, and which failure motivated the final boundaries?
- Were USB and UART both required by real users/platforms or was one an extension path?
- Was extensibility reviewed with another engineer, and what concrete feedback affected the design?

### T4-05 [P1] What host-transport and packet-error coverage was performed?

**Reference:** §§6.5–6.7, 6.18. **Gap:** Rejection logic is documented, but end-to-end robustness and partial enqueue behavior are not validated.

- Were split/coalesced frames, embedded zeros, CRC/version/length errors and oversize input tested on USB and UART?
- Were RX/TX ring overflow, USB busy and partial packet enqueue exercised, and how did the host recover?
- Did a discarded send result ever leave a truncated packet or lose a completion event?
- Which diagnostics were actually available to operators, given TODO parser-error events?

### T4-06 [P0] Which host implementation was used for completed asynchronous transactions?

**Reference:** §6.18; Tasks 3/5/7 §3.5. **Gap:** The included Python skeleton discards events, the manual's C++ utility is absent, but the other reference describes `Stm32KlineClient`.

- Was `Stm32KlineClient` the actual working host for Task 4, or was a different utility used?
- Which firmware/host versions were tested together, and did they agree on command/event status and error payloads?
- How were command ACCEPTED, final event, timeout and unrelated packets distinguished in the real workflow?
- What self-contained host interaction trace can be embedded without requiring the missing utility's source?

### T4-07 [P1] Were ownership, keepalive and operation timeouts tested together?

**Reference:** §§6.8, 6.18; Tasks 3/5/7 §3.5. **Gap:** Only claim/keepalive refreshes a five-second lease, while the C++ host serializes keepalive with waits that may be long.

- Did any command/response/event wait block keepalive long enough to lose ownership?
- Were USB/UART contention, host death, idle UI, lease expiry, release and reacquisition exercised?
- What was the actual maximum operation duration and keepalive schedule in the working configuration?
- What happened before the September cleanup when ownership expired during an open session or active transaction?

### T4-08 [P1] How were physical initialization, echo and UART timing validated?

**Reference:** §§6.9–6.10, 6.14, 6.16. **Gap:** Firmware timings and manual observations are supplied, but calibration and instrument evidence are missing.

- Were the 25/25-ms fast-init pulse, 10400-baud operation and configured interbyte delay measured or inferred from software?
- What justified the 5-ms interbyte, 100-ms echo and 500-ms response values for the supported setup?
- Were all echo modes, delayed final echo, missing echo and mismatched echo exercised?
- What actual evidence distinguishes physical framing errors, pin-transition artifacts and host-protocol corruption?

### T4-09 [P1] What vehicle-response variants and KWP limitations were accepted?

**Reference:** §§6.10–6.13. **Gap:** Compatibility follows one legacy layout; raw completion on any nonempty timed-out response is not complete frame validation.

- Which start/session/request responses were checked against the additive checksum and configured success-byte contract?
- Were partial, concatenated, checksum-invalid, negative, oversized and delayed responses tested?
- Was the fixed response-wait completion policy intentional for this SDK compatibility target, and was its delay acceptable?
- What specific KWP/header variants or initialization modes were outside the requested scope?

### T4-10 [P0] Which vehicle functions were actually demonstrated, and which were only available request data?

**Reference:** §6.14; Tasks 3/5/7 §3.5. **Gap:** The manual reports session/communication/unlock, says lock was not reached, and lacks light arrays; another reference supplies lock/light bytes.

- For the STM32 module specifically, which of session open, communication, unlock, lock, lights on/off and flashing were observed successfully, and when?
- Are the light payloads in Tasks 3/5/7 valid for the same vehicle/controller setup, or only inherited host constants?
- Was physical vehicle action observed, or only a positive ECU/gateway response?
- Can the report include a version/date/function/outcome table that resolves these differences without assuming every listed request worked?

### T4-11 [P1] What cleanup, recovery and overlapping-command behavior was exercised?

**Reference:** §§6.8, 6.12, 6.15, 6.18. **Gap:** Local reset, ECU session state and single completion context are separate concerns.

- Were close, abort, release and timeout tried during fast init, transmission, echo wait and response wait?
- Could stale callbacks or responses affect the next owner/session, and what observable result motivated the September fix?
- Was the host required to serialize all K-Line operations, and was that documented and respected?
- Did local close/reset leave the ECU requiring a new initialization or other recovery? Do not equate local cleanup with ECU reset.

### T4-12 [P1] How were later UART fixes verified, and what is their historical build status?

**Reference:** §§6.15–6.16. **Gap:** The September change references a raw-error accessor added in November, and no historical build was attempted during reference preparation.

- Did the September snapshot build on its own, depend on an uncommitted driver change, or require the November revision?
- What failing observation motivated the 2-ms guard and error-capture ordering change?
- What repeated before/after tests showed improvement, if any, and what errors remained?
- If no verification record exists, should these be described as implemented follow-up changes rather than proven fixes?

### T4-13 [P1] What CAN extension was genuinely in scope and tested?

**Reference:** §§6.3, 6.17. **Gap:** The K-Line project's classic-CAN configuration differs from Task 2, and several extension APIs are unfinished.

- Was basic classic CAN used on hardware in this module, at what actual clock/bitrate and with which peer?
- Was CAN included as a demonstrated feature or only an architectural extension proof?
- Were disabled FD/L-Line, unsupported configuration/filter/reset commands and TODO bus recovery communicated as limits?
- Did any handover or report wording accidentally attribute Task 2's 500k/2M configuration or Flash persistence to this separate firmware?

### T4-14 [P1] What was the reproducible build, integration and handover procedure?

**Reference:** §§3.5, 6.18, 6.21, 7.4. **Gap:** Checked-in project/build artifacts do not establish a clean build or source-to-binary match.

- Which CubeIDE/CubeMX/toolchain versions and project revision built the flashed in-period image?
- Were generated-code hooks and the single HAL-callback definition set documented and checked after regeneration?
- Did another engineer build, flash and use the module from the delivered instructions?
- What firmware memory/timing observations were made at the time, distinct from later stored-ELF size calculations?

### T4-15 [P2] What evidence supports improved portability or reuse beyond the initial setup?

**Reference:** §§6.1, 6.3, 6.18–6.19. **Gap:** A transport-independent API supports portability by design, but broad interoperability is unproven.

- Was the same firmware used from both USB and UART or from more than one host board?
- Was it reused for a second vehicle/request set without firmware changes?
- Did a user report reduced host-timing effort or easier integration? Otherwise frame these as design benefits and intended extension paths.
