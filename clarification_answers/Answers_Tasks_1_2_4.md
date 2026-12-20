# Answers and report evidence — Tasks 1, 2, and 4

Prepared 7 December 2026 for Đào Hồng Minh. This answers every numbered question in `Questions_Tasks_1_2_4.md`. It is a standalone writing reference: implementation behavior, relevant values, observed-record summaries, and limitations are included here. Names of components and commits identify provenance; they do not substitute for an explanation or require opening the repository later.

## Reading the answers correctly

The internship evaluation covers **2 April–28 August 2026**. The original technical reference inspected commit `99a14e0` on 14 November. This review inspects current tracked commit **`517bda3402ebd4005e429b913ec12124d5030f5b`**, three subsequent commits, and relevant present working-directory documents/tests/diagnostic reports. There are now **41 locally reachable commits**. November changes and 23–27 November diagnostic records are post-internship evidence; they cannot establish August delivery, testing, or adoption.

Four evidence levels are used throughout:

- **Source-verified:** behavior is implemented in the inspected code, or a test definition explicitly checks it. Test definitions demonstrate available coverage, not that this review ran or passed them.
- **Recorded result:** an existing report/log records a particular run. Its setup, backend, failures, and scope remain attached to the result.
- **Documented:** a manual describes behavior/observations; this is weaker than an independently available raw test record, and external source claims inside a manual are not silently promoted to inspected source.
- **Not established:** the repository does not answer the question. No person, motivation, platform qualification, test outcome, or acceptance date is invented to fill that gap.

**No project build, test, simulator, diagnostic utility, library callback, or hardware operation was executed for this review.** Only source/document/history searches and read-only examination of stored records were performed. Existing user changes and artifacts were preserved. Literal signing keys, operational bundles, and seed/signature values are omitted because their roles, sizes, ordering, and algorithms are sufficient for report writing.

The question file mentions a report-wide question document, a README, another Tasks 3/5/7 reference, and an external `Stm32KlineClient`. Those materials are not supplied as applicable standalone sources in this repository. All answerable common facts are answered below; missing material is marked rather than delegated to a nonexistent reference.

## Embedded technical baseline

### Task 1: what the current library actually does

The C++17 service is accessed through an exported C ABI and Python `ctypes`. Python supplies complete UDS payload send/receive callbacks; CAN IDs and ISO-TP live outside C++. An opaque native handle owns one state machine. The current exchange is:

```text
10 01 -> 50 01 [optional timing bytes]
10 03 -> 50 03 [optional timing bytes]
27 65 -> 67 65 + seed
27 66 + ECDSA signature -> 67 66       [skipped for an all-zero seed]
31 01 FB 40 + 64-byte master public point -> 71 01 FB 40 + 64-byte peer point
31 01 FB 41 + 96-byte ciphertext -> 71 01 FB 41 [optional 32-byte bundle hash]
10 01 -> 50 01 [optional timing bytes]
COMPLETE
```

Inputs are exactly a **32-byte P-256 signing scalar**, **96-byte operational bundle**, and **16-byte IV**. The ECDSA seed signature is SHA-256-based, encoded as 32-byte `r` followed by 32-byte `s`. ECDH public coordinates are `X32 || Y32`, without the `04` prefix on the wire. The successful derivation computes `AES_key = SHA256(ECDH_secret)[:16]`; CBC encrypts all 96 bundle bytes with no padding. The ciphertext is a provisioning payload, not an operational CMAC key.

Current code validates public-point/scalar sizes, checks the peer point through OpenSSL, requires a 32-byte ECDH result, and returns failure on derivation error. **The earlier hash/fixed-byte simulation fallback was removed in `517bda3` on 25 November.** Positive responses must echo the requested subfunction or routine ID. FB40 must be exactly 68 bytes; FB41 must be four bytes or 36 bytes. If the optional hash is returned, it must match SHA-256 of the original bundle using constant-time comparison. Default-session responses may be two or six bytes; unlock acknowledgment is exactly two bytes.

The service has a configurable monotonic deadline, default 30 seconds, checked between steps. The integrated adapter uses bounded ISO-TP waits, a 30-second default overall limit, and disables the poll-count limit in favor of that deadline. NRC `78` remains pending within bounds; NRC `37` delays security retry by one second. Partial sends fail. Python callback exceptions are stored, signaled to native code as failure, then raised as `KeyExchangeError`. Protocol-version API value 2 prevents the new wrapper silently accepting an older DLL.

### Task 2: adapter, application integration, and exact formats

The native USB CDC adapter bridges FDCAN1 through an external transceiver. The configured kernel clock is 80 MHz. Nominal timing `(BRP,TSEG1,TSEG2,SJW)=(2,63,16,16)` gives 500 kbit/s; data timing `(1,31,8,8)` gives 2 Mbit/s. Both sample points are 80%; TDC is enabled with offset 31/filter 0. USB pins are PA11/PA12; CAN logic RX/TX are PB8/PB9. A 115200 CDC line-coding setting does not define the CAN bitrate.

The USB packet is `A5 5A | type:u8 | flags:u8 | sequence:u8 | length:u16_le | payload | CRC16_le`. CRC uses polynomial `1021`, initial `FFFF`, and covers type through payload. Payload maximum is 96 bytes. CAN payload metadata is `flags:u8 | length:u8 | id:u32_le`, followed by up to 64 bytes; bits 0/1/2 denote extended ID/FD/BRS. A full FD frame uses 79 USB application bytes. Firmware RX ring/command RX queue/USB TX queue depths are 64/16/64. Successful TX is a HAL FIFO submission, with no positive per-frame acknowledgment. Error 4 means FIFO full.

The final TCP CAN-frame broker uses `CB | type:u8 | payload_length:u16_le`, then frame metadata `<QQIBB`: broker sequence, host timestamp in nanoseconds, ID, flags, and length. HELLO/OK/FRAME/SEND are types 1/2/3/4. It owns serial once and fans RX out to independent queues. Current settings select localhost **29537**, **COM6**, 115200, and **2-ms minimum spacing between actual CAN packet serial writes**. Sequence assignment/pacing/write occur under the same lock; producer-side sleeps alone cannot enforce this after network/USB buffering. Status/errors are now decoded and logged by the owner. Clients have a connection-state property; automatic reconnect and per-SEND bus-delivery acknowledgment remain absent.

Earlier alternatives were ASCII SLCAN, a JSON frame/configuration broker on port 29536, direct binary access, and a JSON complete-CIR-payload hub on port 29537. These are versions of the same communication effort. The hub's JSON protocol and final broker's binary protocol are incompatible despite sharing that port. Historical SLCAN helpers are not a simultaneously active final firmware parser.

The current integration keeps **key provisioning as a separate one-shot client**. It sends NM, uses `can-isotp`, performs the native exchange, saves the original bundle after success, and exits. Acquisition reads that key file rather than importing/repeating the exchange. The file stores `anchor_id`, 24-bit `trip_counter`, and a 192-hex-digit bundle. Each trigger run reserves and saves trip+1 before connecting; reset begins at 1 and advances each second. Key replacement uses a flushed/fsynced temporary file and rename, but this plaintext development store is not production key custody or a multi-writer transaction database.

Current anchor default is **1**: diagnostic TX/RX `701/721`, CIR FlowControl/RX `401/421`. Old anchor 8 uses `708/728` and `408/428`. Node index and UDS security level are separate concepts: InCar1 `65/66` provisions keys; Bosch `61/62` belongs to the earlier FE80 radar authorization path.

The six consecutive 16-byte bundle slots are UWB encryption, UWB master-to-anchor MAC, UWB anchor-to-master MAC, BLE encryption, BLE master-to-anchor MAC, BLE anchor-to-master MAC. Current host code uses separate BLE/UWB SysCtrl tags and the BLE anchor-to-master key for radar ACK/CIR authentication. The logical channel choice is documented by the integration manual; it is not inferred from the chip being a UWB device.

Current radar control sends authenticated **A0 start / A5 stop** on standard FD ID `170`, with A1/A6 acknowledgments on the CIR receive stream. Start and stop are padded 48-/16-byte single frames. A valid A1 must match request ID, use case, and success code; acquisition additionally requires authenticated A2 CIR. A valid A6 is required before shutdown is called confirmed. The old FE80/Bosch code is commented, not the active acquisition path. The trigger is the sole FlowControl sender; logger/viewer remain passive raw subscribers.

