# Internship technical reference: Tasks 1, 2, and 4

Prepared for Đào Hồng Minh on 14 November 2026; reviewed and updated **7 December 2026**. This is a detailed evidence and writing reference for the full internship report, rather than a finished submission. It consolidates the relevant code, manuals, prototypes, and Git history so the technical account can be written from this document.

**Standalone use:** all code-derived facts needed to explain the selected tasks are included in the body: purpose, original-system context, architecture, algorithms, data representations, configuration, execution flow, error handling, build/integration approach, development history, results, and limitations. Source paths are provenance, not instructions to retrieve missing explanations. Literal credentials and entire generated/vendor sources are unnecessary for writing the report and are not reproduced.

**Navigation:** [report-section guide](#report-guide) · [Task 1](#task-1) · [Task 2](#task-2) · [Task 4](#task-4) · [results and claims](#results) · [engineering lessons](#lessons) · [all commits](#history) · [provenance labels](#source-index) · [coverage audit](#coverage-audit) · [current revision and recorded results](#current-revision).

**Version reading rule:** in-period history and the 14 November baseline remain useful report material. Statements explicitly labeled historical must not be treated as current behavior. The version corrections in the task sections and the complete current implementation/validation account in Section 12 supersede the baseline where behavior changed. `Answers_Tasks_1_2_4.md` separately answers all 44 clarification questions with the relevant details embedded; neither document requires a code lookup.

## 1. Scope, evidence, and reporting boundaries

### 1.1 Scope agreed for this draft

This document covers **Tasks 1, 2, and 4 only**, as confirmed during preparation. Tasks 8 and 9 are outside scope. Radar capture applications appear under Task 2 because they exercise the CAN adapter; this does not attribute the separate labeling GUI, machine-learning work, or complete radar-processing service to Task 2.

The task definitions in `Internship Evaluation.docx` are:

| Task | Evaluation scope | Purpose supplied by the intern |
|---|---|---|
| 1 | Model and prototype a Python-accessible C++ library for automotive SecOC key exchange, using OpenSSL ECDH and AES-128-CBC, with Python handling UDS over ISO-TP/CAN. | Make the team's hardware security setup convenient and repeatable so engineers can reach and test core product features faster. |
| 2 | Develop an STM32G431 USB-to-CAN FD adapter, SLCAN and binary host protocols, Flash-persistent runtime configuration, and a TCP broker for capture applications. | Reduce dependence on limited Vector tool resources for the CAN communication needed during product development and testing. |
| 4 | Develop STM32 K-Line/KWP diagnostic firmware with USB CDC and UART host interfaces, COBS framing, and CRC-16 integrity checks. | Replace an older transparent K-Line/OBD hardware interface with a programmable, configurable, layered module that can grow to support other available interfaces. |

For Task 1, “bypass” is best expressed in the report as **removing repetitive manual security setup from the engineer's test workflow**. The implementation still sends the diagnostic security-access requests, signs the challenge, performs key agreement, and delivers encrypted key material. The code does not demonstrate removal of the ECU's security checks.

For Task 2, the optimization concerns access to development resources and a reusable communication path. No purchasing records, exact license model, financial savings, or measured replacement coverage for Vector applications are present here. Describe reduced reliance on the licensed toolchain for these CAN workflows, without claiming the adapter replaces every Vector capability.

For Task 4, “standalone” means that the module executes timing-sensitive communication and protocol services in its own firmware behind a device API. It still requires a host application to choose vehicle functions and issue commands. The repository supports a product-oriented prototype, not a claim of a fully qualified commercial diagnostic product.

### 1.2 Snapshot and dates

- Repository inspected: `Bosch_Internship_DaoHongMinh`.
- Original Git snapshot: `99a14e084de33103179c4c3f6fcfb76612e0d503` on `main`.
- Current reviewed tracked snapshot: `517bda3402ebd4005e429b913ec12124d5030f5b`, with relevant present uncommitted documents, tests, and diagnostic records distinguished from committed source.
- All **41 commits reachable through local Git refs** are inventoried in Section 9, including three added since the original 38-commit review. This does not establish that every remote, deleted, or unpushed branch exists locally.
- Evaluation internship period: **2 April–28 August 2026**.
- Last tracked firmware introduction within that period: `db60f75`, **7 August 2026**.
- Later maintenance includes `55b9956` (20 September), `99a14e0` (14 November), `e68565f` (23 November), and `0d9a010`/`517bda3` (25 November). The 23–27 November diagnostic records are also later evidence. None should be attributed to the April–August internship period without an independent in-period record.

The working directory already contained uncommitted changes, including generated/vendor/build outputs, moved instructions, diagnostic tools/tests/reports, and the internship/question documents. The K-Line manual that was untracked during the initial review is now tracked by the 23 November commit. This draft uses present documents but does not treat their presence as proof of in-period delivery. Only the technical-reference and separate answer Markdown documents were edited in the 7 December review.

### 1.3 Evidence vocabulary

| Label used here | Meaning |
|---|---|
| **Implemented** | Behavior is visible in the reviewed source. It is not automatically a hardware validation claim. |
| **History evidence** | A dated commit or diff records the change. Commit dates establish when the work was recorded, not necessarily when every line was written or tested. |
| **Manual-reported** | A local manual describes an observation or test, but the underlying measurement log is not available here. |
| **Artifact-inspected** | A stored file was read and its content counted or checked during preparation. |
| **Interpretation** | Engineering rationale inferred from the code and the user's purpose; use as a reasoned explanation, not a quotation of an undocumented conversation. |
| **Proposed / incomplete** | An extension point, TODO, skeleton, or missing validation; not a completed feature. |

No vehicle, CAN adapter, ECU, or STM32 board was operated for this review. No firmware was flashed or rebuilt. Existing hardware tests were not rerun. Verification consisted of source/history inspection, document extraction, read-only parsing of the saved capture and ELF artifacts, and offline CRC/packet-format checks without opening a serial connection.

The preceding preparation record includes earlier read-only artifact/format work. **On 7 December, no project code, test, simulator, native library, build, or hardware utility was run.** Only searches, document edits, and read-only examination of source/history/stored records were used. A newly present test is reported as defined coverage, not a verified pass.

<a id="report-guide"></a>

## 2. How to use this material in the report's existing sections

`Internship_report.docx` contains a report structure and informal writing guidance. Its central instruction is to explain the situation, the basis for engineering decisions, and how problems were resolved. This draft follows that requirement rather than producing only a list of files or technologies.

| Existing report section | Information to extract from this reference |
|---|---|
| Introduction | Present the common aim: making embedded feature development easier through security automation, accessible CAN communication, and a reusable diagnostic module. State the selected scope and expected learning outcomes. |
| Overview of the Host Organization / Background | Use the provided team context: automotive embedded features and an anchor device, with testing dependent on vehicle communication and security setup. Broader corporate facts should come from approved organizational sources; this repository does not verify them. |
| Motivation | Explain applying CS skills in modular design, interfaces, state machines, and concurrency to unfamiliar physical buses and firmware. Personal motivations remain the author's own account. |
| Workplace Challenges and Problems Identified | Repetitive security prerequisites; constrained access to Vector resources; single-owner serial ports; receive-consumer contention; physical timing and UART errors; an older interface that exposed raw K-Line communication to the host. |
| Technologies, Instruments, Tools and Applications Utilized | Use Section 3 for the technology map, then introduce each technology where it solves an actual problem. |
| Internship Tasks and Responsibilities | Use Sections 4–6 as the main technical account. Describe each task through problem → requirements → architecture → implementation → validation → limitations. |
| Organizational Communication and Teamwork | Use concrete handoff artifacts and interface contracts. Sprint ceremonies, mentor instructions, demos, and reviews need personal recollection or other records; commits alone do not establish those events. |
| Result Achieved and Professional Skills Developed | Use Section 7's deliverables, evidence limits, and skill examples. Avoid inventing percentage improvements or time saved. |
| Lessons Learns and Personal Evaluation | Use the specific design/debugging lessons in Section 8. Distinguish a supported engineering observation from a personal feeling or assessment. |

The technical narrative can be shortened for the final report while retaining this document as the detailed appendix/reference. A useful paragraph pattern is: **what prevented the team from doing its work, what abstraction or mechanism was introduced, why that boundary was chosen, and what evidence shows the resulting behavior**.

## 3. Shared technical setting and terminology

### 3.1 Relationship between the three tasks

```mermaid
flowchart LR
    A[Engineer testing product features] --> B[Task 1: security setup library]
    B --> C[Python UDS and ISO-TP transport]
    C --> D[CAN interface]
    E[Task 2: STM32 USB-to-CAN FD adapter] --> D
    F[Capture / logger / viewer applications] --> G[Task 2: shared TCP broker]
    G --> E
    D --> H[Anchor / automotive development hardware]
    A --> I[Host diagnostic application]
    I --> J[Task 4: framed USB or UART API]
    J --> K[STM32 K-Line / KWP services]
    K --> L[Vehicle diagnostic interface]
```

This diagram shows the common engineering relationships. In the original baseline, the CIR trigger used an independent Python unlock helper rather than the native key-exchange package. Current source adds a concrete Task 1/Task 2 integration: a separate one-shot provisioning client calls the native library over the broker and saves the original bundle; the acquisition client reads that handoff and does not provision again. Task 4 remains a separate module. This is implemented integration, not proof that all three formed one physically validated application during the internship.

### 3.2 Technology map

| Technology | Role in the inspected work |
|---|---|
| C++17 | Task 1 exchange service, native API, OpenSSL integration, compiled library. |
| C / STM32 HAL | Task 2 adapter firmware and Task 4 product services and drivers. |
| Python | Native-library wrapper, diagnostic orchestration, CAN transports, runtime configuration, broker, capture and plotting. |
| OpenSSL | P-256 ECDSA/ECDH, SHA-256, AES-128-CBC through bundled helper functions. |
| `ctypes` / C ABI | Final Task 1 Python-to-native boundary. Earlier arithmetic experiments also explored the Python C API and `pybind11`. |
| CMake / setuptools | Native build, library linkage, and Python package distribution. |
| CAN / CAN FD / BRS | Physical-network communication with classic frames and up to 64-byte FD frames; different nominal and data bit timing. |
| UDS | Diagnostic sessions, security access, routine control, and radar configuration requests. |
| ISO-TP | Segmentation/reassembly of diagnostic or CIR payloads larger than one CAN frame. |
| USB CDC | Native USB virtual serial connection to both STM32 firmware projects. Its host line-coding value is distinct from physical CAN or K-Line bitrates. |
| SLCAN | Earlier ASCII CAN bridge and runtime configuration experiments; retained as a historical design. |
| Binary framing / CRC | Compact Task 2 USB framing and a separate Task 4 COBS device protocol. These protocols are not interchangeable. |
| TCP / queues / threads | Share one serial adapter among multiple host applications while separating receiving, sending, and client delivery. |
| NumPy / Matplotlib | Interpret captured complex CIR samples and display tap magnitude/phase over time. |
| K-Line / KWP | Task 4 physical diagnostic link and higher-level session/request handling. |
| STM32CubeMX / STM32CubeIDE / SWD | Pin/clock/peripheral setup, generated HAL project integration, firmware build/debug workflow. |

### 3.3 Concepts that must remain distinct

1. **Security access versus SecOC key provisioning:** signing a UDS seed authorizes the diagnostic workflow; ECDH and AES then establish/deliver key material. This is not a complete implementation of every SecOC freshness, verification, or secure-message function.
2. **CAN frames versus ISO-TP payloads:** the final broker distributes CAN frames. A CIR application reassembles many such frames into a larger payload. A count of complete CIR payloads is not a count of raw CAN frames.
3. **USB virtual COM settings versus bus timing:** `COM3 @ 115200` identifies the host's CDC serial API configuration; CAN timing is configured separately in FDCAN. In Task 4, the 115200 host UART and 10400 K-Line UART are physically separate peripherals.
4. **Host ownership versus ECU session:** Task 4 host ownership arbitrates USB/UART access to the module. A KWP diagnostic session is a different state machine on the vehicle side.
5. **The TCP broker versus KUKSA:** some history refers to a “databroker” structure. The final Task 2 `COM_owner.py` is a local custom CAN-frame TCP broker; it is not an implementation of KUKSA/VSS or a gRPC service.

### 3.4 Terminology for explaining the work without another reference

| Term | Meaning needed for this report |
|---|---|
| ECU / anchor | An automotive electronic control unit; the anchor is the team's target device participating in the diagnostic/security and radar workflows described here. |
| SecOC | Secure Onboard Communication. In this task the implemented scope is the setup and distribution of key material used by the team's secured communication workflow, not an entire SecOC stack. |
| ECDSA | Elliptic Curve Digital Signature Algorithm; used to sign the diagnostic seed with the configured factory private scalar. |
| ECDH | Elliptic Curve Diffie–Hellman; the successful native path combines a local private scalar and peer public point to obtain shared secret material. |
| SHA-256 | Hash producing 32 bytes; the exchange takes its first 16 bytes to obtain the AES encryption key. |
| AES-CBC / AES-CMAC | CBC is the block-encryption mode used to encrypt the distributed key material. CMAC is the authentication-code construction used by the separate Python cyclic-message helpers. They are different operations. |
| IV | Initialization vector: the 16-byte CBC input configured for the exchange. It is distinct from both the signing key and the material being delivered. |
| UDS / SID / NRC | Unified Diagnostic Services; Service Identifier selects a diagnostic operation; Negative Response Code explains a negative/pending result. A positive SID is normally the request SID plus `0x40` in this implemented exchange. |
| DID / routine ID | Data Identifier, used by the radar WriteData request; routine identifiers select the public-key and encrypted-delivery operations. |
| ISO-TP / CAN TP / PCI | The transport that segments a diagnostic payload across CAN frames; Protocol Control Information identifies single, first, consecutive, or flow-control frames. |
| SF / FF / CF / FC | Single Frame, First Frame, Consecutive Frame, FlowControl. These are transport-frame types, not radar-record types. |
| CAN FD / BRS / DLC | CAN with Flexible Data-rate; Bit Rate Switch selects the configured data-phase timing for a frame; Data Length Code represents supported frame lengths and is nonlinear above eight bytes. |
| FDCAN / FIFO | STM32's CAN peripheral used here; First-In, First-Out hardware/software queues hold traffic awaiting processing. |
| CDC / UART / 8-N-1 | USB Communications Device Class serial interface; Universal Asynchronous Receiver/Transmitter; eight data bits, no parity, one stop bit. A native USB CDC port is not the same physical link as a UART. |
| COBS / CRC | Consistent Overhead Byte Stuffing creates delimiter-safe packet bytes; Cyclic Redundancy Check detects accidental corruption. Neither authenticates a host or encrypts a packet. |
| ABI / opaque handle | Application Binary Interface specifies the compiled calling boundary; an opaque handle refers to a native instance without exposing its C++ layout to Python. |
| HAL / ISR / superloop | Hardware Abstraction Layer; interrupt service routine; repeatedly executed main-loop processing that advances nonblocking services. |
| TSEG / SJW / TDC | CAN time segments; Synchronization Jump Width; Transmitter Delay Compensation. The project-specific values and formulas are supplied in Section 5.5. |
| CIR / PCR / PCI samples | Channel Impulse Response; this viewer's real and imaginary preamble-CIR arrays. Here `PCI` names the imaginary samples, whereas in ISO-TP it names protocol-control information; context matters. |
| K-Line / KWP | The physical diagnostic communication line and the Keyword Protocol session/request behavior implemented above its UART driver. |
| VSS / KUKSA | Vehicle Signal Specification paths and the vehicle-data-broker API represented in the original-system diagrams. These explain the extracted library's original dependencies, not the final local TCP broker protocol. |

### 3.5 Embedded build and memory model shared by Tasks 2 and 4

Both checked-in STM32 Debug makefile sets identify GNU Tools for STM32 `14.3.rel1` and compile for Cortex-M4 using `arm-none-eabi-gcc`, GNU C11, Thumb instructions, the `fpv4-sp-d16` floating-point unit, and the hard-float ABI. Debug options include `-O0`, `-g3`, `-Wall`, separate function/data sections, and stack-usage/cyclomatic-complexity outputs. Defines include `DEBUG`, `USE_HAL_DRIVER`, and `STM32G431xx`.

Linking uses the project linker script, newlib-nano/no-system-call specifications, static libraries, garbage collection of unused sections, and a map-file output. Build outputs include an ELF, map, disassembly listing, and size-report command. These describe the checked-in debug build configuration; no claim is made that release optimizations or timing were benchmarked.

Both linker scripts declare Flash at `0x08000000` with 128 KiB and RAM at `0x20000000` with 32 KiB. Their minimum heap/stack reservations are `0x200`/`0x400` bytes, respectively. Those are linker reservations, not measured maximum runtime usage. Task 2 additionally stores settings in its computed final Flash page; the linker does not explicitly exclude that page from program placement.

Generated makefiles contain absolute workstation-specific linker paths, including an older location in the CAN project. Re-importing/regenerating through CubeIDE or correcting the build path is needed for a different checkout. The build approach is therefore reproducible as a project configuration, not demonstrated as a fully relocatable makefile-only release.

<a id="task-1"></a>

## 4. Task 1 — Python-accessible C++ security setup library

### 4.1 Problem and intended outcome

The team's real-hardware tests needed to pass through diagnostic session setup, security access, public-key exchange, and encrypted key delivery before the engineer could focus on the feature being tested. Repeating that sequence manually or embedding it separately in every test script would duplicate protocol logic and make failures difficult to compare.

The deliverable packages those prerequisites as a reusable native service accessible from Python. The engineer supplies security material and a transport, starts the exchange, advances the service, and inspects completion or failure. Python remains convenient for test orchestration and CAN adapter selection, while C++ owns exchange sequencing and calls OpenSSL-backed cryptographic helpers.

**Report-ready account:** “I developed a Python-accessible C++ prototype that automated the security initialization required before testing the team's automotive features on hardware. The library encapsulated the diagnostic state machine and cryptographic operations, while Python provided the CAN/ISO-TP transport and test orchestration. This reduced the amount of protocol-specific setup that each test script had to reproduce.” The reduction in duplicated setup is supported by the architecture; a numerical speedup was not measured in the available evidence.

### 4.2 Development progression and prototypes

| Stage | Evidence | Technical meaning |
|---|---|---|
| Basic cryptographic model | `f023253`, 7 April | Python `Master` and `Anchor` classes explored P-256 ECDH, SHA-256 truncation, generated symmetric material, and AES-CBC encryption/decryption. This early model used PEM public-key serialization and PKCS#7 padding. |
| Existing-system modeling | 8–17 April commits and present `SDV_diagrams/*.puml` | Class, activity, sequence, state-machine, CAN TP, crypto, and message-handler diagrams documented dependencies and data flow. |
| Language-binding experiments | `53a2a46`, `1110af0`, `3cb297d` | C Python-extension experiments were followed by a small `pybind11` arithmetic module in `cpplib`; these demonstrate learning the native/Python boundary. They are not additional key-exchange products. |
| Library boundary design | `ad9d270`, `56f7132`, `98364f1` | Diagrams evolved from a caller-driven request/response loop to a callback-based service that could use Python CAN communication. |
| Library and automation package | `284098c`, 24 April | Native service, C ABI, `ctypes` wrapper, bundled crypto/logger helpers, mock/example code, real-bus test script, and higher-level anchor client were added. |
| Hardware transport experimentation | June changes to `libtest/sender.py` | CAN sending experiments later moved through serial/broker approaches while retaining Vector-based comparisons. These overlap with Task 2 and should not be counted as another library implementation. |

The initial cryptographic model and final native workflow have different data formats. The final exchange sends raw 64-byte EC public coordinates and encrypts block-aligned key material with CBC padding disabled. Do not describe the original PEM/PKCS#7 demonstration as the final hardware protocol.

### 4.3 What the diagrams establish

The broader diagrams show why extracting a standalone service was useful. The modeled SDV key-exchange system depended on service state, configuration, CAN TP, cryptography, thread/queue infrastructure, logging, message handlers, and a vehicle-data-broker communication path. Activity diagrams distinguish ordinary signal values from raw CAN TP PDU data. The sequence diagram records diagnostic setup followed by ECDSA unlock, ECDH exchange, hashing, and encrypted delivery.

The standalone library avoids requiring the entire modeled SDV runtime for a test. It keeps the exchange core and connects it to a caller-provided transport. This is an interpretation supported by the smaller dependency graph and implementation.

The diagrams are design/history evidence, not exact API documentation. For example, `revised_sequence.puml` sketches a single blocking run and callbacks containing CAN identifiers, whereas the implemented API exposes `start()`/`step()` and callbacks carrying complete diagnostic payload bytes. The transport layer supplies CAN IDs and ISO-TP behavior outside the native core.

The original modeled communication chain is preserved here so the rationale does not depend on opening the diagrams later:

```text
KeyExchange service builds UDS bytes
  -> UdsRequest / CanTP PDU containing data, length, broker address, and frame paths
  -> request bytes represented through path/value maps of uint64 signal values
  -> CAN TP single-/multi-frame processing and CanIf transmission
  -> private vehicle-data-broker request paths
  -> CAN provider maps those signal values to physical CAN traffic
  -> anchor processes and returns a diagnostic response
  -> CAN provider publishes response paths
  -> CanIf fetches signal values and reconstructs transport-frame bytes
  -> CAN TP reassembles UDS response bytes
  -> key-exchange state machine advances
  -> public broker status paths report current exchange status and anchor index
```

The diagrams name request/response path families such as `Vehicle.Body.PK.TesterPhysicalReqAnchor2_Frame1` and `Vehicle.Body.PK.TesterPhysicalResAnchor2_Frame1`, with examples extending through `Frame8`. They name public status paths `Vehicle.Body.PK.KeyExchangeStatusAnchor` and `Vehicle.Body.PK.KeyExchangeAnchorIdx`. These are modeled signal paths; they are not literal paths used by the standalone Python callback transport.

The broader `Service` model supplies start/stop/init and connection checks. `MsgHandler` supplies generic get/set/feed operations, typed extraction from variant-valued signal maps, key-exchange status updates, and cyclic network-management/system-control/time-sync activities. CAN TP helpers manage first/consecutive frames, subscribed receive queues, flow control, and clearing request/response buffers. A thread pool, atomic stop/running flags, queues, logging, and configuration complete the original dependency graph.

The outer modeled state machine can progress through anchors 2–5 and contains a 500-ms anchor-delay constant, retry bookkeeping, stop/reset handling, and ranging-related state. The implemented standalone core is one exchange instance with caller-supplied routing; it does not reproduce that complete multi-anchor/ranging supervisor. The extraction therefore concentrates on the reusable prerequisite sequence and leaves broader coordination in the caller.

### 4.4 Final architecture and responsibility boundaries

```text
Python test / AnchorKeyExchangeClient
  ├─ CAN bus selection and timing
  ├─ ISO-TP segmentation/reassembly
  ├─ optional network-management wakeup
  └─ keyexchange.KeyExchange (Python wrapper)
        └─ ctypes / exported C ABI / opaque handle
              └─ KeyExchangeService (C++ state machine)
                    ├─ UDS request construction and response progression
                    ├─ ECDSA / ECDH / SHA-256 helpers
                    └─ AES-128-CBC key-material encryption
```

| Component | Implemented responsibility |
|---|---|
| `KeyExchange_Service.hpp/.cpp` | Configuration material, exchange state and step, UDS construction, response polling, crypto sequencing, and diagnostic snapshots. |
| `KeyExchange_Interface.h/.cpp` | `extern "C"` exports, opaque `void*` handle, lifecycle, callbacks, setters, state getters, and copying variable-length output. |
| `keyexchange/_native.py` | Locate/load native library, bind argument/result types, convert bytes, retain callback references, expose Python enums/properties, manage destruction and exceptions. |
| `third_party/cryptography` | OpenSSL-backed EC, SHA-256, and AES helpers included in the library build. Their location and use support describing integration/reuse; the repository alone does not prove original authorship of every helper. |
| `libtest/test.py` | Hardware-oriented orchestration, project CAN timing, wakeup thread, ISO-TP callbacks, and exchange diagnostics. |
| `libtest/libtestlib/src/anchor_keyexchange/client.py` | Higher-level configuration, anchor addressing, key generation, run deadline, and output-file handling. |
| `BasicCanPractice` | Small send/receive and UDP multicast request/reply exercises used to understand communication behavior. |
| `cpplib`, `testlib` | Binding/wrapper experiments and dummy classes, consolidated as preparatory work. |

The opaque-handle interface allows native state to remain private and avoids exposing C++ classes directly through the Python boundary. Each handle owns its own `KeyExchangeService` and callbacks. There is also a mutex-protected global callback fallback. That mutex protects global callback access; it does not make arbitrary concurrent operations on one exchange handle safe.

### 4.5 Public API and lifecycle

The native API provides create/destroy; set anchor index, factory private key, SecOC material, IV, and no-response limit; set/clear callbacks; start/step/reset; state/step queries; and getters for encrypted material, last request, last response, and last error.

The Python package exports `KeyExchange`, `KeyExchangeError`, `RunState`, `Step`, `TickResult`, and `find_library_path`. The normal lifecycle is:

```python
# Structural usage example; approved test material and a transport are supplied externally.
from keyexchange import KeyExchange

with KeyExchange(anchor_idx=anchor_id) as exchange:
    exchange.set_callbacks(send_uds_payload, receive_uds_payload)
    exchange.set_factory_private_key(factory_private_key_32_bytes)
    exchange.set_secoc_key(operational_bundle_96_bytes)
    exchange.set_iv(iv_16_bytes)
    exchange.start()
    while not exchange.is_complete and not exchange.is_failed:
        exchange.step()
    # Inspect state, current_step, last_request, last_response, and last_error.
```

This is an interface illustration, not a timed production loop. The caller must supply deadline/pacing behavior appropriate to its transport. The real orchestration code adds a monotonic deadline and sleeps between steps.

The wrapper keeps strong references to both `CFUNCTYPE` callback objects. Send copies native input to Python `bytes`; current receive copies only a complete payload that fits the native buffer and rejects oversize data. The old wrapper capped/truncated instead. Context management and `close()` free the handle, and use after closing raises an error.

Library lookup accepts an explicit path, the `KEYEXCHANGE_DLL` environment variable, or candidate filenames in package/current directories. Windows dependency search includes the library directory, package directories, and an MSYS2 UCRT64 binary directory if present. The current package contains a Windows DLL, static archives, and an import library. Packaging logic recognizes Windows, Linux, and macOS filenames; that alone does not prove validated builds on all three platforms.

### 4.6 Exchange state machine and diagnostic payloads

Top-level states are `IDLE`, `RUNNING`, `COMPLETE`, and `FAILED`. The detailed steps are:

```text
IDLE
  -> DEFAULT_SESSION
  -> EXTENDED_SESSION
  -> REQUEST_SEED
  -> SECURITY_UNLOCK
  -> PUBLIC_KEY_EXCHANGE
  -> DELIVER_ENCRYPTED_KEY
  -> FINAL_DEFAULT_SESSION  [added 25 November; numeric step 9]
  -> COMPLETE
Any detected unrecoverable error -> FAILED
```

Each active step separates request sending from response polling using `mWaitingResponse`. Thus repeated calls do not resend a request simply because its response has not yet arrived.

| Step | UDS payload sent by the core | Expected response / subsequent action |
|---|---|---|
| Default session | `10 01` | Positive SID `50`; advance. |
| Extended session | `10 03` | Positive SID `50`; advance. |
| Seed request | `27 65` | Positive SID `67`; extract seed after the first two bytes and generate an ECDSA signature. |
| Security unlock | `27 66` + 64-byte signature | Positive SID `67`; generate the master's ephemeral ECDH key pair. |
| Public-key exchange | `31 01 FB 40` + 64-byte master public key | Positive SID `71`, with at least 68 bytes total; take the anchor's 64-byte public key from offset 4. Derive the encryption key and encrypt SecOC material. |
| Encrypted delivery | `31 01 FB 41` + ciphertext | Current code requires matching `71 01 FB 41`, length 4 or 36; verify optional bundle hash, then finalize. Original code completed here. |
| Final default session | `10 01` | Current code requires matching `50 01`, then marks COMPLETE. Added 25 November. |

The native callbacks transfer **UDS payloads**, not raw CAN frames. Although the C typedefs are named `SendCanFunc` and `RecvCanFunc`, ISO-TP headers and CAN identifiers are handled by Python.

The original positive-response helper primarily checked SID+40. **Current code instead matches the requested session/security subfunction or complete routine prefix**, requires default/extended-session responses of two or six bytes, a two-byte unlock acknowledgment, exactly 68 bytes for FB40, and four or 36 bytes for FB41. A 36-byte FB41 response must contain the expected SHA-256 of the original bundle. These strict checks were added 25 November and must not be claimed for the April implementation.

### 4.7 Cryptographic processing and representations

The exchange uses P-256 (`prime256v1` / `secp256r1`). There are three distinct keys/materials to explain:

1. **Factory signing private key:** the signing helper expects a 32-byte private scalar. It signs the received seed using ECDSA with SHA-256. OpenSSL's DER signature is decoded into integers `r` and `s`, each zero-padded to 32 bytes, then concatenated into the 64-byte `r || s` format expected by the diagnostic exchange.
2. **Ephemeral ECDH pair:** generation produces a 96-byte blob: 64 bytes of raw public coordinates followed by 32 bytes of private scalar. The public point's standard uncompressed `04` prefix is omitted on the wire and restored where the helper constructs an EC public point for OpenSSL.
3. **SecOC key material to distribute:** supplied by the caller; the automation client generates 96 random bytes. This is the material encrypted for delivery, not the 16-byte AES key derived from ECDH.

For valid keys, the intended derivation is:

```text
Z = ECDH(master_private_scalar, anchor_public_point)
digest = SHA256(Z)
AES_key = digest[0:16]
ciphertext = AES-128-CBC(AES_key, IV, SecOC_material), padding disabled
```

The original service accepted any nonempty multiple-of-16 material. Current `Start()` requires exactly a **32-byte signing scalar, 96-byte operational bundle, and 16-byte IV**, and encryption must produce exactly 96 bytes. The higher-level client's default IV is sixteen zero bytes. The IV is not sent in FB41; peer compatibility requires its configured value. These are protocol/profile choices, not a newly invented or formally assessed cryptographic protocol.

**Historical limitation and implemented correction:** the original helper substituted SHA-256(public/private bytes), or fixed bytes, when ECDH failed; it was not separated by a hardware/simulation switch. Thus original state-machine completion did not prove genuine agreement. **`517bda3` removes that fallback:** current code requires the exact point/scalar sizes, validates the peer point through OpenSSL, and returns failure unless genuine ECDH yields 32 bytes. Independent simulated-peer test definitions decrypt and compare the delivered bundle. This is stronger implementation/test coverage, but physical in-period peer verification and production security qualification remain unestablished.

### 4.8 Python ISO-TP transport and hardware orchestration

The high-level client's `BusConfig` defaults to Vector channel 0, CAN FD enabled, 500 kbit/s nominal and 2 Mbit/s data bitrate. Its arbitration timing uses SJW 16, TSEG1 63, TSEG2 16; data timing uses SJW 8, TSEG1 31, TSEG2 8. These same project values recur in Task 2.

`UdsConfig` derives diagnostic IDs from an anchor ID in `0..15`:

```text
tester -> anchor: 0x700 + anchor_id
anchor -> tester: 0x720 + anchor_id
example anchor 8: TX 0x708, RX 0x728
padding byte: 0x55
```

The small custom `IsoTpCanTransport` implementation uses classic 8-byte CAN data frames for these UDS transfers even though the bus is opened with FD support:

- A payload up to 7 bytes is sent as a single frame with a one-byte length/PCI header.
- Longer payloads use a 12-bit total length, six initial payload bytes, then seven bytes per consecutive frame.
- The sender waits for a flow-control frame and accepts Continue To Send. Consecutive-frame sequence numbers wrap modulo 16.
- Receive processing filters by response CAN ID, accepts normal and escape-length single frames, reconstructs multi-frame payloads, checks consecutive-frame sequence numbers, sends `30 00 00` flow control, and trims padding to the declared length.
- Payloads exceeding the simple 12-bit length scheme are rejected.

This is a purpose-specific transport, not a demonstrated complete ISO-TP implementation: the client does not fully honor the peer's block size and STmin during multi-frame sending. It should not be described as standards conformance testing.

The hardware-oriented `libtest/test.py` additionally runs periodic network management. It sends extended CAN ID `0x14003800` with eight bytes `01 00 FF FF FF FF FF FF` every 100 ms, with a configured wakeup lead time of 300 ms before exchange. That wakeup belongs to test orchestration; it is not implemented inside the C++ exchange service.

### 4.9 Timeout, pending-response, and retry behavior

| Mechanism | Actual behavior and implication |
|---|---|
| Native no-response counter | Default limit 200 polls. A configured limit of zero disables the limit. Failure occurs after the count exceeds the configured value. This measures polling iterations, not a fixed duration. |
| UDS `7F <SID> 78` | Treated as response pending. The old public-key branch omitted poll counting for that response; current code includes it and an overall monotonic deadline. |
| Security delay NRC `0x37` | Seed and unlock steps clear the waiting flag and defer resending that same step by 1000 ms using `steady_clock`. |
| Callback failure | Current send result must equal the full request length; negative/zero/partial acceptance fails. RX lengths outside 0..1024 fail. Python stores callback exceptions and raises them after the native call; oversize Python RX is rejected rather than truncated. These checks supersede the original permissive boundary. |
| Current native deadline | Default 30 seconds, configured by `set_timeout_ms()`, starts in `Start()` and is checked before active steps. Callbacks still need bounded waits; the integrated adapter uses 50-ms RX slices and remaining-time clipping. |
| Higher-level deadline | `AnchorKeyExchangeConfig` defaults to a 10-second overall deadline; `UdsConfig` has a 30-second transport timeout and 10-ms receive poll slices. The deadline is checked between native steps, so a blocking callback can overrun it. |
| Diagnostic observability | Last request, last response, step, state, and error string are retained for identifying where setup failed. |

The exact API results are `OK=0`, `PENDING=1`, `COMPLETE=2`, `FAILED=-1`, `BAD_ARGUMENT=-2`, `NOT_CONFIGURED=-3`, `CAN_CALLBACK_MISSING=-4`. Run states are `IDLE=0`, `RUNNING=1`, `COMPLETE=2`, `FAILED=3`. Original steps0–8 retain their values; final-default is appended as9. Python raises `KeyExchangeError` for negative results rather than normally returning `TickResult.FAILED`.

Configuration setters copy supplied material and reject null/empty inputs. Current `Start()` enforces scalar32/bundle96/IV16 before beginning. The core uses a 1024-byte receive scratch buffer. Negative receive result means failure, zero means no payload yet, and a positive result is the complete UDS payload size; current wrapper rejects an oversize result instead of silently truncating. The earlier example clients retain their own outer timing behavior, while the current broker adapter supplies bounded callbacks and configures the native deadline explicitly.

Variable-length output getters use a two-call contract: call with a null destination to obtain the required length, allocate that much storage, then call again to copy. A nonnull undersized destination receives at most its supplied capacity. This is how the wrapper retrieves encrypted material and last-request/last-response snapshots without exposing `std::vector` across the ABI. The last-error getter returns a native string pointer, converted by Python to text.

Per-instance callbacks take precedence; an unset send or receive callback may fall back independently to the globally registered C callback. The Python object binds the per-instance API. Setting an index does not open a bus, and calling `start()` does not launch a worker thread: progress happens when the caller invokes `step()` and its callbacks.

The retained failure messages distinguish missing material, invalid IV/block size, send/receive callback failure, empty requests, no-response-limit exhaustion, unexpected responses at individual stages, short seed/public-key responses, signature generation, ephemeral key generation, shared-secret/hash derivation, and CBC encryption failure. These make “the setup failed” reportable as a stage-specific diagnostic result rather than a single undifferentiated Boolean.

`Reset()` clears progress and intermediate exchange data but retains configured input material for another run. `Start()` verifies material, clears prior results, and begins at the default-session step. Stored `anchor_idx` is exposed by the service, while actual CAN addressing in the high-level client is derived in Python; do not imply that setting the native anchor index alone routes traffic.

### 4.10 High-level package behavior

`AnchorKeyExchangeClient.from_json()` reads `anchor_id`, `channel`, and `interface`. It validates the anchor range and chooses an output path such as `secoc_key_anchor_8.txt`. The exchange runner generates fresh 96-byte material with Python `secrets`, registers ISO-TP callbacks, configures native inputs, starts/steps the exchange, and writes the generated plaintext material as hexadecimal only after successful completion. The result object records completion, material/path, final step, and the last request/response.

The complete minimal JSON shape is `{"anchor_id": 8, "channel": 0, "interface": "vector"}`. Optional factory-call controls are verbosity, overall timeout (10 seconds by default), settle delay (0 by default), and an output path. The underlying result fields are `completed`, `secoc_key`, `secoc_key_path`, `final_step`, `last_request`, and `last_response`. These names identify what an integrating test can record without inspecting native internal fields.

There is a small documentation/API discrepancy worth preserving: `run_keyexchange()` returns a success **message string** and a path string, whereas the README example names the first returned value `success`. Failure is reported through exceptions rather than a Boolean result in that wrapper.

Fixed signing material exists in the checked-in test helpers. Its literal bytes are deliberately not repeated here: its role, size, use, and prototype storage approach are sufficient for the report. The plaintext output file and fixed test IV are also reasons to describe this as a development utility rather than a production key-management system.

Two different hardware-facing wrappers must remain distinct:

| Detail | `RealAnchorKeyExchangeRunner` test script | `AnchorKeyExchangeClient` package |
|---|---|---|
| Input source | Module constants for bus and diagnostic IDs. | JSON `anchor_id`, `channel`, `interface`, plus optional constructor parameters. |
| Wakeup | Starts a CAN_NM thread and waits 300 ms before the exchange. | No equivalent wakeup thread is implemented in this client. |
| Key material | Uses a fixed configured 96-byte test bundle. | Generates 96 fresh random bytes per exchange. |
| Deadline and polling | Ten-second outer deadline; 10-ms sleep between steps; transport timeout constant is 30 seconds. | Default ten-second outer deadline; 10-ms sleep; default transport timeout is 30 seconds. |
| Native poll override | A `NO_RESPONSE_LIMIT=1000` constant exists, but this runner does not call the setter with it; the native default still applies. | Also leaves the native default unless the underlying API is explicitly configured elsewhere. |
| Output | Writes **ciphertext** to `encrypted_key.txt`. | Writes **generated plaintext key material** to the configured `secoc_key_anchor_<id>.txt` path. |
| Cleanup | Stops network management and shuts down the bus in its runner cleanup. | Uses `close()`/context management to shut down its owned bus. |

The library's delivered routine payload contains the ciphertext, not the IV. IV configuration must already agree with the peer's expected procedure. The source provides a configured zero-IV test path; it does not implement an IV-negotiation message.

For a concrete segmentation explanation, a 64-byte ECDSA signature makes the unlock UDS payload 66 bytes (`27 66` + signature); a raw public point makes the public-key request 68 bytes (`31 01 FB 40` + 64 bytes); and a 96-byte encrypted bundle makes delivery 100 bytes (`31 01 FB 41` + 96 bytes). With the implemented classic-CAN sender, those require respectively **10, 10, and 15 data frames**, excluding FlowControl: one FF carries six payload bytes and each CF carries up to seven. Their FF PCI prefixes are `10 42`, `10 44`, and `10 64`. This explains why merely enabling CAN FD on the bus does not remove the need for ISO-TP in that sender.

### 4.11 Build, examples, validation evidence, and gaps

The CMake project uses C++17, `find_package(OpenSSL REQUIRED)`, and a Python interpreter. It builds position-independent static logger and crypto targets, then links them into shared target `key_exchange_library`. It installs the native header and library. The Python project uses setuptools/wheel, requires Python 3.10 or later, and includes native DLL/SO/dylib patterns as package data. `pip install .` packages the wrapper and included assets; the shown setuptools configuration does not itself define a native CMake build step.

The build minimum is CMake 3.16. Crypto uses OpenSSL 3-style `EVP_PKEY_fromdata`/`OSSL_PARAM` interfaces even though CMake does not impose a numeric version. All targets flatten outputs across configurations. CMake project version remains 1.0.0; `keyexchange` changed from 0.1.0 to **0.2.0** on 25 November and now requires exported native protocol version **2**. The higher-level `anchor-keyexchange` package is separately 0.2.0. The wrapper exposes `library_path` and rejects an older/missing native version API.

The build/package sequence represented by these files is:

```powershell
# Native prerequisites: a compatible C++17 toolchain, CMake, Python, and OpenSSL development files.
# Commands describe the build layout; they were not executed for this review.
cmake -S Key_Exchange_lib/lib -B Key_Exchange_lib/lib/build
cmake --build Key_Exchange_lib/lib/build --config Release
python -m pip install ./Key_Exchange_lib/lib
python -m pip install ./libtest/libtestlib
```

The wrapper can load a rebuilt native file through its explicit `dll_path` argument or `KEYEXCHANGE_DLL`; copying a build to the package is not automatic in the shown setuptools configuration. The higher-level package depends on `python-can` and `keyexchange`. For report purposes, explain the native build and Python packaging as separate integration steps rather than assuming `pip` rebuilds C++ or bundles OpenSSL dependencies.

Available evidence includes the Python conceptual exchange, design diagrams, tiny binding demonstrations, a callback-based example, the real-bus orchestration script, and packaged native build artifacts. These support implementation and prototyping claims, not an independently reproduced end-to-end hardware success rate.

Two reproducibility issues should not be hidden in the reference:

- Historically CMake registered tests against absent `mock_keyexchange_test.py`. Current CTest instead registers existing `test_real_keyexchange.py` as `real_keyexchange_offline`, passes the intended DLL through `KEYEXCHANGE_DLL`, and includes an independent ECDSA/ECDH/AES peer plus failure-path tests. Source coverage is documented; no test was run in this review.
- The old README/example incorrectly assembled a 96-byte factory blob. Current README/example uses a 32-byte scalar and 96-byte operational material. This is a later correction, not evidence the old example ever ran successfully.

**Task 1 result supported by the repository:** a reusable Python-facing native prototype, an explicit diagnostic state machine, OpenSSL integration, transport callbacks, configuration/result APIs, and practical test orchestration. Exact setup-time savings, complete ECU compatibility, robust key custody, full ISO-TP conformance, and production security qualification remain unproven by this repository.

<a id="task-2"></a>

## 5. Task 2 — STM32 USB-to-CAN FD adapter and shared host toolchain

### 5.1 Problem and requirements

The team's development and test activities require CAN communication with automotive hardware, but the existing Vector-based environment has limited licensed resources. The purpose of this task was to provide an additional accessible communication route for the workflows that did not need the full licensed application environment.

The solution combines embedded firmware and host software. A PC connects to an STM32G431 through native USB CDC; the STM32 uses FDCAN1 and an external CAN FD transceiver to reach the bus. Python applications retain familiar `send()`, `recv()`, and `shutdown()` behavior. A broker owns the serial connection and distributes incoming frames to multiple applications.

The practical requirements visible in the implementation were:

- Transmit and receive classic and FD data frames while preserving standard/extended identifiers and BRS state.
- Match the project's 500 kbit/s nominal and 2 Mbit/s data-phase network.
- Change timing, operating mode, options, and TDC without rebuilding firmware.
- Save working settings in MCU Flash and load them at boot.
- Allow a trigger, logger, and viewer to use one physical adapter concurrently.
- Separate competing receive consumers and ensure only one component supplies CIR ISO-TP flow control.
- Support sustained data capture with bounded MCU buffering and useful diagnostics.

**Report-ready account:** “I developed an STM32G431-based USB-to-CAN FD communication path to reduce dependence on limited Vector resources during development and testing. The work grew from an ASCII SLCAN prototype into a compact binary adapter with persistent runtime configuration. On the PC, a TCP broker made the single USB connection available to separate control, logging, and visualization processes.”

This is an additional interface to the physical CAN network, not a software simulation of CAN hardware or a method for circumventing a Vector license. Exact resource availability and organizational cost impact come from the user's context, not a measured repository result.

### 5.2 Consolidated versions: one task, several experimental architectures

The directories represent alternative ways to solve the same adapter/capture problem. They must be combined in the report rather than presented as separate completed projects.

| Version / location | Approach and what it contributed | Boundary or current caveat |
|---|---|---|
| Early root scripts, later under `STM32` | Serial send/receive, custom SLCAN support, runtime timing experiments, serial debug logs. | Historical steps; many root files were moved or replaced. |
| `STM32/stm32_slcan_bus_persistent.py` | Extends Python CAN's SLCAN bus with `X*` commands for timing, mode, options, TDC, apply, read, save, erase, and defaults. | Requires the matching historical ASCII firmware path. |
| `STM32/persistent_COM_Owner.py` and `create_can_bus_stm.py` | JSON-lines TCP broker on port 29536; sender/receiver roles, queued bus/config requests, serial/status logging. | Earlier broker design with configuration and live traffic handled together. |
| `STM32/binary_bus.py` | Larger direct binary transport with configuration support. | Experimental direct access; do not run concurrently with a process owning the same COM port. |
| `STM32/no_broker.py` | Integrated control/receive application used to explore operation without the shared broker. | One-process experimental workflow, not another adapter product. |
| `hub/cir_capture_hub_binary.py` | One application owns diagnostic control and CIR reassembly, then publishes complete payloads to JSON-lines clients and optionally a binary file. | Application-specific hub; current imports resolve through `STM32/create_can_bus.py`, which currently opens a Vector bus. The name alone does not prove current STM32 use. |
| `STM_broker` | Minimal binary serial bus + generic binary TCP CAN-frame broker, with direct configuration in a separate utility. | Clearest final separation of adapter transport, configuration, and capture applications. |
| `firmware/STM32/CANFD` | STM32Cube project containing the corresponding final binary adapter, persistent configuration, diagnostics, and retained legacy SLCAN helpers. | Current receive callback/main loop use binary packets; legacy parser functions are not the active final USB path. |

The August change to `STM32/create_can_bus.py` restores a Vector channel-name factory while preserving commented direct STM32 alternatives. Thus the repository is a record of transport comparisons and experiments; it is not a cleanly packaged single-backend release. In contrast, `STM_broker/create_can_bus_stm.py` explicitly creates the binary TCP client used by the final broker scripts.

### 5.3 Chronology and the engineering problem each change addressed

| Period / commits | Change and significance |
|---|---|
| 17 June, `58d1c94` | Initial serial CAN send/receive work, including changes to an existing sender. Established host-to-board communication experiments. |
| 19 June, `e513668` | SLCAN read/send through a COM-owner process. Addressed the fact that multiple independent programs cannot own one serial port concurrently. |
| 19 June, `94df0e1` | Runtime CAN configuration helpers and custom bus methods. Moved bus timing out of fixed application startup settings. |
| 21 June, `ab06e2f` | Serial-line logging/debug tooling. Made bridge behavior inspectable below the application layer. |
| 22 June, `5ced449` | Persistent runtime configuration path. The commit message explicitly records an earlier receive problem on serial/Vector paths that could not be reproduced; it should not be described as a diagnosed and proven root cause. |
| 29 June, `c12847c`, `d41920c`, `04a4fcf` | CIR trigger/logger/viewer, compatibility adjustments, direct binary transport, smoke tests, and restructuring of experiments. Shifted testing from isolated frames to an actual multi-application capture use case. |
| 30 June, `535954c`, `496aa98` | CIR hub experiment and supporting changes. Centralized reassembly and payload distribution as an alternative to generic frame fan-out. |
| 30 June, `181f735` | Organized `STM32` and `STM_broker`, introduced the binary raw-frame broker and separate direct configuration path. |
| 2 July, `7c813fa` | Cleanup/renaming and a commit message reporting testing with 120k frames. The message does not include a throughput or loss measurement. |
| 2 July, `113c438` | Removed active raw-frame spooling from the final broker because it was not being read. Reduced work on the receive path. |
| 18 July, `7b41164` | Firmware user/developer manual and companion document added. |
| 1 and 7 August, `38d9831`, `ff24155` | A large accidental replacement of `STM32/cir_trigger.py` was corrected. This is repository maintenance, not thousands of lines of new feature implementation. |
| 7 August, `db60f75` | Tracked the STM32 firmware projects and adjusted channel factories/application imports. Firmware's first appearance in Git is later than some host experiments; do not infer that firmware development began only that day. |

### 5.4 Hardware and generated-project integration

The adapter firmware uses the STM32G431 family, FDCAN1, and native USB full-speed CDC. The `.ioc` and July firmware manual establish this project setup:

| Item | Configuration / reason |
|---|---|
| MCU/system and FDCAN kernel clock | 80 MHz in this adapter project. Timing calculations below use this value. |
| USB clock | 48 MHz from the HSI48/USB clock configuration. |
| USB pins | PA11 = D−, PA12 = D+. |
| CAN logic pins | PB8 = FDCAN1_RX, PB9 = FDCAN1_TX. |
| Physical CAN interface | External CAN FD-capable transceiver between logic pins and CANH/CANL. The MCU peripheral is not the electrical transceiver. |
| Default format | FD with bitrate switching (`FDCAN_FRAME_FD_BRS`). |
| Default receive policy | Standard and extended data frames accepted; remote frames rejected. |
| Development files | `.ioc`, generated HAL initialization/interrupt code, customized `Core/Src/main.c`, and `USB_Device/App/usbd_cdc_if.c`. |

The July manual records a PB8/BOOT0 integration issue: externally driven FDCAN_RX can affect reset boot behavior when that pin also participates in boot selection. It prescribes option-byte-controlled boot with `nSWBOOT0=0`, `nBOOT0=1`, while retaining development/debug access. Treat this as a documented board integration consideration, not proof that this review programmed or electrically verified those settings.

Other documented physical checks are common ground, proper bus-end termination, correct transceiver direction, and normal-mode enable/standby control where fitted. These help explain why a working Python program alone does not establish a working CAN link.

### 5.5 Bit timing: exact project values and calculations

The firmware and Python tools use:

```text
bitrate = f_FDCAN / [BRP × (1 + TSEG1 + TSEG2)]
sample point = (1 + TSEG1) / (1 + TSEG1 + TSEG2)
```

| Phase | BRP | TSEG1 | TSEG2 | SJW | Result at 80 MHz | Sample point |
|---|---:|---:|---:|---:|---|---:|
| Nominal/arbitration | 2 | 63 | 16 | 16 | 80 MHz / (2 × 80) = 500 kbit/s | 64/80 = 80% |
| Data | 1 | 31 | 8 | 8 | 80 MHz / (1 × 40) = 2 Mbit/s | 32/40 = 80% |

TDC is enabled with offset 31 and filter 0. The configuration interface also supports normal mode, bus monitoring/listen-only, internal loopback, and external loopback; frame formats are FD+BRS, FD without BRS, and classic CAN. Options cover automatic retransmission, transmit pause, protocol exception, acceptance of standard/extended IDs, and remote-frame policy.

The firmware validates nonzero timing fields, SJW no greater than TSEG2, and conservative ranges: nominal BRP ≤512, TSEG1 ≤256, TSEG2/SJW ≤128; data BRP ≤32, TSEG1 ≤32, TSEG2/SJW ≤16. It rejects a policy disabling both standard and extended IDs. HAL initialization performs additional device-specific checks. Acceptance options are broad ID classes; they are not a full user-programmable per-ID filtering language.

### 5.6 From ASCII SLCAN to binary USB

Early SLCAN code represented each CAN data byte as two hexadecimal characters. Its frame prefixes distinguish classic/FD, standard/extended ID, and BRS:

| Prefix | Meaning |
|---|---|
| `t` / `T` | Classic data frame with standard / extended ID. |
| `d` / `D` | FD frame without BRS, standard / extended ID. |
| `b` / `B` | FD frame with BRS, standard / extended ID. |

Standard identifiers use three hexadecimal digits and extended identifiers use eight. FD DLC codes map to lengths `0..8, 12, 16, 20, 24, 32, 48, 64`; DLC is not a byte count for values above eight. Channel open/close and bitrate presets were supplemented by custom runtime commands:

```text
XBT     nominal and data timing fields
XTDC    TDC enable/offset/filter
XMODE   NORMAL / MONITOR / ILOOP / ELOOP
XOPT    frame format, retransmission, and acceptance options
XAPPLY  apply pending configuration
XGET    read active configuration
XSAVE   save active configuration to Flash
XERASE  erase the saved configuration
XDEFAULT restore pending defaults
```

The final firmware still contains legacy SLCAN functions, but `SLCAN_CDC_RxBytes()` now feeds the binary parser and the superloop services binary commands/transmission. The July manual explicitly identifies the final design as binary rather than an active SLCAN ASCII adapter. Do not present both host protocols as simultaneously operational in that final snapshot.

The binary change reduces expansion for large FD payloads. A 64-byte frame occupies **79 USB protocol bytes**: 9 bytes of packet overhead + 6 bytes of CAN metadata + 64 bytes of data. A simple equivalent extended-ID SLCAN line needs 139 bytes: prefix + eight ID digits + DLC digit + 128 data digits + terminator. This is a format-size comparison calculated from the layouts, not a measured 43% end-to-end speed improvement. For small classic frames, the binary overhead is not necessarily smaller than ASCII.

### 5.7 Final binary USB protocol reference

All multi-byte fields are little-endian. A packet is:

```text
A5 5A | type:u8 | flags:u8 | sequence:u8 | payload_length:u16
      | payload[payload_length] | crc16:u16
```

The fixed header is 7 bytes; trailing CRC is 2 bytes; maximum payload is 96 bytes; maximum packet is 105 bytes. Python's fixed-header shape is `<2sBBBH`. CRC-16/CCITT-FALSE uses polynomial `0x1021`, initial `0xFFFF`, and covers the bytes from `type` through the end of the payload, excluding magic and the CRC field.

| Type | Function |
|---|---|
| `0x01` | CAN TX request. |
| `0x10`, `0x11` | Open/start and close/stop CAN. |
| `0x12`, `0x13` | Ping and request status, implemented in firmware. |
| `0x20` | Apply runtime configuration and optionally save. |
| `0x21` | Read active configuration. |
| `0x22` | Erase saved configuration. |
| `0x23` | Restore default configuration, implemented in firmware. |
| `0x81` | Received CAN frame. |
| `0x82` | Status/diagnostic record. |
| `0x83` | Configuration response. |
| `0x90`, `0x91` | ACK and error response. |

CAN TX/RX payload structure is the same:

```text
flags:u8 | data_length:u8 | arbitration_id:u32 | data[data_length]
Python struct for the fixed part: <BBI
```

CAN flag bit 0 (`0x01`) denotes extended ID, bit 1 (`0x02`) FD, and bit 2 (`0x04`) BRS. These are CAN metadata flags inside the payload, distinct from the outer packet's flags byte. The ID is carried in 32 bits even when only 11 or 29 bits are meaningful. Payload sizes above 64, classic payloads above eight, invalid ID/length combinations, and unsupported DLC sizes are rejected at the relevant firmware checks.

The stream parser tolerates partial arrivals: it finds the two magic bytes, waits for the complete header, bounds payload length, waits for all bytes, verifies CRC, then queues a parsed command. Invalid bytes/CRC/overflow conditions increment diagnostics. Python performs the corresponding buffering/resynchronization. This is necessary because one serial read or USB callback does not equal one application packet.

The actual command-response contract is more specific than a generic ACK/error description:

| Command/path | Success | Failure |
|---|---|---|
| CAN TX `0x01` | Submission count increments and PC6 toggles; **no positive ACK is emitted**. | One-byte error code described below. |
| OPEN/CLOSE/PING | `TYPE_ACK` with payload equal to the command type. | OPEN/CLOSE return `TYPE_ERROR` with the command type if the operation fails. |
| GET_STATUS | `TYPE_STATUS` with the request's sequence. | Failure to obtain HAL status does not produce a dedicated error in this dispatch branch. |
| CONFIGURE | ACK payload `20`. | Error payload `20` for length/mode/format/apply/save failure. |
| GET_CONFIG | `TYPE_CONFIG` with the request's sequence. | Error payload `21` if queuing the response fails. |
| ERASE_CONFIG | ACK payload `22`. | Error payload `22`. |
| DEFAULT_CONFIG | Applies compiled defaults and opens the channel; ACK payload `23`. | Error payload `23`. This command does not itself erase or save the persistent record. |
| Unknown type | No successful operation. | Error payload `FF` and format-error accounting. |

CAN TX error payloads are `01` for a payload shorter than its six-byte metadata, `02` for data length over 64 or mismatched total length, `03` for closed/listen-only channel, `04` for full/busy HAL TX FIFO, and `05` for other frame-validation/HAL-send failure. A CAN TX error increments the applicable counters; success means accepted into the peripheral queue, not confirmed peer delivery.

Malformed magic/CRC/oversized packet data rejected by the parser, or a full command-receive queue, can be discarded before dispatch without a correlated error reply. The command-response table describes frames that reached dispatch; it is not a guarantee that every invalid incoming byte sequence produces a response.

TX validation permits standard IDs up to `0x7FF` or extended IDs up to `0x1FFFFFFF`, rejects BRS on a classic frame, rejects classic length above eight, and maps only legal CAN lengths to HAL DLC constants. The complete length sequence for DLC `0..F` is `0,1,2,3,4,5,6,7,8,12,16,20,24,32,48,64`. The adapter does not silently split an arbitrary nine-byte application payload or pad it to a valid FD length; segmentation/padding belongs above this frame API.

For packet-level reference, using the current Python encoder gives the following **offline-calculated examples**, not captured hardware responses:

```text
Default configure/save payload, 24 bytes:
00 00 19 01 02 00 3F 00 10 00 10 00 01 00 1F 00 08 00 08 00 1F 00 01 01

Full configure packet, command 20, sequence 1; final CRC bytes 91 A8:
A5 5A 20 00 01 18 00 00 00 19 01 02 00 3F 00 10 00 10 00
01 00 1F 00 08 00 08 00 1F 00 01 01 91 A8

CAN TX example: standard ID 350, FD+BRS, eight bytes 00..07, sequence 2:
A5 5A 01 00 02 0E 00 06 08 50 03 00 00 00 01 02 03 04 05 06 07 E0 29
```

The CAN example's payload flag `06` means FD+BRS with a standard ID; `50 03 00 00` is ID `0x350` little-endian. These examples make the envelope, payload byte order, and CRC boundaries reconstructable without source access. Both Python CRC-16 helpers in Tasks 2 and 4 produce `0x29B1` for the check bytes `123456789`.

### 5.8 Firmware receive/transmit pipeline and concurrency

```text
CAN RX:
  FDCAN FIFO0 interrupt
    -> drain FIFO and copy header + up to 64 data bytes
    -> software receive ring
    -> superloop moves frames to binary USB TX queue
    -> nonblocking CDC transmit
    -> USB completion callback retires the queued packet

CAN TX:
  USB receive callback -> binary parser -> command queue
    -> superloop validates command/frame
    -> construct HAL FDCAN header and DLC
    -> FDCAN TX FIFO -> physical CAN bus
```

The key queue depths are 64 frames for the CAN software RX ring, 16 commands for binary USB RX, and 64 packets for binary USB TX. The main loop stops transferring CAN-ring entries when the binary TX queue is full, preserving entries until downstream space becomes available. Interrupt-protected access coordinates shared queue indices/counts.

The receive interrupt drains hardware FIFO0 promptly rather than formatting ASCII or blocking on USB. USB sending retains an in-flight packet until transmit completion; `USBD_BUSY` returns to normal processing for a later attempt. This protects servicing responsiveness, but the finite MCU buffers can still overflow during bursts or prolonged host stalls. The implementation records drops rather than guaranteeing unlimited lossless capture.

Diagnostics expose channel-open/listen state, warning/error-passive/bus-off state, last nominal/data errors, TDC value, TX/RX error counters, RX ring current/high-water occupancy, queue occupancy/depth, hardware FIFO levels, aggregate RX/TX/error/overflow counts, binary CRC/format errors, USB busy/failure counts, and MCU uptime. A compact 64-byte status payload beginning with `STAT` and a version is queued about once per second; its full USB packet is 73 bytes.

The frame API enqueues `TYPE_CAN_RX`. The original Python transport discarded status/error messages; current source decodes STAT and logs error descriptions/controller health in the COM owner. It still does not forward a complete typed status/ACK/error stream to generic TCP frame clients or positively acknowledge each CAN transmission. Firmware and owner diagnostics therefore provide more detail than the client's `send()` return alone.

The exact `TYPE_STATUS` 64-byte payload layout is:

| Offset | Size | Field |
|---:|---:|---|
| 0 | 4 | ASCII `STAT`. |
| 4 | 1 | Status format version, 1. |
| 5 | 1 | Status flags, described below. |
| 6 | 1 | FDCAN activity code. |
| 7, 8 | 1 each | Last nominal-phase and data-phase error codes. |
| 9 | 1 | Measured/peripheral-reported TDC value. |
| 10, 11 | 1 each | HAL TX and RX error counters. |
| 12, 13, 14 | 1 each | CAN RX ring occupancy, high-water mark, depth. |
| 15, 16 | 1 each | Binary USB TX queue occupancy and depth. |
| 17, 18 | 1 each | Binary USB RX command queue occupancy and depth. |
| 19, 20 | 1 each | Hardware RX FIFO0 fill and TX FIFO free level. |
| 21–23 | 3 | Reserved zero bytes. |
| 24 | 4 | CAN RX message count successfully copied into the software ring. |
| 28 | 4 | CAN TX submissions accepted by HAL. |
| 32 | 4 | CAN ring overflow/discard count. |
| 36, 40 | 4 each | CAN RX and TX error counts. |
| 44, 48 | 4 each | Binary USB CRC and format-error counts. |
| 52, 56 | 4 each | USB busy and other failure counts. |
| 60 | 4 | `HAL_GetTick()` uptime in milliseconds. |

Flag bits 0–7 mean channel open, listen-only, warning, error passive, bus-off, any recorded ring overflow, any recorded USB failure, and any recorded binary format error. The last three reflect nonzero accumulated counters, not only the instantaneous condition. Multi-byte counters are little-endian. Hardware FIFO-full/lost and warning/passive/bus-off events also have RAM counters; not every internal counter is included in this packet.

Counter interpretation matters for a report: a repeated `USBD_BUSY` retry is not automatically a lost packet; a ring overflow is a frame discarded after hardware reception; an RX message count excludes those discarded frames; and the TX submission count is not the number of peer acknowledgments. The RX interrupt drains/discards hardware entries when the software ring is full so the hardware FIFO can continue operating, rather than leaving unread entries indefinitely.

### 5.9 Runtime configuration and Flash persistence

The firmware maintains a compiled default configuration, an active configuration, and a pending configuration retained from the earlier staged SLCAN design. Runtime application validates settings, stops the active peripheral, clears software receive state, deinitializes/reinitializes FDCAN, installs filters/TDC/notifications, and optionally reopens the channel. A successful configuration operation is therefore a bus reconfiguration boundary; it is not a live timing change with uninterrupted reception.

`STM_broker/runtime_configuration.py` sends a **24-byte** request, packed as `<BBBB8HBBBB`:

| Payload offset | Field |
|---:|---|
| 0 | Mode: 0 normal, 1 monitor, 2 internal loopback, 3 external loopback. |
| 1 | Format: 0 FD+BRS, 1 FD without BRS, 2 classic. |
| 2 | Options: AR `0x01`, transmit pause `0x02`, protocol exception `0x04`, standard IDs `0x08`, extended IDs `0x10`, remote frames `0x20`. |
| 3 | TDC enabled. |
| 4, 6, 8, 10 | Nominal BRP, TSEG1, TSEG2, SJW as `u16`. |
| 12, 14, 16, 18 | Data BRP, TSEG1, TSEG2, SJW as `u16`. |
| 20, 21 | TDC offset and filter. |
| 22, 23 | Reopen flag and save flag. |

The **32-byte** response uses `<I8HBBBBBBBBI`: clock, eight timing values, mode, format, options, TDC enable/offset/filter, open flag, persistence flag, and apply count. This allows the host to read back interpreted active settings rather than assume the request succeeded.

Its offsets are clock `0..3`; the eight `u16` timing fields at 4, 6, 8, 10, 12, 14, 16, 18; mode 20; format 21; options 22; TDC enable/offset/filter 23/24/25; open 26; persistence 27; and apply count `28..31`. The default option byte is `0x19`: automatic retransmission plus standard/extended ID acceptance. The “persistence” flag records the firmware's saved/loaded state; it does not prove that live configuration and an older saved record remain identical after a later unsaved change.

The direct utility has a dedicated reader thread and sequence matching. Configure/save waits for an ACK containing the command type; explicit errors become exceptions; configuration queries wait for `TYPE_CONFIG`. Its example timeout is two seconds for configuration/erase and one second for readback. Its settings dictionary is the project 500k/2M setup, normal mode, FD+BRS, standard/extended accepted, remotes rejected, TDC enabled, reopen true, save true.

Persistence uses `CAN_FlashConfigRecord` containing:

```text
magic = 0x31474643 ("CFG1" in little-endian)
format version = 1
configuration structure size
CAN_RuntimeConfig contents
CRC32 over the record before the CRC field
```

The storage address is the last Flash page, derived from the MCU Flash-size register where available, with a 128-KiB fallback and a 2048-byte page assumption. Save erases the page, pads a temporary record to 8-byte alignment, writes 64-bit Flash doublewords, and locks Flash again. Boot accepts saved data only if magic, version, size, CRC, and timing validation agree. If applying saved data fails at HAL initialization, it falls back to compiled defaults before entering the error handler only if defaults fail too.

In the legacy staged path, `XSAVE` rejects dirty pending settings so unapplied changes are not mistaken for active ones. Binary configure applies first, then optionally saves active configuration. Erase removes persistence for a subsequent startup; it is separate from applying an immediate default configuration.

The linker script still declares the full 128 KiB program Flash region. The source computes a final-page storage address, but the reviewed linker script does not explicitly reserve that page. The July manual identifies avoiding code/storage overlap as an integration responsibility. Therefore the report should claim **implemented Flash storage and startup validation**, not an already enforced production memory partition or wear-leveling system. Power-failure atomicity and Flash endurance testing are not evidenced.

The Flash checksum is a reflected CRC-32 loop with initial value `0xFFFFFFFF`, polynomial `0xEDB88320`, and final bitwise complement. It covers the record from its magic up to, but not including, its CRC member. This differs from the CRC-16 used on the host wire. The record is a native C structure, so its size/alignment is part of its stored-format compatibility; version and `sizeof(CAN_RuntimeConfig)` checks are important.

For an illustrative 128-KiB, 2-KiB-page memory layout, the address calculation gives `0x0801F800`, page 63 of bank 1. This is arithmetic from the implementation's assumptions, not a Flash-size reading from the review machine. With the ordinary four-byte structure alignment of this target, the runtime structure occupies 36 bytes and the complete record 48 bytes, written as six 8-byte doublewords; another ABI/layout must not assume those sizes without matching the stored-format checks.

Configure/save is not a transaction with rollback: if applying settings succeeds but Flash programming fails, the command reports failure even though the live peripheral may already be using the new settings. Erasing the record clears the persistence flag without immediately replacing active timing. Likewise, the binary default command applies/reopens defaults without erasing a previous saved record; a later reboot can load that saved record again. These distinctions explain why active readback, saved state, and reboot behavior are separate validation questions.

### 5.10 Final host architecture: one COM owner and binary TCP fan-out

```text
cir_trigger.py       cir_raw_log.py       cir_spectrogram_viewer.py
      \                    |                    /
           BrokerCanBus / create_can_bus_stm.py
                          |
               TCP 127.0.0.1:29537
                          |
                    COM_owner.py
                          |
                 STM32BinaryCanBus
                          |
               COM3 / binary USB CDC
                          |
                    STM32 FDCAN1
```

`COM_owner.py` opens the serial port exactly once. `STM32BinaryCanBus` runs a serial reader, converts binary CAN RX packets into `can.Message` objects, places them on a receive queue, and serializes writes with a lock. Its public surface resembles a Python CAN bus, although it is a small custom object rather than a fully implemented `can.BusABC` backend.

The broker has a dedicated bus receive loop and a per-client outgoing queue/writer. A slow client therefore does not directly perform socket writes inside the shared receive loop. Connections use `TCP_NODELAY`; socket receive helpers accumulate the requested byte count instead of assuming TCP message boundaries.

The broker wire protocol is distinct from the USB protocol:

```text
TCP packet header: <2sBH
  magic b"CB" (2 bytes)
  packet_type:u8
  payload_length:u16

Frame payload header: <QQIBB (22 bytes)
  broker_sequence:u64
  timestamp_ns:u64
  arbitration_id:u32
  CAN_flags:u8
  data_length:u8
  followed by CAN data
```

Packet types are HELLO=1, OK=2, FRAME=3, SEND=4. A client sends HELLO and expects OK; received frames are broadcast as FRAME packets; transmitted frames arrive as SEND packets. The broker sequence increments for each incoming CAN frame. The timestamp is generated on the PC when the serial frame becomes a Python message, then represented in nanoseconds in the TCP packet. It is not a hardware CAN timestamp with demonstrated nanosecond accuracy.

`BrokerCanBus` creates one TCP connection, performs the handshake, runs a reader thread, buffers incoming frames, and sends through a socket write lock. `channel_name` is retained for compatibility with existing call sites; it does not select a separate physical CAN channel. Its unpacking reads the sequence field but does not expose/enforce a sequence-gap check for application callers.

The final Python receive and per-client queues are unbounded. The explicit policy is to prefer accumulated delay over deliberate host-side drops. This helps avoid a configured queue limit discarding live capture frames, but it can consume increasing memory if a consumer cannot keep up. It does not remove finite MCU queues, TCP stalls, CRC rejection, serial disconnection, or process failure as loss sources.

At the TCP layer, empty HELLO and OK packets are exactly `43 42 01 00 00` and `43 42 02 00 00`. Each subsequent CAN packet occupies `5 + 22 + data_length` bytes; a 64-byte frame therefore uses 91 TCP application bytes before TCP/IP overhead. The USB envelope is not forwarded unchanged: the broker decodes it, constructs a CAN message, then adds its own sequence/timestamp header.

New clients begin receiving after registration; the broker has no history replay or initial snapshot of previously received frames. A client's SEND operation is not immediately echoed as an RX frame by this final broker. Only received adapter traffic enters its receive broadcast. Closing the bus sends a best-effort USB CLOSE, stops the reader, and closes serial; client shutdown closes the socket and joins its reader. Automatic reconnect is not implemented, and some reader/writer exception paths exit quietly. A robust unattended application would need explicit connection-health/error propagation above this minimal interface.

There is no application-level transmit acknowledgment in the TCP SEND interface. Current serial code logs firmware ERROR/STATUS records, but successful CAN TX still has no positive firmware ACK. A Python socket write therefore does not prove another CAN node received/acknowledged the frame. Current clients expose connection health through `connected`, and acquisition reacts to disconnect; automatic reconnect remains absent. The direct configuration utility has a stronger correlated command-response contract than live frame sending.

### 5.11 Why configuration was separated from the broker

The earlier JSON broker carried send requests and configuration operations through a shared bus worker. That exposed a richer remote API, but it also mixed bus reinitialization and serial response processing with live traffic handling.

The final arrangement keeps the high-rate broker path to frames only. A separate program owns COM3 briefly to configure/save/read settings; afterwards it exits and the broker owns COM3 for data. This makes startup and ownership rules concrete and prevents ordinary broker startup from silently overriding saved timing.

The earlier JSON broker's richer interface is summarized here so its contribution can be explained without its files:

| Earlier mechanism | Detail and implication |
|---|---|
| Transport | Newline-delimited JSON at `127.0.0.1:29536`; a client opens separate sender and receiver connections and announces its role. |
| CAN fields | JSON message includes ID, standard/extended/remote flags, FD/BRS, hexadecimal data, and receive metadata. |
| Commands | `send`, `configure`, `get_config`, `save_config`, `erase_config`, `default_config`, each correlated with a request ID. |
| Worker scheduling | One bus worker drains configuration requests, then send requests, then attempts receive with a 50-ms timeout. This serializes direct bus/configuration access. |
| Sender responses | `send_result` or `config_result` reports success/error; handler waits are 3 seconds for send, 5 seconds for configure/read/default, and 8 seconds for save/erase. |
| Broadcast | RX frames, optional software TX echo, and decoded status are sent to subscribers. Status uses the historical synthetic extended CAN ID `0x1FFFFFFE` with `STAT` data. |
| Latency boundary | Broadcast writes occur through the shared worker path; unlike the final design, independent per-client frame queues are not the same isolation boundary. This motivates the later architecture, without proving a measured latency comparison. |
| Client receive behavior | It filters out status and software TX echo so normal `recv()` resembles Vector with `receive_own_messages=False`. |

There are three distinct local protocols: the legacy JSON frame/config broker on **29536**, the JSON **complete-CIR-payload** hub on **29537**, and the final binary **CAN-frame** broker on **29537**. The two users of port 29537 are alternatives; their clients/protocols are not interchangeable and they cannot both bind that endpoint simultaneously. The hub sends a JSON hello followed by payload events; the final frame broker expects the client's binary HELLO first.

The operating rule is:

```text
Configure: direct utility owns COM3; broker stopped.
Capture: broker owns COM3; applications connect over TCP.
```

Only one direct serial owner can run at once. The distinction between configuration and capture is a design choice about ownership and predictability, not merely a directory cleanup.

The final broker's disk spooling was removed in `113c438`. Its old file was not being read, so keeping a write on the receive path had no demonstrated consumer benefit. Do not claim the final broker provides replay, durable delivery, or automatic backlog recovery from disk. The separate hub's complete-payload capture file is a different artifact and mechanism.

### 5.12 CIR control, logging, and viewing as a realistic adapter use case

The original CIR applications demonstrate why multiple processes and correct receive ownership mattered. **The table and Bosch/FE80 sequence below describe the historical anchor-8 path.** Current acquisition is a separate-key-file, authenticated A0/A5 application path for configurable anchor indices, default 1. Its complete current packet/security/start-stop behavior and recorded-versus-unvalidated distinction are embedded in Section 12. The old diagnostic code remains commented for reference, not active.

| Traffic | Project configuration |
|---|---|
| Diagnostic unlock | TX `0x708`, RX `0x728`, normal 11-bit ISO-TP addressing, padding `0x55`. |
| CIR stream | RX `0x428`, FlowControl TX `0x408`, padding `0x00`, STmin 0, block size `0x0F`. |
| CAN network management | Extended ID `0x14003800`, eight-byte `01 00 FF FF FF FF FF FF`, approximately every 100 ms. |
| Time synchronization | Standard ID `0x50`; SYNC then FUP, approximately a one-second cycle. |
| System control | Standard ID `0x350`; 64-byte frame approximately every second. |

`cir_trigger.py` creates one bus object and one dispatcher. The dispatcher reads from that bus and routes `0x728` and `0x428` into separate queues. This avoids two consumers calling `recv()` on the same stream and taking each other's messages.

Its setup enters extended diagnostic session (`10 03`), requests a seed with `27 61`, signs that seed using the Python P-256 helper, and sends `27 62` plus the signature. It handles response-pending replies and checks positive session/security responses. These security subfunctions differ from Task 1's `65/66`; do not combine them into one interchangeable ECU security level.

After unlock, the script issues WriteDataByIdentifier `0x2E` to DID `0xFE80` with the configured 22-byte data record, then checks for positive SID `0x6E`. For exact reference, the current complete 25-byte request is:

```text
2E FE 80 01 01 03 00 0A 00 09 00 00 00 01 0D 01 01 00 40 02 E4 00 1A 00 01
```

The repository does not supply an authoritative field-by-field specification for that data record. It can be described as the radar configuration/precondition request; assigning meanings to each byte would be invention.

The time-sync sender builds an 8-byte SYNC and a 12-byte FUP. It uses a four-byte big-endian elapsed timer, a sequence counter updated each second modulo 17, and a four-byte truncated AES-CMAC on FUP. The SysCtrl sender places three-byte big-endian trip/reset counters in bytes 9–14 of a 64-byte frame; its three-byte truncated CMAC is placed at bytes 15–17 and repeated at bytes 28–30. The MAC input is `03 05 || trip(3 bytes) || reset(3 bytes)`. These scripts use fixed test keys. Describe implemented message generation without claiming complete time-synchronization or freshness-protocol conformance.

More precisely, SYNC data is `10 00 seq 00 || timer_u32_be`; FUP's authenticated prefix is `18 00 seq 00 || timer_u32_be`, followed by the first four CMAC bytes. SYNC is followed by a 10-ms sleep before FUP and then a 990-ms sleep before the next cycle, so Python scheduling adds to those nominal waits. The timer is elapsed `time.time_ns()` modulo `2^32`—approximately a 4.295-second wrap for that low-order nanosecond field—not a four-byte seconds counter. The SysCtrl trip counter begins at 0 and reset counter at 1; trip increments each iteration. These are test-message generation rules, not an implemented persistent vehicle freshness store.

The scripts set `is_fd=True`, but do not consistently set BRS on every outgoing application message. Configuring an FD+BRS-capable peripheral does not force BRS onto each frame; the per-frame flag still selects it. Distinguish the network's available data-phase timing from a claim that every application frame uses the faster phase.

Only `cir_trigger.py` actively transmits CIR FlowControl. Logger/viewer ISO-TP transmit callbacks are no-ops, allowing passive reassembly of the same broadcast CAN stream. Multiple independent FlowControl senders could disturb the producer's segmentation state; the single-owner rule is therefore part of protocol correctness as well as resource sharing.

On the normal control path, the RX dispatcher and CAN_NM start first, a 100-ms lead time is allowed, then the unlock ISO-TP layer starts, unlock and WriteData run, and finally time-sync, SysCtrl, and CIR receiver threads start. The CIR receiver drives reassembly/FlowControl but discards its reconstructed payload because the passive applications independently receive the broadcast frames. That is the final frame-broker variant; the alternative hub publishes the reconstructed payload itself.

The normal Ctrl+C path sets a stop event and joins workers. Early setup-failure returns stop the unlock layer and close the bus, but do not set that same stop flag before returning; consequently the source does not demonstrate clean worker termination on every setup failure. This is a remaining orchestration limitation, separate from the successful-path architecture.

### 5.13 CIR data structure, file output, and visualization

After ISO-TP reassembly, the viewer expects this payload:

| Byte range | Meaning in the script |
|---|---|
| 0 | PDU ID, expected `0xA2`. |
| 1 | Encryption flags; viewer accepts `0x00` and skips encrypted data. |
| 2 | Use-case bitmask. |
| 3 | Status. |
| 4–5 | Packet index: current verified parser uses big-endian; the old viewer comment said little-endian. |
| 6–9 | Sensor timestamp: current verified parser uses big-endian; the old viewer comment said little-endian. |
| 10 onward | `N` signed 16-bit real samples, followed by `N` signed 16-bit imaginary samples. |
| Last 4 bytes | Current profile: one truncated freshness byte plus three CMAC bytes. The passive viewer excludes them without authentication. |

A full 64-tap example is `10 + 64×2 + 64×2 + 4 = 270` bytes. For each tap the viewer computes:

```text
magnitude = sqrt(real² + imaginary²)
phase = atan2(imaginary, real)
```

It converts integer data to floating point before these calculations and retains up to 1000 columns. The old viewer used native `int16`; current code explicitly uses **`>i2` big-endian signed samples**, correcting that mismatch with the documented/current Gen3 profile. Passive viewer/logger do not authenticate the security trailer. Current trigger separately verifies freshness/CMAC and validates the 64-tap layout before declaring acquisition running.

The plotting callback then subtracts **each frame column's mean across its taps** from its magnitude column before display. Therefore the displayed magnitude heatmap is a mean-centered spatial magnitude representation and can contain negative values; it is not the unmodified nonnegative magnitude array. Phase is displayed unchanged with a fixed `−π..π` color range. Magnitude color limits adapt to the current window. The animation requests updates every 100 ms, uses two shared-x-axis heatmaps, and disables cached animation-frame data.

The horizontal axis is received frame index, not calibrated elapsed seconds. Packet index and sensor timestamp are documented payload fields but are not used by this viewer to resample data or detect missing/duplicate sensor records. A 1000-column window therefore represents 1000 accepted records, with its real duration depending on actual arrival rate. This is another reason to avoid treating a continuous-looking heatmap as proof of lossless or regularly sampled acquisition.

Despite “spectrogram” in its filename, this Task 2 viewer displays **CIR tap magnitude and phase across received frames**. It does not compute an STFT in the reviewed script. Do not confuse it with the separate Task 8 STFT visualization or claim that radar motion/breathing algorithms were implemented here.

The passive logger writes `_cir_log_1_anchor.csv` with frame number, local receive time formatted to four fractional digits, and the complete reassembled payload as hexadecimal. It flushes each row and overwrites the existing file at startup. Its count is a count of logged ISO-TP payloads. `counted_frames.py` scans large files in 1-MiB chunks for `,A2 00 02 FF`, keeping a boundary overlap so matches crossing chunks are retained. This is a practical payload-pattern count, not a packet-loss or CAN-conformance test.

### 5.14 Alternative hub architecture and saved artifact evidence

The `hub` experiment moves CIR reassembly into the owner application, then distributes complete payloads rather than every raw CAN frame. This reduces repeated reassembly in viewers/loggers but couples the hub to a particular radar protocol. The final generic broker instead preserves frame-level access and leaves application interpretation to clients.

Hub clients receive JSON-lines events with type `cir_payload`, sequence, host `time_ns`, and `payload_hex`. The hub also supports a binary append-only capture with records:

```text
b"CIR1" | sequence:u64 | time_ns:u64 | payload_length:u32 | payload
```

Configured hub queues include 4096 unlock frames, 65536 CIR frames, 10000 events per client, and 100000 pending raw-capture records. Some paths use a drop-oldest policy and counters. These differ from the final broker's unbounded queues; the two designs should not be described as having one uniform backpressure policy.

**Artifact-inspected result, obtained during this draft:**

| Property | Observation |
|---|---|
| File | `hub/_cir_capture_payloads.cirbin` |
| Size | 29,289,578 bytes. |
| Complete parseable records | **100,247**. |
| 270-byte payloads | **99,532**, each beginning `A2 00 02 FF`. |
| 14-byte payloads | **715**, each beginning `A2 00 00 0D`. These are not the full 64-tap records. |
| Structure check | Every parsed record had the expected `CIR1` framing and declared number of payload bytes; the parser consumed the full file with no trailing partial record. |
| Sequences | One nonconsecutive transition, which was a reset/repeat rather than a forward jump. The file therefore contains more than one sequence run and should not be described as one uninterrupted run. |
| Stored first/last host time | 30 June 2026, approximately 02:00:12–02:19:21 at UTC+07, based on timestamps stored in the artifact. These are not independent timing measurements. |
| SHA-256 | `9e5ddb9790a834a506f9650ed32920454499fe839abf633148ef73ba27d31c65` |

This file demonstrates substantial stored reassembled payload data and provides a stronger concrete result than relying on filenames alone. It does **not** establish losslessness: there is no independent transmitted-frame ground truth, no per-record CRC in this capture container, and no comparison with every sensor packet index. The 120k-frame commit statement is a separate developer-reported test, not this artifact's observed record count. Also, subsequent factory changes mean this artifact alone does not establish which physical adapter/backend was used for every recorded run.

### 5.15 Reproduction and handoff notes

The final workflow documented in `test.md` and the local broker manual is:

1. Install Python CAN, serial, ISO-TP, cryptography, NumPy, and plotting dependencies.
2. Verify settings: current broker `127.0.0.1:29537`, serial `COM6`, line coding 115200, CAN serial TX pacing 2 ms. COM3 was the earlier default.
3. With the broker stopped, configure/save settings through the direct utility and read them back.
4. Start `COM_owner.py` and keep it running.
5. Run the independent `key_exchange.py` and wait for successful bundle save; then start `cir_trigger.py` with the matching key file. It owns FlowControl and sends authenticated A0/A5 rather than repeating provisioning or the old Bosch/FE80 setup.
6. Start the logger and/or viewer as separate broker clients.
7. Stop clients and trigger before the broker; stop the broker before reconfiguring.

There is an import-layout mismatch: the direct utility imports `STM_broker.setting`, while broker/client files import sibling modules such as `setting`. From the repository root, `python -m STM_broker.runtime_configuration` is the natural direct-configuration form; the other scripts are typically launched from their own directory. The existing guide explicitly notes this distinction. The reference records it rather than claiming a polished unified launcher.

Current tracked requirements pin `python-can 4.6.1`, `can-isotp 2.0.7`, `cryptography 44.0.1`, `numpy 1.26.4`, `matplotlib 3.8.4`, GUI/capture packages, and **`pyserial 3.5`**. The earlier missing-pyserial observation is historical and has been corrected. TkAgg still needs Tk. These are environment/configuration facts, not a tested cross-platform release matrix.

A consistent command layout from the repository root is recorded below. These are operational reference commands, not actions performed during this review; configuration and each running application use the separate terminal/process described above.

```powershell
# Dependency file captures this repository's environment, including pyserial.
python -m pip install -r .\STM_broker\requirements.txt

# One-shot direct configuration; no COM owner may be running.
python -m STM_broker.runtime_configuration

# Start in separate terminals, in this order:
python .\STM_broker\COM_owner.py
python .\STM_broker\key_exchange.py
python .\STM_broker\cir_trigger.py
python .\STM_broker\cir_raw_log.py
python .\STM_broker\cir_spectrogram_viewer.py

# After logging, count the full-CIR marker rather than all possible payload types:
python .\STM_broker\counted_frames.py .\STM_broker\_cir_log_1_anchor.csv
```

The viewer/logger are optional independent consumers. These commands intentionally select `STM_broker` files, avoiding the older folder's current Vector factory. Use the stored configuration dictionary/readback and the port/protocol table above to explain the workflow; no missing configuration file needs to be reconstructed from source.

### 5.16 Task 2 result and remaining scope

The supported result is a working implementation path comprising STM32 firmware, binary serial framing, configurable/persistent FDCAN setup, a shared host broker, and realistic radar-control/capture clients. Its strongest architectural contributions are explicit serial ownership, efficient large-frame representation, separation of configuration from capture, and controlled ISO-TP FlowControl ownership.

The repository does not establish a measured maximum bus load, sustained frame rate, latency distribution, complete loss rate, long-duration memory bound, automatic reconnect/replay, every Vector feature's replacement, or financial savings. The generic frame wrapper omits some metadata such as hardware timestamps, remote/error-frame semantics, and ESI propagation. These limits qualify the result; they do not negate the implemented development utility.

<a id="task-4"></a>

## 6. Task 4 — Layered STM32 K-Line/KWP diagnostic module

### 6.1 Problem, intended product direction, and scope

The previous board was a hardware interface between the host and the vehicle's K-Line at the OBD port. According to the user's context, it did not run an application or layered protocol software of its own. The host therefore remained responsible for low-level communication behavior.

The new firmware introduces a programmable module between the host and the physical diagnostic link. USB CDC and UART hosts send framed commands; STM32 services carry out physical initialization, byte timing, echo processing, response timeouts, and KWP checksum/session handling. Vehicle-specific feature requests remain host data. The same host application can therefore use either transport while relying on one firmware implementation of the timing-sensitive operations.

The intended growth path is a configurable vehicle-interface product with reusable software layers and room for additional bus services. The source already separates K-Line and CAN services, but several CAN configuration features are incomplete and CAN FD capability is disabled in this project. Product direction should be distinguished from validated final feature coverage.

**Report-ready account:** “I developed firmware that transformed the older raw K-Line interface concept into a command-driven diagnostic module. The host communicates through a versioned USB/UART device API, while the STM32 handles physical K-Line timing, echo checks, bounded transactions, and KWP session operations. Separating host transport, framing, services, and hardware drivers made the module easier to configure and extend without embedding a particular vehicle function in the firmware.”

### 6.2 Relevant artifacts and chronology

Primary project: `firmware/STM32/KLINE_USBtoUART`.

| Evidence | Contribution and reporting date boundary |
|---|---|
| `db60f75`, 7 August 2026 | Introduced the tracked STM32 product project, product modules, protocol/architecture/migration documents, integration instructions, and Python host example. This is the principal in-period Git evidence for Task 4. |
| `55b9956`, 20 September 2026 | Added automatic K-Line/KWP cleanup when host ownership ends, silent reset APIs, and service-level diagnostic payload changes. Post-internship maintenance. |
| `99a14e0`, 14 November 2026 | Added the 2-ms post-fast-init receive guard and detailed UART error capture/accessor logic, including HAL callback-order handling. Post-internship maintenance. |
| `e68565f`, 23 November 2026 | Firmware 0.1.2 timing patch, native regression definitions and isolated build helper; now tracks the interface manual. Post-internship source, with no new physical timing validation claimed by the manual. |
| `STM32G431_KLINE_Firmware_Interface_Manual_v1.1.md` | Originally untracked; tracked on 23 November. Contains reported vehicle/bench observations and later timing documentation. Test dates/firmware pairings cannot automatically be assigned to August. |

The original review found firmware `0.1.1`; current macros are **`0.1.2`**, while packet protocol remains **1**. Earlier 0.1.1 covered multiple source revisions. Use commit IDs/version boundaries to distinguish August, September cleanup, November guard, and 23 November timing behavior.

### 6.3 Hardware and transport arrangement

```text
S32G / Linux host -- USB CDC --\
                              > framed API -> dispatcher -> K-Line / KWP service
Orin / other host -- UART4 ---/                         -> separate CAN service
                                                          |
                    USART3 -> L9637D -> vehicle K-Line     FDCAN1 -> transceiver
```

The architecture document uses S32G-over-USB and Orin-over-UART as example integration routes. The later local manual also describes Linux/Jetson over USB. The API is transport-independent; those examples are not exclusive board/platform assignments.

| Signal / peripheral | Current project mapping |
|---|---|
| USB FS | PA11 D−, PA12 D+; CDC host interface. |
| UART4 host TX/RX | PC10 / PC11, 115200 baud, 8-N-1, 3.3-V logic. |
| USART3 K-Line TX/RX | PB10 / PB11, default 10400 baud, 8-N-1. PB10 changes between GPIO and UART alternate function during fast init. |
| K-Line transceiver | L9637D in the local manual: logic TX/RX connects to USART3, K connects to the vehicle line, with automotive supply and shared ground. |
| FDCAN1 RX/TX | PB8 / PB9 in the `.ioc`. |
| Optional L-Line input | PC6 is allocated, but the product capability flag is disabled pending confirmed physical mapping. |

This is a different STM32 project from the Task 2 CAN adapter. Its current main code selects HSI as SYSCLK, and its `.ioc` records 16-MHz system/FDCAN clock values. FDCAN is configured for classic CAN with nominal prescaler 16 and TSEG1/TSEG2 both 1, yielding approximately 333.3 kbit/s for that 16-MHz kernel assumption. Do not copy Task 2's 80-MHz/500k/2M operating claims into this project's current CAN capability description.

The local manual reports approximately 510 ohms of K-Line pull-up to automotive supply in the tested setup, and says this resolved previously observed framing errors/corrupted echo. This is a reported property of that hardware setup, not a general new resistor specification independently verified for all boards or vehicles.

For completeness, the manual records this **project-specific cable mapping**, which must not be presented as a universal DB9 standard:

| OBD-II pin | Function | Project DB9 pin |
|---:|---|---:|
| 7 | K-Line | 4 |
| 6 | CAN High | 3 |
| 5 | Signal ground | 1 |
| 4 | Chassis ground | 2 |
| 14 | CAN Low | 5 |
| 15 | L-Line | 8 |
| 16 | Battery supply | 9 |
| 2 | J1850 Bus+ contact | 7 |
| 10 | J1850 Bus− contact | 6 |

A contact on a connector does not establish supported protocol hardware or firmware. The developer/user skeleton explicitly says not to claim J1850 support without its corresponding transceiver.

### 6.4 Layered firmware architecture

| Layer / source module | Responsibility |
|---|---|
| `product_app.c` | Initializes modules, registers cleanup callback, and advances the application superloop. |
| `usb_cdc_transport.c`, `uart_transport.c` | Move host bytes through RX/TX rings and peripheral callbacks; no vehicle interpretation. |
| `transport_manager.c` | Separate decoder state per host transport, input pumping, encoded output routing. |
| `packet_codec.c`, `cobs.c`, `crc16_ccitt.c`, `byte_order.h` | Frame boundaries, binary fields, CRC, version and size checks. |
| `command_dispatcher.c` | Validate request type, correlate responses, enforce ownership, route command ranges. |
| `session_manager.c` | One owning host transport, claim/release/keepalive, timeout, and later teardown callback. |
| `event_manager.c` | Construct asynchronous events with correlation sequences and route them to the initiating host/current owner. |
| `device_service.c` | Hello/version, capability bitmap, owner/status information; reset command remains unimplemented. |
| `kline_driver.c` | Physical fast-init waveform, baud changes, interrupt-driven byte TX/RX, error capture, and abort/recovery. |
| `kline_service.c` | Transactions, echo policy, timeout boundaries, bounded response assembly, asynchronous completion. |
| `kwp_service.c` | KWP open/request/close state machine, additive checksums, SDK-compatible response validation. |
| `can_driver.c`, `can_service.c` | Separate classic CAN start/stop/send/receive path and extension points. |
| `ring_buffer.c`, `timebase.c` | Fixed-size byte buffering with critical sections and wrap-safe millisecond deadlines. |

The superloop calls transport processing, session processing, K-Line processing, KWP processing, CAN processing, and transport processing again. Processing transport both before and after services allows newly completed events/responses to move toward the host promptly.

No RTOS is used. Host/packet/protocol operations advance in the superloop. Current driver initialization also starts a **1-MHz TIM2 compare timer**, whose IRQ advances physical fast-init/P4 actions independently of loop scheduling; UART IRQs capture RX arrival timestamps and TX completion. This supplements the earlier byte/flag-only interrupt description. No physical timing measurement here establishes hard real-time bounds under all loads.

### 6.5 Host transport buffering and common packet decoding

Both USB and UART use the same device protocol. Each has its own byte rings and packet decoder so an incomplete USB packet cannot be combined with bytes arriving on UART.

Configured capacities are 1024-byte host RX storage and 2048-byte host TX storage per transport, a 512-byte K-Line RX ring, and a 32-entry CAN RX queue. The byte-ring implementation requires a power-of-two storage size and leaves one slot empty to distinguish full from empty, so usable byte capacity is one less than the declared size. The CAN ring also uses the next-index-equals-tail convention, giving 31 usable slots in its declared 32-entry array.

Byte rings protect shared head/tail updates with saved/restored PRIMASK state. Overflow increments a counter and returns failure. USB TX uses a 64-byte staging buffer and in-flight tracking, relying on USB CDC TxState to determine when the buffer can be reused. UART host RX is interrupt-driven one byte at a time; UART TX uses staged chunks up to 64 bytes and transmit-complete callbacks. The current implementation uses interrupt transfers rather than a DMA-based host pipeline.

The decoder accumulates nonzero encoded bytes until delimiter `0x00`, decodes COBS, checks minimum size, validates exact declared length and the 512-byte payload ceiling, checks CRC, and verifies protocol version. An oversize buffer resets accumulation. Malformed input is rejected before dispatch. Protocol-diagnostic counters/events are still marked TODO in `transport_manager.c`; rejection does not imply that every parse error is surfaced to the host.

### 6.6 Complete device packet layout

The decoded packet is:

```text
offset  size  field
0       1     protocol_version = 1
1       1     message_type: 1 REQUEST, 2 RESPONSE, 3 EVENT
2       2     sequence
4       2     command_or_event
6       2     status
8       2     payload_length
10      N     payload
10+N    2     CRC16
```

All multi-byte integers are little-endian; the ten-byte header corresponds to `<BBHHHH`. Maximum payload is 512 bytes and maximum decoded packet is 524 bytes. The configured encoded buffer is 528 bytes. The whole decoded structure including CRC is COBS encoded and followed by one zero delimiter.

COBS removes zero bytes from the encoded content so `0x00` reliably separates packets even when binary payloads contain arbitrary values. CRC-16 uses initial `0xFFFF` and polynomial `0x1021`, covering version through payload; the CRC is appended little-endian before encoding. CRC protects integrity against accidental corruption; it is not an authentication mechanism.

Sequence numbers are selected by the host. The immediate response copies the request sequence and command. A later completion event uses the initiating request's sequence and an event ID. The host must correlate these two different message types rather than treating any packet with a matching sequence as final success.

```mermaid
sequenceDiagram
    participant H as Host
    participant A as Device API
    participant K as K-Line / KWP
    H->>A: REQUEST KWP_OPEN_SESSION, seq 20
    A->>K: Start asynchronous operation
    A-->>H: RESPONSE seq 20, ACCEPTED
    K->>K: Fast init, paced TX, echo, bounded RX, checksum
    K-->>A: Completion result
    A-->>H: EVENT KWP_SESSION_OPENED, seq 20, OK/error
```

`ACCEPTED` means the operation started. It is not proof that the physical initialization, ECU response, or checksum validation succeeded.

### 6.7 Commands, statuses, and capability discovery

| Command group | IDs | Implemented surface |
|---|---|---|
| Device | `0001` hello, `0002` version, `0003` capabilities, `0004` status, `0005` reset | First four implemented; reset returns `NOT_IMPLEMENTED`. |
| Host session | `0101` claim, `0102` release, `0103` keepalive | Exclusive transport ownership and timeout. |
| Raw K-Line | `1001` configure, `1002` fast init, `1003` write, `1004` transceive, `1005` abort | Physical/transaction-level API. |
| KWP | `1101` open, `1102` request, `1103` close | Firmware-managed diagnostic session behavior. |
| CAN | `2001` configure, `2002` start, `2003` stop, `2004` send, `2005` set filters, `2006` clear filters | Start/stop/send/receive implemented; configure/filter commands return `NOT_IMPLEMENTED`. |

The dispatcher requires ownership for command IDs in `0x1000..0x2FFF`. Device discovery is accessible without ownership. Unknown supported-range or unrecognized commands return a status rather than being interpreted as raw bus data.

| Status | Numeric code | Meaning |
|---|---|---|
| OK | `0x0000` | Immediate or final success. |
| ACCEPTED | `0x0001` | Asynchronous operation started. |
| INVALID_ARGUMENT / INVALID_LENGTH / INVALID_STATE | `0x0100` / `0x0101` / `0x0102` | Invalid values, shape, or operation state. |
| UNSUPPORTED / NOT_IMPLEMENTED | `0x0103` / `0x0104` | Unknown/disabled behavior versus a reserved but unfinished function. |
| BUSY / NOT_OWNER | `0x0105` / `0x0106` | Active resource conflict or wrong host transport. |
| TIMEOUT | `0x0200` | Required echo/response/session activity not obtained in time. |
| CHECKSUM_ERROR | `0x0201` | KWP response validation failed; open also uses this for a failed success-byte check after an otherwise successful raw transaction. |
| ECHO_MISMATCH | `0x0202` | Returned echo differs from the transmitted byte sequence. |
| RX_OVERFLOW / TX_ERROR / BUS_ERROR | `0x0203` / `0x0204` / `0x0205` | Receive limit, transmit, or UART/bus failure. |
| INTERNAL_ERROR | `0x7FFF` | Internal/peripheral-operation failure. |

Capabilities use a `u32` bitmap: bit 0 USB CDC, bit 1 host UART, bit 2 K-Line, bit 3 KWP, bit 4 classic CAN, bit 5 CAN FD, bit 6 L-Line input. Current configuration enables bits 0–4 and disables bits 5–6. Hello returns protocol version plus three firmware-version bytes; version returns only those three bytes. Status currently returns the owning transport ID and an optional L-Line input value, not comprehensive bus statistics.

### 6.8 Host ownership and keepalive rules

Ownership identifies a transport: NONE=0, USB_CDC=1, UART=2. It is not a user identity or cryptographic authorization scheme. A claim succeeds when no transport owns the module or when the same transport reclaims it; a competing transport receives BUSY. Owner-only operations from another transport receive NOT_OWNER.

The owner lease is **5000 ms**. Only a successful claim or explicit keepalive refreshes it. Ordinary K-Line, KWP, or CAN commands do not. The local manual recommends a two-second keepalive interval, including while an interactive UI is idle. A host blocked on human input can lose ownership even if it used the bus successfully moments before.

At expiry, an event `SESSION_TIMEOUT` (`0x9301`) is sent to the expired transport with TIMEOUT status. The current post-period implementation first silently resets K-Line/KWP state, then clears owner/deadline, then sends that timeout event. Explicit release performs the same local cleanup, clears ownership, and relies on its normal response rather than emitting stale completion events.

The registered cleanup callback currently calls `kwp_service_reset()`, which also resets the K-Line service. It does not implement a full CAN-stop/reset policy. Thus “all bus resources are reset on release” would exceed the actual code.

### 6.9 Physical K-Line driver state machine

The driver owns low-level USART3 behavior and GPIO transitions:

```text
IDLE
  -> FAST_INIT_LOW -> FAST_INIT_HIGH -> FAST_INIT_RX_GUARD -> IDLE
  -> TX_WAIT_UART -> TX_INTERBYTE -> TX_WAIT_UART -> ... -> IDLE
```

The RX guard was added 14 November; August firmware suspended RX during pulses but lacked it. **In current 0.1.2 the two-ms guard sits inside the 25-ms high phase**, not after a full 50-ms low/high interval. TIM2 compare callbacks drive those phases. The original 14 November sequence below is historical where it refers to an extra post-pulse guard.

Fast initialization proceeds as follows:

1. Require the driver to be idle and low/high durations to be nonzero.
2. Clear stale idle errors, suspend UART reception with `HAL_UART_AbortReceive()`, and clear stale bytes.
3. Preload PB10 low and switch it from USART alternate function to GPIO output.
4. Hold low then high for the requested durations. Current0.1.2 uses hardware compare deadlines; the older implementation used main-loop tick checks. Neither design calls a long blocking delay for the pulse.
5. Restore USART3 alternate function.
6. Current code restores AF around 48 ms and keeps RX suspended until about 50 ms; it clears transition UART state, rearms RX, and latches completion. Excessive phase/StartCommunication launch delay fails with TX_ERROR. The 14 November code instead added the guard after 50 ms; that schedule is superseded by 0.1.2.

KWP open uses fixed 25-ms low and 25-ms high phases. Raw `KLINE_FAST_INIT` accepts its own durations. The driver manipulates the TX pin and avoids interpreting the intentional low pulse as a UART break/framing error.

For data transmission, the driver copies up to 256 bytes. With nonzero delay it submits one byte, captures UART TX-complete time, and schedules the next byte through TIM2 compare after the configured gap. It no longer relies on the superloop to supply that gap. Explicit zero delay uses one whole-buffer UART interrupt transfer. Delay means the post-byte gap, not total byte interval. Abort/reset cancels the compare so pending bytes cannot launch after teardown.

K-Line reception uses one-byte interrupt receive into a 512-byte ring. The superloop consumes bytes. Baud can be reconfigured while idle in the range 300–250000; the default is 10400. Reconfiguration aborts/reinitializes USART and clears stale receive/error state. Abort restores the UART pin mode, aborts transfers, clears transaction state and ring data, and resumes reception.

### 6.10 Raw K-Line transaction service

The service adds transaction semantics above the driver:

```text
IDLE -> FAST_INIT -> IDLE
IDLE -> WAIT_BUS (current profiled KWP, if P3 requires) -> TX
     -> WAIT_ECHO (if required) -> WAIT_RESPONSE (if required) -> IDLE
```

It accepts a TX buffer, interbyte delay, echo timeout, response timeout, maximum response length, and echo mode. It copies the TX bytes, tracks how much echo has arrived, gathers a bounded response, and invokes a stored completion callback.

Echo modes are:

| Value | Mode | Behavior |
|---:|---|---|
| 0 | RETURN | Do not discard/verify transmitted echo; received bytes become part of returned data. |
| 1 | DISCARD | Consume one echoed byte per transmitted byte without value comparison. |
| 2 | VERIFY_AND_DISCARD | Compare each echo byte against TX and discard it; mismatch ends the operation. |

Echo is recognized during TX, echo wait, and response wait so a final echoed byte arriving just after the UART TX completion is still handled correctly. If echo remains after the final transmitted byte, the service starts the echo deadline. It starts the **response deadline after TX and required echo processing**, not when the request first arrived over USB.

A write-only operation sets response limit to zero and completes after TX/echo. **Raw KLINE_TRANSCEIVE and KWP echo mode 0** retain capacity/window completion: at deadline a nonempty response can return raw OK, and zero bytes yields TIMEOUT. **Current KWP echo modes 1/2 instead use a length-aware internal policy:** total=`response[3]+5`, early frame completion, exact checksum boundary, P1 maximum 20 ms, and P3 minimum bus quiet 55 ms before a subsequent request. Arrival-time comparisons include one character time because RX timestamps mark byte completion. None of these internal policy fields changes protocol-v1 request layouts.

The original capacity/window policy explains the manual's roughly 500–600-ms transactions: a short valid reply could still wait for the configured window. Current KWP modes 1/2 remove that artificial wait while retaining P4 and P3. The manual estimates 110–135 ms for one 13-byte request/response scenario versus roughly 573 ms before, but explicitly labels this calculated, not a measured vehicle speedup. Raw compatibility behavior remains available.

Maximum raw TX and RX sizes are 256 bytes each. Overflow beyond the requested response bound can finish with RX_OVERFLOW. Active driver errors are consumed and translated to a completion result; idle-line errors are ignored by the service so stale noise does not permanently occupy it.

### 6.11 Raw K-Line command payloads

Every integer below is little-endian. A listed `u16` length must match the actual trailing bytes; these are device payload fields before the outer COBS envelope.

| Command | Payload | Completion |
|---|---|---|
| `KLINE_CONFIGURE 0x1001` | `baud:u32` | Immediate OK/error. |
| `KLINE_FAST_INIT 0x1002` | `low_ms:u16, high_ms:u16` | ACCEPTED, then `0x9001`. |
| `KLINE_WRITE 0x1003` | `interbyte_ms:u16, echo_timeout_ms:u16, tx_length:u16, tx_data[]` | Verify/discard echo; ACCEPTED, then `0x9002`. |
| `KLINE_TRANSCEIVE 0x1004` | `interbyte_ms:u16, echo_timeout_ms:u16, response_timeout_ms:u16, maximum_rx:u16, echo_mode:u8, tx_length:u16, tx_data[]` | ACCEPTED, then `0x9003`. |
| `KLINE_ABORT 0x1005` | No data required by current handler. | Immediate OK; an active operation may also complete through its callback with INVALID_STATE. |

For raw K-Line completion events containing data, the payload is `rx_length:u16 || rx_data[]`. Empty completions can have no payload. This wrapper differs from KWP completion events, which carry the raw ECU response directly.

### 6.12 KWP state machine and compatibility with the previous host SDK

The KWP layer reproduces the behavior described in `MIGRATION_FROM_JETSON_SDK.md`:

```text
CLOSED
  -> OPENING_FAST_INIT
  -> OPENING_START_REQUEST
  -> OPEN
  -> REQUEST_ACTIVE
  -> OPEN
  -> CLOSED on explicit close or current ownership teardown
```

An open operation:

1. Requires KWP state CLOSED and validates host-supplied transaction parameters.
2. Stores the start request without its checksum and the initiating host/sequence.
3. Runs 25/25-ms physical fast init.
4. Appends an 8-bit additive checksum to the start request.
5. Uses the K-Line transaction service for byte timing, echo, and bounded response read.
6. Checks a configurable success byte and the SDK-compatible response checksum.
7. Sets OPEN on success or CLOSED on failure, and emits `KWP_SESSION_OPENED` (`0x9101`) using the original sequence.

The additive request checksum is `sum(request_bytes) mod 256`. The current response checker follows the legacy SDK's particular layout:

```text
checksum_index = response[3] + 4
expected = sum(response[0:checksum_index]) mod 256
valid if checksum_index is within the response
         and response[checksum_index] == expected
```

It requires at least five response bytes and does not establish generic support for every KWP header/length variant. Describe **compatibility with the supplied SDK use case**, not a universal KWP2000 protocol stack.

Default success-byte interpretation is index 4, value `0xC1`, but both are supplied in the open command. The legacy inter-symbol delay constant was not included with the supplied SDK material, so the new command requires the host to pass a calibrated interbyte delay explicitly. A named unspecified-value macro exists; it is not an automatic measurement or calibration mechanism.

A KWP request requires OPEN, appends its checksum, uses stored transaction settings from open, validates the response checksum, emits `KWP_RESPONSE` (`0x9102`), and returns to local OPEN state even when that request completes with an error. Host retry and vehicle-specific interpretation remain above this layer. A close aborts an active K-Line operation when needed, sets CLOSED, and emits `KWP_SESSION_CLOSED` (`0x9103`). Local close/reset does not demonstrate sending a vehicle-specific “end diagnostic session” frame to the ECU.

### 6.13 KWP payloads and event data

`KWP_OPEN_SESSION 0x1101` carries a fixed 13-byte prefix followed by the start request:

```text
interbyte_delay_ms:u16
echo_timeout_ms:u16
response_timeout_ms:u16
maximum_response_length:u16
echo_mode:u8
success_index:u8
success_value:u8
start_request_length:u16
start_request_without_checksum[start_request_length]

Python fixed-prefix struct: <HHHHBBBH
```

`KWP_REQUEST 0x1102` carries `request_length:u16 || request_without_checksum[]`. `KWP_CLOSE_SESSION 0x1103` requires no payload in the current handler. The practical maximum checksum-free KWP request is 255 bytes because its appended checksum must fit the driver's 256-byte TX buffer; raw K-Line TX can use the full 256 bytes.

KWP open/request completion events carry raw received bytes without the raw K-Line service's `u16` length wrapper. The event status indicates whether they are successful response bytes or error diagnostic data. A host must not parse all nonempty event payloads as valid ECU responses regardless of status.

The complete event catalog and payload/correlation rules are:

| Event | ID | Sequence and payload |
|---|---|---|
| KLINE_FAST_INIT_COMPLETE | `0x9001` | Original command sequence; normally empty on success; raw-K-Line data wrapper applies if diagnostic data is returned. |
| KLINE_WRITE_COMPLETE | `0x9002` | Original command sequence; normally empty on success; errors can include diagnostic data. |
| KLINE_TRANSACTION_COMPLETE | `0x9003` | Original command sequence; `u16 data_length` followed by returned bytes when nonempty. |
| KWP_SESSION_OPENED | `0x9101` | Original open sequence; raw ECU response on success or failure diagnostics, without a length prefix. |
| KWP_RESPONSE | `0x9102` | Original request sequence; raw ECU response or error diagnostics. |
| KWP_SESSION_CLOSED | `0x9103` | Close sequence; empty success payload. |
| CAN_FRAME_RECEIVED | `0x9201` | Sequence 0; 12-byte metadata plus CAN data, described in Section 6.17; sent to current owner. |
| CAN_BUS_ERROR | `0x9202` | Reserved; complete emission/recovery logic is not implemented. |
| SESSION_TIMEOUT | `0x9301` | Sequence 0; TIMEOUT status and no payload, addressed to the expired owner. |
| PROTOCOL_ERROR | `0x9302` | Reserved; decoder diagnostic emission is still TODO. |

Events are routed through the transport TX queue rather than separate event storage with delivery acknowledgments. The host must inspect message type, event ID, status, and correlation sequence. A synchronous close handler can queue its CLOSED event before its immediate command response; a dispatcher should not assume every event necessarily follows its corresponding response in the received byte stream.

### 6.14 Vehicle-specific compatibility example and what was actually reported

The later untracked interface manual supplies a Honda/body-controller example. The byte records are included here to preserve the report reference, with their original scope: one reported setup, not a claim of cross-vehicle compatibility.

| Operation | Host passes without checksum | Observation recorded in the manual |
|---|---|---|
| Start session | `81 46 F0 81` | Firmware appends `38`; reported response `80 F0 46 03 C1 DA 8F E3`. |
| Communicate before action | `80 10 F0 03 21 00 01` | Reported response `80 F0 10 08 61 00 13 00 00 00 00 00 FC`. |
| Unlock | `80 10 F0 08 30 05 01 00 00 00 00 00` | Reported successful response `80 F0 10 02 70 05 F7`. |
| Lock | `80 10 F0 08 30 04 01 00 00 00 00 00` | Listed as a legacy request; that particular recent STM32 run did not reach it because host ownership had timed out. Do not call it an observed successful lock test. |

The reported open parameters are interbyte delay 5 ms, echo timeout 100 ms, response timeout 500 ms, maximum RX 64 bytes, echo mode 2, success index 4, success value `0xC1`.

This example makes the firmware's configurability concrete: the firmware understands open/request mechanics, while the host chooses start/communication/action payloads. It does not hard-code `LOCK_CAR` or `UNLOCK_CAR` product commands. The manual refers to hazard/light ON/OFF calibration arrays but says their actual definitions were unavailable. Their bytes and successful behavior must not be invented; the generic request interface can carry them once supplied.

The same manual reports a bench echo matrix `55`, `AA`, `FF`, `00`, `F0`, and `0F`, each returned unchanged both before and after fast init with the pull-up installed. Those are **manual-reported observations**, not tests rerun during this draft. Exact test date, vehicle model/year/controller revision, hardware revision, and raw traces are not established here.

### 6.15 Post-internship correction: stale ownership and KWP state

The September change addresses a lifecycle defect that is useful to discuss as later maintenance. Clearing host ownership did not necessarily clear an open KWP session or an in-flight K-Line completion callback. A new owner could therefore encounter a local INVALID_STATE or a stale callback/event belonging to an ended session.

The corrected teardown path is:

```text
SESSION_RELEASE or lease timeout
  -> session_manager cleanup callback
  -> kwp_service_reset()
  -> kline_service_reset()
       clear completion callback/context first
       abort physical driver
       clear transaction fields and command context
  -> reset KWP state to CLOSED and defaults
  -> clear owner/deadline
  -> release response, or one timeout event
```

Clearing callbacks before abort/reset is the essential detail. A normal completion callback can change KWP state back to OPEN or emit an event with the old sequence. Teardown therefore needs a **silent reset**, separate from a user-visible abort that reports operation completion. This illustrates that ownership, protocol state, callbacks, and physical driver state must be cleaned up as one lifecycle boundary.

The change resets module-local state; it does not establish that a vehicle ECU returns to its normal operating mode solely because the host released the module.

### 6.16 Post-internship correction: fast-init receive guard and UART diagnostics

The November driver changes target a reported `HAL_UART_ERROR_FE` immediately after PB10 returns from GPIO fast-init control to its USART3 alternate function. Suspending RX only during the low/high pulse was insufficient for that observed transition.

The new `FAST_INIT_RX_GUARD` state keeps RX suspended for 2 ms after restoring the pin. Before rearming, it clears stale parity/framing/noise/overrun flags where supported, flushes receive data, and clears the HAL error state generated by the transition. This is deliberately distinguished from clearing a genuine error during a normal active transaction.

The driver also records raw UART error flags so the public BUS_ERROR result can be diagnosed more precisely. There is a subtle HAL ordering issue:

1. The HAL interrupt handler can detect FE/NE/PE while RXNE is also set.
2. It may call RX-complete before the later error callback.
3. The previous RX-complete callback immediately rearmed `HAL_UART_Receive_IT()`.
4. Rearming could clear `huart->ErrorCode`, so the later error callback reported BUS_ERROR with raw error code zero.
5. The updated callback checks `ErrorCode` before rearming, discards the affected byte, stores the flags, latches BUS_ERROR, and defers restart when appropriate.

The code preserves the first outstanding public error until consumed and only requests an RX restart if the HAL receive state is READY. That distinguishes recoverable interrupt-mode errors from conditions where HAL ended reception.

Current error event encoding is:

- For direct raw K-Line BUS_ERROR completions: `data_length:u16 (=4) || hal_uart_error_code:u32`.
- KWP completion paths forward the underlying diagnostic data; the fast-init failure path specifically forwards the four-byte raw error value.
- Existing success responses retain their prior layout.

The raw flags can distinguish framing, noise, parity, overrun, DMA, or receive-timeout categories as supported by the HAL. Their role is diagnosis, not a new vehicle response format.

The included HAL header assigns parity `0x01`, noise `0x02`, framing `0x04`, overrun `0x08`, DMA `0x10`, and receiver timeout `0x20`; none is `0x00`, and simultaneous conditions are a bitmask. For example, a raw-K-Line BUS_ERROR payload `04 00 04 00 00 00` means a two-byte returned-data length of four followed by raw framing flag `0x00000004`. A KWP failure forwarding only that raw value would carry `04 00 00 00`, interpreted together with BUS_ERROR status. This avoids confusing a diagnostic extension with vehicle response bytes.

Historical build caveat: the September service change references the raw-error accessor that is added to the driver/header in November. Thus a later checked-in build artifact should not be used as proof that the exact September source snapshot is independently rebuildable. This review did not attempt historical firmware builds.

### 6.17 CAN extension and the limits of the scalability claim

The product already has a separate CAN frame representation, HAL driver, service, command group, and receive event. This supports the architectural claim that the module can grow beyond K-Line without changing the host framing or transport layers.

`CAN_SEND 0x2004` payload is `identifier:u32 || flags:u8 || length:u8 || data[]`, with flag bits extended/FD/BRS. Notice its field order differs from Task 2's USB CAN payload, which starts with flags/length before ID. The protocols cannot be used interchangeably even though they describe similar metadata.

Receive event data contains `identifier:u32`, then separate one-byte extended/FD/BRS values, one-byte length, `timestamp_ms:u32`, and the frame data, for a 12-byte fixed part. The timestamp is a module tick captured during receive servicing, not the Task 2 host nanosecond field.

Current limits are explicit:

- Classic CAN start, stop, send, and RX event generation are implemented.
- FD/BRS transmit is rejected while `PRODUCT_CAP_CAN_FD` is zero.
- CAN configure and filter APIs return NOT_IMPLEMENTED.
- Bus-off/warning/passive callbacks contain TODOs rather than complete error events/recovery policy.
- L-Line input capability is disabled pending confirmed wiring.
- Device reset is reserved but not implemented.

Accordingly, write “designed with separate CAN extension points and an implemented basic classic-CAN path,” not “completed a universal configurable CAN FD/OBD product.” The fully configurable FD adapter belongs to Task 2's separate project.

### 6.18 Host SDK example, integration, and current gaps

The included Python `obd_module_client.py` demonstrates CRC, COBS, packet packing/decoding, sequence numbers, hello, claim/release, open KWP, and request payload construction. Its parser checks version, exact length, and CRC consistently with the firmware.

It is explicitly a **minimal client skeleton**. Its synchronous `request()` returns the matching RESPONSE, while unrelated events are discarded with a comment that a production SDK should queue them. It does not provide a complete asynchronous event dispatcher, periodic keepalive, robust multi-command coordination, or a full finished diagnostic application. Therefore it can return ACCEPTED without waiting for the operation's final event.

The later manual references a C++ Linux/Jetson utility named `kline_usb_test_keepalive.cpp`; that source is not present among the reviewed workspace C++ files. The manual's described utility behavior is useful handoff context, but it should not be counted as an included SDK implementation or independently reproduced build.

The integration instructions require generated USART/USB/FDCAN setup, adding product sources/includes, forwarding CDC reception to `ProductApp_USB_CDC_Receive`, calling `ProductApp_Init()` and repeatedly `ProductApp_Process()`, and routing HAL callbacks to the appropriate transport/driver modules. The checked-in main/callback files provide that application structure. Re-generating CubeMX code must preserve these hooks.

Buffer sizes, maximum payloads, UART assignments, timeouts, and capability flags are centralized in `product_config.h`; baud and transaction parameters are also configurable through commands. This project's source does not implement general Flash persistence for all product settings. Task 2's persistent FDCAN configuration must not be attributed to Task 4 by association.

The code is modular but still has prototype limits: partial transport writes and overflow reporting need stronger end-to-end recovery; parser errors are not fully reported; the host skeleton does not consume completion events; concurrent asynchronous commands require careful state/context handling; and broader vehicle/protocol coverage is not established. No evidence here demonstrates full hardware-in-loop regression, automotive qualification, or a completed multi-platform SDK.

The device has one K-Line transaction state/context and is not a parallel transaction queue. Current code rejects new raw operations as BUSY **before** replacing an active context; the regression definition checks sequence 41 remains correlated after rejecting 42. Host discovery/keepalive can continue while it serializes physical transactions and waits for completion. P3 waiting is an accepted internal state, canceled by teardown; it does not queue additional KWP operations.

The transport writes a packet into a ring byte by byte and reports whether the entire encoding was queued. If space runs out partway through, a prefix may already have been placed in the ring; callers frequently discard the Boolean send result. Thus the current design has bounded storage and an overflow counter, but not an atomic whole-packet enqueue/retry contract. This is the concrete meaning of the remaining transport-overflow limitation.

### 6.20 Worked session, wire examples, and timing budget

The following workflow and encoded vectors were assembled for the **14 November 0.1.1 baseline** and are not a hardware transcript. Command/event grammar stays compatible in current 0.1.2, but current hello version payload is `01 00 01 02`, and optimized KWP completion can arrive earlier. Version-dependent CRC/example bytes below remain explicitly historical.

| Stage | Host action and expected interpretation |
|---|---|
| Discover | Baseline hello payload `01 00 01 01`; current 0.1.2 payload `01 00 01 02`. Capability payload remains `1F 00 00 00`. |
| Claim | Send SESSION_CLAIM; require OK. Begin periodic keepalive before allowing long waits or human input. |
| Configure physical link | If needed, set K-Line baud with KLINE_CONFIGURE while idle; 10400 is already the default. |
| Open KWP | Send the 17-byte open payload below with a chosen sequence. Require the immediate ACCEPTED, then wait for `0x9101` with the same sequence. Only final OK establishes successful local open. |
| Use the session | For the documented compatibility case, send the communication request and wait for `0x9102`, then send the desired vehicle-specific action and wait again. Host supplies bytes without their checksum. |
| Maintain ownership | Continue SESSION_KEEPALIVE independently of UI activity and command completion. A normal request does not extend the five-second owner lease. |
| End normally | KWP_CLOSE_SESSION, then SESSION_RELEASE. Current release also performs silent local cleanup. |
| Recover after timeout | Recognize `0x9301`; discard the ended operation's expected completion, claim again, and reopen KWP from CLOSED under the current cleanup implementation. |

With 5-ms interbyte delay, 100-ms echo timeout, 500-ms response timeout, max RX 64, verify/discard echo, success index 4/value C1, and four-byte start request, the open payload is:

```text
05 00 64 00 F4 01 40 00 02 04 C1 04 00 81 46 F0 81
```

The meaning of each group follows the field order in Section 6.13. Its full packet at sequence 20 is:

```text
04 01 01 14 03 01 11 01 02 11 02 05 02 64 04 F4 01 40
05 02 04 C1 04 07 81 46 F0 81 E4 F9 00
```

These are COBS-encoded wire bytes; the last zero is the delimiter, not part of the COBS body. For a smaller transparent example, a HELLO request at sequence 1 is:

```text
Decoded header + CRC:
01 01 01 00 01 00 00 00 00 00 2C 67

COBS-encoded wire packet:
04 01 01 01 02 01 01 01 01 01 03 2C 67 00

Baseline 0.1.1 HELLO response decoded header + version payload + CRC:
01 02 01 00 01 00 00 00 04 00 01 00 01 01 F8 67

Same response encoded on the wire:
04 01 02 01 02 01 01 01 02 04 02 01 05 01 01 F8 67 00
```

These examples were calculated and round-tripped through the included Python packet implementation without creating a serial client. They preserve the byte order, version interpretation, CRC coverage, zero-byte encoding, and packet delimiter needed for a report figure or technical appendix.

For the historical 14 November schedule, 10400/8-N-1 gives about 0.962 ms per byte; five TX bytes plus four 5-ms gaps give 24.8 ms. Adding 50-ms fast init, an extra two-ms guard, and the old 500-ms response window gives approximately **577 ms** before other delays. This is a historical calculation. Current 0.1.2 folds the guard into high and completes compatible KWP frames by length, so that fixed-window calculation must not be presented as its current expected transaction time.

### 6.21 Exact initialization and interrupt-routing responsibilities

The product initialization order is session manager → command dispatcher → K-Line service/driver → KWP service → CAN service/driver → host transports, followed by registering the current session-cleanup callback. Generated peripheral initialization for GPIO, FDCAN1, UART4, USART3, and USB occurs before `ProductApp_Init()`.

The callback routes are:

| Entry point | Destination |
|---|---|
| UART4/USART3 IRQ handler | `HAL_UART_IRQHandler()` for the generated handle; HAL invokes the callbacks below. |
| `HAL_UART_RxCpltCallback` | Calls both host UART and K-Line RX callbacks; each filters by UART instance before acting. |
| `HAL_UART_TxCpltCallback` | Same instance-filtered routing for TX completion. |
| `HAL_UART_ErrorCallback` | Same instance-filtered routing for restart/error handling. |
| CDC receive | Copies incoming bytes via `ProductApp_USB_CDC_Receive()` and immediately rearms the USB endpoint. |
| FDCAN IRQ handler | HAL FDCAN handler, then product RX FIFO0/error/error-status callbacks. |
| Main loop | Repeated `ProductApp_Process()`, which advances deadlines, consumes buffers, dispatches commands, and queues/sends responses/events. |

Only one central `product_hal_callbacks.c` definition set should be linked. Defining a second set elsewhere causes duplicate symbols or diverts the intended routing. The generated product build lists all 19 product C files, so the layered modules are included in the checked-in build configuration rather than existing only as loose design files.

Time comparisons use `((int32_t)(now - deadline) >= 0)` on the HAL millisecond tick, allowing the short deadlines here to work across unsigned counter wrap. The deadlines remain cooperative: the loop must continue running. This is why transports/transactions avoid long blocking delays and why a host must not interpret a configured millisecond value as an independently measured hard timing guarantee.

### 6.19 Task 4 result supported by the evidence

Within the internship period, the repository supports development of a layered STM32 K-Line/KWP firmware implementation, a common integrity-checked USB/UART API, host ownership, bounded asynchronous transactions, a compatibility model for the earlier SDK, a basic CAN service boundary, and integration documentation/examples.

Current source additionally supports the September teardown fix and November guard/diagnostic improvements. The later local manual reports successful echo, session-open, communication, and unlock observations in a particular setup. Keep those three statements separate when writing the final report: **in-period implementation**, **post-period maintenance**, and **manual-reported hardware observations of unspecified test date**.

<a id="results"></a>

## 7. Results, contribution, and defensible claims

### 7.1 Deliverable and evidence ledger

| Task | Concrete deliverable | Strongest available evidence | Defensible result statement |
|---|---|---|---|
| 1 | Native exchange service, exported C interface, Python wrapper, build/package setup, automation client, diagrams, and test scripts. | `284098c` source and preceding model/binding history. | Developed a Python-accessible C++ prototype that centralizes the security setup sequence and exposes transport/configuration/result APIs. |
| 2 | STM32 binary USB/CAN FD firmware, runtime/Flash configuration, binary TCP frame broker, clients, capture/plot tools, and manual. | June–August source/history, July manual, and inspected saved capture. | Developed an additional CAN FD development interface and shared capture architecture that reduces dependence on the limited licensed setup for these workflows. |
| 2 | Substantial complete-payload capture artifact. | 100,247 parseable stored records, including 99,532 full 270-byte records; details in Section 5.14. | Demonstrated a saved capture artifact at substantial scale; do not equate this with a lossless raw-CAN benchmark. |
| 2 | Larger test reported in development history. | `7c813fa` message reports testing with 120k frames. | Developer-reported test scale, without independent throughput/loss evidence. |
| 4 | Common framed USB/UART API and layered K-Line/KWP firmware, host ownership, configuration, classic CAN service boundary, documentation, and Python example. | `db60f75` source and architecture/protocol/migration files. | Implemented a configurable diagnostic firmware architecture that moves timing and transaction responsibilities onto the module. |
| 4, later | Ownership cleanup and UART guard/diagnostic improvements. | `55b9956`, `99a14e0` diffs. | Continued maintenance after the evaluation period improved local-session recovery and diagnosis of physical/UART transition errors. |
| 4, later manual | Echo, start-session, communication, and unlock observations. | Untracked v1.1 interface manual. | Manual-reported hardware observations for a particular setup, with unspecified test date. |

### 7.2 What to combine rather than count twice

- Treat `STM32`, `hub`, and `STM_broker` as alternative stages of Task 2's CAN/capture solution. Explain the change in ownership/reassembly boundaries once.
- Treat the duplicate trigger/logger/viewer and signing helpers as reused application logic around alternative transports. Do not claim each copy as a separately designed algorithm.
- Treat `cpplib`, `testlib`, the earlier C-extension work, and the native-library wrapper as the progression toward Task 1's final binding approach.
- Treat `SDV_diagrams` and `Key_Exchange_lib/diagram` as complementary models of the original system and proposed library, not implementations of every class shown.
- Count generated HAL/CMSIS/USB middleware, startup files, and build outputs as project dependencies/artifacts. The number of tracked files or inserted lines is not a measure of code personally authored.
- Discuss CIR preconditions and capture under Task 2 only to explain the adapter workload. Task 7 processing and Tasks 8/9 labeling/ML are distinct responsibilities.
- Keep the Task 2 adapter and Task 4 product CAN layer separate: related hardware concepts do not make their protocol, feature completeness, persistence, or timing configuration identical.

### 7.3 Claims to avoid and accurate replacements

| Overstatement | Accurate replacement supported here |
|---|---|
| “I bypassed the security mechanism.” | “I automated the required security setup so feature tests did not have to reproduce it manually.” |
| “I implemented all of SecOC.” | “I prototyped the diagnostic security-access and key-provisioning workflow used before feature testing.” |
| “The library is production-secure.” | “The development prototype integrates OpenSSL. The old fallback was removed in later hardening; plaintext/test-material handling and missing production qualification remain limitations.” |
| “The STM32 replaces Vector.” | “The STM32 provides an additional CAN/CAN FD path for selected development and capture workflows.” |
| “The binary protocol is 43% faster.” | “For an example 64-byte extended-ID frame, the binary representation is 79 bytes versus 139 ASCII bytes; actual throughput was not measured here.” |
| “120,000 frames proves no data loss.” | “The commit reports a 120k-frame test; a separate artifact contains 100,247 complete payload records. Neither supplies independent loss ground truth.” |
| “The viewer computes an STFT.” | “The Task 2 viewer plots complex CIR tap magnitude and phase over time.” |
| “The broker supplies nanosecond CAN timestamps.” | “It serializes host-generated timestamps in a nanosecond integer field.” |
| “Flash persistence is fully production-ready.” | “A versioned CRC-protected last-page record and boot fallback are implemented; linker reservation, endurance, and interruption behavior are not established.” |
| “The K-Line module supports all OBD protocols and CAN FD.” | “It implements the documented K-Line/KWP compatibility path and basic classic CAN; several extension APIs remain incomplete and FD is disabled.” |
| “The module is autonomous vehicle-control software.” | “It is a command-driven module; the host still supplies vehicle-specific feature data and policy.” |
| “Lock/unlock/hazard were all validated.” | “The later manual records session/communication/unlock success; lock was not reached in the cited run and hazard arrays were unavailable.” |
| “The September and November fixes were delivered during the internship.” | “They are later maintenance, included separately from the April–August internship work.” |

### 7.4 Stored firmware build artifacts: additional quantitative reference

The **14 November read-only inspection** of then-existing ELF32/ARM files gave the following sizes. These are historical artifact observations. Current generated outputs contain user changes and were not remeasured/rebuilt for this review; the table is not a current source-to-image match, runtime measurement, or proof a 0.1.2 image was flashed.

| Property, bytes | Task 2 `CANFD.elf` | Task 4 `KLINE_USBtoUART.elf` |
|---|---:|---:|
| File size including debug/symbol information | 1,193,124 | 1,377,344 |
| Vector table | 472 | 472 |
| `.text` | 45,052 | 58,764 |
| `.rodata` | 140 | 152 |
| All allocated stored read-only sections, including small init/unwind sections | 45,672 | 59,404 |
| Initialized `.data` | 420 | 388 |
| `.bss` | 19,980 | 16,496 |
| Heap/stack reservation section, including alignment | 1,536 | 1,540 |
| Allocated NOBITS total (`.bss` plus heap/stack reservation) | 21,516 | 18,036 |

An approximate Flash-backed allocated-data total is read-only stored sections plus the initialized-data load image: **46,092 bytes** for CANFD and **59,792 bytes** for K-Line. The much larger ELF file sizes include debugging information and must not be called firmware Flash usage. Static section sizes do not measure worst-case stack depth, heap growth, interrupt load, latency, or capture throughput. These quantities are useful implementation context only if presented with that distinction.

<a id="lessons"></a>

## 8. Engineering decisions and lessons for the report

### 8.1 Boundaries made the work reusable

Across the tasks, the main design pattern is to isolate responsibilities that change for different reasons:

| Boundary | Why it mattered | Example of the resulting flexibility |
|---|---|---|
| Exchange core / transport | Cryptographic sequencing should not depend on one CAN device. | Native service calls payload callbacks; Python selects and manages communication. |
| Serial owner / applications | One port must serve several consumers without receive contention. | Broker fans incoming frames out to independent trigger/logger/viewer processes. |
| Raw frames / radar payloads | Generic communication and application-specific interpretation have different reuse goals. | Generic broker supports arbitrary frame clients; hub demonstrates centralized CIR reassembly. |
| Configuration / capture | Reinitializing a peripheral and streaming live data require different ownership and latency behavior. | Direct configure/save utility precedes the frame-only broker. |
| Host transport / packet protocol | USB and UART should carry the same command semantics. | Task 4 gives each transport its own decoder but shares dispatcher/services. |
| Physical K-Line / transactions / vehicle functions | Pin timing, echo/timeout handling, and vehicle action selection are different layers. | Driver generates pulses; KWP service validates responses; host selects feature payloads. |

These are supported design explanations, not evidence that every alternative was formally benchmarked. In the report, explain the tradeoff: each boundary reduces repeated logic and coupling, but adds interfaces, buffering, state, and integration work that must be validated.

### 8.2 Debugging required reasoning across layers

Useful concrete stories are:

1. **Serial ownership:** apparent application access problems led to an explicit single-owner process and TCP distribution. The solution concerned resource ownership, not only parsing a frame correctly.
2. **Receive-consumer contention:** independent ISO-TP purposes needed queues behind one dispatcher; otherwise readers could consume traffic intended for each other.
3. **Large-frame representation:** ASCII expansion became a reason to retain payloads as binary, while queueing and diagnostics remained necessary because representation efficiency alone does not prevent overflow.
4. **Persistence versus startup:** saving settings was insufficient if application startup overwrote them; separating direct configuration from the live broker made this contract clearer.
5. **K-Line echo timing:** echo can arrive after the last TX-complete callback, so transaction logic must model both physical directions rather than assume transmission completion means all echo has been consumed.
6. **Ownership versus protocol state:** the later stale-session fix shows that clearing a resource owner without clearing callbacks and KWP state leaves hidden state behind.
7. **HAL callback ordering:** the November diagnostic fix shows how a recovery call can erase the error it is supposed to help diagnose. Capturing state before rearming is part of reliable observability.
8. **Electrical versus software behavior:** the later manual's pull-up/echo account shows why protocol errors may require inspecting the physical line and transceiver environment as well as code.

For a report confined to the internship, use the first five as in-period engineering themes and place the last three in an explicitly dated follow-up discussion where appropriate. The precise day a particular lesson was personally learned is not established by the repository.

### 8.3 Professional skills supported by specific artifacts

| Skill | Concrete example to discuss |
|---|---|
| Understanding an unfamiliar system | Class/activity/state/sequence diagrams documenting security flow and its dependencies before extraction into a utility. |
| Interface design | Opaque C ABI, byte-oriented callbacks, versioned packets, explicit statuses, and correlated completion events. |
| Cross-language integration | Python/C++ conversion, callback lifetime, shared-library dependency resolution, and package/build boundaries. |
| Embedded development | Clock and pin mapping, FDCAN bit timing/DLC, interrupt callbacks, GPIO/UART mode switching, and Flash record storage. |
| Concurrency and resource management | Single COM owner, dispatcher queues, per-client writers, controlled FlowControl ownership, and session teardown. |
| Troubleshooting | Serial logging, firmware counters/high-water marks, checksum/CRC checks, error snapshots, and stage-specific diagnostics. |
| Documentation and handoff | Firmware manual, running instructions, protocol layouts, migration mapping, architecture notes, integration steps, and examples. |
| Scope and evidence discipline | Distinguishing prototypes from final paths, reported tests from measured artifacts, and implementation from validation. |
| Version control | Tracking design evolution, renames, correction of an accidental replacement, and source/build compatibility across later revisions. |

### 8.4 Suggested text for the surrounding report sections

The paragraphs below are draft wording grounded in the technical evidence. The author should adapt personal reflections to their own experience.

**Introduction / task scope:** “These tasks focused on improving the development environment around embedded automotive features. Rather than implementing one isolated feature, I worked on the prerequisites that made hardware testing practical: security initialization, CAN communication, and vehicle diagnostic access. The common objective was to turn repeated setup and low-level communication details into reusable interfaces, allowing later tests and applications to concentrate on the feature under development.”

**Challenges:** “A recurring challenge was that communication correctness depended on several layers working together. A Python request could be well formed while the underlying bus timing, serial ownership, response routing, or physical signal was still incorrect. This required me to reason about the complete path from an application API to interrupt callbacks and the external transceiver. I also had to distinguish failures of protocol state from failures of the transport itself.”

**Technology discussion:** “The work connected software-engineering concepts from my studies to embedded constraints. State machines made diagnostic sequences explicit; modular interfaces separated transport from service logic; and queues and callbacks coordinated asynchronous events. On the hardware-facing side, I applied these ideas to CAN FD timing, USB CDC buffering, K-Line initialization pulses, UART echo behavior, and Flash-backed configuration.”

**Results:** “The security task produced a Python-facing native prototype for the setup sequence used before feature tests. The CAN task produced an additional STM32-based communication path with persistent configuration and a broker for separate applications. The K-Line task produced a layered command API that moved physical timing and transaction handling into firmware. The repository also contains documentation and examples intended to make these utilities understandable and reusable by another engineer.”

**Lessons:** “The main lesson was that making a utility reusable requires more than making one successful request. Ownership, buffer limits, timeouts, error information, version compatibility, and cleanup all become part of the interface contract. I also learned to separate an implemented feature from evidence that it has been validated: a test script, a successful status message, and a complete capture file each answer different questions.”

### 8.5 Teamwork and communication: what the code can and cannot supply

The repository demonstrates communication through artifacts: diagrams to explain system behavior, stable interfaces to connect native and Python code, running instructions for multiple processes, a migration table from the earlier SDK, and manuals separating operator use from developer extension. These are concrete handoff contributions.

It does not establish who reviewed each design, what was said in a meeting, sprint estimates, acceptance decisions, exact demonstration dates, feedback from a particular colleague, or whether a deadline was met. The final report can add those facts from the author's own records, but should not derive them from commit volume or invent them to fill the teamwork section. This is the remaining non-code information boundary, not a reason to re-open the implementation when writing technical sections.

<a id="history"></a>

## 9. Complete local commit inventory and scope classification

Dates follow the local Git author-date calendar. Descriptions explain relevance rather than reproducing every informal subject. The table now accounts for all **41** locally reachable commits, including unrelated work and later maintenance; the original 38 rows are retained and three later rows added.

| # | Commit | Date | Scope and meaning for this draft |
|---:|---|---|---|
| 1 | `f023253` | 7 Apr 2026 | Task 1: initial Python model of master/anchor key agreement and encrypted material transfer. |
| 2 | `60237e2` | 8 Apr 2026 | Task 1: initial class/state diagrams of the security setup system. |
| 3 | `751b852` | 8 Apr 2026 | Task 1: updated diagram notes image; documentation refinement. |
| 4 | `c94d2ea` | 13 Apr 2026 | Task 1: dependency-focused CAN TP, cryptography, class and sequence diagrams. |
| 5 | `3aa0135` | 13 Apr 2026 | Task 1: diagram cleanup and more detailed key-exchange class model. |
| 6 | `f6ccc30` | 13 Apr 2026 | Task 1: message-handler model and dependency refinements. |
| 7 | `53a2a46` | 17 Apr 2026 | Task 1 preparation: CAN practice, C/Python-extension experiment, activity/data-path diagrams and reorganization. |
| 8 | `1110af0` | 17 Apr 2026 | Task 1 preparation: refinement of the earlier C extension example. |
| 9 | `3cb297d` | 17 Apr 2026 | Task 1 preparation: `cpplib`/pybind11 arithmetic test replacing the earlier extension experiment. |
| 10 | `ad9d270` | 17 Apr 2026 | Task 1: library class/data-flow design and binding-experiment changes. |
| 11 | `56f7132` | 19 Apr 2026 | Task 1: revised library class and sequence diagrams. |
| 12 | `98364f1` | 20 Apr 2026 | Task 1: callback/Python-CAN integration direction in revised sequence diagram. |
| 13 | `284098c` | 24 Apr 2026 | Task 1: native library, C ABI, wrapper, crypto/build assets, automation client and test/examples. |
| 14 | `37376b1` | 5 May 2026 | Separate `Agent` tools work; outside selected tasks. |
| 15 | `7ac1e5e` | 5 May 2026 | Separate `Agent` safeguard changes; outside selected tasks. |
| 16 | `e30bd40` | 5 May 2026 | Separate `Agent` extensibility refactor; outside selected tasks. |
| 17 | `1dfd087` | 7 May 2026 | Mainly `Agent` provider refactor; also relocated broader SDV diagrams now used as Task 1 modeling evidence. No new security protocol inferred from the move. |
| 18 | `3f49350` | 18 May 2026 | Separate assistant tools/refactor; outside selected tasks. |
| 19 | `e58be15` | 20 May 2026 | Separate LM Studio/assistant integration; outside selected tasks. |
| 20 | `58d1c94` | 17 Jun 2026 | Task 2: initial serial CAN scripts and sender experiment. |
| 21 | `e513668` | 19 Jun 2026 | Task 2: SLCAN COM owner and brokered send/receive. |
| 22 | `94df0e1` | 19 Jun 2026 | Task 2: runtime configuration helpers, custom SLCAN methods, serial send/config experiments. |
| 23 | `ab06e2f` | 21 Jun 2026 | Task 2: raw serial logging and debug support. |
| 24 | `5ced449` | 22 Jun 2026 | Task 2: persistent configuration/owner variants; message records a receive issue that could not be recreated. |
| 25 | `c12847c` | 29 Jun 2026 | Task 2: CIR trigger, passive logger/viewer, wakeup and bus helpers. |
| 26 | `d41920c` | 29 Jun 2026 | Task 2: viewer channel/factory compatibility adjustment. |
| 27 | `04a4fcf` | 29 Jun 2026 | Task 2: binary direct transport, no-broker and smoke-test experiments; removal/replacement of earlier helpers. |
| 28 | `535954c` | 30 Jun 2026 | Task 2: central CIR hub/capture experiment and binary configuration support. |
| 29 | `496aa98` | 30 Jun 2026 | Task 2: capture artifact growth and ignore-file changes; not a separate feature. |
| 30 | `181f735` | 30 Jun 2026 | Task 2: move/consolidate experiments under `STM32`; introduce `STM_broker` binary frame broker and separate direct configuration. |
| 31 | `7c813fa` | 2 Jul 2026 | Task 2: cleanup/renaming, script adjustments, count helper, and developer-reported 120k-frame test. |
| 32 | `113c438` | 2 Jul 2026 | Task 2: remove active broker spool writes and retain unbounded receive queues. |
| 33 | `7b41164` | 18 Jul 2026 | Task 2: CAN FD user/developer manual, including root DOCX. |
| 34 | `38d9831` | 1 Aug 2026 | Task 2 file accidentally replaced with large conversation-like content; corrected next relevant commit. Do not count as feature expansion. |
| 35 | `ff24155` | 7 Aug 2026 | Corrected that `STM32/cir_trigger.py` replacement. |
| 36 | `db60f75` | 7 Aug 2026 | Tasks 2 and 4: tracked STM32 firmware projects and adjusted bus factories/imports. Vendor/generated files and build outputs are included in the large file count. |
| 37 | `55b9956` | 20 Sep 2026 | Task 4 post-period: silent cleanup of stale ownership/KWP/K-Line state and related service diagnostics. |
| 38 | `99a14e0` | 14 Nov 2026 | Task 4 post-period: fast-init RX guard, raw UART error capture/accessor, and associated generated/build updates. |
| 39 | `e68565f` | 23 Nov 2026 | Task 4 post-period: firmware 0.1.2, TIM2 physical timing, RX timestamps, length-aware KWP completion, P1/P3 policies, cancellation/context checks, and native regression/build helpers. |
| 40 | `0d9a010` | 25 Nov 2026 | Tasks 1/2 post-period: separate broker provisioning/key handoff, operational security/control helpers, pacing/status/connection behavior, and capture changes. Present A0/A5 implementation and untracked diagnostics are distinguished from legacy physical records. |
| 41 | `517bda3` | 25 Nov 2026 | Task 1 post-period: strict response/material checks, genuine ECDH failure behavior, versioned native wrapper, deadlines/callback errors, final default session, corrected examples, and independent-peer tests. |

Author labels vary between personal, fixed-term, and external-work identities. They do not by themselves prove separate contributors or the organizational acceptance status of a change. The user's task context and evaluation establish the intended internship attribution; the code documents implementation content.

<a id="source-index"></a>

## 10. Provenance labels — explanations already embedded

This index records component/document names only. The explanations are embedded in this reference, including current revisions and results in Section 12. It contains no requirement to retrieve technical content from a code link.

| Source group | Local sources | What this draft extracted |
|---|---|---|
| Evaluation and report guidance | Internship Evaluation.docx (`Internship%20Evaluation.docx`), Internship_report.docx (`Internship_report.docx`) | Selected task descriptions, internship period, report structure, decision/rationale emphasis. |
| Task 1 native state/API | service implementation (`Key_Exchange_lib/lib/src/KeyExchange_Service.cpp`), service header (`Key_Exchange_lib/lib/src/KeyExchange_Service.hpp`), C header (`Key_Exchange_lib/lib/include/KeyExchange_Interface.h`), C exports (`Key_Exchange_lib/lib/src/KeyExchange_Interface.cpp`) | States, UDS payloads, callbacks, timeout behavior, lifecycle, diagnostics. |
| Task 1 cryptography | EC/hash helpers (`Key_Exchange_lib/lib/third_party/cryptography/cryptography.cpp`), AES helper (`Key_Exchange_lib/lib/third_party/cryptography/AES128.cpp`) | Key sizes/representations, signatures, derivation, CBC behavior, simulation fallback. |
| Task 1 Python and packaging | native wrapper (`Key_Exchange_lib/lib/src/keyexchange/_native.py`), CMake (`Key_Exchange_lib/lib/CMakeLists.txt`), package configuration (`Key_Exchange_lib/lib/pyproject.toml`), README (`Key_Exchange_lib/lib/README.md`), example (`Key_Exchange_lib/lib/test/test.py`) | Loading/binding/lifetime, build targets, packaging, example/test discrepancies. |
| Task 1 automation | anchor client (`libtest/libtestlib/src/anchor_keyexchange/client.py`), hardware test script (`libtest/test.py`), client README (`libtest/libtestlib/README.md`) | JSON config, IDs, custom ISO-TP, key generation/output, wakeup, deadlines. |
| Task 1 models | `SDV_diagrams/*.puml`, `Key_Exchange_lib/diagram/*.puml`, historical initial Python test | Original dependency model, extraction rationale, evolution from sketches to actual API. |
| Task 2 firmware | main firmware (`firmware/STM32/CANFD/Core/Src/main.c`), CubeMX project (`firmware/STM32/CANFD/CANFD.ioc`), USB callbacks (`firmware/STM32/CANFD/USB_Device/App/usbd_cdc_if.c`), linker script (`firmware/STM32/CANFD/STM32G431C8UX_FLASH.ld`) | Binary protocol, buffers, active/pending settings, Flash persistence, timing/pins, status, linker caveat. |
| Task 2 firmware manual | July DOCX manual (`STM32_CAN_FD_Over_Serial_Manual.docx`) | Firmware V1.3 reference, clocks/pins, boot-pin policy, binary/legacy distinction, extension guidance. |
| Task 2 final host path | COM owner (`STM_broker/COM_owner.py`), serial bus (`STM_broker/stm32_binary_can_bus.py`), TCP client (`STM_broker/create_can_bus_stm.py`), direct configuration (`STM_broker/runtime_configuration.py`), settings (`STM_broker/setting.py`) | Ownership, framing, threading/queues, metadata, ACK limits, configuration process. |
| Task 2 applications | trigger (`STM_broker/cir_trigger.py`), logger (`STM_broker/cir_raw_log.py`), viewer (`STM_broker/cir_spectrogram_viewer.py`), counter (`STM_broker/counted_frames.py`) | Diagnostic preconditions, FlowControl ownership, periodic messages, CIR structure, CSV, magnitude/phase. |
| Task 2 variants | `STM32/*.py`, hub (`hub/cir_capture_hub_binary.py`), hub bus factory (`hub/create_can_bus.py`), current STM32 factory (`STM32/create_can_bus.py`) | SLCAN/JSON/direct/hub alternatives and current Vector-factory caveat. |
| Task 2 capture and handoff | saved capture (`hub/_cir_capture_payloads.cirbin`), running instructions (`test.md`), local broker manual (`docs/STM32_CAN_FD_Over_Serial_User_Developer_Manual.md`), local requirements (`STM_broker/requirements.txt`) | Artifact count, sequence reset, reproduction steps, environment/import limitations. |
| Task 4 packet and ownership | `firmware/STM32/KLINE_USBtoUART/Core/Src/product/{packet_codec,cobs,crc16_ccitt,transport_manager,command_dispatcher,session_manager,event_manager}.c` | Shared USB/UART framing, validation, command routing, ownership, asynchronous events. |
| Task 4 physical and protocol | K-Line driver (`firmware/STM32/KLINE_USBtoUART/Core/Src/product/kline_driver.c`), transaction service (`firmware/STM32/KLINE_USBtoUART/Core/Src/product/kline_service.c`), KWP service (`firmware/STM32/KLINE_USBtoUART/Core/Src/product/kwp_service.c`) | Timing states, echo/deadlines, checksum/session logic, later error/cleanup behavior. |
| Task 4 configuration/extensions | `Core/Inc/product/{product_config,product_types,command_ids}.h` and `Core/Src/product/{device_service,can_driver,can_service,product_app,ring_buffer,timebase}.c` under the K-Line project | Sizes, status/command IDs, capabilities, CAN scope, superloop and cleanup hooks. |
| Task 4 design and migration | architecture (`firmware/STM32/KLINE_USBtoUART/docs/ARCHITECTURE.md`), protocol (`firmware/STM32/KLINE_USBtoUART/docs/PROTOCOL.md`), migration (`firmware/STM32/KLINE_USBtoUART/docs/MIGRATION_FROM_JETSON_SDK.md`), integration (`firmware/STM32/KLINE_USBtoUART/integration/STM32CUBEIDE_INTEGRATION.md`) | Layer responsibilities, SDK mapping, generated-code integration, proposed bring-up checks. |
| Task 4 host/manual | Python skeleton (`firmware/STM32/KLINE_USBtoUART/examples/python/obd_module_client.py`), local v1.1 manual (`firmware/STM32/KLINE_USBtoUART/STM32G431_KLINE_Firmware_Interface_Manual_v1.1.md`), developer/user manual skeletons | Host event gap, later reported tests, vehicle payload scope, intended handoff and incomplete product documentation. |
| Shared embedded build and stored images | Both STM32 projects' `Debug/*/subdir.mk`, `Debug/makefile`, linker scripts, and stored CANFD ELF (`firmware/STM32/CANFD/Debug/CANFD.elf`) / K-Line ELF (`firmware/STM32/KLINE_USBtoUART/Debug/KLINE_USBtoUART.elf`) | Target/ABI/compiler/linker settings, relocation caveat, read-only image section sizes, and distinction from runtime profiling. |
| Task 4 exact UART flag values and callback routing | HAL UART header (`firmware/STM32/KLINE_USBtoUART/Drivers/STM32G4xx_HAL_Driver/Inc/stm32g4xx_hal_uart.h`), product callback router (`firmware/STM32/KLINE_USBtoUART/Core/Src/product/product_hal_callbacks.c`) | Raw diagnostic bit values and the instance-filtered path from interrupts to host/K-Line services. |
| Entire chronology | Local Git history, all 41 reachable commits; relevant historical versions/diffs | Dates, progression, duplicate/moved experiments, corrections, and post-period distinction. |

Some source groups use compact brace notation to list several files; those entries are descriptive paths, not shell commands. The current local manuals/requirements are part of this reviewed working snapshot even where Git does not yet track them.

<a id="coverage-audit"></a>

## 11. Standalone coverage audit and preparation record

### 11.1 Coverage required for writing the technical report

The document was checked by topic rather than only by file count. Each row below identifies the actual explanation available in this document; none requires following a source link to obtain its technical content.

| Information a report writer needs | Included reference |
|---|---|
| Why the work was needed and how each task helps the team | Sections 1.1, 4.1, 5.1, 6.1, and the report-ready wording. |
| The report's requested sections and what belongs in each | Section 2 and Sections 7–8. |
| Terms needed to explain the technology | Sections 3.2–3.4; task-specific terminology is expanded where introduced. |
| Original system and reason for extracting a library | Section 4.3 includes the service/broker/CAN-provider data path, signal representations, supervisor scope, and what the smaller library retained. |
| Task 1 internals and callable interface | Sections 4.4–4.10 include ownership, callbacks, states, UDS bytes, key formats, crypto processing, numeric return values, buffers, timeouts/retries, transport behavior, and output contracts. |
| Task 1 example and build differences | Sections 4.2, 4.10–4.11 separate exploratory bindings, both test runners, random/fixed material, plaintext/ciphertext files, native build, and Python packaging. |
| Task 2 hardware and bus configuration | Sections 5.4–5.5 include pins, clocks, physical-layer role, bit timing formulas/values, DLC, filters, TDC, and mode choices. |
| Task 2 exact communication formats | Sections 5.6–5.10 include legacy ASCII, binary USB types/fields/CRC/errors, complete status offsets, config request/readback offsets, TCP framing/handshake, and worked packets. |
| Task 2 execution, memory/queue boundaries, and persistence | Sections 5.8–5.11 explain ISR/main-loop/USB completion, queue sizes, counter semantics, native Flash record/CRC32, apply/save/erase/reboot differences, and owner/application concurrency. |
| Task 2 application workload and visualization | Sections 5.12–5.13 include control IDs/payloads, sequence/timer/CMAC rules, single FlowControl ownership, CIR format, mean-centered plotting, logging, and counting behavior. |
| How all duplicated CAN approaches relate | Sections 5.2–5.3, 5.11, 5.14, and 7.2 consolidate direct, SLCAN/JSON, application hub, final binary broker, and current Vector comparison paths. |
| Task 4 product architecture and host/device contract | Sections 6.3–6.8 explain hardware separation, layer responsibilities, exact packet/status/command structure, capabilities, ownership, and keepalive. |
| Task 4 physical and protocol behavior | Sections 6.9–6.13 include timing states, byte pacing, echo choices, timeout start/completion policy, checksum algorithm, KWP progression, complete command payloads, and event contracts. |
| Task 4 host integration and concrete examples | Sections 6.14 and 6.18–6.21 include compatibility payloads, client limitations, discovery/open/request/release sequence, COBS/CRC examples, timing-budget calculation, initialization, and callbacks. |
| Exact later fixes and why they mattered | Sections 6.15–6.16 separate ownership teardown/callback state from the RX guard/HAL error-ordering issue and retain their post-internship dates. |
| Build configuration and quantitative artifacts | Section 3.5, Section 4.11, Section 5.14, and Section 7.4 distinguish build settings, stored captures/images, and actual measurements. |
| What can be claimed as a result | Sections 7.1 and 7.3 identify supported deliverables, measured/countable artifacts, reported observations, and unsupported generalizations. |
| Development progression and what changed in every local commit | Section 9 accounts for all 41 commits, including out-of-scope work, moves/corrections, generated files, and later maintenance. |
| All added clarification questions and newer source differences | Section 12 embeds current changes/results. The separate answer document explicitly addresses all 44 IDs, without replacing answers by code pointers. |
| Lessons and concrete technical decisions | Section 8 ties modularity, ownership, buffering, recovery, versioning, documentation, and debugging to specific implementation examples. |

### 11.2 Preparation and offline verification

The draft was prepared by extracting paragraph/table content from the two internship DOCX files and the July CAN manual, reading relevant current sources/manuals, inventorying all local commit history, inspecting the relevant historical changes, and parsing the stored CIR binary and ELF files without modifying them. The standalone audit additionally checked the full diagnostic/error contracts, runner/output differences, plotting transformation, legacy/final protocol differences, build configuration, and host/module lifecycle examples.

The Task 2 packet examples were generated using the actual pure packing/CRC functions extracted from the configuration utility. Task 4 request/response examples were encoded and decoded through the included Python packet implementation, with type/sequence/command/status/payload preserved. Both CRC helpers returned `0x29B1` for `123456789`. These are offline serialization checks only: no `DeviceClient`/serial object was constructed, no MCU was programmed, and no bus/vehicle action occurred.

Document validation checks internal navigation, balanced code blocks, one inventory row per locally reachable commit, and all 44 answer IDs. Code hyperlinks were replaced with provenance labels, so copying either Markdown file away from the repository does not remove any required technical explanation. The 7 December review used no builds or project-code execution. External-source claims inside local manuals remain labeled documented rather than silently treated as inspected external implementation.

### 11.3 Boundaries that remain unknown rather than requiring code retrieval

For the final internship report, the technical sections can be written from this draft without revisiting the code. The facts that remain unavailable are organizational/personal or validation records outside the repository: exact staff feedback, meeting/demo dates, measured time savings, license/cost numbers, full hardware test matrices, precise vehicle/hardware revisions, and acceptance/sign-off. Omit those claims or add them from actual records; the missing facts should not be filled with invented details.

Unavailable vehicle light-calibration bytes and a missing referenced C++ utility remain genuine missing evidence. The earlier absent CTest example is now historical: current CMake registers existing independent-peer tests. These distinctions are explained here rather than deferred as future extraction. Both documents retain their technical explanations, diagrams, parameter tables, examples, results, and commit account when copied away from the repository.

The clearest overall contribution is the construction of reusable development interfaces around difficult prerequisites. Task 1 makes security initialization callable from a test, Task 2 makes a shared physical CAN connection available to multiple tools, and Task 4 makes low-level diagnostics available through a consistent module API. Each result is strongest when presented with its actual implementation boundary, the reason for that boundary, and the evidence available for it.

<a id="current-revision"></a>

## 12. Current revision and recorded results — 7 December 2026

### 12.1 Version reconciliation and evidence boundary

This section embeds the implementation details and newly available records that answer the December question file. It supersedes older baseline behavior where the table below identifies a change. Source/test definitions were read; **no project code, tests, builds, simulators, or hardware tools were executed** for this update.

| Topic | Original/baseline behavior | Current inspected behavior / evidence |
|---|---|---|
| Native ECDH | Substituted hash/fixed bytes on failure. | Strict point/scalar validation; failed derivation returns failure. Added 25 November. |
| Native material/correlation | Any aligned bundle, SID-focused checks, incomplete send check. | Scalar32/bundle96/IV16; exact prefix/length/send checks and optional installed-bundle hash. |
| Completion | Ended at FB41. | Final `10 01`/`50 01` before COMPLETE; zero seed skips signature unlock. |
| Wrapper | Old binary could be loaded; callback exceptions inadequately contained. | Native protocol version 2 required, actual binary path exposed, callback exception/oversize propagated. |
| Provisioning/acquisition integration | Separate examples; CIR independently used Bosch unlock/FE80. | One-shot broker provisioning writes original bundle; acquisition reads it and sends authenticated A0/A5. |
| Radar receive interpretation | Passive native-endian samples, four-byte trailer skipped. | Big-endian samples; trigger verifies freshness/CMAC; passive consumers still do not authenticate. |
| Serial TX/health | Frame-only and unpaced; status/errors not surfaced. | Owner uses 2-ms serialized TX spacing, logs status/errors; client connection state exposed. |
| K-Line completion/timing | Capacity/window waits and superloop-dependent byte gaps; extra guard after 50 ms. | Firmware0.1.2: length-aware KWP modes1/2, TIM2-driven gaps, RX timestamps, P1/P3 guards; RX guard inside high. |
| Validation | June artifact/July scale statement and manual observations. | Later CAN diagnostic failures and legacy authenticated CIR runs are available; current A0/A5 physical validation remains unestablished. |

The 23 November real-key manual contains two time layers: early chapters prescribe corrections based on an external Gen3 source inspection; its current-implementation chapter describes the separate-client design. Some prescribed fixes are now implemented and some earlier described acquisition paths are commented out. This reference resolves the differences against the current host/native code. It does not claim to have inspected the external Gen3 repository or the unavailable Tasks3/5/7 report.

### 12.2 Task 1 current native state, validation, and failure behavior

The current service retains C++17/OpenSSL, opaque C handles, and byte-oriented callbacks. `KeyExchange_GetProtocolVersion()` identifies the corrected native contract as version2; the Python0.2.0 wrapper binds/checks it before creating a handle. A missing/old version causes a rebuild-required error instead of silently using an old installed library. `library_path` reports which native file was selected. These checks identify an interface contract, not independently prove that an arbitrary DLL was built from a named commit.

The successful current sequence is default session → extended session → request InCar1 seed → optional signed unlock → FB40 → FB41 → final default session → COMPLETE. The original detailed-step integers0–8 remain stable; FINAL_DEFAULT_SESSION is appended as9 rather than renumbering COMPLETE7/FAILED8.

| Check | Current rule and failure meaning |
|---|---|
| Configuration | Start requires factory signing scalar exactly32 bytes, original operational bundle exactly96, IV exactly16. Wrong size fails before transport begins. |
| Session response | SID50 plus the exact requested session byte; total length2 or6. |
| Seed | `67 65` plus a nonempty seed. If every seed byte is zero, generate the ephemeral pair and skip `27 66`, treating the level as already unlocked. |
| Signature unlock | `27 66` plus raw64-byte ECDSA signature; acknowledgment exactly `67 66`. |
| FB40 | Exact `71 01 FB 40` prefix and exactly64 public-key bytes, total68. |
| ECDH | Exact public64/private32; restore uncompressed04 for OpenSSL; call public-point check; require genuine32-byte derived output. No simulation substitute remains. |
| Wrapping | SHA256(secret) truncated to16; AES128-CBC with configured IV, no padding; output must be96 bytes. |
| FB41 | Exact prefix `71 01 FB 41`; total4 or36. Optional32-byte tail must equal SHA256(original96-byte bundle), compared using constant-time comparison. A four-byte acknowledgment has no peer hash proof. |
| Finalization | Send `10 01` and wait for correlated `50 01`; only then set COMPLETE. |
| Send callback | Returned count must equal full UDS request length. Zero/partial/negative result fails. |
| Receive callback | Native length must lie in0..1024. Python rejects oversize responses and exceptions; it does not silently truncate. |
| Negative UDS | Matched three-byte NRC78 is pending; NRC37 delays security retry1000 ms. Other negative replies fail with step/SID/NRC diagnostics. |

The native timeout defaults to30,000 ms and is configured with `set_timeout_ms()`. Start sets a `steady_clock` deadline; each active step checks it. The no-response limit still defaults200 polls and zero disables it. Current FB40 pending handling also uses that accounting, fixing the old exception. The integrated runner disables the poll limit and applies one monotonic30-second default budget. A deadline checked between callbacks is not sufficient if arbitrary callers supply indefinitely blocking callbacks; the new adapter bounds them.

The Python callback wrapper retains callable references. It catches exceptions, stores the original exception, returns -1 to native code, and raises `KeyExchangeError("Transport callback failed: ...")` afterward. This gives a defined path across ctypes rather than allowing an ignored callback exception to look like valid bytes.

The independent offline peer definition is technically stronger than a mock that only returns successful SIDs. It constructs a separate P-256 private key, verifies ECDSA against the test signing public key, consumes the native public point, derives its own wrapping key, decrypts FB41, and compares the exact plaintext bundle. Cases also inject pending/zero seed, wrong session/security/routine prefix, public-point length63/65, invalid point, wrong install hash, material lengths, partial send, callback failure, monotonic deadline, and one-second NRC37 retry. Current CTest registers this existing pytest source with an explicit native DLL environment. **These are source-defined checks, not tests run by this review or an in-period hardware success rate.**

### 12.3 Provisioning client, bounded ISO-TP, and key-file lifecycle

The one-shot broker client is separate from acquisition. It creates its own broker connection, a 100-ms NM worker, and normal11-bit diagnostic ISO-TP with TX`700+n`, RX`720+n`, FD enabled, outgoing data length8, padding55, block size15, and STmin0. BRS is opt-in. It waits300 ms for wakeup before native exchange and uses the existing `can-isotp` implementation instead of the original hand-written sender that ignored peer separation/block-size details.

Its CLI takes anchor0–14 (default1), key-file path, optional signing-key file, IV hex, fixed bundle file, explicit native path, timeout(default30 s, allowed positive up to3600), and BRS flag. Input lengths are checked before use. Existing in-car test credentials/IV supply the default; their literal bytes are not needed for the report and are not reproduced.

`DiagnosticTransport` serializes transactions with an RLock. Receive waits are50 ms clipped by remaining overall time; send timeout is at most1 second, also clipped. A stopping transport or oversized response raises instead of returning a success-like value. The exchange adapter configures the native timeout, disables poll-count exhaustion, starts, prints step changes, and uses1-ms stop-aware waits. It returns the original bundle only after success. Cleanup stops NM, stops started ISO-TP, and closes only that client subscription; the shared COM owner remains running.

The handoff file is sibling `keys.txt` independent of working directory:

```text
# Operational keys: six AES-128 keys in provisioning order
anchor_id=1
trip_counter=0
bundle=<192 hex digits representing the original 96 bytes>
```

The loader requires exactly those three entries, rejects duplicate/unknown/missing fields, validates anchor0–14, exact bundle96, and trip0..FFFFFF, and can require a matching anchor. It does not accept the encrypted96-byte FB41 ciphertext as equivalent operational material merely because its size matches: the producer must preserve the original input.

Save writes a temporary file in the same directory, flushes/fsyncs it, and replaces the destination; failed exchange does not replace the prior completed bundle. The one-shot client also prints plaintext material. Acquisition calls `reserve_trip()` before connecting: load matching keys, fail if trip exhausted, increment trip, save, then use that fixed trip for the run. A new exchange writes a new bundle with trip0. Key files are ignored by Git; plaintext storage/printing is still development handling, not an encrypted keystore. Atomic replacement does not provide multi-process reservation locking. One freshness-master trigger should run at a time, and acquisition must stop before replacing the installed bundle.

The six16-byte slots, now explicit in host code, are:

| Bytes | Key | Current role |
|---|---|---|
| 0–15 | UWB encryption | Reserved for configured UWB encrypted traffic; current verified radar profile is unencrypted. |
| 16–31 | UWB M2A MAC | UWB SysCtrl tag and A0/A5 master-command authentication. |
| 32–47 | UWB A2M MAC | Anchor UWB logical-channel MAC material. |
| 48–63 | BLE encryption | BLE logical-channel encryption material where enabled. |
| 64–79 | BLE M2A MAC | BLE SysCtrl tag. |
| 80–95 | BLE A2M MAC | Current received A1/A2/A6 authentication, matching the documented logical BLE channel. |

The later manual attributes this ordering/channel configuration to external firmware inspection. Current host code implements it; that does not by itself establish the exact flashed external firmware or the original April interpretation of every bundle slot.

### 12.4 Current freshness, SysCtrl, TimeSync, and authenticated radar control

Current settings select anchor1/COM6, localhost29537, serial line coding115200, and serial CAN TX interval0.002 s. Addressing derives diagnostic701/721, CIR FC401/RX421, and target mask bit1. Old anchor8 values708/728/408/428 remain historical comparisons. Security level65/66 is not a synonym for node index, and Bosch61/62 is not interchangeable with InCar1 provisioning.

Full freshness is eight bytes:

```text
trip:u24_be | reset:u24_be | ((message_count << 1) | (reset & 1)):u16_be
trip/reset range: 1..FFFFFF; message count range: 1..7FFF
```

The wire security envelope is `raw || freshness[-1] || CMAC3`. CMAC3 is the first three AES-CMAC bytes over `counter_id || raw || full_freshness8`. Master broadcast counter ID is4F; received application counter ID is`80|anchor`. A SecurityContext holds current and previous reset epochs and TX/RX counters under one RLock. Receive reconstruction retains/advances the high count portion once on low-seven-bit rollover; it does not brute-force candidates. At least128 missing messages can make reconstruction ambiguous. A constant-time tag comparison precedes updating the stored count, so rejected/replayed data cannot advance state.

Trip is reserved once per trigger run; reset begins1. SysCtrl sends the first current reset, then increments reset about once per second, retaining the preceding receive epoch and resetting the master transmit count. SysCtrl fields remain trip bytes9–11 and reset12–14 in a 64-byte frame on ID350. The input `03 05 || trip3 || reset3` now has two different tags: BLE M2A at15–17 and UWB M2A at28–30. The old cloned-zero-key tag and incrementing-trip-every-second behavior are historical, not current.

TimeSync on ID50 now sends two **eight-byte, unauthenticated** frames in this configured profile: SYNC10 carries elapsed whole seconds; FUP18 carries subsecond nanoseconds. The sender uses monotonic elapsed time and a modulo16 sequence, with nominal10-ms gap then990-ms wait. The old modulo17/low32 nanoseconds/twelve-byte CMAC FUP is no longer the active profile. This is source-configured compatibility; it is not a claim that every vehicle's TimeSync is unauthenticated.

The preserved radar parameter record is19 bytes: prefix`00 0A 00 09`, then `(rf_port << (2*anchor)).to_bytes(4,big)`, then suffix`0D 01 01 00 40 02 E4 00 1A 00 01`. RF port allows0/1/2, default1; node index0–14. The code identifies use case1 as CPD and permits0/1, report config1/3. Meanings of every preserved radio byte are not established here and must not be invented.

Current acquisition sends standard CAN-FD ID170 with already-built single-frame ISO-TP PCI:

| Item | Start | Stop |
|---|---|---|
| Raw PDU ID/encryption | A0,00 | A5,00 |
| Body | type02, target mask:u16_be, request_id:u8, use_case:u8, report_config:u8, parameters19 | type02, mask:u16_be, request_id:u8, use_case:u8 |
| Authentication | UWB M2A key, counter ID4F, shared full freshness | Same contract with next master count. |
| Raw+security PDU length |31 bytes |11 bytes |
| Single-frame prefix |00, PDU length |00, PDU length |
| Padded CAN data length |48, padding CC |16, padding CC |
| Required ACK | Authenticated A1 | Authenticated A6 |

A1/A6 raw acknowledgment is five bytes: PDU ID, zero encryption flag, request ID, use case, response code. The receiver validates envelope/freshness first. Control accepts only matching request/use-case and response code0 within three seconds; unrelated ACKs do not extend the deadline. After A1, the trigger additionally waits up to three seconds for authenticated A2 with the requested use-case bit. An acknowledgment alone is not reported as active streaming.

The startup order is validate/reserve keys before connection → dispatcher/NM →100-ms wake interval → CIR ISO-TP → TimeSync/SysCtrl/receiver → initial SysCtrl readiness(max1.5 s) →100-ms settling →A0 →A1 →validA2 →running. Worker exceptions/disconnect set failure. On exit or startup failure after attempting A0, the trigger attempts A5 while NM, SysCtrl, routing, and reception remain active, then requires A6. It subsequently sets stop, joins workers, stops started ISO-TP, and closes the client. A stop failure is reported; it does not mask an already-propagating primary error. No new verified-stream TCP service/port29538 is present.

### 12.5 CIR layout and passive-versus-verified consumers

The authenticated A2 raw body is266 bytes for64 taps: PDU/encryption/use-case/status, packet index:u16_be, timestamp:u32_be, real64×int16_be, imaginary64×int16_be. Its security trailer makes the received reassembled PDU270 bytes. Current verified parser requires that exact profile. It reports use-case mask, status, packet index, timestamp ticks, real, and imaginary arrays. Encrypted application profiles are rejected rather than silently decoded as plaintext.

The trigger verifies A1/A2/A6 through one shared receive freshness stream using BLE A2M material. Logger/viewer use independent broker subscriptions and passive ISO-TP callbacks, never FlowControl; they do not need/load the operational key file. Logger retains complete received payloads in the original CSV interface. Viewer uses explicit big-endian sample arrays, computes magnitude and phase, mean-centers magnitude per frame across taps, and plots up to1000 columns every100 ms. Its legacy header comments mentioning little-endian do not override the executed parser expressions.

Passive plots are therefore unauthenticated visualizations even when the trigger has independently accepted authenticated records. Their x axis is frame index, not resampled sensor time. Neither raw plotting nor an intact packet count demonstrates no sensor gaps/duplicates or calibrated signal quality. No STFT is implemented in this viewer, and no connection to the separate Qorvo labeling/ML work is established by this repository.

### 12.6 Current adapter pacing, status, and diagnostic tooling

The minimal binary USB/TCP frame formats in Section 5 remain unchanged. Current serial transport enforces pacing **at the actual write boundary**, under one lock shared by all broker client senders. It waits until the next permitted CAN TX time, allocates the rolling packet sequence inside that lock, writes, and records the next slot from monotonic time. Non-CAN controls do not reset the gap. Stop interrupts a waiting sender. Invalid negative/nonfinite intervals fail before opening serial. The default broker interval is2 ms; the transport constructor can be configured separately.

This addresses finite FDCAN TX-FIFO submission pressure: fast CF/control producers can otherwise fill the peripheral queue even when individual producers appear paced. It is not an application-level delivery acknowledgment or a measured throughput guarantee. Firmware rejects full FIFO with error04; successful submission still emits no positive per-frame ACK.

Current owner logs ERROR packet sequence/code/description and decodes STAT health: open/listen, warning/passive/bus-off, nominal/data last errors, TEC/REC, free FIFO slots, received count, and HAL-queued TX count. Error names map0 no-error,1 stuff,2 form,3 ACK,4 bit1,5 bit0,6 CRC,7 no-change. Unhealthy status is logged as warning. Clients expose connection-state on reader exit; the trigger reacts, but no automatic reconnect/replay is implemented.

Connection-state here describes TCP, not a full hardware heartbeat. A serial-reader exception can terminate its loop while the broker still has open TCP clients. A connected socket or successful SEND cannot by itself prove live serial reception, healthy CAN, or peer acknowledgment.

Direct configuration supports a read-only option that queries settings without applying/saving. Its ordinary configured path still applies/saves the dictionary. Separate diagnostic tooling checks register-derived clocks/timing/pinmux/mode, internal loopback, single-node symptoms, exact two-node delivery, and transceiver feedback where compatible diagnostic firmware exists. Temporary diagnostic configuration refuses Flash save and attempts restoration even on failure. Optional GPIO/register probe functions in archived helpers are not guaranteed commands in the known-working production HEX; tool availability and physical adapter capabilities must not be conflated.

Source-defined regression examples include an unpaced12-frame burst with a modeled three-slot FIFO accepting3/rejecting9, paced submission preserving the burst, concurrent senders preserving sequence/order/gaps, invalid intervals, and cancellation during a wait. Those expected assertions are not new physical performance results or test passes recorded by this review.

### 12.7 Task 4 firmware 0.1.2: physical timing, response boundaries, and compatibility

Commit `e68565f`, 23 November, changes the firmware patch version to2, keeps protocol version1, and preserves command IDs, payload layouts, statuses, event IDs, and correlation. Current hello payload is `01 00 01 02`; capability mask remains1F. A host must continue to distinguish ACCEPTED from final event success even though compatible responses can now complete much sooner.

**Hardware timebase:** driver initialization configures TIM2 as a 32-bit 1-MHz free-running counter. It derives the timer clock from APB1, doubles it when the APB prescaler requires, and fails initialization unless the result is at least1 MHz and evenly divisible by1 MHz. Channel1 is internal output compare, with no output pin. Scheduling disables the prior compare, writes CCR1/callback, clears status, enables the interrupt, and generates a compare event if the deadline passed during setup. The IRQ cancels the one-shot before invoking its callback. Cancel clears the interrupt/callback under saved/restored PRIMASK.

**Physical TX:** nonzero interbyte delay sends one USART3 byte, then the UART TC callback records microsecond completion, advances the index, and arms TIM2 for `complete + delay_ms*1000`. The compare callback launches the next byte. This keeps configured P4 spacing independent of superloop progress. Explicit zero delay submits the entire buffer once. Abort/reset/error cancels compare and transfers before state cleanup, preventing a pending byte from launching afterward.

**Fast init:** the nominal low/high durations remain25/25 ms. Compare timing raises TX at25 ms, restores PB10 AF around48 ms, holds RX suspended through a full2-ms transition guard, then clears transition-only UART state and rearms at about50 ms. Delayed compare delivery/StartCommunication launch beyond the roughly1-ms tolerance returns TX_ERROR rather than silently extending timing. The initial KWP start request deliberately skips the normal inter-request P3 guard after successful fast init. This replaces the old extra two-ms delay after a50-ms waveform.

**Timed RX:** the byte ring now has a parallel512-entry32-bit arrival-time array, adding2048 bytes of source-defined timestamp storage. RX IRQ records arrival times and latest bus activity; TX completion also updates activity. Ring overflow becomes an active driver/service error rather than merely losing bytes silently. HAL error flags are captured before rearming as described in Section 6.16.

**Internal response policy:** a policy structure adds `length_field_completion`, `length_offset`, `length_bias`, `inter_request_min_ms`, and `response_interbyte_max_ms`. These are internal C fields, not new wire parameters. KWP applies:

```text
length-aware = echo mode is DISCARD or VERIFY_AND_DISCARD
length_offset = 3
length_bias = 5
P1 maximum = 20 ms
P3 minimum quiet = 55 ms, except initial StartCommunication after fast init
```

After byte3 arrives, expected total is its value+5. If that exceeds the requested/buffer bound, the transaction fails RX_OVERFLOW. At exactly the expected size it marks the frame complete and stops appending bytes. The KWP checksum is at total-1 and modes1/2 now require exact frame length; the open success-byte check is still configurable. Frame-complete callbacks/events remain in service processing, not arbitrary host/transport interrupt context.

RX timestamps mark completion of a character, while P1 refers to the inter-character gap. The allowed difference therefore includes `20,000 us + ceil(10,000,000/baud)`—about20,962 us at10400/8-N-1. It uses recorded arrivals even when the superloop drains a backlog, so a delayed reader cannot hide a real invalid gap. Partial frames fail at the P1 or overall deadline. The overall receive origin is captured final TX/echo time, so a late loop does not grant another500-ms window. There is no universal ten-ms silence heuristic.

Subsequent KWP requests can return ACCEPTED while in a new WAIT_BUS state. Physical transmission begins only after55 ms since recorded bus activity. Late/unrequested RX bytes extend that quiet interval even after the prior complete frame. Close/abort/release/owner timeout cancels waiting or scheduled TX. The service still does not queue parallel KWP requests. Current raw-command handling rejects BUSY before replacing an active completion context, preserving the initiating sequence/event.

Raw KLINE_TRANSCEIVE and KWP echo mode0 retain the old capacity/window policy and can return nonempty partial raw data as OK at timeout. They receive no implicit KWP frame-length/P3 semantics. Device lease timeout remains five seconds, refreshed only by claim/keepalive, and no ECU keepalive is generated. The included Python client still lacks a completed asynchronous event/keepalive engine.

The native regression source defines seven groups: early completion/raw compatibility; P1/bounds/backlog/late frames; timer P4/zero-gap/cancellation; BUSY correlation/ring overflow/error diagnostics; KWP P3/ownership cleanup; wrap/checksum; and fast-init failure/close. Examples assert AF48 ms/RX50 ms, retained5-ms gaps without running the superloop, valid20-ms versus invalid21-ms gaps, correct cancellation while waiting, and sequence41 retained after rejecting42. Those simulated assertions are available evidence of coverage intent. They were not compiled/run here and are not scope measurements. The manual explicitly requests bench verification before calling0.1.2 ECU-validated.

For report comparison, a 13-byte TX at10400 with12 five-ms gaps takes about72.5 ms. A13-byte no-gap RX takes about12.5 ms; adding25–50 ms hypothetical ECU turnaround gives110–135 ms completion before the next55-ms quiet requirement. This is the manual's **calculated scenario**, not a measured reduction from573 ms. The actual line and interrupt-load timing remain validation work outside the records available here.

### 12.8 Newly available recorded results: successes and failures kept separate

The following facts were read from existing reports; none was newly executed. Dates are later than the internship. The reports are present working-directory artifacts, not proof all test utilities or records were committed on their runtime date.

| Record / local period | Recorded setup and result | What it establishes and does not establish |
|---|---|---|
| 23 November internal diagnostic | Internal format checks passed; COM6 analysis says5/5; readback shows80-MHz,500k/2M, AF9 PB8/PB9. | Supports configured controller/software path; register-derived bitrate is not oscillator or peer-link measurement. |
| 23 November separate-board reset investigation | Initially REC127/error-passive; standard clean-state test aborted before external sends. Readback has nSWBOOT0/nBOOT0/nBOOT1 all1; reset entered DFU. No firmware/option bytes written. | Supports a boot-selection problem in that device. Its serial identity differs from COM6, so the settings cannot be assigned to every board. |
| 23 November COM6 normal/local-feedback test | Started clean; one normal classic TX produced bit0_error and TEC136, with no completed peer receipt. During separate pin sampling PB9 was low in29/40 snapshots and PB8 high in all40. | Supports a local TX-to-RX feedback issue, not which component/wire/logic level caused it. |
| 23 November cleanup |126 internal echoes reported; original normal/open configuration restored; TEC/REC0, no bus-off. Record persistence remained false. | Supports volatile restoration/clean state, not Flash save/power-cycle/endurance testing. |
| 23–24 November pulse records | One16-cycle50-us low/high transceiver result RX_STUCK_HIGH; a distinct pin-feedback record PASS; voltage session INTERRUPTED with stop confirmed. | Separate probes/setups, not an aggregate proof the transceiver and CAN bus passed. |
| 24 November two-node classic | Exact expected frame absent in both directions after roughly1-second waits; controller error states; TWO_NODE_PATH_FAILED. State-oriented attempt aborted before cases. | Explicit failures; do not claim successful two-node FD/BRS compatibility from these files. |
| 27 November legacy baseline | Bosch segmented `27 62` received STM32 error04; unlock false; no CIR. | Recorded FIFO-full symptom during real diagnostic sending. |
| 27 November paced legacy attempt | Unlock/start/stop succeed without recorded firmware error, but initial paced run has0 CIR. | Pacing corrected a submission symptom; application readiness/security was still a separate issue. |
| 27 November real-key control/capture experiments | Real operational SysCtrl/authentication followed by received application PDUs; variants include time-sync/start-order/keepalive changes. | Supports distinct application prerequisites; not a controlled proof every single variant alone caused success. |
| 27 November about13:58 local,10-second observation |999 application PDUs,999 authenticated,999 64-tap layouts verified;5,171 recorded CAN_RX events;1,162 serial CAN_TX events;11 authenticated SysCtrl observations; no recorded firmware error; confirmed stop `6E FE80`. | Stronger version-specific physical application record; not maximum adapter capacity, independent no-loss ground truth, or current A0/A5 validation. |
| 27 November about13:59 local,3-second restart |295 authenticated/layout-verified CIR PDUs; observed trip advances6→7 across these two records; confirmed FE80 stop, no recorded firmware error. | A later legacy restart example, not evidence every client automatically reconnects or every deployment reserves counters correctly. |

The successful records identify an external **Downloads legacy broker/application copy**, not simply every file at current HEAD. Metadata distinguishes a probe-injected pacing override from an already-present source pacing interval: `tx_pacing_added=false` together with `source_tx_interval=0.002` does **not** mean the successful run was unpaced.

The sanitized successful diagnostic sequence is `10 03` →`50 03 ...`, `27 61` →pending78→`67 61 + seed`, `27 62 + signature` →pending78→`67 62`, FE80 start→`6E FE80`, periodic suppressed-response TesterPresent`3E80`, and FE80 stop→`6E FE80`. Its recorded requests do not contain FB40/FB41. Consequently it proves neither native provisioning in that run nor physical A0/A5/A1/A6 acceptance. The current real-key manual explicitly distinguishes the expected A0/A5 refactor from these legacy observations.

User-reported measurements in one CAN investigation were supply4.8 V, S pin0.73 V, idle CRX about4.0 V and CTX about3.3 V, relative to module ground, with the anchor disconnected. Analysis discusses a TJA1051/non-VIO module, but approximate values do not prove its exact fitted variant or root cause. The record's electrical interpretation should not be presented as this review's independently verified component qualification. Complete cable length/termination/BOM/instrument/author information is not established.

No adequate matched physical record establishes Flash save→power-cycle→reload, deliberate corrupt record fallback, power interruption, endurance, every parser corruption/queue-full recovery, or a full hot-unplug matrix. Available diagnostic test definitions guard against saving during temporary configuration and check restoration, malformed formats, failure status, and exact peer matching. Their presence is not a test pass or an in-period acceptance result.

### 12.9 How the 44 answers change the final-report evidence account

The separate answer document covers T1-01..13, T2-01..16, and T4-01..15. This reference embeds the corresponding technical explanations, so the answers do not defer extraction back to code. The main resolved differences are:

- The permissive native prototype and strict current library are different dated revisions.
- The originally conceptual native/broker relationship now has an implemented separate-client/file handoff.
- Six operational keys, temporary wrapping key, signing scalar, and ciphertext are distinct objects with explicit roles.
- Old Bosch/FE80 acquisition, authenticated current A0/A5 acquisition, passive visualization, and authenticated trigger acceptance are different paths.
- The viewer's executed big-endian decoding supersedes its stale little-endian comment; plotting still mean-centers and still is not STFT.
- Owner-side status/pacing and client connection health improved, but per-frame delivery ACK, replay, and automatic reconnect remain absent.
- The0.1.2 timing policy is implemented and has source-defined simulated coverage; measured ECU timing is not established.
- Later physical failure records and successful legacy application records can both be reported, with their setups and scope preserved.

Unresolved facts are genuinely not established by the repository: original requester/reviewer/maintainer roles, acceptance/handover dates, exact in-period physical test matrix, delivered source-to-binary pair, adoption/resource savings, and unavailable external host/calibration material. This is not a request to reopen the code later. State the supported result and its limit, or add an actual personal/organizational record if available. Do not turn architecture properties into undocumented motives, test definitions into passed runs, or later repairs into internship achievements.