Application authentication is `raw || truncated_freshness_byte || CMAC3`. The CMAC input is `counter_id || raw || full_freshness8`. Freshness is trip:u24_be, reset:u24_be, and `((message_count<<1)|(reset&1)):u16_be`. Current and immediately previous reset epochs are tracked; receive counters update only after constant-time MAC comparison. Counter IDs are `4F` for master broadcast and `80|anchor_id` for received application PDUs. Gaps of 128 or more are ambiguous under the reconstruction rule; the code does not brute-force missing high bits.

A full unencrypted CIR PDU is 270 bytes: 10-byte header, 64 signed 16-bit real samples, 64 imaginary samples, and four security-trailer bytes. Current parsing is **big-endian** for sample arrays; the verified parser also decodes packet index/timestamp big-endian. The old little/native-endian viewer was a historical mismatch. Plotting computes magnitude/phase, then subtracts each frame's mean magnitude across taps and updates heatmaps every 100 ms over at most 1000 columns. It performs no STFT. The passive viewer/logger do not verify MAC/freshness; the trigger does.

### Task 4: baseline API and later timing implementation

The module replaces a transparent K-Line hardware interface with a command API over USB CDC or host UART4 at 115200, while USART3 operates K-Line at 10400 through L9637D. A common decoded packet is `version:u8, type:u8, sequence:u16, command:u16, status:u16, length:u16, payload, CRC16`; integers are little-endian, CRC is CCITT with initial FFFF, and COBS plus a zero delimiter frames it. Payload maximum is 512 bytes. Request/response/event types are 1/2/3. An ACCEPTED response means an operation started, not that it completed.

A transport claims ownership for five seconds; only claim/explicit keepalive refresh it. Device commands are `0001..0005`; ownership `0101..0103`; raw K-Line `1001..1005`; KWP `1101..1103`; CAN `2001..2006`. K-Line completion events are `9001..9003`, KWP open/response/close `9101..9103`, owner timeout `9301`. Current capability bitmap is `1F`: USB, UART, K-Line, KWP, classic CAN; FD and L-Line remain disabled. CAN configure/filter and device-reset APIs are incomplete. This project does not inherit Task 2's FD timing/persistence implementation.

KWP request bytes are supplied without checksum. Firmware appends `sum(bytes) mod 256`. The compatible response profile uses checksum index `response[3]+4` and total length `response[3]+5`. Success byte defaults to index 4/value C1. Raw TX/RX bounds are 256 bytes; KWP request payload maximum is 255 before adding checksum. Echo modes 0/1/2 are return/discard/verify-and-discard. A raw K-Line event carrying bytes uses `u16 length || bytes`; KWP events carry response bytes directly.

Firmware **0.1.2**, introduced 23 November by `e68565f`, keeps protocol v1 but changes timing: a 1-MHz TIM2 compare timer drives fast init and configured TX gaps; RX interrupts capture arrival timestamps. The 25-ms low/25-ms high waveform includes the 2-ms RX guard inside high, with AF restoration around 48 ms and RX rearm around 50 ms. Excessively late timing/start launch fails rather than silently transmitting late. KWP echo modes 1/2 complete at the declared response length and validate checksum, with P1 max 20 ms and P3 min quiet interval 55 ms. Configured 5-ms P4 gaps are retained. Raw commands and KWP echo mode 0 retain the capacity/timeout completion policy. These are code policies and simulated-test targets, not new measured vehicle timing.

Release/lease timeout silently cancels K-Line/KWP work and clears callback/context before resetting local state. It does not reset the ECU or send vehicle keepalive. The included Python example still returns immediate responses and lacks a production asynchronous event queue.

## Task 1 answers

### T1-01 [P1] What concrete workflow and users defined the library's requirements?

The user-provided purpose and evaluation establish an internal development/testing utility: engineers needed the required security procedure completed before exercising core features on real hardware. The existing-system diagrams describe a service-driven route through UDS, CAN TP, vehicle-signal maps, private/public data brokers, and a CAN provider. They do not establish whether the operator previously typed each request, ran another tool, or copied a script in a particular test session.

The reusable operations are default/extended diagnostic sessions, seed-based authorization, public-key exchange, wrapping/delivery of operational keys, and inspection of step/error/result. A defensible before/after is: **before**, a test needed the larger service/communication setup or equivalent protocol orchestration; **after**, a Python caller could configure a native handle, attach transport callbacks, start/step the exchange, and inspect a result. The later separate broker client adds one-shot provisioning and a key-file handoff to acquisition.

No requirement issue, requester identity, specific in-period feature-test acceptance checklist, supported-OS contract, or measured baseline duration is recorded. Timeout/platform/package values in this document are implementation choices, not proven original requirements. Report the qualitative reduction of repeated setup, without a numerical time saving or invented operator story.

### T1-02 [P0] What was authored versus extracted or reused from the original system?

The chronology records initial crypto modeling on 7 April, original-system diagrams on 8–17 April, binding experiments on 17 April, revised library diagrams on 17–20 April, and the native/Python package on 24 April (`284098c`). The new tracked structure includes the exchange service, C exports, Python wrapper, client, build definitions, and examples. Crypto/logger helpers are bundled in a `third_party` subtree; location and a common adding commit do not establish whether each helper was newly authored, copied unchanged, or adapted from team material.

The work implements an **existing peer/team diagnostic provisioning sequence**: fixed UDS security levels/routines and wire representations recur in models, clients, and later integration documentation. There is no evidence supporting invention of ECDH, ECDSA, CBC, or a new automotive security protocol. A suitable attribution is “modeled the existing flow and developed/adapted a reusable implementation and Python interface.” Exact line ownership and the role/person supplying credentials/protocol requirements are not established.

The broad service, message-handler, CAN TP, and dependency diagrams model an existing system; the library class/sequence diagrams are proposals that changed before implementation. In particular, a diagram's blocking run/ID-bearing callback became the implemented caller-stepped, payload-only callback interface. Diagrams are evidence of modeling/design, not proof every depicted class was implemented here.

### T1-03 [P1] Why was a native C++ core with a C ABI selected over the explored alternatives?

The final boundary is source-verified: C++17/OpenSSL logic behind `extern "C"`, opaque handles, primitive pointers/lengths, and `ctypes` bindings. Earlier work includes a pure-Python cryptographic model, a Python C-extension experiment, a small `pybind11` arithmetic module, and dummy native-wrapper classes. The final shared library does not expose C++ class layout or require the final package to be a `pybind11` extension.

This structure retains native helpers while allowing Python to choose transport and orchestrate tests; the C ABI avoids passing `std::vector` or compiler-specific class representations across the binding. These are demonstrable architectural properties. The repository does **not** record a contemporaneous decision note proving that interpreter ABI, performance, portability, a failed prototype, or a reviewer request was the deciding reason. Replacement of an experiment is not evidence it failed.

No maintenance owner or handover agreement is identified. Report the explored alternatives, selected structure, and properties above; phrase any personal reason as the author's own recollection only if independently known, not as a recovered fact.

### T1-04 [P0] What evidence establishes a valid end-to-end exchange with the intended peer?

An in-period real-anchor FB40/FB41 transcript, board/firmware identity, attempt count, and peer-side key comparison are **not established**. Native COMPLETE in the original fallback-capable prototype was insufficient proof of ECDH agreement.

Current source supplies a materially stronger **offline peer test definition**: a Python peer independently verifies the native ECDSA signature, performs P-256 ECDH using its own private key, derives SHA-256[:16], decrypts FB41 with AES-CBC, and asserts the decrypted 96 bytes equal the original test bundle. Variants include pending responses, zero seed, optional install hash, and initial/final default session. This is real cryptographic computation in a simulator, not physical ECU acceptance. No test was run for this review.

The stored 27 November radar reports show Bosch `10 03`, `27 61/62`, FE80 start/stop, and authenticated CIR. They contain no FB40/FB41 exchange in that run and must not be reused as proof of Task 1's native provisioning. A report can claim implementation plus independently modeled peer-verification coverage, while leaving physical provisioning success/date/version unestablished.

### T1-05 [P0] What was the simulation fallback's status in the delivered prototype?

At `284098c` and the 14 November baseline, failed ECDH could return SHA-256 of public/private bytes, or fixed fallback bytes if hashing failed. It was inside the ordinary helper, without a separate hardware/simulation switch. The core then accepted nonempty output. The source comment calls it simulation behavior, but its author, inherited/new status, and whether it ran against a physical peer during the internship are not established.

This is now an implemented correction, not merely intended follow-up: `517bda3` on 25 November removes padding/substitute outputs, requires 64-byte peer point and 32-byte scalar, performs OpenSSL public-point validation, and returns failure unless genuine derivation produces 32 bytes. The wrapper also requires native protocol version 2, reducing accidental old-DLL use.

Write both dates accurately: “The original prototype contained permissive simulation fallback; a later revision changed derivation to fail on invalid input or ECDH failure.” Do not retroactively call the April prototype fail-closed or assert that the fallback never executed in an undocumented hardware run.

### T1-06 [P1] What agreement with the peer defined the key bundle, IV and serialization choices?

Current code requires a 32-byte signing scalar, 96-byte operational bundle, 16-byte IV, 64-byte raw public coordinates, 64-byte raw signature, and 96-byte unpadded ciphertext. The six-key order is embedded in the baseline above and implemented by the host splitter: UWB encryption/M2A/A2M, then BLE encryption/M2A/A2M, each 16 bytes. The later integration manual attributes that order to an externally inspected anchor key-storage function. The host implementation supports the mapping now; the old arbitrary-multiple-of-16 native API alone did not establish those six semantics during the internship.

The IV is configured locally and not carried in FB41. The test/default path uses zero IV; compatibility requires the peer's configured IV, but no in-period negotiation or peer configuration record establishes its provenance. Raw EC/scalar values are big-endian integer representations; the wire public point omits the uncompressed `04` prefix.

Current test definitions reject wrong scalar/bundle/IV lengths, invalid public points, 63-/65-byte public responses, and wrong install hashes. The independent peer definition verifies actual derivation/decryption. Their source verifies the checks exist, not that they passed on an actual anchor. No relationship to an unavailable Tasks 3/5/7 report should be asserted beyond the matching six-slot host/document contract now present.

### T1-07 [P1] Which real timing and negative-response cases were exercised?

The original runner uses a ten-second outer loop, a possible 30-second transport wait, 10-ms step sleeps, and a native 200-poll default; its declared 1000-poll constant is not applied. A blocking receive can therefore overrun its outer deadline before the loop regains control. No record proves that particular overrun happened on hardware.

The later broker adapter uses 50-ms receive slices, send timeout at most one second clipped by remaining overall time, a 30-second default exchange deadline, 1-ms stop-aware pacing, and native poll-limit zero. Native code additionally checks a monotonic deadline, and NRC `37` defers seed/unlock retry by 1000 ms. NRC `78` remains bounded by polling/deadline mechanisms.

Defined offline tests assert a ten-millisecond pending-response deadline terminates within one second and that an NRC-37 seed retry occurs no sooner than one second later. Stored Bosch traces show actual pending `7F 27 78` followed by `67 61`/`67 62`; this is a different authorization path from InCar1. No in-period matrix proves silence, interrupted transport, late replies, or peer recovery after native reset. Current cleanup/reset mechanisms are implemented; a successful ECU recovery sequence cannot be inferred solely from them.

### T1-08 [P1] How much response correlation and ISO-TP compatibility was required and validated?

Original positive-response checks were largely SID-only, and its small classic-CAN ISO-TP sender accepted ContinueToSend without implementing the peer's block size/STmin. It filtered the expected CAN ID and checked consecutive-frame sequence numbers, but did not provide a standards-conformance or stale-response-proof claim.

Current native checks match the session/security subfunction and all four routine-prefix bytes, constrain response lengths, and reject negative/unrelated responses. The 1024-byte scratch buffer rejects invalid returned lengths; the wrapper rejects oversize payloads rather than silently truncating; send callbacks must return the entire requested length. Test definitions inject wrong sessions/security levels/routine IDs, truncated/oversized public responses, an invalid all-zero public point, partial sends, callback exceptions, and wrong hashes.

The broker integration uses `can-isotp` rather than that original hand-written transport, with normal 11-bit addressing, eight-byte outgoing data length, FD enabled, padding 55, receive block size 15, and STmin 0. This is configured compatibility, not proof every peer flow-control profile was exercised. UDS itself has no arbitrary transaction token here: serialized transactions and prefix matching reduce miscorrelation, but an identical late response is not universally distinguishable. No in-period acceptance note or full physical fault-injection matrix is available.

### T1-09 [P0] Which wrapper and transport path was the delivered user-facing workflow?

The April package exposes the low-level handle plus two different orchestration examples: the real-bus runner adds NM and writes ciphertext; the packaged anchor client generates a new bundle and writes original plaintext after success. The repository does not identify a signed-off in-period primary entry point or which anchor IDs were physically tested. Original multi-anchor 2–5 supervision is modeled, while the standalone core handles one caller-routed exchange at a time.

There is now a concrete Task 1/Task 2 integration: the separate broker `key_exchange.py` creates its own subscription, NM worker, and diagnostic ISO-TP layer, calls the native service, restores default session, saves the original 96 bytes to `keys.txt`, and exits. Acquisition then reads that file and never imports/repeats native provisioning. Default target is anchor 1; its CLI supports indices 0–14. A stored key file validates its anchor and trip range before use.

Accordingly, “only conceptual relationship” is accurate for the earlier baseline, not current source. The correct updated claim is later implemented integration through a standalone provisioning client and shared key handoff. It does not establish that the integration or multi-anchor behavior was delivered or adopted during April–August.

### T1-10 [P1] What host platforms and build/package combinations actually worked?

The repository contains a Windows DLL and wrapper search support for DLL/SO/dylib filenames. Current documentation gives an MSYS2 UCRT64/MinGW C++17/OpenSSL 3 build route; the wrapper adds the UCRT64 binary directory to Windows dependency lookup where available. Python packaging requires 3.10 or later. These are artifact/configuration facts, not a tested OS/version matrix.

Native CMake project version remains 1.0.0, the current `keyexchange` wrapper is 0.2.0, and its required native protocol version is 2. The package-level anchor client is a separate 0.2.0 layer. A built DLL must be placed beside the source wrapper or selected explicitly/environmentally; `library_path` exposes the actual file. CMake and Python packaging are separate steps.

No clean second-machine install, Linux/macOS success record, complete compiler/OpenSSL/Python version tuple for the April binary, or independently checked source-to-shipped-DLL match is available. CPython cache filenames do not qualify an environment. Report Windows-oriented build/package artifacts and documented cross-platform naming, not demonstrated portability to all named platforms. No build or DLL load was attempted in this review.

### T1-11 [P1] How should the broken/missing examples and tests be represented?

The earlier CMake registrations pointed to absent `mock_keyexchange_test.py`, and the earlier README/example assembled a 96-byte factory blob even though signing expected 32 bytes. There is no evidence those exact examples worked or that the discrepancy was communicated during the internship.

`517bda3` corrects the README/example to a 32-byte signing scalar and 96-byte operational bundle. CTest now registers an existing pytest file through `real_keyexchange_offline`, sets the intended DLL path in the test environment, and includes an independent Python peer. The test definitions cover ECDSA/ECDH/AES roundtrip, pending/zero-seed/hash variants, response correlation, material sizes, partial sends, callback exception/oversize handling, monotonic timeout, and security delay. They are inspectable coverage, not a newly verified pass count.

A minimal report illustration is: construct one `KeyExchange`, attach bounded whole-UDS callbacks, configure scalar32/bundle96/IV16 and timeout, start, call step until complete/error, retain the **input** bundle for operation, inspect the result, and close the handle. Describe it as an API usage illustration unless paired with a recorded run. The corrected tests must not be dated back to April.

### T1-12 [P1] What operating assumptions accompanied callback ownership, concurrency and test-material handling?

Each handle owns its service state and per-handle callbacks. A mutex protects global callback fallback, not concurrent mutation of one exchange. Python keeps strong references to C callback objects and closes the handle through context management; setters copy byte inputs. The later adapter additionally serializes the exchange under a reentrant transport lock. No physical or stress-tested multi-handle concurrency record is available.

Current wrappers capture callback exceptions, return a native error sentinel, and raise the saved exception at the Python boundary. The earlier wrapper lacked that protection. Source tests exercise callback failure and context-managed cleanup; broad lifetime/thread safety qualification is not established.

The old runner writes encrypted bytes; the anchor package writes plaintext; the current broker one-shot prints and saves the original plaintext bundle for subsequent SysCtrl/radar authentication. Failed exchange does not replace the handoff file. Each acquisition reserves a new trip; only one freshness-master trigger should use that file at a time. Git exclusion, atomic replacement, and a nonrevealing object representation reduce accidental handling problems but do not encrypt storage or supply interprocess counter locking. These are development-tool assumptions, not production key custody. Current manuals describe them; an actual handover briefing is unrecorded.

### T1-13 [P2] What demonstrated benefit or adoption can be reported?

The source demonstrates a reusable native API and a later consuming broker application. That is stronger than only a proposed abstraction: provisioning output is passed into a stored six-key context used by a separate acquisition process. It removes the need for that acquisition process to reimplement ECDSA/ECDH/CBC and diagnostic progression.

No named user adoption, deployment count, baseline/repeated setup-time measurements, or in-period observation of a replaced manual step is recorded. The 27 November legacy radar run is useful communication/application evidence but does not identify who adopted the April native library.

Use a qualitative result: “The work centralized the security prerequisites behind a Python-accessible service and was later connected to the shared CAN toolchain through a separate provisioning client.” Do not add percentage/time savings, broad department rollout, or mentor acceptance without another actual record.

## Task 2 answers

### T2-01 [P1] What exact development-resource constraint was the adapter intended to solve?

The user's context establishes limited Vector-licensed development resources and the need for CAN access during product development/testing. The evaluation establishes an STM32 USB-to-CAN FD adapter plus configuration and connection-sharing tools. No allocation log distinguishes license seats, physical interfaces, workstation reservations, or waiting time as the precise bottleneck, and no requester/acceptance record identifies a person or role.

The implemented alternative covers raw classic/FD data-frame TX/RX, standard/extended IDs, BRS metadata, nominal/data timing, runtime options, persisted settings, shared receive access, radar preconditions, logging, and visualization. It does not reproduce Vector's complete applications, licensing environment, calibration/analysis features, or broad qualification.

A supportable concrete workflow is several independent Python applications sharing one STM32 through a COM owner, instead of each opening a physical device. Adequate source-level compatibility means matching the project's CAN timing and preserving required frame bytes/flags and ISO-TP traffic. That is an implemented contract, not an independently recorded acceptance requirement. No blocked engineer/day or cost example is available; keep the result an additional communication path and reduced architectural dependence.

### T2-02 [P0] Which firmware/host combination was final, and which was actually used on hardware?

The last in-period tracked firmware introduction is `db60f75`, 7 August. The clearest final in-period host structure is the `STM_broker` binary frame broker/client family, with a separate direct configuration utility; the July manual describes binary USB and historical SLCAN. Earlier direct/ASCII/JSON/hub experiments form development stages, not simultaneous final protocol support. Current older-folder factories selecting Vector are comparison/experimental paths, not proof the final broker opens Vector.

There is no formal in-period delivery manifest naming the flashed binary and exact tested host revision. The June capture contains records but no backend identity proving which interface produced them. Its backend stays unspecified.

Later records are more specific: 27 November legacy probes name an external Downloads copy of the broker/application and record existing 2-ms serial pacing, Bosch/FE80 control, authenticated CIR, and confirmed stop. They must not be attributed to every current checkout file. The current manual explicitly says the later A0/A5 refactor is expected/source-and-test-defined behavior, not physically validated by those legacy runs. Current production CAN source still uses binary framing; optional GPIO-probe commands belong to archived diagnostic helpers and are not supported by every known-working image.

### T2-03 [P1] What was the actual adapter hardware and physical test setup?

Source/manual identify the STM32G431 family, native USB FS, FDCAN1, PB8 RX/BOOT0, PB9 TX, PA11/PA12 USB, and an external CAN transceiver. The linker declares 128-KiB Flash/32-KiB RAM, but a linker declaration is not a photographed part-marking or independently verified board revision. Later analysis discusses a TJA1051/non-VIO module; its exact fitted suffix and board BOM are not conclusively established by the measurements.

The 23 November COM6 record contains user-reported module supply 4.8 V, S-pin 0.73 V, idle CRX about 4.0 V and CTX about 3.3 V, referenced to module ground; the anchor was disconnected in that diagnostic setup. These are reported measurements with limited precision, not proof of the transistor/logic-level fault's root cause. Cable length, protection network, termination resistance, designer of the PCB, and measurement operator identity are not recorded completely.

BOOT0 was more than a hypothetical precaution in later evidence: a different device's readback recorded `nSWBOOT0=1`, `nBOOT0=1`, `nBOOT1=1` and entry into DFU after reset. Its serial identity differs from COM6; do not copy its option bytes onto another board. That report records no option-byte or firmware writes. It supports a diagnosed boot-selection issue, not a documented completed production fix during the internship.

### T2-04 [P1] What evidence and constraints drove the successive architecture changes?

Single-port ownership and per-purpose RX queues directly address resource/consumer contention. Binary representation avoids large-frame ASCII expansion: 64-byte extended FD data needs 79 USB bytes versus 139 for the illustrated SLCAN line. Per-client writer queues separate a slow socket from the common receive loop. A separate configuration process avoids mixing peripheral reinitialization with live frame traffic. Those mechanisms are source-verified; a contemporary decision/review narrative or controlled comparison for every change is not recorded.

The generic broker preserves arbitrary CAN-frame access; the hub centralizes only one application's CIR reassembly. This explains their different reuse boundaries, but the actual organizational reason for selecting generic fan-out is not written down. The 22 June commit says an earlier receive symptom could not be recreated, so its root cause remains unresolved in the record.

A later problem does have a specific experiment: the 27 November legacy baseline received STM32 error `04` during segmented `27 62`, failed unlock, and captured no CIR. Adding serial-output pacing removed recorded FIFO rejection and allowed unlock/FE80 start. Pacing alone still produced zero CIR in an early run; subsequent correct operational SysCtrl/freshness produced authenticated payloads. Thus transport FIFO pressure and application authentication were distinct diagnosed stages, not one universal “CAN fixed” result.

### T2-05 [P1] Which CAN/CAN FD functions were actually verified against independent nodes?

The implementation supports classic/FD data frames, 11-/29-bit IDs, legal lengths, BRS, normal/monitor/loopback configuration, and TX/RX. The original report does not contain an in-period full physical coverage matrix.

Existing November records distinguish validation levels. An internal-loopback diagnostic records internal formats passed and settings restored; COM6 analysis states 5/5 internal formats passed. Hardware register readback supports an 80-MHz kernel, 500k/2M timing, AF9 PB8/PB9, and controller state. Register-derived bitrates do not measure oscillator accuracy or prove an independent receiver saw FD+BRS at that speed.

The two-node classic tests on 24 November **failed**: neither direction delivered the exact expected frame, each timed out around one second, and controller errors were observed. Another state test stopped before cases with SETUP_OR_CONTROL_ERROR. Do not turn the presence of a two-node test into a pass.

Later successful legacy radar traces contain real received CAN traffic and authenticated application records, supporting a narrower working path. BRS defaults off in that documented profile. These results do not establish every ID/length/mode or 2-Mbit/s physical FD test. Distinguish “HAL queued,” “internal echo matched,” “physical peer received,” and “authenticated application accepted”; they are different success criteria.

### T2-06 [P1] What malformed-input and stream-recovery checks were performed?

The binary parser buffers partial reads, finds `A5 5A`, bounds length, waits for the declared bytes, checks CRC, and dispatches complete frames. Bad CRC/magic/oversize or full command queue can be silently discarded with counters before a request-specific error exists. A dispatched invalid CAN frame can produce errors `01..05`; those paths are distinguishable only when the owner/diagnostic tooling exposes the counters or reply.

The earlier drafting session documented offline packet-format examples/CRC checks; it did not demonstrate live malformed-USB injection. Current test sources exercise real serial-codec parsing through simulated serial endpoints, invalid diagnostic/register/probe formats, configuration readback mismatch, and failure handling. They verify what assertions exist; this review neither ran them nor recovered a complete hardware parser-fuzzing report.

No dated in-period record proves recovery after every fragmented/coalesced frame, random-byte stream, bad CRC, queue exhaustion, or unplug. Report implemented bounded/resynchronizing parsing and available offline checks, with physical fault-injection coverage unestablished. Do not claim “all invalid frames recover without reset” merely from the parser's presence.

### T2-07 [P0] What precisely do the large-capture results demonstrate?

The 2 July commit message reports “120k frames” without specifying unit, duration, source, or ground-truth method. Its meaning cannot be narrowed confidently to raw CAN frames, CSV rows, or reconstructed payloads.

The separate June binary capture has an explicit container: each record is `CIR1`, sequence:u64_le, host time_ns:u64_le, length:u32_le, and payload. The earlier read-only inspection counted **100,247 complete records**: **99,532 of 270 bytes beginning A2 00 02 FF**, and **715 of 14 bytes beginning A2 00 00 0D**. The parser consumed all 29,289,578 bytes without a trailing partial record. There was one sequence reset/repeat. These are stored payload records, not raw CAN counts; the short records are not 64-tap data. The artifact does not establish why the status differed or why the sequence restarted.

Stored first/last times were approximately 02:00:12–02:19:21 on 30 June at UTC+07, across multiple sequence runs. There is no independent transmitted ground truth proving losslessness. Later 999-/295-record authenticated runs are distinct November experiments, not confirmation of the July “120k” unit or the June file's physical backend.

### T2-08 [P2] Are throughput, delay, loss and host-memory claims supported by measurements?

No controlled in-period maximum-frame-rate, bus-load, latency distribution, CPU/RAM, slow-client or paused-host study is recorded. The final Python queues are unbounded, intentionally favoring lag over configured host drops; that can increase memory with backlog and does not eliminate MCU overflow. A source queue policy is not a measured memory bound.

There is a later limited observation: the 27 November record labeled a ten-second observation contains **999 authenticated/layout-verified CIR PDUs**, 5,171 recorded CAN_RX events, 1,162 serial CAN TX events, 11 authenticated SysCtrl observations, no recorded STM32 error, and confirmed FE80 stop. A three-second restart records 295 CIR PDUs and confirmed stop with the next trip. Those counts describe that run's instrumentation/window, not adapter saturation capacity or an independent end-to-end loss rate. Dividing 999 by the nominal ten seconds is only an approximate observed application-record rate.

The 79-versus-139-byte example remains a size calculation. The 2-ms transmit interval is an implemented pacing bound at serial submission, not proof of 500 delivered frames/second. No evidence establishes all clients consumed without backlog or that long-duration memory remained bounded.

### T2-09 [P1] What persistence behavior was actually checked on the board?

Firmware implements validate/apply/readback/save/load/erase. A 24-byte configuration request can apply settings and optionally save; its 32-byte reply reports timing/options/open/persistence/apply count. Saved state uses magic CFG1, version 1, structure size, and CRC32. Boot checks the record and falls back to defaults if validation or HAL apply fails.

The later COM6 diagnostic records support a narrower actual table:

| Behavior | Evidence status |
|---|---|
| Read existing 80-MHz, 500k/2M normal configuration | Recorded. |
| Change volatile diagnostic mode and read back | Recorded by internal/normal diagnostics. |
| Restore original configuration/open state | Recorded as passed; examples retained `persist=false`. |
| Save then physically power-cycle/reload | No adequate matched run found. |
| Corrupt stored record, erase/reboot, or interrupt Flash programming | No adequate physical run found. |
| Apply succeeds but save fails | Code permits this; no observed board case establishes it occurred. |

The diagnostic tool/test definitions guard against saving Flash during temporary checks. Volatile restoration cannot be relabeled persistence validation. Defaults application does not erase old stored settings; erase does not immediately replace active timing. The report can explain those code paths and the recorded readback/restoration, while keeping the full power-cycle matrix unvalidated.

### T2-10 [P1] How was the reserved Flash page protected in the delivered build?

The inspected firmware computes the final page from Flash-size information, with 128-KiB/2-KiB fallback assumptions. On that illustrative layout the storage address is `0801F800`. The linker still exposes the full 128-KiB program region. No separate reservation, enforced linker assertion, or in-period placement sign-off establishes protection of the storage page.

The record's magic/version/structure-size/CRC checks protect interpretation, not program-code placement. Save erases one page and programs aligned 8-byte words. An earlier stored-ELF inspection found a roughly 46-KiB Flash-backed allocation for its specific image; this is a historical artifact calculation, not a future-proof linker guarantee or proof every delivered/flashed image was checked.

Later hardware configuration/register reports support controller settings but not a complete exact-part/Flash-layout/endurance qualification. No power-cut or Flash-wear result is recorded. Report implemented persistence plus the unreserved-page limitation; do not invent an external linker policy. Current Debug artifacts have user changes and are not a new verified build in this review.

### T2-11 [P1] How were live-transmission failures and connection health made visible to users?

The old minimal path discarded non-frame records. Current serial transport now logs firmware errors and decodes 64-byte STAT records: open/listen, warning/passive/bus-off, nominal/data errors, TEC/REC, free TX slots, and received/queued counts. It labels error 4 FIFO full and maps HAL CAN error values 1..6 to stuff/form/ACK/bit1/bit0/CRC. `7` is “no change.” Current broker clients expose `connected`; the trigger dispatcher treats a disconnected broker as worker failure.

Stored baseline records show this distinction mattered: a segmented unlock produced error 4 despite the higher application sending the request. Later diagnostic tools also distinguish controller submission, internal loopback, exact peer matching, and error-state transitions. The final TCP SEND operation still has no positive bus-delivery response; a successful call proves socket submission only, and firmware success proves HAL queue acceptance rather than peer acknowledgment.

A reconnect/status record and a successful later application restart exist, but they are not a general hot-unplug/automatic-recovery matrix. Automatic reconnect is absent; operator recovery remains stopping/restarting the appropriate owner/client and restoring a valid bus state. No dated in-period operator training/sign-off or universal connection-health guarantee is established.

`connected` identifies the TCP reader state, not full serial/CAN health. The serial reader can exit on an exception without automatically closing every broker client; an open TCP connection therefore cannot prove the adapter/peer receive path is still operating.

### T2-12 [P1] How was shared receive/FlowControl ownership validated under realistic startup and failure conditions?

The architecture has one physical serial owner; each client gets a separate TCP frame stream and its own ISO-TP consumer. Only the trigger transmits CIR FlowControl. The provisioning client owns a different diagnostic ISO-TP instance and exits before acquisition; logger/viewer transmit callbacks remain no-ops. Joining after start provides only subsequent frames, with no replay or snapshot; joining mid-multiframe can miss that payload and must wait for a subsequent first frame.

Current test definitions connect independent clients through a real TCP broker with virtual/simulated transport, check passive logger/viewer receipt and sole FlowControl ownership, trigger restart/trip reservation, failed start, corrupt/replayed application data, and unconfirmed stop. They are source coverage, not rerun physical demonstrations. Legacy stored runs show control/CIR workers operating together but do not demonstrate every optional GUI/logger was active simultaneously.

The earlier trigger's early failure could leave stop flags/workers unmanaged. Current code starts workers under a try/finally, records worker failure, attempts stop while NM/SysCtrl/CIR routing remains active, sets stop, joins, stops started layers, and closes the bus. It fails if A1/A2/A6 confirmation is missing. Loss/replacement of the sole FlowControl owner is not automatically recovered. Handover knowledge and the in-period failure matrix remain unestablished.

### T2-13 [P0] What is the actual relationship to the other security and radar tasks?

The original constants select anchor 8; current broker default is anchor 1 with CLI-derived IDs. This is node addressing: diagnostic `700+n/720+n`, CIR `400+n/420+n`, target mask `1<<n`, and RF-port bits shifted by `2*n`. Different target indices do not themselves prove different board generations. InCar1 `65/66` authorizes key provisioning, while Bosch `61/62` is a separate security level used by the legacy FE80 path. They are not interchangeable authorizations.

Current acquisition does not send either pair: the one-shot client provisions, and the trigger sends authenticated A0/A5 using saved keys. Host code now uses explicit big-endian real/imaginary CIR arrays and `>HI` index/timestamp decoding in the verified parser. That corrects the earlier native/little-endian viewer. The integration manual describes the matching Gen3 profile; without the other task's full source/trace, the question's Task-7 decoder equivalence cannot be extended to every radar source.

No Qorvo labeling/recording GUI or CNN/LSTM integration is demonstrated in this repository. Shared concepts and files do not prove an end-to-end Tasks 8/9 connection. The old copies reused signing/cyclic-control logic; the current one-shot explicitly uses the Task 1 library through an ISO-TP adapter, while acquisition uses separate operational-security helpers. This is the verifiable integration boundary.

### T2-14 [P1] What can be said about radar-control and capture-data validity?

Who originally supplied FE80 and approved each radio parameter is not recorded. Current host helper constructs 19 parameter bytes with fixed prefix `00 0A 00 09`, a four-byte big-endian RF selector `rf_port<<(2*anchor_id)`, and suffix `0D 01 01 00 40 02 E4 00 1A 00 01`. It adds start/use-case/report configuration for FE80 or A0. Code labels use case 1 CPD and permits 0/1; detailed meanings of every preserved radio byte are not independently established by this repository. Do not invent them.

Legacy November instrumentation records 999 authenticated application PDUs and verified 64-tap layouts, with observed trip/reset and successful diagnostic start/stop. Current trigger verifies truncated CMAC, reconstructs freshness, rejects replay/mismatch, correlates ACKs, and requires a valid CIR use-case bit. These are stronger than mere byte receipt, but not a complete signal-quality or true acquisition-rate validation.

Passive logger/viewer still do not authenticate the trailer or enforce index continuity. Their host timestamps are reception metadata. The viewer is mean-centered tap magnitude/phase over record index, without STFT, gap-aware resampling, or independently documented reference-signal comparison. No complete sensor timestamp wrap/gap/duplicate or physical-signal calibration result is available. Keep authenticated trigger acceptance separate from raw visualization quality.

### T2-15 [P1] What reproducible handover was delivered and used?

The repository contains the July firmware manual, running instructions, current real-key integration manual, source diagrams, requirements, direct configuration utility, and independent application scripts. Current requirements explicitly add `pyserial==3.5`; earlier absence is historical. Other pins include Python CAN 4.6.1, can-isotp 2.0.7, cryptography 44.0.1, NumPy 1.26.4, and Matplotlib 3.8.4. TkAgg still requires Tk. Source supports sibling/package launch handling; the real-key manual gives a consistent broker-directory launch order.

The current workflow is: configure with no COM owner running; start the owner on COM6; run one-shot exchange and wait for successful save; optionally start passive consumers; start the trigger with the matching key file; stop acquisition and confirm A6 before closing its workers; stop the owner before reconfiguration. Use the binary broker at 29537, not the historical JSON hub on the same port.

The stored successful run identifies Windows-style COM/Downloads paths and its actual legacy source, but does not prove a clean install of all current scripts on another engineer's machine. No definitive delivery manifest, recipient build/flash/capture/stop feedback, or complete OS/version matrix exists. Report documented handoff artifacts and actual version-specific recorded runs, not an independently proven frictionless handover.

### T2-16 [P2] Did the adapter reduce reliance on the original tools in actual team use?

The code and later records support an additional functioning development path for selected work: STM32 transport, broker sharing, diagnostic control, and a legacy run with authenticated radar records. The later native provisioning and A0/A5 architecture also consume that shared path in source/test definitions.

No department deployment inventory, number of users, waiting-time comparison, cost record, or duration of replacement across team workflows is provided. Some older comparison factories still select Vector, and full Vector capabilities were not replicated. Their presence does not tell which activity still required Vector or why a particular engineer used it.

The defensible result is “provided an additional CAN communication route and shared capture tooling, reducing the design's dependence on the limited original tool resources for selected workflows.” Actual adoption scale, quantified savings, and complete replacement coverage remain unestablished.

## Task 4 answers

### T4-01 [P1] What limitations of the previous interface became the new module's actual requirements?

The user's description establishes that the previous board was a transparent K-Line electrical interface without its own programmed application/protocol layers. The migration document names a supplied Jetson K-Line SDK with host-side fast-init pulse generation, delayed UART writing, TX-echo handling, bounded response reading, additive checksum, response checksum position `response[3]+4`, and success-byte check at index 4/value C1.

Those behaviors became firmware responsibilities behind transport-independent commands. The host retains vehicle-function selection, retry policy, application sequencing, logging, and interpretation. Configuration now includes baud, interbyte/echo/response timing, maximum response length, echo mode, and session-success interpretation. Separate K-Line and CAN service boundaries support extension.

The exact old board make/revision, a formally recorded reliability defect, requester, and acceptance checklist are not established. The broad configurable-product direction is supplied by the user; the repository does not date whether every extension was in the initial brief or added during design. Describe moving timing/transaction responsibility onto the module and enabling reuse, not an undocumented before/after failure rate or completed universal OBD product.

### T4-02 [P0] Which behaviors belong to the in-period delivered firmware?

`db60f75` on 7 August is the in-period tracked project baseline. It contains framed USB/UART API, dispatcher, owner lease, K-Line/KWP services, echo/checksum/bounded response handling, classic-CAN boundary, integration documents, and Python skeleton. It is not a signed-off flashed-image manifest.

Separate later changes precisely: 20 September adds silent K-Line/KWP cleanup on ownership release/timeout and service diagnostic forwarding; 14 November adds the raw UART-error accessor/capture and post-fast-init guard; 23 November introduces firmware 0.1.2 with timer-driven pacing and early KWP response completion. Protocol v1 stays unchanged while firmware behavior evolves. Earlier 0.1.1 macro reuse did not uniquely identify all revisions.

The current manual includes reported echo/session/communication/unlock observations but does not supply their complete date/version/hardware trace. Its new timing chapter explicitly does not claim 0.1.2 ECU validation. Therefore the report should identify the August implementation, put later fixes in a dated follow-up subsection, and avoid using the current manual or old stored ELF as proof of August reliability or of a newly flashed 0.1.2 image.

### T4-03 [P1] What physical K-Line hardware and vehicle setup were used?

The local manual names STM32G431CBU6 plus L9637D. USART3 PB10 TX connects to transceiver TX and PB11 RX receives its RX; default K-Line is 10400 8-N-1. UART4 host PC10/PC11 uses 115200 8-N-1; USB uses PA11/PA12. The manual's cable maps OBD K-Line pin 7 to project DB9 pin 4, battery pin 16 to DB9 pin 9, and grounds to DB9 pins 1/2. This is that cable's mapping, not a universal DB9 assignment.

The manual reports a roughly 510-ohm pull-up from K to automotive supply, not a series resistor. It says framing/corrupted echo occurred without it and that `55`, `AA`, `FF`, `00`, `F0`, `0F` each echoed unchanged before/after fast init when fitted. Those are manual-reported setup observations.

The exact assembled-board revision, protection circuit/BOM, vehicle model/year/body-controller firmware, installation date/person, and raw scope/logic trace are not established. The later CAN transceiver voltage/probe records concern a different interface and cannot fill K-Line electrical validation gaps. Do not convert manual echo bytes into an oscilloscope-measured waveform or claim qualification across Honda vehicles.

### T4-04 [P1] Why were the layered superloop and protocol boundaries selected?

The implementation supplies a clear resource/task boundary: transport modules buffer bytes; COBS/CRC/codec validates packets; dispatcher enforces ownership/routes commands; services model transactions/protocols; drivers operate UART/GPIO/CAN. A superloop processes these stages, with interrupts handling arrivals/completions. This avoids requiring an RTOS scheduler for the implemented service model while preserving USB/UART command equivalence.

COBS makes zero a delimiter despite arbitrary binary payloads; CRC catches accidental corruption; version/type/sequence/length/status fields support compatibility and asynchronous correlation. The chosen fixed buffers—host RX 1024 and TX 2048 bytes per transport, K-Line RX 512, transaction buffers 256—make resource bounds explicit. These are source properties, not evidence a formal optimization study selected them.

No dated rejection of an RTOS/alternative framing scheme, reviewer feedback, or requester requiring both physical host transports is documented. The architecture/migration notes show USB and UART integration possibilities for Linux/S32G/Orin. Report the implemented boundaries and their direct engineering effect; identify actual personal decision motives only from genuine recollection, not from presumed best practices.

### T4-05 [P1] What host-transport and packet-error coverage was performed?

The firmware accumulates COBS bytes until zero, validates decoded minimum/exact length, maximum 512-byte payload, CRC, and protocol version before dispatch. USB and UART have independent decoder/ring state. The Python skeleton implements matching encode/decode checks. The previous drafting record documents offline serialization examples, not live USB/UART fault injection.

Packet writes are byte-wise into a bounded ring. If full partway through, a prefix may already be queued; many callers ignore the send Boolean. Thus atomic whole-packet retry/recovery is not demonstrated. Decoder protocol-error events remain TODO, although overflow counters and raw bus errors exist. USB busy is retried through staging, but that is not a measured stress-test guarantee.

Current C test definitions target driver/service/timer behavior, not a complete two-transport COBS fuzz campaign. They include K-Line ring overflow and command-context preservation, but do not establish that physical USB/UART split/coalesced input, every embedded-zero/version/CRC error, host disconnect, partial enqueue, or lost completion event was exercised. State implemented rejection/buffering and the available coverage; the physical transport fault matrix remains unestablished.

### T4-06 [P0] Which host implementation was used for completed asynchronous transactions?

The included Python `DeviceClient.request()` returns the matching RESPONSE and discards other packets with a comment requiring a production event queue. It does not establish final success for ACCEPTED operations. The manual references an absent C++ keepalive utility; `Stm32KlineClient` is mentioned in the questions/other-reference context but is not available here as an inspectable implementation. No record identifies either as the paired in-period production host.

A self-contained **illustrative** trace, not a captured run, is:

```text
REQ seq=1 DEVICE_HELLO -> RESP OK, current payload [protocol=1, fw=0.1.2]
REQ seq=2 SESSION_CLAIM -> RESP OK
REQ seq=20 KWP_OPEN_SESSION -> RESP ACCEPTED
EVT seq=20 KWP_SESSION_OPENED -> OK + raw compatible ECU response
REQ seq=21 KWP_REQUEST -> RESP ACCEPTED
EVT seq=21 KWP_RESPONSE -> status + raw response/diagnostic bytes
Periodic SESSION_KEEPALIVE continues independently
KWP_CLOSE_SESSION -> response and CLOSED event; then SESSION_RELEASE
```

An integrating host must queue unrelated events, correlate type/sequence/event ID, distinguish final status from ACCEPTED, and handle timeout separately. Raw K-Line event data has a length prefix; KWP data does not. Exact host/firmware versions actually tested together, and their observed dispatcher behavior, remain unestablished by this repository.

### T4-07 [P1] Were ownership, keepalive and operation timeouts tested together?

Claim or explicit keepalive refreshes a 5000-ms module-owner deadline. Ordinary KWP requests do not. A two-second keepalive period is documented advice, not evidence that the unknown working host maintained that schedule. The available Python skeleton does not provide a background keepalive/event engine; the question's external C++ client's locking/wait behavior cannot be verified here.

Current native C test definitions claim ownership, enter KWP, wait for P3, and exercise release/timeout cleanup so pending TX does not occur after teardown. They also exercise busy/event correlation, close/abort, and counter wrap. Those are simulated operations without a real ECU. No comprehensive physical USB/UART contention, host-death, idle-menu, or maximum-operation-duration table is recorded.

Before the September fix, dropping owner state could leave KWP OPEN or callbacks alive; later ownership could inherit stale protocol state. The fix detaches callbacks, aborts/reset local state, then clears ownership. This explains the failure mechanism but does not establish a measured occurrence frequency. The module lease is distinct from an ECU diagnostic-session timeout; no vehicle keepalive is automatically generated by this lease or the timing patch.

### T4-08 [P1] How were physical initialization, echo and UART timing validated?

The values 25/25-ms fast init, default 10400 baud, and the example 5/100/500-ms interbyte/echo/response settings are visible in source/manual. The manual labels the latter as used in the supported setup, but does not supply a complete calibration procedure, instrument identity, waveform file, or in-period measurement date.

Current 0.1.2 uses a 1-MHz TIM2 counter, computed from the APB clock (with timer-clock doubling when applicable). Compare interrupts drive P4 gaps after USART TX completion and drive fast-init stages. The AF transition occurs around 48 ms and RX resumes around 50 ms; the 2-ms guard is inside high. An IRQ/service launch over roughly 1 ms late fails with TX_ERROR. Arrival timestamps preserve actual RX-byte ordering/gaps even if the loop drains late.

Defined simulation checks assert these timing points, retain 5-ms gaps without superloop execution, compare zero-delay whole-buffer behavior, reject mismatch/late/partial/overflow cases, and preserve framing-error flags. The manual's echo matrix is separate physical-observation evidence. No complete physical all-echo-mode/delayed-final-echo/missing-echo or repeated before/after guard matrix establishes its full hardware robustness. Do not equate timer register configuration or simulated microseconds with a measured loaded-line timing guarantee.

### T4-09 [P1] What vehicle-response variants and KWP limitations were accepted?

The implemented compatibility profile uses `expected_total=response[3]+5`, checksum at `response[3]+4`, and configured open success byte index 4/value C1. It is based on the supplied SDK layout, not a universal decoder for all KWP headers/address modes. KWP response semantics beyond that checksum/open test remain a host responsibility; a checksum-valid negative service response is not automatically interpreted as a failed vehicle action by the generic request service.

Before 0.1.2, completion waited for capacity or the response window; nonempty partial raw data could return OK at timeout. In current KWP echo modes 1/2, a declared-length-complete frame finishes early and checksum is checked; partial/missing data times out under a 20-ms P1/overall bound. Extra bytes are left outside that frame and extend the 55-ms bus-quiet guard. Raw K-Line and KWP mode 0 intentionally retain legacy behavior.

Simulation definitions cover exact boundary, partial/oversize/late frames, valid/invalid gaps, delayed draining, checksum failure, and trailing activity. They do not establish a physical negative/concatenated/delayed response acceptance matrix or why the original author selected a timeout for a particular ECU. Five-baud init, every KWP addressing/header variant, and negotiated OEM timing are not implemented/validated here as general features.

### T4-10 [P0] Which vehicle functions were actually demonstrated, and which were only available request data?

The available manual gives this evidence table; dates and exact firmware/controller pairing are not supplied:

| Function | Checksum-free request / recorded response | What is supported |
|---|---|---|
| Session open | `81 46 F0 81`; sent checksum 38; response `80 F0 46 03 C1 DA 8F E3` | Manual-reported successful session response. |
| Communicate | `80 10 F0 03 21 00 01`; response `80 F0 10 08 61 00 13 00 00 00 00 00 FC` | Manual-reported response. |
| Unlock | `80 10 F0 08 30 05 01 00 00 00 00 00`; response `80 F0 10 02 70 05 F7` | Manual describes successful unlock; independently available vehicle-action video/trace absent. |
| Lock | `80 10 F0 08 30 04 01 00 00 00 00 00` | Legacy request data. The cited recent run did not reach it because ownership expired. |
| Lights on/off/flashing | Names of calibration arrays only | Actual byte arrays and matching physical result are not supplied here. |

No unavailable Tasks 3/5/7 host constant should fill those bytes or prove it targets the same controller. A positive ECU response and an observed physical actuator action are different evidence. The report may describe generic payload transport and the manual-reported examples, but cannot claim all lock/unlock/hazard functions passed or assign an unsupported test date.

### T4-11 [P1] What cleanup, recovery and overlapping-command behavior was exercised?

The current code differentiates user abort (may complete an active operation with INVALID_STATE) from silent teardown reset. Release/lease expiry clears completion callbacks/context before aborting/resetting K-Line and KWP, then drops the owner; timeout emits one owner-timeout event. This prevents a stale completion callback reopening KWP or delivering an old sequence after ownership ends. It resets local module state, not the ECU.

The November timing patch cancels scheduled compare TX and P3 waiting on abort/reset/close paths, preserves last bus activity for the next quiet guard, and rejects a new raw operation before overwriting an active event context. The regression definition starts command sequence 41, rejects sequence 42 as BUSY, and expects completion to remain sequence 41. Other definitions exercise waiting-request cancellation, checksum failures, framing diagnostic payload, and reset/counter wrap.

These are source-defined simulated checks. No exhaustive physical state-by-state teardown experiment across low pulse, TX, echo, response, and host death is recorded. The host still must serialize physical K-Line requests and consume final events; the firmware is not a parallel transaction queue. Whether a particular ECU required ignition/session restart after local teardown is not established and cannot be inferred from local CLOSED state.

### T4-12 [P1] How were later UART fixes verified, and what is their historical build status?

Static history shows the September service referenced a raw-error accessor that was added to the driver/header in November. It does not reveal whether an uncommitted implementation existed on the original machine. No September checkout was built in this review, so report a source-consistency caveat rather than an invented compiler transcript or successful historical build.

The November source comments identify framing error after GPIO-to-AF transition and HAL callback ordering that could erase `ErrorCode` before diagnostic capture. The fixes suspend/guard RX, clear transition-only UART state, capture errors before rearming, and forward raw flags with BUS_ERROR. Framing flag is 04; parity/noise/overrun/DMA/receive-timeout flags are 01/02/08/10/20.

Later native tests define simulated framing/error/cancellation/timing checks, and the manual reports echo success with the physical pull-up. Neither establishes a dated repeated vehicle before/after guard test. The 0.1.2 manual explicitly requests physical bench validation. Describe these as implemented follow-up corrections with available simulation coverage and limited reported hardware observations, not universally proven cures.

### T4-13 [P1] What CAN extension was genuinely in scope and tested?

The K-Line product has a separate basic classic-CAN service: start, stop, send, RX queue, and received-frame events. Its current configuration uses HSI/system/FDCAN values of 16 MHz and nominal BRP 16/TSEG1 1/TSEG2 1, implying about 333.3 kbit/s for that kernel assumption. No physical peer/clock trace proves that rate was used successfully in this module.

FD capability is zero; FD/BRS sends are rejected. CAN configuration/filter commands and device reset return NOT_IMPLEMENTED; error/bus-off reporting/recovery contains TODOs. L-Line input is disabled pending confirmed wiring. This supports a modular extension boundary and basic implemented path, not a completed FD/OBD feature matrix.

The other Task 2 firmware's 80-MHz 500k/2M configuration, binary USB packet format, Flash persistence, and CAN diagnostic reports must not be transferred to this separate product. No handover sign-off confirms recipients understood all limits, but the capability flags, statuses, and integration manual state them. Appropriate wording is “separate classic-CAN extension path with incomplete configuration/FD support.”

### T4-14 [P1] What was the reproducible build, integration and handover procedure?

The checked-in generated Debug makefiles identify GNU Tools for STM32 14.3.rel1 and target Cortex-M4, GNU C11, Thumb/hard-float FPv4, debug O0/g3, HAL/STM32G431 defines, newlib-nano/static linking, linker map and disassembly outputs. Both projects declare Flash128 KiB/RAM32 KiB with minimum heap512/stack1024 bytes. Absolute workstation linker paths mean the project must be imported/regenerated or paths corrected for another checkout.

Integration is explicit: initialize generated GPIO/FDCAN/UART4/USART3/USB, then ProductApp; pump ProductApp in the loop; forward/rearm CDC reception; route UART/FDCAN IRQs through HAL; link a single product callback router. Current timing also initializes TIM2 and forwards TIM2 IRQ to its compare handler. The isolated build script derives production sources from the CubeIDE manifest and writes temporary outputs; it is a provided tool, not a build run in this review.

Exact CubeIDE/CubeMX versions for the flashed August image, source/binary identity, another engineer's clean build/flash/use, and in-period memory/timing measurements are not established. Earlier stored-ELF size calculations remain historical artifact observations, not proof a current 0.1.2 binary was built/flashed or profiled.

### T4-15 [P2] What evidence supports improved portability or reuse beyond the initial setup?

USB and UART feed independent decoders into the same packet/dispatcher/service implementation. KWP commands accept vehicle bytes and timing rather than embedding lock/light application commands. A changed vehicle request can therefore be represented as different host data without changing that command grammar; this is direct source-level flexibility.

The architecture documents S32G/Orin/Linux integration possibilities, and a minimal Python host illustrates the protocol. There is no named physical two-host demonstration, second-vehicle reuse record, multi-platform finished SDK, or recipient feedback quantifying reduced effort.

Use design-scope wording: “The common USB/UART API and separation of physical timing from vehicle-function data support host portability and reuse.” Do not call that demonstrated cross-vehicle interoperability or claim two physical transports were both accepted by a user unless an actual record is added.

## Reconciled validation record

This table is included so the answer document itself preserves the evidence distinctions needed when drafting results.

| Record/version | Included technical result | Boundary |
|---|---|---|
| April–August library/adapter/module commits | Implementations and models described above. | No complete in-period acceptance/test matrix recovered. |
| June CIR artifact, earlier documented read-only inspection | 100,247 complete records, of which 99,532 full 270-byte CIR records; one sequence reset. | Backend identity and transmitted ground truth absent. |
| 2 July `7c813fa` | Developer says 120k frames tested. | Unit, duration, loss method unspecified. |
| 23 November internal CAN diagnostics | Internal format checks, register-derived 80-MHz/500k/2M, volatile restoration. | Does not establish physical transceiver/peer operation. |
| 23 November local feedback investigation | COM6 starts clean; external normal test produces bit0 error/TEC136; TX pin goes low while RX stays high in 29 observed low samples. | Supports local feedback-path problem, not an identified defective component. |
| 23 November probe reports | One transceiver-path result RX_STUCK_HIGH; a distinct pin/feedback probe records PASS; a voltage run is INTERRUPTED. | Separate setups/results; not an aggregate CAN success. |
| 24 November two-node tests | TWO_NODE_PATH_FAILED in both directions; another state test aborts before cases. | No FD/BRS peer-coverage claim from those failures. |
| 27 November unpaced legacy baseline | Error04 during Bosch unlock, unlock false, no CIR. | Later legacy workflow and instrumentation. |
| 27 November paced legacy probe | Unlock/start/stop succeed, no error04, but initially no CIR. | Pacing solved a transport symptom, not all prerequisites. |
| 27 November real-key SysCtrl/capture runs | A ten-second record has 999 authenticated/layout-verified CIR PDUs; three-second restart 295; confirmed FE80 stop and zero recorded firmware errors. | External legacy source named in records; not FB40/FB41 proof, A0/A5 physical validation, maximum throughput, or zero-loss certification. |
| Current native/virtual CAN/TCP/K-Line test definitions | Independent crypto peer, strict error cases, freshness/ACK/control checks, pacing model, and timer/ownership regression coverage. | Source inspected only. No test/build executed here; no fresh pass count. |

## Completeness and reporting rules

All **44 question IDs** are answered: T1-01 through T1-13, T2-01 through T2-16, and T4-01 through T4-15. Answers distinguish current code from historical implementation and observation from simulated-test intent. They include the required mechanisms and values directly; no answer consists only of a file path, line number, or instruction to inspect code.

The remaining unknowns are actual missing evidence: original requester/reviewer/maintainer roles, exact handover acceptance, undocumented test dates/attempts, physical platform matrices, quantitative resource savings, and unavailable external host/vehicle-calibration sources. These are not omitted extraction work. A factual report can state the supported implementation/result and its limit using this document alone.

For final-report prose, retain three separate categories: **internship contribution**, **later implementation/maintenance**, and **later recorded validation**. The existence of a later source correction does not establish that it was present during the internship, and the existence of a test does not establish it passed. This distinction resolves the question file's main version and validation ambiguities without inventing history.


