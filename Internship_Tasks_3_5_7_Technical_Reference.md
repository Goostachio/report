# Internship technical reference: SDV maintenance, Android dashboard, and child-presence detection

**Author of the work:** Đào Hồng Minh

**Evaluation tasks covered:** 3, 5, and 7

**Project:** KeyKeeper Software Defined Vehicle (SDV) proof of concept

**Reference prepared:** 15 November 2026

**Purpose:** A detailed source of facts, technical explanations, decisions, and report-writing material. The explanations below are intended to stand on their own; the file and commit references provide traceability rather than requiring another code review.

**Standalone use:** This document is the technical reference for writing the task 3, 5, and 7 chapters after leaving the workspace. Architecture, behavior, contracts, important implementation values, change rationale, examples, and validation limits are recorded in the document itself. Source filenames and commit hashes are optional provenance, not instructions to reopen the repository. Where an exact value or result cannot be established from the available evidence, that gap is stated explicitly rather than deferred to an unspecified code lookup. This is a report-writing reference, not a replacement source distribution or a claim that an unavailable hardware/algorithm specification has been reconstructed.

## Contents

1. [Scope, evidence, and interpretation](#1-scope-evidence-and-interpretation)
2. [Project context and the inherited system](#2-project-context-and-the-inherited-system)
3. [Task 3 — Maintaining compatibility as the system changed](#3-task-3--maintaining-compatibility-as-the-system-changed)
4. [Task 5 — Making the Qt dashboard an independently buildable Android application](#4-task-5--making-the-qt-dashboard-an-independently-buildable-android-application)
5. [Task 7 — Moving CPD acquisition control and processing into the main SDV device](#5-task-7--moving-cpd-acquisition-control-and-processing-into-the-main-sdv-device)
6. [Validation and the strength of the evidence](#6-validation-and-the-strength-of-the-evidence)
7. [Consolidated development timeline](#7-consolidated-development-timeline)
8. [Material mapped to the internship report sections](#8-material-mapped-to-the-internship-report-sections)
9. [Technical reference tables and terminology](#9-technical-reference-tables-and-terminology)
10. [Source map and boundaries for the final report](#10-source-map-and-boundaries-for-the-final-report)

## 1. Scope, evidence, and interpretation

### 1.1 What this reference covers

The three evaluation tasks describe connected parts of one engineering effort:

| Evaluation task | Contribution described in this reference | Central engineering question |
|---|---|---|
| **3: SDV compatibility and maintenance** | A WebSocket/JSON-to-KUKSA router; legacy head-unit networking; localization and vehicle-action behavior; host integration of an STM32 K-Line gateway; build, deployment, logging, and startup maintenance; key-exchange receive and retry corrections. | How can an existing demonstration keep working when its software interfaces, hardware connections, and execution platforms change at different times? |
| **5: Linux Qt dashboard to Android** | A reproducible CMake/Qt/NDK dependency and packaging pipeline, an Android client build configuration, application metadata and platform adaptation, APK production and installation procedures, and connectivity to the remotely hosted services. | How can the team control its own dashboard changes while continuing to use another team's Android head unit? |
| **7: UWB radar integration for CPD** | Main-device radar control, CAN-FD/ISO-TP CIR reception, data decoding, bounded asynchronous processing, a C++ adaptation of provided signal-processing algorithms, parameter alignment, service lifecycle integration, and stream-liveness handling. | How can the anchors collect radar measurements while the main SDV computer owns processing and application behavior? |

Task 6 overlaps with task 3 in the S32G3 deployment path. This reference includes the software changes needed to maintain compatibility on that platform. It does **not** reconstruct a Yocto image-development task: the inspected repository does not provide the board's complete Yocto layers, image build history, or hardware bring-up records. Similarly, the STM32 firmware tasks are separate evaluation items. Here, the emphasis is the SDV host's use of that hardware, not a claim that the firmware source is present in this repository.

### 1.2 Evidence used

The review used both Word documents in the repository root, the project's documentation, the source code at the checked-out revision, relevant local branches and remote-tracking references already available locally, and commit differences. No remote fetch, deployment, target-board modification, or source-code change was needed to prepare this reference.

The starting checkout was `with_SecOC_turned_on`, at `932caeaa` (13 August 2026). That checkout contains the most developed CPD implementation inspected here. It is not a complete superset of the other branches:

| Evidence snapshot | Why it matters |
|---|---|
| `932caeaa`, checked-out CPD/SecOC branch | Current 64-tap C++ detector, direct CAN CPD source, pipeline, watchdog, shared backbone, and the final ranging changes on this branch. |
| `feature/adapt_emc_version`, especially `4e5eba5a` / equivalent `d12b7775` | STM32 K-Line host client and associated service changes that are absent from the checked-out CPD branch. |
| `chore` / `develop`, especially `3e5b4f36` | September build-orchestration consolidation, standalone manual, and build-mode regression tests. |
| `153-featurefix-baseline-for-cantp-library`, at `dae9b650` | September adaptation of key-exchange waiting and retries to the newer CAN-stack receive interface. |

Where these lines differ, this reference identifies the implementation and its status. It does not combine mutually exclusive branch behaviors into an imaginary single deployed version.

### 1.3 Attribution and dates

For the work from **5 May 2026 onward**, all commit identities are treated as the same contributor, following the author's explicit clarification. Different account names are therefore not presented as different people. Rebased, cherry-picked, and merged copies of the same change are consolidated by purpose.

The routing foundation has author dates in April and early May, but was committed into the inspected line on 22 May. For example, the router introduction is author-dated 22 April (`a73d3ef9`), its route-table update 23 April (`b2fb6ee5`), localization routing adaptation 29 April (`4d9bbb33`), and key-exchange display gap filling 3 May (`b352614d`). These are included because they establish the maintenance sequence explicitly identified by the author. They should not be relabelled as first authored on 5 May. The clearly dated May sequence begins with `0f100237`, author-dated 5 May, and `ba5f47fe`, author-dated 6 May.

The evaluation's printed end date is not used as a cutoff. Relevant maintenance through September is included. Locally visible November stash objects contain the two report documents; they do not establish an additional November implementation milestone for these tasks.

### 1.4 How to read claims in this document

The following distinctions matter when converting this reference into the final report:

- **Inherited implementation:** existing architecture, service behavior, dashboard components, vendor libraries, generated model code, or supplied algorithms that formed the starting point.
- **Implemented contribution:** behavior established by the inspected changes and source.
- **Engineering rationale:** an explanation supported by the code and the project context; where a contemporaneous decision record is unavailable, this is an interpretation of why the approach addresses the problem.
- **Validation:** the particular behavior checked by a test, a historical record, or an available artifact. Passing a local protocol test does not establish target-board interoperability or occupant-detection accuracy.
- **Author-supplied context:** the team's lack of control over the earlier Android build and the earlier CPD processing location. These are contextual facts supplied for this draft; source code alone cannot reconstruct the original hardware installation or organizational discussions.

## 2. Project context and the inherited system

### 2.1 Purpose of KeyKeeper SDV

KeyKeeper is described in the project documentation as a team experimentation platform for Perfectly Keyless concepts. Its relevant functions are secure communication with vehicle anchors, UWB ranging and proximity/localization, vehicle lock/light interactions, and child-presence detection. The useful framing for the internship report is a **proof of concept for moving vehicle features into software services on a main computing platform**.

An anchor is a vehicle-side communication/sensing device. In the ranging use case, anchors provide distance observations associated with a mobile device. In the CPD use case, a radar-capable anchor provides complex channel impulse responses from which motion and periodic breathing can be estimated. These are different measurement functions even when they share a CAN network and some infrastructure.

The documentation describes three architectural variants: independently compiled service executables communicating with a dashboard through KUKSA, a dashboard and services compiled together, and container-oriented deployment. These variants explain why the repository contains more than one launch path and more than one dashboard form. They are historical alternatives, not separate internship achievements to count repeatedly.

The top-level README calls the dashboard web-based in places. The implementation relevant to task 5 is a **C++ Qt Widgets application**, including `.ui` forms, C++ widgets, resources, and Android packaging. The report should follow the source on this point.

### 2.2 The inherited software layers

| Layer | Components and responsibilities |
|---|---|
| User interface | Qt dashboard: key-exchange progress, ranging/localization display, CPD status, and vehicle-function controls. A socket-oriented dashboard variant uses the legacy JSON protocol. |
| Application services | C++ key exchange, ranging, localization, K-Line vehicle actions, and CPD application behavior. |
| Internal SDK | KUKSA client API, message helpers, jobs/thread pools, logging, configuration, cryptography, CAN transport, serial handling, and shared data interfaces. |
| Signal distribution | A Rust KUKSA databroker, accessed through gRPC and generated Protocol Buffers messages. Public data represents application-facing state and commands; private data represents CAN-facing values and internal coordination. |
| CAN integration | Python DBC/VSS feeder: decode CAN messages into named signals; publish them to the databroker; convert selected VSS actuator changes back to CAN messages. |
| Deployment | CMake, Bash, Docker, local/native execution, remote feeder arrangements, and later S32G3-native services with systemd management. |

**VSS** gives signals hierarchical names and types, such as `Vehicle.Body.PK...`. A **DBC** defines the CAN message identifier, bit positions, byte order, and interpretation of each signal. The feeder is the bridge between those representations. A **Protocol Buffers** schema describes RPC messages; `protoc` and the gRPC plugin generate C++ code from it. These are separate kinds of schema, and mismatches at either boundary can break an otherwise compilable service.

### 2.3 The inherited hardware and ownership mismatch

The original installation assumed a particular set of devices, wiring, serial ports, addresses, and software interfaces. The author's context adds an important organizational boundary: the earlier Android head-unit dashboard was built by a different team, and the SDV team could not freely rebuild and modify it.

That made the integration problem larger than adjusting a function call. The head-unit application expected its existing WebSocket service names, JSON fields, and network destinations. The maintained backend increasingly used KUKSA signal APIs. Some hardware-facing services assumed Jetson-specific connections; later work needed an S32G3 host and an STM32 gateway. CPD had a board-specific acquisition/processing workflow that did not fit the desired main-device architecture.

The internship contribution therefore developed along three connected boundaries:

```text
Legacy application contract         Controlled application build
          |                                    |
     task 3 router                       task 5 Android APK
          |                                    |
          +------------ KUKSA public API ------+
                               |
                       SDV feature services
                               |
                   CAN / private signal layer
                               |
                  anchors and vehicle gateway
                               ^
                    task 7 radar integration
```

### 2.4 Before-and-after comparison

| Area | Inherited situation | Resulting contribution |
|---|---|---|
| Legacy dashboard connection | Existing Android application and JSON protocol had to be accommodated. | Router translated commands and state between that contract and the backend's KUKSA APIs. |
| Head-unit networking | Application destinations and actual Wi-Fi networks did not line up; reconnects could remove routing state. | Host aliases, NAT/forwarding, Android policy routes, persistent repair, and later a direct LAN client path. |
| Dashboard change ownership | Team depended on another team's application build. | Team-owned Qt-to-Android build and APK deployment workflow. |
| Vehicle action interface | Jetson UART and host-managed KWP timing were assumed. | SDV host could delegate timing-sensitive K-Line work through a framed STM32 gateway. |
| Platform deployment | Multiple manually selected development arrangements. | Explicit build/run variants, remote deployment, board-owned service startup, logging, and checks for dependencies. |
| Localization/action behavior | Existing calculations and repeated broker requests could produce unstable display/action behavior or treat missing data poorly. | Threshold calibration, coherent display snapshots, state-aware vehicle requests, bounded lock retries, and invalid-distance handling. |
| CPD responsibility | Separate, hardware-specific acquisition and Python processing workflow; SDV consumed a reported result. | Main-device C++ service controls collection and processes raw CIR observations, then publishes its own result. |
| CPD reliability | Acquisition state and result availability could diverge. | Session generation, history resets, bounded queues, age checks, and first-frame/inter-frame watchdogs. |

### 2.5 What a KUKSA operation actually means in this implementation

There are two different data fields behind the service API. Keeping them distinct explains the complete command path without requiring the RPC helper source:

| Project helper | Underlying VAL v1 operation | Meaning in this project |
|---|---|---|
| `msg::SetMessageToCan` → `SetMultipleSignalAPI_v1` | gRPC `Set`, selecting `FIELD_ACTUATOR_TARGET` | Request values that the feeder can turn into physical CAN transmission. |
| `msg::FeedVehicleAPI` → `FeedMultipleSignalAPI_v1` | gRPC `Set`, selecting `FIELD_VALUE` | Publish current application or coordination state that other services read. |
| `msg::GetMessageFromCan` → `GetMultipleSignalAPI_v1` | gRPC `Get`; extract each returned entry's `value` | Read current published values into a typed path/value map. Despite its name, it can read software-only coordination paths as well as CAN-derived values. |
| `SubMultipleSignalAPI_v1` | Streaming gRPC `Subscribe`, requesting `FIELD_VALUE` | Receive maps of changed current values; one subscription response is queued as one map. |

For example, a dashboard START command writes the **current value** of the public CPD `RadarSession` signal. `CPDApp` reads it and begins acquisition. When the service sends a CAN request through the retained feeder path, it writes the private signal's **actuator target**. The feeder observes that target, encodes a DBC message, and transmits it. A received CAN frame is decoded and published back as **current values**. Confusing these fields can leave a command visible in the broker without creating the intended CAN transmission.

Each ordinary request helper creates a gRPC channel/stub for the configured `host:port`; the inspected channel uses `InsecureChannelCredentials`. Typed map entries are converted into protobuf datapoints and placed into a multi-entry request. A successful RPC and a zero broker error code return `EXIT_SUCCESS` (zero), which the `msg` layer maps to `MSG_SUCCESS`. Some inherited API comments say “1 on success”; the implementation and call-site checks use zero.

The subscription uses a completion queue and 50 ms polling of that queue so it can observe a stop flag and cancel the RPC. That 50 ms is a local wait/check interval, not a maximum network delivery delay. The synchronous Get/Set helpers do not set a per-call deadline in the inspected code. Consequently, an outer service's nominal poll period or protocol deadline must not be described as a guaranteed wall-clock bound on every possible gRPC stall.

The value-extraction helper explicitly handles unsigned 64-bit, unsigned 32-bit, and signed 32-bit datapoints; unhandled protobuf value cases fall back to unsigned zero. The outgoing converter accepts more C++ alternatives. This asymmetry is an inherited limitation of the selected API implementation, relevant when extending the signal schema; it is not a general property of KUKSA or Protocol Buffers.

The inherited `Service::Run` checks public-broker connectivity before initialization. After a failed connection check it waits 50 seconds before retrying. Some services execute their long-running work inside `Init`, while the shared backbone uses its own worker lifecycle. The systemd pre-start checks described later independently wait for **both** broker TCP endpoints. These layers help startup ordering, but neither a successful TCP connect nor public-broker connectivity proves that an anchor is ready for a particular application request.

## 3. Task 3 — Maintaining compatibility as the system changed

### 3.1 Problem and responsibility

The task was to preserve useful system behavior while the project moved between legacy head-unit integration, Jetson Orin operation, and S32G3 execution. Maintenance included interfaces, asynchronous state handling, physical communication assumptions, deployment paths, and failure recovery.

The first major responsibility was routing: keep the existing head-unit application usable against the newer backend. Later responsibilities expanded to hardware-facing behavior and the tools used to build, deploy, observe, and restart that backend. This is a useful progression for the report because it explains why apparently different changes belong to one maintenance task.

### 3.2 WebSocket/JSON-to-KUKSA routing

#### Existing communication contracts

The Python COM server is a WebSocket message dispatcher. Clients register a `client_id`; subsequent messages identify sender and receiver. It forwards messages to registered clients and reports protocol errors. The bridge does not replace this server. It joins that network as the service endpoints expected by the legacy dashboard.

`WebsocketRouter` is implemented in `CDS/SDK/Websocket/src/websocket_router.cpp/.hpp`, with an executable entry point in `websocket_main.cpp`. It registers three endpoints:

- `KeyExchangeService`
- `RangingService`
- `LocalizeService`

Each endpoint owns its WebSocket client, Boost.Asio context, and worker thread. The router owns the run/stop lifecycle and joins the threads during shutdown. It polls for queued incoming messages and publishes backend state with nominal 10 ms periods. These are configured loop periods, not measured end-to-end latency guarantees.

#### Command conversion

The command routing table matches both the intended receiver and the command string. This keeps all accepted legacy command mappings visible in one place instead of distributing them through repeated string checks.

| Legacy receiver | `message` command | Backend operation |
|---|---|---|
| `KeyExchangeService` | `start_keyexchange` | Set key-exchange start state and anchor index through the public message API. |
| `KeyExchangeService` | `reset_keyexchange` | Set reset state. |
| `KeyExchangeService` | `stop_keyexchange` | Set stop state. |
| `RangingService` | `start_ranging` | Set `RANGING_START`. |
| `RangingService` | `stop_ranging` | Set `RANGING_STOP`. |
| `LocalizeService` | `start_localize` | Set `LOCALIZE_START` and enable localization publication to the dashboard. |
| `LocalizeService` | `stop_localize` | Set `LOCALIZE_STOP` and disable that publication. |

A representative inbound message is:

```json
{
  "type": "message",
  "sender": "IVIClient",
  "receiver": "RangingService",
  "message": "start_ranging"
}
```

The router validates that `receiver` and `message` exist and are strings. It ignores the protocol's `Done` message and logs commands with no route. For recognized commands, the `msg` SDK functions perform the typed KUKSA operations. For example, ranging status is represented at `Vehicle.Body.PK.RangingServiceStatus`; key exchange uses `Vehicle.Body.PK.KeyExchangeStatusAnchor` and `Vehicle.Body.PK.KeyExchangeAnchorIdx`.

The checked-out older state model starts routed key exchange with `Anchor1`. The later CAN-stack line initializes the ranging-anchor exchange sequence at Anchor 2 and uses renamed state constants. These are version-specific contracts. The report should describe the translation responsibility without implying that every branch uses identical anchor numbering or enumeration values.

#### State conversion and suppression of duplicate updates

The return direction reads public backend state and constructs the existing dashboard's JSON messages. Ranging and localization status are published when their values change. Key exchange includes anchor identity, display state, and the request/response strings expected by the old interface.

Representative display mappings are:

| Stage | Request label | Response label |
|---|---|---|
| Default diagnostic session | `1001` | `5001` |
| Extended session | `1003` | `5003` |
| Security seed | `2765` | `6765` |
| Security unlock | `2766` | `6766` |
| Shared-key routine | `3101FB40` | `7101FB40` |
| Encrypted-key routine | `3101FB41` | `7101FB41` |

These are dashboard-facing labels constructed from the state. They are not a recording of each actual CAN response. The bridge maps `KeyExchangeStop` to a completed display state for the legacy interface. That compatibility mapping must not be used as independent proof that a stopped or failed exchange succeeded on the hardware.

#### Handling a latest-value store as a progress display

The databroker stores the latest value of a state signal. A fast service can advance through several key-exchange states between router polls. Without adaptation, the dashboard may jump over progress steps even though its animation expects an ordered sequence.

The router keeps the last state and anchor index. If a normal progression advances beyond the next expected step, it emits the intervening display steps before the latest step. An anchor change restarts the displayed sequence for that anchor. Repeated values are suppressed. Failure states remain distinct from the normal progression.

This solved a presentation/protocol mismatch. It did **not** turn the databroker into an event log. Reconstructed intermediate messages indicate expected progress ordering; they cannot establish the time of a hardware exchange or prove that every intermediate response was observed by the router.

#### Coherent localization presentation

The router also compensates for partial distance updates. The localization service can write the four anchor distances separately. The router maintains a per-slot cache, replaces a slot when it reads a nonzero value, and waits until all four slots have been populated. It then derives both zone and proximity from the same cached array.

The legacy display uses the nearest anchor to select front-left, front-right, back-right, or back-left. It uses a 200 cm range boundary with 10 cm hysteresis. The actual expressions enter the farther range above **210 cm** and return below or at **190 cm**; a comment describing entry simply above 200 is less precise than the expression. Proximity is the minimum cached distance.

Outgoing `localize_param` messages contain `distance_1` through `distance_4`, `zone`, and `proximity`, encoded as strings to match the legacy contract. These are display-slot names; they should not be mistaken for physical Anchor 1 through Anchor 4 in the later configuration, where the ranging devices are Anchors 2 through 5.

The rationale was to avoid combining a zone computed from one update with distances from another. The cache supplies the latest available value per anchor, not a simultaneous four-anchor sample with a common acquisition timestamp. It also lacks the later service's complete invalid-sentinel treatment. These limits matter if describing this bridge as a temporary compatibility solution.

**Evidence:** `a73d3ef9`, `b2fb6ee5`, `4d9bbb33`, `b352614d`; `COM/COM.py`; `CDS/SDK/Websocket/src/websocket_router.*`.

#### Complete representative protocol exchange

The following examples capture the actual field contract. Example distances and the selected anchor are illustrative values, not recorded measurements.

Each WebSocket endpoint can first register with:

```json
{"type":"register","client_id":"IVIClient"}
```

The server returns `{"type":"register","status":"success"}`. Router-owned service endpoints register the same way using their respective service names. The COM server keeps a mapping from client identity to connection and forwards a message to the connection named by `receiver`. It validates required fields using JSON Schema. It can also accept an initial message and register the connection under its `sender`; explicit registration is the clearer lifecycle. Registration here supplies routing identity, not cryptographic authentication.

For a ranging start, the inbound example already shown is followed by a state publication such as:

```json
{
  "type":"message", "sender":"RangingService", "receiver":"IVIClient",
  "message":"ranging_status", "status":"1"
}
```

For the legacy key-exchange state `SecCreateShareKey=4` on example Anchor 2:

```json
{
  "type":"message", "sender":"KeyExchangeService", "receiver":"IVIClient",
  "message":"Anchor2", "data":"4", "request":"3101FB40",
  "response":"7101FB40", "event":"keyexchange_status",
  "status":"4", "anchorIdx":"2"
}
```

For a nearest front-left distance of 120 cm in the near range:

```json
{
  "type":"message", "sender":"LocalizeService", "receiver":"IVIClient",
  "message":"localize_param",
  "distance_1":"120", "distance_2":"220",
  "distance_3":"350", "distance_4":"250",
  "zone":"5", "proximity":"120"
}
```

The service names route the packet; `message` selects the dashboard operation; numeric strings preserve the existing dashboard's parser expectations. Localize display slot 1 corresponds to the first ranging-array element and thus physical Anchor 2 in the maintained four-anchor configuration. An absent receiver produces a COM protocol error rather than running a backend operation. A successful COM forwarding operation likewise does not certify that the backend or vehicle completed the requested action.

### 3.3 Restoring connectivity to the legacy Android head unit

#### Why application compatibility also required network work

The legacy application expected addresses in `192.168.1.0/24`, while the Wi-Fi deployment used `192.168.8.0/24`. An application can have the correct message protocol and still fail because its hardcoded destination is unreachable. Android also uses interface-specific policy routing; an apparently correct route in the ordinary main table may not govern application traffic.

`setup_network.sh`, introduced on 5 May, automated the relevant configuration:

1. Detect the active Wi-Fi interface and Orin's DHCP address, with manual overrides available.
2. Add `192.168.1.105/24` and `192.168.1.106/24` as host aliases, preserving destinations expected by existing application configurations.
3. Enable IPv4 forwarding and add a checked-before-adding NAT MASQUERADE rule for the legacy subnet.
4. If UFW is active, allow the head-unit subnet to reach the WebSocket and public databroker ports.
5. Install a NetworkManager dispatcher hook to reapply host-side alias/NAT configuration when the interface comes up.
6. Connect to the head unit through ADB and add a route to `192.168.1.0/24` via Orin in Android's **`wlan0` routing table**.
7. Verify the route with `ip route get`, restart the dashboard application, and start a background route watcher.

The script contains development-device operations such as requesting root ADB, selecting an Android user, and attempting a permissive SELinux setting. These are specific to the accessible bench device. The report should describe them as part of that integration environment rather than as general requirements for an Android APK.

#### Repair after reconnect or reboot

`aivi2_route_watcher.sh` addresses the fact that Android can rebuild its policy routes after boot or Wi-Fi reconnection. It polls ADB connectivity, distinguishes online/offline transitions, waits briefly for Android networking to settle, reapplies a missing route, and optionally restarts the application. It also checks for route loss during an already-online session.

The watcher defaults to a 5-second poll interval and writes a separate log. The launch code detaches its standard input/output/error so a background watcher does not hold the parent script's output pipe open. This is a small but practical process-management detail: a command that successfully spawns a background process can still appear to hang if that process retains the captured output stream.

The later controlled-dashboard LAN path simplifies this arrangement: configure the APK with the reachable host address and use a shared subnet, such as head unit `192.168.56.240`, host `192.168.56.100`, and S32G3 `192.168.56.101`. These are recorded bench examples, not platform-mandated addresses.

**Evidence:** `0f100237`, `ba5f47fe`; `setup_network.sh`; `build_environment/scripts/run/aivi2_route_watcher.sh`; the Android build guide.

### 3.4 Localization and vehicle-action maintenance

#### Separate display compatibility from vehicle control

The router's nearest-anchor display approximation and the C++ Localization service's vehicle-action logic serve related purposes but are not identical algorithms. The former preserves a legacy interface; the latter owns proximity-derived requests to other services.

In the maintained configuration, the four ranging anchors correspond to:

| Distance-array slot | Physical anchor | Position used in the logic |
|---|---:|---|
| 0 | 2 | Front-left |
| 1 | 3 | Front-right |
| 2 | 4 | Back-right |
| 3 | 5 | Back-left |

The service obtains distance signals through typed KUKSA values, selects the closest valid observation, calculates a zone/range, and publishes distances and proximity for clients. Existing Kalman-filter support remains in the code; the inspected `SetFilterDistance` path copies the temporary distances directly and leaves the filter-future assignment commented out. It would be inaccurate to claim that every active ranging path uses Kalman filtering.

#### Calibration and decision boundaries

The May update aligned the range threshold to 200 cm. The July demonstration update revised action logic and configuration. `car_config.json` contains, among other fields, a 200 cm range threshold, 180 cm width, 260 cm height, a 10 ms localization cycle setting, and Kalman parameters `P=1000`, `Q=50`, `R=10000`. Compiled fallback defaults differ from this calibration file, and command-line/runtime values may also override defaults. These numbers describe configurations, not a measured vehicle-size-independent calibration.

The maintained vehicle-action branches are:

| Proximity | Behavior in the inspected implementation |
|---|---|
| `<= 200 cm` | Clear pending far-zone lock retries; request unlock only if the observed door state and last request justify a transition. |
| `> 200` and `<= 250 cm` | No new action in the currently active branches. A broader neutral-zone branch exists as commented code. |
| `> 250` and `<= 300 cm` | Welcome-region behavior. If locked and welcome is armed, request lights/welcome indication. If already unlocked, issue an edge-triggered lock request and clear the welcome indication. |
| `> 300 cm` | Rearm welcome behavior and perform bounded lock requests until locked or the retry limit is reached. |

The far-zone lock policy keeps its retry state inside Localization: at most **four requests**, separated by at least **800 ms** after a successful request publication. This prevents repeatedly writing lock commands at the normal service-loop frequency. Successful publication means the request entered the broker; the separate door state is still needed to observe the resulting state.

The code maintains a short historical proximity buffer and averages available history in one processing path. Variables use names such as `medianHistoricalProximity`, but the active arithmetic computes a mean. The report should avoid calling that implementation a median or Hampel filter.

#### Missing data is not a zero-centimetre observation

The later August changes introduce an explicit invalid-distance value `0xFFFF` and also recognize the configured error value `0xFFF1`. Distance arrays are initialized with the invalid sentinel. Closest-anchor selection ignores invalid entries; when every entry is invalid, the result is a dead zone/unavailable proximity and vehicle actions are skipped.

This is a meaningful correctness improvement. Initializing a missing distance to zero would make a disconnected anchor appear to be the closest possible anchor and could trigger an inappropriate proximity action. The same distinction is relevant to CPD scene activation, which consumes localization proximity.

**Evidence:** `96473508`, `faf1ac31`, `36fcf6b6`; `Localization_MainFunction.cpp`, `Localization_Algorithm_Default.cpp`, `Localization_Init.cpp`, calibration JSON, and `msg_handler_typedef.hpp`.

#### Configuration precedence and the complete recorded calibration

The recorded calibration JSON is reproduced here so its content is available without the file:

```json
{
  "RANGE_THRESHOLD":200.0,
  "ANGLE_THRESHOLD":135.0,
  "PI":3.14159265358979323846,
  "WIDTH":180,
  "HEIGHT":260,
  "ANCHOR_COUNT":4,
  "ZONECOUNT":5,
  "LOCALIZE_TASK_CYCLE":10,
  "FREQ_GET_DISTANCE_CNT":4,
  "ERROR_DISTANCE_VALUE":65521,
  "FREQ_FILLTER_KALMA":19,
  "Q":50,
  "P":1000,
  "R":10000
}
```

The inspected executable accepts `--config`, `--height`, `--width`, `--addr_public`, and `--addr_private`. It starts from compiled values, attempts to load the JSON, then applies explicit height/width and address arguments. On a failed JSON load it logs the failure and continues; it does not automatically abort. On a successful load, the loader assigns the selected keys using a helper whose default is **zero** for a missing key. The supplied JSON omits `OFFSET_BACK`, `OFFSET_FRONT`, and `ANGLE_BOUNDARY_90_DEGREE`, so those assignments become zero in that path.

Not every JSON field is assigned by this executable's loading block: `P/Q/R`, anchor/zone counts, and frequency-count fields do not all become live overrides merely because they are present in the file. The actual compiled/service path determines their use. This distinguishes a recorded calibration file from an assertion that every listed parameter was dynamically applied. CLI height and width override loaded values; the S32G launcher can therefore supply its own geometry even when the file contains 180/260.

`FUNCTION_TYPE=2` is the selected build default and chooses the service's filter-capable path. As explained above, its distance-copy step currently bypasses the Kalman-future result. The final report can discuss available filtering/configuration infrastructure and the actual selected behavior separately.

### 3.5 Adapting the host to an STM32 K-Line gateway

#### Earlier timing ownership

The inherited K-Line SDK uses a Jetson-style UART path, `/dev/ttyTHS1`, at **10,400 baud**. `OBD9141` handles KWP fast initialization, including the documented 25 ms low/25 ms high sequence, timed byte transmission, checksum generation, and response handling on the host. `Kline` assembles the communication, lock/unlock, and light-request flows on top of it.

That design couples the host service to a particular serial device and timing behavior. Moving the main service to a different board is easier if a microcontroller owns the time-sensitive vehicle-side exchange and the host talks to it through a stable command protocol.

The August K-Line branch introduces `Stm32KlineClient` and changes the default host endpoint to `/dev/ttyACM0` at **115,200 baud**. `KLINE_STM32_DEVICE` can override the device path. This rate is the **host-to-gateway** rate; it does not mean that the vehicle K-Line baud rate changed to 115,200.

#### Binary framing contract

The host serial packet, before COBS encoding, is:

| Field | Width | Encoding |
|---|---:|---|
| Protocol version | 1 byte | Version 1 |
| Packet type | 1 byte | Request=1, response=2, event=3 |
| Sequence | 2 bytes | Little-endian |
| Command | 2 bytes | Little-endian |
| Status | 2 bytes | Little-endian |
| Payload length | 2 bytes | Little-endian |
| Payload | Variable | Command-specific |
| CRC | 2 bytes | Little-endian CRC value over header and payload |

The raw packet is COBS-encoded and terminated by `0x00`. COBS keeps zero bytes out of the encoded packet body, so the zero delimiter identifies frame boundaries. The CRC implementation uses initial value `0xFFFF` and polynomial `0x1021`. The decoder rejects short packets, inconsistent lengths, CRC mismatches, and incompatible versions; the receive buffer rejects encoded frames larger than 4096 bytes.

This gateway framing checksum is different from the vehicle-side KWP checksum. CRC detects corruption in the host transport; successful KWP/ECU status is still a separate outcome.

#### Commands, ownership, and asynchronous completion

| Command | Identifier | Purpose |
|---|---:|---|
| `DEVICE_HELLO` | `0x0001` | Check the attached device/protocol. |
| `SESSION_CLAIM` | `0x0101` | Obtain ownership of the gateway session. |
| `SESSION_RELEASE` | `0x0102` | Release ownership. |
| `SESSION_KEEPALIVE` | `0x0103` | Maintain ownership while active. |
| `KWP_OPEN_SESSION` | `0x1101` | Ask the gateway to initialize KWP. |
| `KWP_REQUEST` | `0x1102` | Execute a KWP request. |
| `KWP_CLOSE_SESSION` | `0x1103` | Close the vehicle session. |

The constructor opens the port in raw 8N1 mode, checks `DEVICE_HELLO`, claims the session, and starts a keepalive thread. A keepalive is attempted every 2 seconds. The class owns its file descriptor and shuts down its worker, closes/relinquishes the session, and releases the descriptor during cleanup.

Long operations can return `OK` immediately or `ACCEPTED` followed by a completion event with the same sequence number. The host waits up to 1.5 seconds for the command response and up to 5 seconds for the completion event. A backlog preserves unrelated packets while it waits for the correct response/event.

A mutex keeps the request/response/event exchange atomic relative to the keepalive thread. Without that serialization, the keepalive could consume an operation's event or interleave a command during a timing-sensitive exchange.

The KWP open payload sends gateway timing and validation settings: 5 ms inter-byte delay, 100 ms echo timeout, 500 ms ECU response timeout, 64-byte maximum response, verify/discard echo mode, and the configured successful-response byte/index and start request. The microcontroller can therefore implement timing while the host retains explicit control of the session parameters.

#### Integration into feature behavior

`Kline::Client()` creates the gateway client lazily. Lock, unlock, and light operations are serialized by the `Kline` wrapper's mutex. Failures are logged, the client is discarded, and the next operation can create a new connection instead of reusing a broken session.

The first-request handling in `KlineService` was also changed to inspect the returned success value before publishing the desired door status. A stale lock request is rechecked and can return early. On operation failure, the service publishes `KLINE_ERROR`. This improves the distinction between **requesting a door action** and **reporting that the gateway completed it**. It is not evidence of an independently measured physical door sensor.

The vehicle-facing request constants remain the existing Honda-specific payloads. They are passed to the gateway as KWP requests; they are not the COBS/CRC host-packet header:

| Existing request | Payload bytes, before the vehicle-side checksum |
|---|---|
| KWP start | `81 46 F0 81` |
| Establish communication | `80 10 F0 03 21 00 01` |
| Lock | `80 10 F0 08 30 04 01 00 00 00 00 00` |
| Unlock | `80 10 F0 08 30 05 01 00 00 00 00 00` |
| Signal lights on | `80 10 F0 08 30 08 0F 00 00 00 00 00` |
| Signal lights off | `80 10 F0 01 20` |

Preserving these application payloads while changing the host transport shows the boundary of the adaptation. The drawing retains a K-Line transceiver between the low-voltage logic and vehicle-side line; a USB/serial host connection is not itself the vehicle electrical interface. The gateway wrapper supports count-based flashes with a 300 ms on interval and duration-based flashing with a 500 ms on interval. These are demonstration control timings, not a general vehicle diagnostic specification.

The report should consolidate direct serial, gateway, and any broker-mediated experiments under the same purpose: adapting the SDV vehicle-action boundary. The inspected snapshots contain the direct `Stm32KlineClient` contract. They do not contain the separate STM32 USB-to-CAN firmware or a standalone shared-adapter TCP broker implementation from evaluation task 2, so their internal implementation should not be invented here.

**Evidence:** `4e5eba5a` / `d12b7775`; `CDS/SDK/Kline/src/Stm32KlineClient.*` in that branch; the associated `Kline.*`, default configuration, CMake, and service changes. These files are absent from the starting CPD checkout.

### 3.6 Maintaining builds and deployment across Orin and S32G3

#### Explicit execution variants

The repository supports desktop UI, legacy socket UI, headless services, Android dashboard client, a remote Raspberry Pi feeder, and S32G3 execution. The maintenance work made these choices visible in build/run entry points and aligned artifact lookup with the selected mode.

Separate build directories matter because CMake caches toolchain, target architecture, Qt kit, feature options, and dependency paths. Reusing one directory across these variants can silently pick up the wrong assumptions. Relevant paths include `_builds/default_ui_release`, `_builds/head_unit_lan_release`, `_builds/android_dashboard_release`, `_builds/socket_ui`, and `_builds/s32g3_services`, with installed board binaries in `dist/s32g3_services`.

The July fixes to headless/head-unit build-path selection are therefore maintenance of an executable workflow, not cosmetic path changes. The correct binary can exist while a launcher looks in the wrong variant directory.

#### S32G3 compilation and package staging

`CrossCompile/s32g3_toolchain.cmake` targets Linux/AArch64 through `aarch64-linux-gnu` tools, with `-fPIC -march=armv8-a+crc -mtune=cortex-a53`. It supplies compiler/binutils choices and package-search modes. On an ARM64 build host such as Orin, the architectural relationship differs from an x86 host, but target libraries and runtime compatibility still have to be checked.

The deployment flow configures a Release build without a local UI or native databroker build, builds the services, installs into a staging directory, and transfers artifacts by SSH/SCP. It includes executables, installed shared libraries, localization calibration, scripts, and systemd units. Optional CPD deployment adds `CPD_app` and retains a legacy Python-runtime-copy path.

Before overwriting target executables, the script attempts to stop running services. Each binary is copied to a temporary filename and renamed to its final name on the target. This avoids exposing a partially copied executable as the final executable, although it does not make the complete multi-file deployment transactional.

The toolchain file contains an optimistic comment about not needing a board-specific sysroot. That comment should not become a general compatibility claim in the report. Actual success also depends on target glibc, library ABI, dynamic-loader paths, architecture, and consistent protobuf/gRPC dependencies. The contribution here is the build/deploy mechanism and dependency checks, not proof that arbitrary ARM64 Linux binaries work on every Yocto image.

#### Protobuf/gRPC generation as a compatibility issue

The source schemas can remain unchanged while generated C++ stops compiling against a different installed protobuf/gRPC version. The deployment checks verify that `protoc` and `grpc_cpp_plugin` come from the same tool location and inspect generated-header requirements such as modern `grpcpp/ports_def.inc`. CMake package discovery supports both configuration-package and legacy module forms of protobuf.

The June generated-code changes should be described as **matching generated stubs to the available dependency toolchain**. Large generated-file diffs do not represent thousands of lines of independently designed application logic. Editing out generated version checks would hide rather than resolve the underlying compatibility problem.

#### Runtime management on the target

The S32G3 path uses `keykeeper-runtime.target` and individual units for CAN configuration, public databroker, private databroker/feeder, shared master backbone, key exchange, ranging, localization, K-Line, and optional CPD. Application services use native executables; databroker/feeder infrastructure uses Docker in this arrangement.

The units define dependency ordering and run a databroker readiness check before native service startup. `After=` establishes order, while `Requires=`/`Wants=` express dependencies; the explicit readiness script checks TCP endpoints rather than assuming that a started container is already accepting requests. Native services use `Restart=on-failure` with a 2-second retry delay. Configuration is written to `/etc/keykeeper-s32g.env`, and native libraries are found through the deployed library path.

The public databroker listens on an address reachable by the dashboard. The private broker is a separate logical endpoint for CAN-facing traffic; on-board deployment can use loopback with a distinct port. Port/address values vary across older scripts, repository defaults, and generated target environment files. In particular, `8090` is the legacy COM port in one flow and a private-broker default in an older feeder wrapper. The important invariant is **different reachable endpoints for the intended roles**, not one universal meaning for every numeric port.

#### One K-Line owner at a time

`run_s32g3.sh` supports `--kline-host s32g` and `--kline-host orin`. It can stop/disable the board K-Line service and run K-Line on Orin while leaving the rest of the stack on S32G3. Before creating a second owner, it checks that the other instance stopped. A separate switch mode changes K-Line ownership without restarting all healthy services.

This is a practical transition strategy: move the services that are ready to the target platform while preserving a working hardware connection for one interface. It also prevents two processes from issuing competing requests to the same vehicle gateway.

#### Observability and demonstration operation

The launch scripts support dedicated service logs, remote journals, Docker logs, local K-Line logs, and Android logcat. The head-unit path can select a particular ADB serial, launch the application, and follow its process-filtered log. This helps distinguish a backend service failure from an APK crash or a network route problem.

The July commit records an initial working S32G3 autostart/head-unit arrangement. That is useful historical evidence of a runtime milestone. It does not establish that every subsequent experimental branch was successfully deployed or that all radar/security paths were validated on the board.

**Evidence:** `ab29f304`, `9e800f6e`, `2a1be420`, `d1be7533`, `cf179e9d`, `ead366d3`, `21733654`, and deployment/systemd assets under `CrossCompile/keykeeper_s32g_exec` and `build_environment/scripts`.

#### Concrete deployment and startup contract

| Item | Recorded implementation |
|---|---|
| Target deployment root | `/home/pk_sdv/keykeeper_s32g_exec` |
| Native executable directory | `<deployment-root>/bin` |
| Deployed shared-library directory | `<deployment-root>/lib` |
| Calibration directory | `<deployment-root>/config` |
| Target scripts and unit-source directories | `<deployment-root>/script` and `<deployment-root>/systemd` |
| Installed environment file | `/etc/keykeeper-s32g.env` |
| Installed unit location | `/etc/systemd/system` |
| Native runtime library lookup | Deployed `lib` directory followed by `/usr/local/lib` |
| Public Docker container | `sdv-keykeeper-public-databroker` |
| Private broker/feeder Docker container | `sdv-keykeeper-feeder` |
| Locally built image used for both roles | `sdv-keykeeper-feeder:latest`; public role overrides the command to launch the databroker. |
| Public VSS file in that image | `/app/mapping/vss_5.0/vss_dbc_public.json` |
| Private VSS file | `/app/mapping/vss_5.0/vss_dbc_private.json` |
| Network arrangement | Docker host networking; private feeder container has the permissions needed for the configured CAN interface. |
| Container restart policy | `unless-stopped` |
| Native service restart policy | `on-failure`, 2-second delay |
| Pre-start broker wait | Public and private endpoint checks in sequence; configured timeout counter defaults to 30 for each endpoint. |
| Infrastructure-unit timeout | 300-second start / 120-second stop in the inspected broker/feeder units. |

The wait script attempts a one-second TCP connection and sleeps between failed attempts. Its timeout counter is not a precise total stopwatch: connection-attempt time and sleep both contribute. It checks listening TCP sockets, not a completed KUKSA request or valid schema.

The public and private brokers can both use port 55555 on the **same board** when bound to different addresses—for example board LAN address `192.168.56.101` and loopback `127.0.0.1`. Binding a broker to all interfaces at that port can conflict with the other instance. This is why addresses, ports, and role must be recorded together.

The feeder deployment script builds the image, saves/compresses it, transfers the archive to the target, loads it into the target Docker daemon, and starts the private broker/feeder. Native service deployment is a separate operation. Merely copying service executables does not install the container image or the target's prerequisites.

At the final CPD checkout, the runtime target requires the two broker/feeder roles and master backbone, and wants CAN, key exchange, ranging, and localization. K-Line and CPD are enabled according to installer choices. The CPD unit also has a condition requiring its executable to exist. Its command passes public/private addresses but does **not** pass `--can_interface`, so it uses the executable's `can0` default unless the unit/command is changed. Setting a generic `CAN_PORT` elsewhere is not automatically a CPD executable override.

Older documentation describes an opt-in marker that disables key exchange after deployment. The current unit in this checkout has no such `ConditionPathExists` marker, and the runtime target still wants key exchange. The report should identify the marker as an earlier branch policy rather than promise that it is enforced by the final checked-out unit. As with the restored ranging path, the relevant final behavior is determined by the recorded unit content.

### 3.7 Key-exchange timeout and retry corrections

#### Failure mechanism

A diagnostic exchange is asynchronous: a request may receive no response, an incomplete multi-frame response, a negative response, or UDS response-pending `7F <request SID> 78` before a final answer. A receive loop that waits indefinitely prevents the state machine from reaching its failure/retry path. The UI can then appear unable to reset because execution remains inside the blocking receive operation.

The July/August corrections add explicit receive deadlines to the legacy CAN-TP helper, including waiting for consecutive frames. They distinguish ordinary response timeout from timeout after NRC `0x78`. The August variant also corrects the ISO-TP First Frame length calculation to `((byte0 & 0x0F) << 8) | byte1`; adding the two fields without shifting is incorrect for payloads above 255 bytes.

In the shared-key step, the state machine clears old responses before a new transaction, checks the minimum expected positive-response length before extracting a 64-byte public key, clears the in-progress flag after a failed attempt, and retries with a fresh ECDH key pair. Invalid responses and empty responses count toward a three-attempt limit. A pending response is followed by another bounded wait rather than an unbounded block or an immediate return that strands the state.

The report should state this narrowly: **the changed receive paths and shared-key retry behavior became bounded**. The inspected code does not prove that every possible loop, diagnostic service, and failure branch in the entire inherited system has been comprehensively hardened.

#### Adaptation to the newer CAN-stack line

The September `dae9b650` change carries the same concern into a different transport interface. `WaitForUdsResponse` reads complete PDUs through `CanTpManager`, with:

- A 5-second initial deadline and a 10 ms poll interval.
- Matching of positive responses to `request SID + 0x40`.
- Matching of negative responses to the original request SID.
- A 5-second extended deadline after the first matching NRC `0x78`; repeated pending messages do not extend it indefinitely.
- A minimum positive-response size, allowing short/incomplete responses to remain pending until timeout.
- Calls to `CanTp_MainFunctionRx()` to advance receive processing while waiting.
- Separate logs for no response, incomplete multi-frame response, and pending-response timeout.

The helper returns a matching negative response for the caller to interpret; a `true` return is not synonymous with diagnostic success. The public-key check still needs the complete expected data after transport completion. The companion September state-naming change updates dashboard/router references to the newer enum names.

These are versions of the same maintenance concern and should form one report subsection rather than two unrelated achievements.

**Evidence:** `6d460970` / `8c35bb7d`; `5b1bf85d` / `3ad7af81`; `ecdce123`; `dae9b650`; legacy `canTp.cpp`, and later `KeyExchange_Init.cpp`/`KeyExchange_StateMachine.cpp` in the CAN-stack branch.

#### Protocol sequence and state-version distinction

The inherited key-exchange protocol first enters diagnostic sessions, obtains a security seed, signs/unlocks the session, exchanges elliptic-curve public keys, derives the shared key, and encrypts/transmits the application key bundle. A P-256 keypair representation contains public X and Y coordinates (32 bytes each) and a 32-byte private scalar. The shared-key response in the older line requires a four-byte routine-response prefix plus 64 bytes of public key before extraction. The application bundle is 96 bytes and is encrypted with AES-128-CBC using the derived key material. This context explains why complete multi-frame reception is necessary: a positive SID alone is not enough data to complete ECDH.

The old public enum uses values 0–6 for default session, extended session, seed, unlock, create shared key, send encrypted key, and completion; START/STOP/RESET/INIT are 7/8/9/10, and FAIL is 253. The later CAN-stack enum inserts explicit SEND/CHECK phases and changes the numbering:

```text
0 INIT, 1 START, 2 STOP, 3 RESET,
4 REQUEST_DEFAULT_SESSION, 5 CHECK_DEFAULT_SESSION,
6 REQUEST_EXTENDED_SESSION, 7 CHECK_EXTENDED_SESSION,
8 REQUEST_GETSEED_INCAR1, 9 CHECK_SEED_INCAR1,
10 REQUEST_UNLOCK_INCAR1, 11 CHECK_UNLOCK_INCAR1,
12 CREATE_SHAREKEY, 13 CHECK_RESPONSE_SHAREKEY,
14 SEND_ENCRYPTEDKEY, 15 CHECK_RESPONSE_ENCRYPTEDKEY,
16 REQUEST_ECU_RESET, 17 CHECK_ECU_RESET,
18 COMPLETE, 253 FAIL
```

Thus an old dashboard interpreting state 4 as “create shared key” would misread the newer state 4, “request default session.” The September naming/matching work must be understood as coordinated schema/state-machine maintenance, not just capitalization cleanup. The legacy progress gap-filling assumption of steps 0–6 belongs to the old state model and should not be applied to the newer numeric sequence unchanged.

### 3.8 Shared anchor infrastructure and compatibility with new radar hardware

The CPD integration exposed common prerequisites needed by multiple anchor-facing services: network management, system-control messages, and radio time synchronization. Duplicating those senders inside CPD, Ranging, and other services could create conflicting counters, power states, or wire formats.

`master_backbone` becomes the common owner. Services request a phase through private VSS coordination signals: `0=inactive`, `1=NM wake`, `2=cyclic running`, and wait for acknowledgements when needed. Domain services still own their commands and the decision that an anchor accepted a request.

The current branch deliberately retains different compatible profiles:

| Item | CPD / Anchor 1 bench profile | Ranging / Anchors 2–5 profile |
|---|---|---|
| Master NM | 500 ms when CPD-only | 100 ms when ranging is requested |
| SysCtrl | 1000 ms; CPD trip/reset and separate BLE/UWB CMAC fields | 100 ms; established power-mode profile with zero counters/authenticators |
| TimeSync | 8-byte SYNC and 12-byte CMAC-bearing follow-up, separated by 10 ms; about 1-second cycle | 8-byte SYNC and 8-byte follow-up, separated by 10 ms, then 960 ms remainder; sequence starts at `0x0F` |
| Security responsibility | Retained secured CPD mode can request shared freshness grants | Current restored ranging path does not use those secured grants |

The backbone serializes ownership of shared CAN IDs and initially leaves cyclic traffic inactive until a service demands the relevant phase. Earlier handover text describes a global 500 ms cold-start guard; the current `Init` starts workers without that fixed sleep. The current diagnostic CPD source owns its explicit 100 ms delay after NM-wake acknowledgement. The purpose is to preserve a working ranging profile while adding CPD prerequisites, rather than assuming all anchors accept one newly designed profile.

An earlier experiment added secured ranging PDU generation and authenticated result decoding. The 13 August `5edd64ea` change removes `Ranging_secoc_transport.*`, `Ranging_result_receiver.cpp`, and the corresponding test. The current implementation instead sends the established ranging command payloads through the eight-part `MasterHi_M2A` carrier. Its target mask is `0x1E00`, selecting Anchors 2–5 while leaving CPD Anchor 1 clear; the ranging-parameter responder count is four. It sends setup PDUs `0x10`, `0x11`, `0x12`, `0x13`, and an explicit stop `0x14`.

This history is evidence of experimentation and restoration of compatibility. The current source does **not** justify saying that ranging always verifies authenticated setup/results. Some handover passages still describe that earlier path. This reference follows the surviving code and preserves the secured-ranging work as an earlier approach, without counting it twice or presenting removed code as the final runtime.

**Evidence:** `690755be`, `8f1bee5e`, `3a93b249`, `5e4f4ffa`, `e0a0a89b`, `36fcf6b6`, `5edd64ea`; current `MasterBackbone` and `RangingProtocol.*`.

#### Shared master message layout and ownership

The NM payload is `01 00 FF FF FF FF FF FF`, sent under extended CAN ID `0x14003800`. The DBC's decimal identifier includes its extended-frame marker; it must not be copied directly as an unrelated 29-bit on-wire identifier.

The 64-byte SysCtrl carrier uses these fields in the CPD profile:

| Byte position | Field |
|---|---|
| 0, low nibble | System power mode |
| 1–8 | Big-endian 64-bit anchor power-mode field |
| 9–11 | Big-endian 24-bit Trip counter |
| 12–14 | Big-endian 24-bit Reset counter |
| 15–17 | First three bytes of BLE CMAC |
| 28–30 | First three bytes of UWB CMAC |
| Other bytes in the constructed carrier | Zero unless another mapped field explicitly supplies a value. |

Both authenticators cover `03 05 | Trip24 | Reset24` using their respective direction/domain keys. The current CPD profile supplies zero system/anchor modes, starts Trip/Reset at 0/1, and increments Trip per CPD cycle. It makes a freshness allocation epoch available only after a successfully published nonzero Trip. The restored ranging profile supplies system mode 2, anchor modes `20 22 22 22 22 22 22 22`, and zero counters/authenticators. When both profiles are demanded, one shared worker owns the common CAN ID and schedules their publications; ownership avoids competing independent senders, but simultaneous-profile acceptance on hardware still needs validation.

For CPD TimeSync, byte 0 is `10` for SYNC and `18` for follow-up, byte 2 carries the sequence, and bytes 4–7 contain the low 32 bits of a profile-relative nanosecond timer in big-endian order. The follow-up appends the first four CMAC bytes over its first eight bytes, making twelve bytes. Ranging TimeSync instead uses the existing adjusted wall-clock representation: seconds in SYNC with user byte `01`, nanoseconds in follow-up with user byte `F8`, and an eight-byte length for both. These radio synchronization messages are distinct from the 1.2 MHz CIR timestamps used by the detector.

Freshness requests use monotonically advancing nonzero request IDs so an old grant can be distinguished from the requested grant. The backbone polls control/freshness at nominal 20 ms and avoids allocating within 25 ms of the current epoch's expiry. A successful token grant proves software freshness allocation, not an accepted radar command; the domain service still checks its response.

### 3.9 September consolidation and documentation

The later cleanup moves repeated configure/build/install logic into `build_environment/scripts/build_scripts/build_project.sh`. A shared function selects default UI, socket UI, headless, Raspberry Pi, or S32G settings. `--head-unit-lan` remains an alias for the headless arrangement, preserving existing runtime paths. The S32G deploy script delegates to the shared build logic instead of maintaining another independent copy.

The change also introduces a standalone Sphinx manual configuration, HTML/preview/PDF commands, and a CI workflow that runs build-mode tests and uploads an HTML manual artifact. The standalone manual avoids requiring the full Doxygen/Java/API-documentation dependency chain for ordinary operator instructions. The CI workflow uploads a review artifact; it is not evidence of publishing a website.

The nine build-mode tests exercise orchestration in a disposable snapshot with recorded tool calls: argument preservation, multiple targets, endpoint overrides, error propagation, no unintended installation after failure, S32G/RPi path choices, headless prerequisite failure, and Docker argument forwarding. They do not compile Android libraries or execute services on a target board.

**Evidence:** `3e5b4f36`, later merged into the development line; `build_project.sh`, `build_environment/tests/test_build_modes.py`, `docs/manual`, and `.github/workflows/user-manual.yml` in that snapshot.

### 3.10 Report-ready description of task 3

> My maintenance work began by reconnecting the existing head-unit interface to the SDV backend. I implemented a routing layer that preserved the dashboard's WebSocket/JSON contract while translating commands and status into the KUKSA signal APIs used by the services. This required handling asynchronous state updates and network configuration as well as message conversion. As the hardware arrangement changed, I extended the maintenance work to S32G3 deployment and startup, STM32 K-Line host integration, localization-driven vehicle actions, and key-exchange receive/retry handling. The common responsibility was to preserve a demonstrable end-to-end system while replacing assumptions tied to the previous devices and software versions.

The strongest examples to expand in the full report are the latest-value-versus-event mismatch in key-exchange progress, the difference between an unavailable distance and a real zero distance, the transfer of timing ownership to the STM32 gateway, and bounded diagnostic recovery. They explain engineering reasoning more clearly than a list of modified files.

## 4. Task 5 — Making the Qt dashboard an independently buildable Android application

### 4.1 Problem, goal, and ownership

Before this work, another team built the Qt dashboard for its Android head unit. The SDV team could use the application but could not fully control the process that turned dashboard changes into an installable application. That dependency contributed to the mismatch between the software interface and the evolving hardware/backend arrangement.

The goal was to make the application reproducible within the SDV team's own build environment: modify the C++/Qt source, compile its native dependencies for Android, generate an APK, sign it, and install it on the existing head unit. Owning the application build did not require owning the head unit's operating-system image or replacing the head unit.

This is distinct from the task 3 router. The router accommodates the earlier application contract. Task 5 supplies a controlled application path that can evolve with the backend. Both approaches can remain useful during a transition, but they should be explained as related stages of removing an integration dependency.

### 4.2 Chosen architecture: a remote dashboard client

The Android package is a client of services running on Orin or S32G3. It does not contain a second copy of the complete vehicle-control runtime or the CAN feeder.

```text
Linux build host
  dashboard C++/Qt source + .ui forms + resources
      + Android Qt kit + NDK + Android native dependencies
      + host protoc / grpc_cpp_plugin
                         |
                  native app libraries
                         |
                Qt Android deployment
                         |
                     Gradle APK
                         |
                sign and install by ADB
                         v
Android head unit: dashboard client
                         |
                   gRPC / protobuf
                         v
Orin or S32G3: public KUKSA databroker
                         |
                    C++ services
                         |
             private broker / feeder / CAN
```

The practical benefits are a smaller Android dependency graph, no need for CAN hardware access from Android, and one backend instance owning the vehicle functions. The same public state/command contract can be used by a Linux desktop client and the Android dashboard.

The existing Qt UI components, key-exchange visualization, localization display, and CPD views were inherited. The contribution was the platform adaptation and build/deployment pipeline, together with necessary client/packaging adjustments. It should not be presented as designing the entire dashboard from scratch.

### 4.3 Separating application and backend build targets

The new `ANDROID_DASHBOARD_CLIENT` CMake option lets the root project include the SDK code required by the dashboard without building all host services. This required changes at multiple levels:

| Build level | Adaptation and purpose |
|---|---|
| Root `CMakeLists.txt` | Run package discovery for an Android client even when the normal backend `BUILD_CODE` option is off; include CDS for required client libraries. |
| `CDS/CMakeLists.txt` | Generate the network configuration header and include SDK libraries while skipping `Services` for the Android client. |
| `CDS/SDK/CMakeLists.txt` | Select generated gRPC code, the KUKSA client, message/CAN-TP support used by that SDK graph, and common jobs/threading/logging support. Avoid the full service/serial/filter/WebSocket hardware-service graph. |
| Dashboard target | Compile the Qt application, add its UI/features/resources, link client-side libraries, and set Android deployment properties. |
| Package discovery | Prefer Android-target dependency packages rather than host Linux libraries; retain native Linux discovery paths for other build modes. |

The configured Android build sets `UI_BUILD=ON`, `UI_SOCKET_BUILD=OFF`, `ANDROID_DASHBOARD_CLIENT=ON`, `BUILD_CODE=OFF`, `BUILD_DOCS=OFF`, `BUILD_DATABROKER=OFF`, and `SINGLE_BUILD=OFF`. These options express the remote-client architecture in the actual build graph.

The dashboard uses Qt's automatic UI compilation, meta-object compilation, and resource compilation (`AUTOUIC`, `AUTOMOC`, `AUTORCC`). `qt_add_executable(... MANUAL_FINALIZATION ...)` defines the application and `qt_finalize_executable` completes the platform deployment setup. The Android build rejects the separate debug-UI option instead of silently packaging an unsupported variant.

**Evidence:** initial Android adaptation `ec71a4da`; subsequent June cleanup; current root/CDS/SDK/dashboard CMake files.

### 4.4 Host tools and target libraries are different build products

A native dependency can appear in two roles:

- A program executed **during the build on Linux**, such as `protoc` or `grpc_cpp_plugin`.
- A library linked **into the Android application**, such as protobuf, gRPC, OpenSSL, or Abseil.

The host generator must run on the build machine. The linked library must match Android's ABI and runtime. Using an Android executable as a host generator, or linking the host's `/usr/lib` library into an Android target, is incorrect even if the package names match.

The pipeline therefore keeps a host vcpkg triplet and an Android target triplet. The default target is `arm64-android` for application ABI `arm64-v8a`; the host triplet is detected from the Linux build host. A matching desktop Qt kit supplies host-side Qt tools, while `android_arm64_v8a` supplies the Android Qt libraries and platform plugin.

The configured dependency manifest contains:

| Dependency | Manifest minimum version | Role |
|---|---:|---|
| gRPC | `1.76.0` | RPC client library, plus a host package for generation tools. |
| Protocol Buffers | `6.33.4` | Target message runtime, plus a host package for `protoc`. |
| Abseil | `20260107.1` | Utility dependency used by the modern dependency set. |
| OpenSSL | `3.6.2` | Dependency of the client/RPC stack. |
| c-ares | `1.34.6` | Resolver dependency. |
| utf8-range | `6.33.4` | UTF-8 support in the protobuf dependency graph. |
| nlohmann-json | `3.12.0` | JSON support used by application/SDK code. |

These are the checked-in manifest constraints, not a recommendation to always use those versions. `vcpkg-configuration.json` fixes a registry baseline (`22d9c655dc24ad24c6cac27607005e619ce46740`), making package selection more reproducible than taking whichever dependency happens to be installed on a developer's machine.

`android_dashboard_append_vcpkg_cmake_args` converts the resolved target prefix into explicit CMake hints for protobuf, gRPC, Abseil, JSON, c-ares, utf8-range, OpenSSL, crypto, and SSL. The Android package-discovery branch loads the dependencies referenced by exported gRPC targets before using gRPC itself. Where a reflection target is unavailable, it can fall back to `gRPC::grpc++` for the client link.

### 4.5 Toolchain and Android version settings

The maintained configuration distinguishes the installed SDK from the API levels declared by the application:

| Item | Inspected default / documented requirement | Meaning |
|---|---|---|
| Target ABI | `arm64-v8a` | Architecture of the native application libraries. |
| Qt target kit | `android_arm64_v8a` | Qt libraries and Android platform integration. |
| Qt host kit | Matching `gcc_64` desktop kit | Build-time Qt tools. |
| Qt version | Installer default `6.11.1`; guide states Qt 6.4+ | Repository build configuration, subject to kit compatibility. |
| Android SDK platform installed | `android-36` | Installed compile/build platform package. |
| Android build tools | `36.0.0` | APK tooling, including signer availability. |
| Android NDK | `27.2.12479018` | Native C/C++ Android compiler and sysroot. |
| Java | 21 | Java/Gradle build environment in the documented pipeline. |
| Minimum application SDK | 28 | Declared minimum API; also the default NDK platform setting. |
| Target application SDK | 35 | Target behavior/API declaration in the script and CMake defaults. |
| Android SDK CMake package | `3.22.1` | SDK-installed CMake tooling package. |

Installing platform 36 and declaring target SDK 35 are different settings, not a contradiction. A July commit title contains the text “235”; the inspected build defaults use **35**, and that commit's actual source addition is the Java activity workaround described below. A report should use the source settings rather than reproduce a commit-title typo as an API level.

### 4.6 Build orchestration and dependency preparation

The main entry point is:

```bash
DATABROKER_ADDR_PUBLIC=<reachable-host>:55555 \
  ./build_all.sh --android-dashboard --release
```

The detailed implementation is `build_environment/scripts/build_scripts/build_android_dashboard.sh`. Its modes divide the work into useful stages:

| Mode | Work performed |
|---|---|
| `configure` | Validate tools/paths/endpoint, repair incompatible generated CMake cache state, and configure the Android build. |
| `build` | Build the `apk` target from an existing configuration and copy APK artifacts. |
| `prepare` | Install/check dependencies and configure, without compiling the APK. |
| `regenerate_proto` | Prepare matching host tools and regenerate protobuf/gRPC C++ sources. |
| `all` | Prepare dependencies, regenerate sources, configure, build, and report artifacts. |

Earlier versions select these stages through workflow JSON files; the September build cleanup consolidates ordinary build routing while retaining the dedicated Android build script. This is one evolving pipeline, not multiple independent Android ports.

The dependency installer and shared environment resolver handle:

- Standard host build tools and Java.
- Qt Android and desktop host kits, including completing a partial Qt installation through its maintenance tool.
- Android command-line tools and `sdkmanager` packages.
- SDK/NDK discovery from explicit variables or common installed locations.
- vcpkg bootstrap and manifest installation for host and target.
- Discovery of host `protoc` and `grpc_cpp_plugin`.
- Validation of `adb`, `apksigner`, kit files, and dependency prefixes.
- Reusable environment exports and logging of resolved locations.

The resolver is shared by the installer and build script. This avoids having installation use one SDK location while configuration later searches a different location. Explicit environment variables remain available for an existing tool installation or a controlled corporate machine.

The script detects an existing CMake cache configured with a different Qt Android kit or toolchain. In that case, it removes only generated cache/configuration files before reconfiguration. This is targeted cleanup for an incompatible generated state, not deletion of application source.

### 4.7 Generated RPC source compatibility

`CDS/Proto/generate_protofiles.sh` generates C++ protobuf classes and gRPC stubs from the chosen KUKSA schema version. It accepts VAL v1, VAL v2, or the older databroker schema family. The Android pipeline selects the appropriate host generators on `PATH` before generation.

The key problem is the compatibility set:

```text
.proto schema
    + protoc version
    + grpc_cpp_plugin version
    + generated .pb / .grpc.pb source
    + target protobuf / gRPC headers and libraries
```

The source schema's API version and the compiler/runtime package version are separate concepts. Selecting KUKSA VAL v1 does not mean selecting protobuf version 1.

The June changes regenerate checked-in source and restore a native-desktop generation path so the Android work does not strand the Linux build on incompatible generated headers. This is a concrete example of a cross-platform change creating a maintenance responsibility for the original platform.

Because generated sources are stored in a shared repository directory, alternating native and Android toolchains can change those files. The operational rule is to regenerate them using the matching toolchain before the relevant build. The repository does not provide complete isolation of generated source per target, so the report should not claim that a single generated snapshot is universally compatible with every installed runtime version.

### 4.8 APK packaging and Android-specific application files

The application CMake file creates an Android package-source directory in the build tree, substitutes package metadata into the manifest, copies resource/provider configuration and Java source, and sets Qt Android target properties. Qt's deployment tooling collects application libraries and required Qt components, then the Gradle stage produces the APK.

Relevant package defaults are:

| Property | Value |
|---|---|
| Application ID | `com.neoslusion.keykeeperdashboard` |
| Application label | `KeyKeeperDashboard` |
| Version code | `1` |
| Version name | `0.1.0` |
| Qt application class | `org.qtproject.qt.android.bindings.QtApplication` |
| Activity | `com.neoslusion.keykeeperdashboard.KeyKeeperDashboardActivity` |
| Native application library metadata | `KeyKeeperDashboard` |

The manifest includes Internet permission, the launch intent, hardware acceleration, screen support, a Qt-compatible activity configuration, and a FileProvider. It enables cleartext traffic for the development connection. This is consistent with the bench's insecure databroker path; it is not evidence of a production TLS/authentication deployment.

The custom activity extends `QtActivity`. On creation, resume, content change, and return of window focus, it recursively disables Android accessibility/autofill traversal of the Qt view tree and posts a repeat operation for the attached tree. This is a compatibility workaround for the head-unit environment. Its observable effect includes suppressing those platform integrations. Without an accompanying crash trace, the draft cannot establish a more specific Android framework root cause.

The C++ application entry point also disables Qt's accessibility backend when that feature is compiled in and checks it again every second through a Qt timer. The Java view-tree workaround and the Qt backend setting are two layers of the same compatibility approach; they should be discussed together, with their effect on accessibility acknowledged, rather than counted as unrelated features.

### 4.9 Network endpoint embedded in the application

`DATABROKER_ADDR_PUBLIC` is resolved before configuration and placed into the generated network configuration used by the client. An explicit full address takes priority; otherwise the script builds it from `VDB_ADDRESS_PUBLIC` and `VDB_PORT_PUBLIC`, preserving explicit overrides while loading defaults.

This is operationally important: `127.0.0.1` on Android means the head unit itself. If the broker is on Orin or S32G3, the APK must use that machine's reachable LAN address. The script rejects a loopback endpoint for the remote Android client.

The shared C++ executable also accepts a process argument `--addr_public` and passes the resolved endpoint into the welcome/main window. The packaged Android activity's configured argument string is empty, however, and the maintained install/launch workflow normally uses the baked-in address. There is no implemented application settings screen for broker selection in the inspected work. This distinguishes the native executable's argument capability from the ordinary APK user flow.

For example, an Orin-hosted demonstration can use `192.168.56.100:55555`, while an S32G3-hosted demonstration can use `192.168.56.101:55555`. The APK's configured address and the backend's bound/reachable public endpoint must agree. In the inspected implementation this is primarily a build-time choice; the report should not imply that a runtime settings screen for arbitrary broker switching was implemented.

### 4.10 Corporate network and reproducibility concerns

Dependency installation and Gradle downloads may traverse a corporate proxy. The script translates standard HTTP(S) proxy variables, or an Android-specific override, into Java proxy options in `GRADLE_OPTS`. It also translates `no_proxy` entries into Java's non-proxy-host format.

This matters because a command-line download tool, Qt installer, SDK manager, and Java/Gradle can interpret proxy configuration differently. Having an SDK installed does not prove that the packaging stage can retrieve its Java dependencies. The pipeline keeps proxy handling visible at the stage that needs it.

Resolved kit, SDK, NDK, host-generator, target-prefix, build-directory, artifact-directory, and broker values are logged. This makes a failed build diagnosable from its environment rather than from undocumented machine-local assumptions. The draft intentionally does not reproduce account credentials or signing passwords found in setup examples; their literal values are unnecessary to explain the implementation.

### 4.11 Build artifacts, signing, and installation

The build runs:

```bash
cmake --build <android-build-directory> --target apk --parallel <jobs>
```

It finds generated `.apk` files and copies them to `dist/android_dashboard_<build-type>/`, normally `dist/android_dashboard_release/`. It fails if the build produced no APK. The May “built apk” commit and later artifact relocation/signing-related history provide evidence of an APK milestone. This does not mean that a current signed APK is present in every checked-out branch.

The documented release signing step is separate from the build script's artifact-copy step. A representative procedure, with local paths/secrets supplied by the operator, is:

```bash
apksigner sign --ks <keystore> --ks-key-alias <alias> \
  --out <signed.apk> <unsigned.apk>
adb -s <device-serial> install -r <signed.apk>
```

Wireless ADB may require an initial `adb pair` with the pairing endpoint and then `adb connect` with the debugging endpoint. These are different ports/purposes. Installation and app launch require access allowed by the head-unit owner; building the APK itself does not require modifying the head unit's OS image.

The backend head-unit-LAN runner can start services without a local dashboard, open service logs, and follow Android logcat. A useful end-to-end verification sequence is therefore: build the backend for the intended endpoint, build/sign/install the client, confirm network reachability, launch it, and check both backend state and application logs.

### 4.12 Outcome and limits

The task's concrete deliverable is a team-controlled path from dashboard source to an installable Android application. It reduces dependence on an externally maintained build and allows dashboard modifications to follow backend changes.

The evidence supports the platform build graph, dependency preparation, stub generation, packaging, signing/install procedures, and an APK milestone. It does not support a claim that a complete Android OS was developed, that all head-unit configurations are supported, that application distribution was production-ready, or that a fresh APK was built and installed during preparation of this reference.

### 4.13 Report-ready description of task 5

> The existing dashboard ran on an Android head unit controlled by another team, which limited our ability to align application changes with the SDV backend. I adapted the C++/Qt dashboard into a separately buildable Android client and established the native dependency and packaging pipeline needed to produce an APK within our own environment. The work involved separating dashboard dependencies from host services, distinguishing host-side code generators from Android libraries, matching protobuf/gRPC versions, configuring the Qt and NDK toolchains, and documenting signing, installation, networking, and logging. This gave the team control over its application modifications while retaining the existing head-unit hardware.

The most useful technical example for the report is the two-toolchain problem: the code generator executes on Linux while its output is compiled against Android-target libraries. It demonstrates why this was more than selecting an Android compiler for an existing executable.

### 4.14 Dashboard command, polling, and presentation behavior

The controlled Android client uses the same public `msg`/KUKSA API as the native dashboard, rather than the legacy COM socket protocol. The following captures its behavior at the UI boundary:

| Feature | Command/data flow | Presentation/lifecycle detail |
|---|---|---|
| Key exchange | Write public START; poll state and anchor; update anchor indicators and progress. | A worker performs the polling; failure handling releases the start button and marks the relevant anchor. The UI's watchdog is separate from the transport receive deadline. |
| Ranging/localization | Write public service requests and read published distances/zone. | The worker loop has a nominal 10 ms sleep; the display updater throttles work to about 50 ms. These are scheduling choices, not measured frame/latency guarantees. |
| CPD | Entering the page starts result/status polling; clicking the sensing widget writes `RadarSession=1`. | The worker sleeps 100 ms and the updater also checks a 100 ms throttle. A start flag suppresses repeated clicks. |
| Leaving/stopping CPD | Write `RadarSession=0`, clear local running/start flags, join the worker, and reset UI elements. | This is a remote command; stopping the UI worker alone would not stop radar acquisition. |

Qt widgets are updated through queued invocations so worker-thread operations are marshalled to the GUI thread. Window destruction sets the stop flags and joins outstanding workers. These inherited/client mechanisms are relevant to the port because networking and UI object ownership continue to matter on Android; the Android port should not be described as newly creating all of them.

CPD public result 0 makes the sensing widget show discovery/unknown; 1 selects `NO_HUMAN`; 2 selects `BABY_DETECTED`; 3 selects `ADULT_DETECTED`. Results are mapped to the front-right seat overlay because the public signal is the fixed front-passenger path. Before a new request the UI resets the overlay to unknown. Some popup notifications are commented out, and an older STOP presentation path can retain an already drawn seat state. A displayed seat is therefore not an independent position measurement or a guaranteed live acquisition indicator; the public session/result and backend watchdog are the meaningful data contract.

In the inspected UI, the initial calls that would disable CPD until key exchange are commented out, and opening the sensing page is not guarded by that completion condition. This permits the diagnostic CPD bench path to be exercised independently of application-key exchange. It does not remove the diagnostic `27 61/62` access sequence needed by the radar source; the source history inspected here does not establish that the original UI component design was part of the Android port.

The separately named “CPD shortcut” commit adds a **launch arrangement**, not that UI gate change: `--cpd-ui` launches a dashboard, CPD application, local public broker, and Dockerized legacy NXP/FT4222 Python radar workflow. The recorded container includes `ft4222=1.8.1` and `ftd2xx=1.3.3` dependencies and access to USB device information. This is a legacy acquisition convenience path. It does not start the final master backbone/private-feeder prerequisites or automatically replace Python acquisition with the new direct-CAN C++ source. It should not be used as evidence that the two CPD architectures are simultaneously the same final configuration.

Existing responsive presentation includes resolution presets 1200×500, 1600×900, and 600×900, plus custom dimensions, stacked feature pages, and resize-aware visual components. Those support reuse across displays, but the recorded code does not establish a full usability evaluation or support for every automotive screen density/orientation.

## 5. Task 7 — Moving CPD acquisition control and processing into the main SDV device

### 5.1 Responsibility and architectural change

The earlier CPD arrangement used a different board/setup for acquisition and processing. The internship integration changes the division of responsibility: the radar anchor collects CIR data, while the main SDV device—Orin or S32G3—controls acquisition, reconstructs observations, runs the detector, and owns the application result and response behavior.

The repository establishes the earlier workflow through NXP NCJ29D6 testware/device drivers, an FT4222H USB/SPI interface, and Python acquisition/processing scripts. The author's description supplies the original processing-board context; the source does not establish a precise commercial board model or justify saying that the Python interpreter ran inside the radar chip itself.

The contribution is therefore broader than changing a radar identifier. It covers the chain from requesting measurements to using a fresh, correctly interpreted result in an SDV application.

### 5.2 The inherited CPD workflow

The old live script is `CDS/Services/CPD_python/src/apps/testware/radar/rbd_main_breathing_rate_estimation_live.py`. It:

- Discovers FT4222H-connected devices and communicates with NCJ29D6 testware through vendor UCI/device helpers.
- Configures and starts radar acquisition, including calibration-related commands.
- Receives CIR notifications and shares observations through Python multiprocessing-managed data structures.
- Runs a breathing/motion processing process and publishes results through a Python KUKSA client.
- Uses the public seat-occupant result and radar-session signals consumed by the SDV UI/application.

Its checked-in live configuration requests **45 taps** and a **10,000,000 ns frame interval**, corresponding to a nominal 100 Hz. The script's motion window is **356 frames** and breathing window **1024 frames**, with FFT zero padding to **2048** points, a calibration offset of **13 taps**, low-pass filtering, and spectral processing. It classifies large motion as `Adult` when its selected-tap mean SNR reaches 20 and uses a low-signal rule to report an empty vehicle. Those earlier thresholds are specific to that earlier processing path.

The inherited `CPDApp` is a C++ application-policy state machine. Before the integration, it reads a CPD result supplied through the databroker rather than acquiring and processing the CIR stream itself. Its monitoring/warning/intervention logic predates the new transport and model integration.

There is also generated C++ from a Simulink model, with a header identifying model version 1.446 and code generation in June 2025. This is inherited model-generated code. The new CMake library does not present that runner as the current detector: it remains available as `cpd_legacy_model`, while `cpd::algorithm` points to the new implementation.

### 5.3 Evolution of the integration, consolidated by purpose

| Stage | What changed | Why it belongs to the same task |
|---|---|---|
| Initial main-device pipeline | Added hardware-neutral CIR input, a C++ detector interface, asynchronous processing, ISO-TP/CIR decoding, and service lifecycle integration. | Moved raw-data ownership and processing into SDV. |
| Anchor master/security alignment | Added shared NM/SysCtrl/TimeSync ownership, freshness support, and a retained secured CPD service mode. | Supplied the prerequisites needed to make the new anchor communicate correctly. |
| Bench-specific acquisition path | Fixed the CPD target to Anchor 1, matched the supplied diagnostic precondition flow, and added Bosch security access plus FE80 control. | Matched the actual test anchor without assuming unknown application keys. |
| Direct CAN reception | Bypassed the latest-value broker for time-sensitive diagnostic/CIR frames while retaining KUKSA application state and coordination. | Addressed frame loss in the measurement path. |
| Algorithm alignment | Replaced the earlier Python-style C++ experiment with the supplied Honda single-anchor core and its 64-tap calibration assumptions. | Matched processing to the radar generation and reference outputs. |
| Classification/liveness | Added the explicit strong-motion `Adult` branch and first-frame/inter-frame watchdog. | Preserved expected UI semantics and prevented stale sensing sessions. |

The original algorithm, its generated-code form, the first C++ adaptation, and the hardware-aligned detector are related versions/reference implementations. They should not be described as four independently invented CPD algorithms.

### 5.4 Final functional decomposition

| Component | Ownership |
|---|---|
| `master_backbone` | Shared master CAN prerequisites and private coordination; no occupant classification. |
| `DatabrokerCirFrameSource` | Radar control, direct-CAN or broker-based transport, ISO-TP, security-mode handling, and raw-CIR decoding. Its name remains historical even when it uses direct CAN. |
| `CirIsoTpReassembler` | Assemble ISO-TP application payloads from physical CAN/CAN-FD frames and request flow control. |
| `SensorPipeline` | Validate frames, bound work queues, discard stale/ambiguous history, run the detector on a worker, and expose results/statistics. |
| `HardwareAlignedCpd` | Transport-independent signal-processing and occupant-result mapping. |
| `CPDApp` | Start/stop sensing, publish public results, handle scene activation, warnings/intervention, and data-stream liveness. |
| Dashboard | Display public CPD state/results and send user commands. |

The `ICirFrameSource` interface supplies `Start(handler)` and `Stop()` operations. A decoded `CirFrame` contains a 16-bit acquisition sequence, 32-bit radar timestamp ticks, optional session generation, local steady-clock receive time, a history-reset marker, and 64 complex samples. This separates the algorithm's data contract from the way the data was transported.

The final default data flow is:

```text
Dashboard -> public CPD start/stop signal
                         |
                      CPDApp
                         |
             start/reset SensorPipeline
                         |
          request shared backbone wake phase
                         |
    direct CAN UDS control on 0x701 / response 0x721
                         |
             Anchor 1 acquires CIR frames
                         |
          CAN 0x421 -> ISO-TP reassembly
                         |
        A2 envelope check -> 64 complex taps
                         |
       bounded queue -> HardwareAlignedCpd
                         |
       public Subject result + application policy
```

Private KUKSA remains in use for backbone control and the retained broker transport/security mode. Direct reception bypasses a problematic **measurement path**, not the whole SDV signal architecture.

### 5.5 Two deliberately separate radar-control modes

#### Default diagnostic bench mode

`RadarControlMode::DiagnosticWriteDataBench` is the default. It matches the supplied bench's diagnostic sequence and does not require unknown AnchorCom application-service keys.

For fixed Anchor 1, the relevant CAN identifiers are:

| Direction/function | CAN identifier |
|---|---:|
| Diagnostic request to anchor | `0x701` |
| Diagnostic response from anchor | `0x721` |
| CIR data from anchor | `0x421` |
| ISO-TP FlowControl to anchor | `0x401` |
| Shared master network management | `0x14003800` (extended ID) |
| Shared SysCtrl | `0x350` |
| Shared radio TimeSync | `0x050` |

The startup sequence is:

1. Set up the selected receive transport and clear queued/partial CIR state.
2. Request the shared backbone's NM-wake phase and require its acknowledgement.
3. Wait the configured **100 ms** diagnostic wake delay.
4. Send extended diagnostic session request `10 03`; require `50 03`.
5. Send security seed request `27 61`; obtain the seed from `67 61`.
6. Sign that seed with the supplied development P-256 credential and send `27 62` plus a raw **64-byte `r || s` signature**; require `67 62`.
7. Send FE80 Stop to remove a previous acquisition state; classify its response before proceeding.
8. Clear stale CIR/reassembly state, send FE80 Start, and require `6E FE 80`.
9. Advance the diagnostic session generation, enable CIR delivery, and request the backbone's cyclic-running phase.
10. Arm CPD's frame-liveness watchdog once source startup completes.

This diagnostic security access is distinct from authentication of the later measurement stream. The default decoder validates the A2 format but **does not verify its CMAC**. The report must preserve that distinction: diagnostic access can be accepted while the CIR data remains unauthenticated at the application-message level.

#### Exact FE80 control requests

The start request is the following 25-byte UDS message:

```text
2E FE 80
01 01 03 00 0A 00 09 00 00 00 01 0D 01 01 00 40 02 E4 00 1A 00 01
```

The stop request begins `2E FE 80 00 01` and supplies 20 zero bytes for the remaining configuration positions, also producing 25 bytes. These bytes reproduce the supplied precondition contract. The source alone does not document a reliable field-by-field semantic name for every FE80 byte, so the report should not invent register meanings for them.

The sender packages diagnostic requests as CAN-FD frames carrying **eight data bytes**, with `0x55` padding and no bitrate-switch flag on the transmitted frames. Long requests use ISO-TP segmentation and observe the peer's flow control. A CAN-FD frame need not use a 64-byte payload; the hardware's expected framing profile determines that choice.

FE80 Stop accepts a normal `6E FE 80` response. During the pre-start cleanup, `7F 2E 24`—request-sequence error—is classified separately and can be tolerated before Start, because the anchor may already be in a state where Stop is not valid. Other unexpected responses stop the startup sequence. The code avoids treating all negative responses as success and does not hard-reset the anchor as a generic recovery action.

TesterPresent (`3E 00`) support is present with a 2000 ms default period when enabled, but **disabled by default** to match the supplied Python flow. It should not be described as continuously active in every bench session.

#### Diagnostic timing and flow-control details

| Operation | Inspected value/behavior |
|---|---|
| Direct socket write | Retry a temporarily non-writable socket within a nominal 1-second write deadline, using readiness polling. |
| Waiting for peer diagnostic FlowControl | 5-second deadline. WAIT status continues waiting within that deadline; overflow/invalid status fails the operation. |
| Peer block size | Zero permits the remaining consecutive frames; nonzero limits each transmitted block. |
| Peer STmin | `00..7F` means milliseconds; `F1..F9` means 100–900 microseconds. The transmitter interprets these encodings when spacing consecutive frames. |
| Waiting for a diagnostic response | 5 seconds, discarding unrelated responses. Matching negative responses are returned for operation-specific handling. |
| NRC `7F <SID> 78` in this CPD direct path | Restarts that response deadline by another 5 seconds for each matching pending response. |
| Source-side backbone phase acknowledgement | 1-second polling window, nominal 10 ms polls. |

The CPD pending-response rule differs from the newer September key-exchange helper, which extends its deadline only after the **first** pending response. Repeated CPD NRC `0x78` messages can keep the direct diagnostic wait alive; there is no additional total transaction cap in that function. The CIR watchdog is armed after source startup, so it should not be claimed to bound every pre-start diagnostic wait. These details qualify the general term “timeout handling” without requiring another inspection of the implementation.

#### Retained secured service mode

`RadarControlMode::SecuredService` follows the AnchorCom application protocol:

| PDU | Function |
|---|---|
| `0xA0` | Configure/start radar request |
| `0xA1` | Configure/start acknowledgement |
| `0xA2` | CIR result |
| `0xA5` | Stop radar request |
| `0xA6` | Stop acknowledgement |

The source waits for platform freshness, protects outgoing service PDUs, subscribes to incoming carrier values, verifies received messages, and requires an authenticated accepted `A1` before declaring secure-mode readiness. A stop acknowledgement has a bounded wait. This mode's software implementation exists, but real target acceptance depends on correctly provisioned keys and firmware behavior. Its existence does not establish that the default bench stream was authenticated.

The two modes represent different prerequisites and evidence. They should remain separate in the report even though they share decoding and processing code.

The retained A0 application payload is 26 bytes. For fixed Anchor 1 its recorded value, before protection, is:

```text
00 00 02 01 01 03 00 0C 00 09 00 01 80 00 10 02 01 00 40 02 E4 00 14 00 01 00
```

The target field is constructed from `1 << anchorCanIndex`; request ID and CPD use-case ID are both 1. A5 stop uses `00 00 02 01 01`. The protected PDU is placed into a 64-byte CAN-FD Single Frame as `00 | protected-length | protected-data | zero fill` and published through the eight-part master carrier on CAN `0x170`. Incoming A1/A6 acknowledgements must first authenticate, then contain the matching request/use-case bytes and an accepted status (`00` or the specifically retained `24` handling). A1 has a 1-second wait; A6 a 500 ms wait.

Secure startup also expects valid platform Trip/Reset before acquisition starts, waiting up to one second with 20 ms polls. Its freshness-token request has a 500 ms window and 10 ms polls. Unlike the default diagnostic path, it does not perform the same automatic bench wake/running phase sequence in `Start`; platform freshness must already have been arranged. These prerequisites are another reason to distinguish retained software support from a demonstrated selectable production mode.

`CPD_app` exposes only `--addr_public`, `--addr_private`, and `--can_interface` as the relevant command-line overrides. Radar-control mode, direct-versus-broker selection, anchor index, TesterPresent enablement, and model/pipeline tuning are constructor/configuration-structure choices in the inspected integration, not a documented set of CLI switches. Writing `--secured-mode` or a hypothetical threshold argument in the final report would invent an interface.

### 5.6 Why direct CAN was added

A databroker is suitable for application state and commands. A raw ISO-TP stream is a sequence of fragments in which ordering and completeness matter. A latest-value update path can overwrite an earlier fragment before a subscriber processes it; independently publishing subfields can also mix pieces of different physical frames.

The initial integration routed CIR carrier parts through the private broker. The August change explicitly introduces direct CAN to avoid signal loss in that path. In the current default configuration, `diagnosticDirectCan=true` and `canInterface="can0"`.

The Linux socket is `PF_CAN`, raw, nonblocking, close-on-exec, with CAN-FD reception enabled. Filters accept the exact standard CIR and diagnostic-response identifiers for the selected anchor and exclude extended/RTR mismatches. It requests a 1 MiB receive buffer and binds to the selected interface. A receive worker polls, drains available frames, dispatches diagnostic responses separately, and passes CIR fragments to the reassembler.

The receive worker sends FlowControl promptly rather than waiting for the signal-processing worker. It accepts normal CAN or CAN-FD frame sizes, checks data length, and uses the actual received length. It does not assume that every received frame contains 64 meaningful bytes.

While radar is not marked ready, it discards partial CIR state. After decoding a complete observation, it attaches the active session generation and local receipt time and submits it to the bounded pipeline. That makes freshness/session handling possible without asking the detector to know about CAN sockets.

This change addresses the identified transport failure mechanism. The repository does not contain a quantified before/after loss-rate study or target CPU benchmark, so the report should not invent a percentage improvement.

### 5.7 ISO-TP reassembly and flow control

`CirIsoTpReassembler` supports:

- A normal Single Frame with length in the low nibble.
- A CAN-FD extended Single Frame with an additional length byte.
- First Frames with a 12-bit length.
- Consecutive Frames with modulo-16 sequence numbers.
- A configured block size and FlowControl requests after the First Frame and subsequent full blocks.
- Reset on malformed input, impossible lengths, or a sequence mismatch.

The default maximum payload is **4095 bytes**. The default block size is `0x0F` (**15 consecutive frames**) and separation time is zero. A flow-control payload starts `30 0F 00` and is padded to an eight-byte CAN-FD data frame for the bench.

First Frame length is reconstructed as:

```text
length = ((byte0 & 0x0F) << 8) | byte1
```

On completion, the reassembler truncates padding beyond the announced application length. It does not pass incomplete measurements to the detector. The standalone reassembler itself does not provide every possible ISO-TP timeout mechanism; transport control waits and the application stream watchdog supply additional bounds. This is more precise than claiming a complete standards-certified ISO-TP implementation.

For scale, the default diagnostic A2 message is 270 bytes before ISO-TP framing. **Calculated examples**, not measured bus captures: with full 64-byte CAN-FD data fields, it requires one First Frame and four Consecutive Frames; with eight-byte fields throughout, it requires one First Frame and 38 Consecutive Frames. The actual load includes CAN arbitration, framing, flow-control messages, and the other cyclic traffic.

### 5.8 CIR wire layout and numerical conversion

After any secured-mode envelope verification, the logical CIR payload is **264 bytes**:

| Offset in CIR payload | Length | Meaning/handling |
|---|---:|---|
| 0–1 | 2 bytes | Retained header bytes; the decoder does not assign additional semantic meaning to them. |
| 2–3 | 2 bytes | Acquisition sequence, big-endian unsigned 16-bit. |
| 4–7 | 4 bytes | Radar timestamp ticks, big-endian unsigned 32-bit. |
| 8–135 | 128 bytes | Real components for taps 0–63, each a big-endian signed 16-bit integer. |
| 136–263 | 128 bytes | Imaginary components for taps 0–63, same representation. |

The components are **planar**, meaning all real components precede all imaginary components. They are not interleaved as real0/imag0/real1/imag1. Each signed component is converted to `float` and paired as `std::complex<float>`.

In diagnostic mode, the outer message is:

```text
A2 | 00 | 264-byte CIR payload | 1-byte freshness field | 3-byte CMAC field
```

The expected length is therefore `2 + 264 + 4 = 270` bytes. The diagnostic decoder checks the length and `A2 00` prefix, strips the envelope, and decodes the payload. It does not authenticate the trailer. Secured mode verifies through `DevelopmentSecOc` before delivering the application payload.

The inspected decoder converts integer values directly. It does not implement a complete AGC/fixed-point-to-physical-amplitude calibration. The detector's magnitude threshold and reference calibration therefore depend on the actual anchor scaling matching the assumed input scale. Recording and validating that scale remains necessary for deployment conclusions.

#### Worked observation-decoding example

Consider this illustrative logical payload prefix:

```text
02 FF | 12 34 | 01 23 45 67 | FF E0 FF E1 ...
header  sequence timestamp    real tap 0, real tap 1, ...
```

At logical offset 136, suppose the imaginary values begin `00 64 00 65 ...`. The decoder produces acquisition sequence `0x1234=4660`, timestamp `0x01234567`, tap 0 `(-32 + j·100)`, and tap 1 `(-31 + j·101)`. Reading the two bytes immediately after `FF E0` as tap 0's imaginary part would be wrong: those bytes are real tap 1.

If a later timestamp is 12,000 ticks greater, the model's elapsed interval is `12000/1200000=0.01 s`, regardless of how closely the host happened to receive the two CAN transfers. Unsigned timestamp subtraction also yields 12,000 for the example wrap from `FFFFF000` to `00001EE0`. Likewise CIR sequence `FFFF` followed by `0000` is an ordinary forward delta of one. These examples explain why signedness, byte order, planar layout, and modular counters all belong to the integration contract.

### 5.9 Preserving physical frame boundaries in the feeder

Direct CAN does not remove the need to maintain a correct DBC/VSS path. The retained broker transport and other services still depend on it.

The feeder changes introduce a `VSSFrameObservation` containing the physical CAN identifier, receive timestamp, and all decoded observations from that frame. `CanReader` collects eligible signals into one queue item per received frame. The feeder makes at most one databroker update call for that frame's eligible entries instead of combining unrelated frames or independently publishing every carrier part.

This matters when the 64-byte payload is represented by multiple integer VSS signals. The Anchor 1 carrier has ten parts with byte widths:

```text
8, 4, 4, 4, 4, 8, 8, 8, 8, 8   -> total 64 bytes
```

Reconstruction uses little-endian conversion for those numeric carrier pieces. Missing trailing parts can represent a shorter physical DLC; a missing interior part followed by later parts is rejected. The old diagnostic numeric signals also have big-endian conversion helpers. The source therefore distinguishes **DBC integer representation** from **the big-endian CIR application payload inside the frame**.

The DBC-to-VSS generator marks transport carrier prefixes as unthrottled (`interval_ms=0`), while ordinary signal mappings keep their interval behavior. Receive-only response/carrier paths omit `vss2dbc`, preventing a received observation from being reflected back onto the bus as a transmitted command. Additional transforms maintain split carrier mappings and private coordination signals after regeneration.

The feeder's TimeSync DLC logic is also covered by a test: without the MAC field the relevant frame is eight bytes; including the 32-bit MAC makes it twelve bytes. This is an example where publishing the right values with the wrong DLC still produces an incompatible wire message.

For a simple carrier-conversion example, wire bytes `01 02 03 04 05 06 07 08` map to numeric DBC value `0x0807060504030201` for a little-endian 64-bit part. The same eight bytes interpreted as a big-endian diagnostic integer would be `0x0102030405060708`. Neither conversion changes the fact that, after reassembly, CIR components themselves are decoded as big-endian signed 16-bit values. The ten-part layout's byte offsets are 0, 8, 12, 16, 20, 24, 32, 40, 48, and 56.

Atomic publication reduces one source of inconsistency. It does not guarantee lossless delivery through all downstream broker/subscriber scheduling, which explains retaining the direct CAN path for the bench stream.

### 5.10 Shared security and freshness support

The retained development security library separates BLE/UWB encryption and direction-specific MAC keys. Its six-key bundle has six 16-byte entries in this order: UWB encryption, UWB master-to-anchor MAC, UWB anchor-to-master MAC, BLE encryption, BLE master-to-anchor MAC, and BLE anchor-to-master MAC. This is a 96-byte provisioning contract. Literal key values are unnecessary for the internship explanation.

For an unencrypted protected PDU:

```text
CMAC input = CounterId | PduId | Flags | ApplicationPayload | FullFreshness8
Wire PDU   = PduId | Flags | ApplicationPayload | TruncatedFreshness1 | CMAC3
```

Full freshness carries 24-bit Trip, 24-bit Reset, and a 15-bit message counter plus the reset flag. The CMAC is truncated to three bytes on the wire. Receive verification reconstructs candidate freshness, compares the MAC in constant time, tracks counters by direction/domain/epoch, and advances replay state only after verification passes. Current/previous and adjacent epoch handling permits a valid message crossing a SysCtrl update without allowing an unauthenticated candidate to move the receive state.

The shared allocator reserves counter values for a CounterId. For example, UWB master-to-anchor broadcast uses `0x4F`, and Anchor 1 BLE anchor-to-master uses `0x81`. Private request/grant/acknowledgement values coordinate freshness without mapping those internal messages to physical CAN signals. Tokens are encoded as Trip shifted by 39 bits, Reset by 15 bits, and the 15-bit message counter in the low bits.

The encrypted development helper additionally pads plaintext to a 16-byte AES boundary using ascending padding bytes, derives an IV from freshness, encrypts with AES-128-CBC, and authenticates the resulting ciphertext and freshness. This supports the retained security infrastructure and earlier ranging experiment; it should not be described as encryption applied to every default diagnostic CIR frame.

The security implementation is a development integration with supplied/demo credentials and local tests. It is not a production HSM/NVM key lifecycle or evidence that the physical test anchor accepts every provisioned key bundle. The final restored ranging path is also separate from the retained secured CPD path, as explained in task 3.

### 5.11 Bounded asynchronous processing

#### Queue and lifecycle

`SensorPipeline` separates reception from computation through a condition-variable-driven worker and a bounded queue. The default configuration is:

| Setting | Default |
|---|---:|
| Queued frames | Maximum 256 |
| Maximum local frame age | 500 ms |
| Outer algorithm evaluation stride | Every 10 processed frames |
| Maximum tolerated missing sequence count in a forward gap | `0x7FFE` |
| Algorithm history | At most 1400 filtered frames, plus initialization handling |

Start clears queue, counters, sequence/session state, prior evaluation, and model history. A duplicate start is rejected. Stop signals the worker, counts/discards pending frames, joins the thread, and resets model/session state. Frames with the wrong number of taps, submitted before start, or submitted after stop are rejected.

When the queue reaches capacity, the pipeline drops the pending backlog, counts an overflow, and marks the new frame to reset history. This chooses recent data and a new observation window instead of allowing an ever-growing delay while reporting old measurements as current.

The 256-frame queue is not permission to process 2.56 seconds of stale data at 100 Hz: the 500 ms age limit independently discards observations that have become too old. Local steady time measures processing age; the radar timestamp serves the signal-processing time axis.

#### Sequence discontinuities and sessions

The acquisition sequence is interpreted modulo 16 bits. Normal delta 1 is contiguous. An unambiguous forward jump below half the sequence space can be tolerated, while duplicate/backward/ambiguous ordering resets history. The default tolerates broad forward gaps because the anchor's acquisition counter can advance while emitted observations pause. A stricter maximum-gap configuration can reset history after smaller gaps.

Tolerated missing acquisitions are still counted. The model uses actual timestamps for breathing analysis instead of pretending every acquisition arrived at the nominal interval. This does not mean arbitrary data loss has no effect: it can reduce usable evidence, distort the effective window duration, and requires validation on real data.

A changed nonzero session generation resets history. Explicit reset markers, stale data, and queue overflow also reset it. The pipeline publishes a special reset evaluation so `CPDApp` clears its cached public result to `NA`. Otherwise, a previous `Child` result could remain visible after the data that supported it had been discarded.

The reported statistics include accepted, rejected, dropped, processed, sequence-discontinuous, stale, overflow, and history-reset counts. These are useful evidence when distinguishing detector behavior from transport failure.

### 5.12 Hardware-aligned C++ detector: contract and parameters

The implemented class is `HardwareAlignedCpd`; `PythonCompatibleCpd` and its configuration alias remain for source compatibility. The library is exposed as `cpd::algorithm`. It operates independently of KUKSA, CAN, UI, or vehicle-action policy.

| Parameter | Value | Role |
|---|---:|---|
| Tap count | 64 | Required CIR aperture. |
| Motion taps | 11–49 inclusive | 39 calibrated taps. |
| Breathing cells under test | 11–57 inclusive | 47 taps; additional taps provide training neighborhoods. |
| Motion window | 700 frames | Approximately 7 seconds at nominal 100 Hz. |
| Breathing window | 1400 frames | Approximately 14 seconds at nominal 100 Hz. |
| Processing chunk | 50 frames | Initialization and chunk-local processing boundary. |
| Motion downsampling factor | 25 | Average 25 input samples per motion sample. |
| Breathing reevaluation | 50 fresh frames | Approximately 0.5 seconds nominal. |
| Timestamp clock | 1,200,000 ticks/s | Converts hardware timestamps to elapsed seconds. |
| Nominal sample rate | 100 Hz | Simulation/default cadence and configuration bounds. |
| High-pass pole | 0.99 | Slow-time static/background suppression. |
| Normalization magnitude threshold | 2.0 input units | Ignore very small averaged complex samples. |
| NUDFT grid | 0.1–1.25 Hz, 0.05 Hz steps | 24 positive frequency candidates, with both signs evaluated. |
| Child breathing band | 18–60 BPM | Candidate range used for presence classification. |
| Motion threshold | 20 in the reference score's units | Subtracted to produce motion margin. |
| Adult strong-motion threshold | 30 in that score's units | Configurable demonstration classification. |
| Breathing threshold | −7.4 dB | Subtracted from detected spectral-energy score. |
| CFAR false-positive parameter | `1e-5` | Analytical threshold configuration, not measured system error rate. |
| CFAR reference count for scaling | 114 | Preserved from the supplied reference. |
| CFAR actual training stencil | 78 cells | 13 taps × 6 neighboring frequency positions. |

At a different actual sample rate or with missing frames, the frame-count windows have different physical durations. The 7-/14-second figures are calculations at the nominal rate, not measured startup latency guarantees.

Configuration validation checks aperture bounds, compatible window/chunk/downsampling sizes, positive sampling/timing values, valid frequency range, child-band support, threshold ordering, and sufficient CFAR neighborhoods. The runtime rejects a frame whose tap count differs from the configured count.

### 5.13 High-pass preprocessing

The detector buffers the first 50 frames. For each tap, it initializes the filter state to the negative complex mean of that first chunk. It then replays those buffered frames through the same filter, so initialization does not simply throw the first chunk away.

For complex input `x[n]`, state `s[n−1]`, output `y[n]`, and pole `a=0.99`:

```text
y[n] = x[n] + s[n−1]
s[n] = −x[n] + a · y[n]
```

Equivalently after initialization:

```text
y[n] = x[n] − x[n−1] + 0.99 · y[n−1]
```

This suppresses slowly changing/static components across successive radar frames while retaining motion-related changes. The state is maintained independently for all 64 complex taps. Computation converts the input `complex<float>` values to complex double precision, and a deque retains the bounded filtered history.

### 5.14 Motion branch in detail

The motion branch processes taps 11–49. For each tap:

1. Select the latest 700 filtered frames for the signal statistic.
2. Average every 25 real samples and every 25 imaginary samples separately, giving 28 downsampled samples in each component.
3. Apply the reference signal IIR filter to both components and sum their sample variances.
4. Apply a separate reference background IIR to the available retained history, then take the complex magnitude for the latest 700 background samples.
5. Divide background magnitudes into 14 chunks of 50 frames. Compute sample variance and mean for each chunk, and combine within-chunk variance with the variance contribution of chunk means.
6. Sum signal and background strengths across calibrated taps and calculate the motion margin.

The IIR recurrence is the direct difference equation `y[n] = (Σ b[k]x[n−k] − Σ a[k]y[n−k], k>=1)/a[0]`. The coefficients are part of the adaptation contract:

```text
Signal numerator b:
  [0.0543, 0, -0.2173, 0, 0.3260, 0, -0.2173, 0, 0.0543]
Signal denominator a:
  [1, -3.8712, 6.5695, -6.8335, 5.1067, -2.7629,
   0.9705, -0.2030, 0.0255]

Background numerator b:
  [0.6089, -2.4358, 3.6537, -2.4358, 0.6089]
Background denominator a:
  [1, -3.0176, 3.5072, -1.8476, 0.3708]
```

Sample variance uses divisor `N−1`. If `μ_c` and `v_c` are each background chunk's mean and sample variance, and `μ` is the mean of the 14 chunk means, the tap noise statistic is:

```text
noise_tap = mean_c(v_c) + mean_c((μ_c − μ)²)
```

An important implementation detail is that the motion score named `...Db` uses:

```text
motion_margin = 10 · ln(signal_strength / noise_strength) − 20
```

The implementation calls `std::log`, the natural logarithm, rather than `log10`. This preserves the reference arithmetic; it should not be silently rewritten as conventional power decibels when describing or reproducing the numerical outputs. The separate breathing score does use `log10`. The report can call this a reference motion score/margin and explain the naming once.

If signal or noise strength is effectively zero, the motion margin is negative infinity. Positive motion margin indicates motion. Adding the motion threshold back to the margin yields the score compared with the adult threshold of 30.

### 5.15 Breathing preprocessing and non-uniform DFT

#### Chunk-local averaging and normalization

For each tap and each frame in the 1400-frame window, the detector adds the current sample and up to two preceding samples **within the same 50-frame chunk**, then divides by three. At the first and second sample of a chunk, absent preceding terms are effectively zero; the divisor remains three. The implementation tracks each frame's input index to preserve these chunk boundaries as the rolling window moves.

If the averaged complex magnitude exceeds 2.0, it normalizes that complex sample by its magnitude. Otherwise it contributes zero. This retains phase-related changes while limiting amplitude domination by strong reflections and excluding very small values in the assumed input scale.

#### Timestamp handling

Elapsed time is computed from the hardware ticks, using unsigned 32-bit subtraction from the window's first timestamp and dividing by 1,200,000. This handles a single ordinary counter wrap within a window. The detector rejects a breathing evaluation if elapsed times are non-finite or fail to increase strictly.

The implementation also supplies a simulation overload that synthesizes nominal timestamps. Live integration forwards radar timestamps; it does not substitute arrival time for measurement time. This distinction matters when CAN reception or scheduling is uneven.

#### Spectrum

For each frequency `f` and tap `k`, with normalized sample `z_k[n]` and elapsed hardware time `t_n`:

```text
X_plus(f,k)  = Σ z_k[n] · exp(−j·2π·f·t_n)
X_minus(f,k) = Σ z_k[n] · exp(+j·2π·f·t_n)
P(f,k)      = (|X_plus|² + |X_minus|²) / (2·N²), N=1400
```

This is a non-uniform DFT because the actual timestamp values define the sampling positions. It avoids treating irregularly timed observations as an exactly uniform sequence. Both frequency signs are evaluated because the input is complex.

The power heatmap is built over **all 64 taps**, even though detection cells use only taps 11–57. Training neighborhoods near the detection aperture edges still need surrounding taps. Reducing the computed heatmap to the cells under test would change the CFAR boundary behavior.

### 5.16 CFAR and breathing decision

For each candidate frequency in the child band, and each tap under test, the algorithm forms a training neighborhood:

- Taps from `k−6` through `k+6`: 13 tap positions.
- Lower frequency offsets −2 and −3.
- Upper frequency offsets +2, +3, +4, and +5.
- The immediate ±1 frequency neighbors are guard cells.

That is **78 actual training cells**. The mean training energy is multiplied by the reference scale:

```text
alpha = 114 · ((1e-5)^(−1/114) − 1)
threshold(f,k) = mean(training energy) · alpha
```

The use of 114 in the scale and 78 cells in the stencil is intentional reference compatibility, not a claim that the implementation uses a symmetric 114-cell neighborhood. If the cell's power exceeds the threshold, its energy is added to the accepted energy for that frequency.

The strongest accepted frequency gives:

```text
breathing_score_db = 10 · log10(sum of accepted energy at that frequency)
breathing_margin_db = breathing_score_db − (−7.4)
breathing_rate_bpm = 60 · frequency_hz
```

A positive margin produces a breathing estimate. If no cell contributes accepted energy, the estimate has no BPM and a negative-infinity margin. The 0.05 Hz candidate spacing corresponds to **3 BPM grid spacing**. This is numerical search resolution, not established physiological measurement accuracy.

The breathing calculation is cached and reevaluated after 50 fresh frames. The outer pipeline may request an evaluation every 10 frames, but that does not force a full spectral recomputation every 10 frames.

### 5.17 Classification and semantic limits

The result values preserve the existing public contract:

| Value | Result | Meaning in this implementation |
|---:|---|---|
| 0 | `NotAvailable` / `CPD_NA` | Insufficient/invalid observation or reset history. |
| 1 | `NoPassenger` | Full observation available and no accepted motion/breathing detection. |
| 2 | `Child` | Breathing detected in the configured band, or motion above the lower threshold but below the adult threshold. |
| 3 | `Adult` | Reference motion score reaches the separate development threshold of 30. |

Before 700 frames, the detector reports no available classification. After the motion window, it can report motion-derived Child/Adult without waiting for a full breathing window. It waits for the complete 1400-frame observation before concluding NoPassenger. With a full window, strong adult motion takes precedence over a breathing result; otherwise positive breathing or lower motion indicates Child. If a breathing evaluation cannot be formed because timestamps are invalid, absence of motion is not treated as proof of an empty cabin.

The Adult output is a configurable stand-in for the older “large motion = adult” behavior. It **does not infer age**. A child can move strongly and an adult can breathe in the chosen band. The result names preserve demonstration semantics; they are not a validated biological classifier.

The radar uses one receive antenna at one fixed anchor. It cannot obtain an inter-antenna phase difference or identify a physical cabin direction/seat from this input alone. The dashboard's front-passenger seat signal is a fixed application mapping, not a measured localization result. CPD zoning would require additional spatial information, such as multiple calibrated antennas/anchors or fusion with another sensor. The separate ranging service's exterior phone localization does not automatically supply occupant-seat localization.

The detector is classical signal processing. Task 9's CNN/LSTM work is a separate evaluation task and should not be inserted here as if the inspected CPD runtime contains that learned classifier.

#### Reference pseudocode for the decision path

```text
on a complete CIR observation:
    validate tap count and session/sequence/age
    reset history and publish NA if continuity policy requires it
    apply/initialize slow-time high-pass filter
    retain at most 1400 filtered observations

every 10 processed observations:
    if fewer than 700 observations: result remains NA
    else:
        calculate reference motion margin
        classify strong motion against the separate Adult threshold
        if fewer than 1400 observations:
            publish motion-derived Child/Adult if detected; otherwise NA
        else:
            refresh timestamp-aware breathing calculation if 50 new frames elapsed
            if strong Adult motion: Adult
            else if accepted breathing has positive margin: Child
            else if lower-threshold motion: Child
            else if a valid full-window breathing evaluation exists: NoPassenger
            else: NA
```

This is explanatory pseudocode, not a second implementation. Before the full window, silence means insufficient evidence. With a full window, the absence of accepted energy is an actual negative algorithm outcome; failure to form a valid timestamp-based evaluation is a different condition. At a nominal 100 Hz, a 30 BPM periodic component is 0.5 Hz and lies exactly on the configured grid. Whether that component passes CFAR and the energy threshold still depends on the actual CIR/noise input; the frequency alone does not force Child.

### 5.18 Relationship to the supplied algorithm and reference recordings

The hardware-aligned adaptation preserves the single-anchor core: high-pass initialization, calibrated tap apertures, IIR statistics, chunk-local normalization, timestamp-aware NUDFT, asymmetric CFAR, and threshold arithmetic. It deliberately leaves application management to SDV rather than copying the supplied embedded manager's complete lifecycle, two-anchor fusion, timers, or 20-second reset policy.

The rolling 1400-frame history is an SDV lifecycle choice. It supports repeated evaluation during a monitoring session. Resetting the processing history on source/session faults is owned by the pipeline rather than embedded in the signal-processing function.

The replay test defines five recorded-reference cases, each evaluated after 1400 accepted rows. CSV parsing takes timestamp column 4, real columns 5–68, and imaginary columns 69–132, using semicolon-separated fields. Expected margin tolerance is **0.01** in the reference's named score units:

| Reference recording/scenario | Expected motion margin | Expected breathing margin / BPM | Expected SDV result |
|---|---:|---|---|
| Adult walking around an empty vehicle, 10 Feb 2026 | −35.1018 | No accepted breathing | NoPassenger |
| Empty vehicle, 10 Feb 2026 | −44.1690 | No accepted breathing | NoPassenger |
| Novelic 1-year-old simulator, first-left window, 22 BPM / 3 mm | −11.4506 | No accepted breathing | NoPassenger |
| `4aNB`, first-right child-restraint scenario, 30 BPM / 3 mm | 31.5908 | No accepted breathing | Adult, under the added strong-motion demonstration rule |
| Novelic 1-year-old simulator, second-left restraint, head-only, 30 BPM / 3 mm | −17.6759 | 13.1844 / 30 BPM | Child |

These expected results are useful precisely because they expose the difference between **matching a reference calculation** and **being correct against the scenario label**. The 22 BPM simulator case expects no detection in the reference; the strong-motion case receives the development Adult output. Neither should be rewritten as universal successful child detection.

The recording files are expected under an external/local `local_truth/.../test_inputs` tree, which is absent from the inspected workspace. CMake registers the replay target only when the files exist. The expected-output table and historical handover are available, but the recorded-data replay was **not rerun** during preparation of this draft.

### 5.19 Integration with the CPD application state machine

`CPDApp` now owns a frame source and `SensorPipeline`. `BeginMonitoring` starts a fresh pipeline, clears/publishes `NA`, starts the source, and enters monitoring only after source startup succeeds. On failure it stops local processing and publishes STOP. Shutdown stops the source before joining/resetting the pipeline, preventing a source from continuing to submit observations into a stopping worker.

`ReadCPDResult` now reads the local model result rather than trusting a separate external Python result producer. The model callback maps the detector's enum to the public CPD enum, logs margins/BPM when the result changes, and publishes the result through `msg::SetResultCPD`. History-reset callbacks clear cached availability immediately.

The inherited policy states remain:

```text
IDLE -> MONITORING -> INITIAL_WARNING -> ESCALATION_WARNING -> INTERVENTION
             \________________ reset/stop/driver-return _______________/
```

Relevant behavior and actual configured values are:

| Policy item | Inspected behavior/value |
|---|---|
| Manual control | Public radar-session START/STOP from the dashboard. |
| Scene activation | Arm when proximity is below 250 cm; start monitoring after the driver moves away. |
| Child detection | Enter initial warning and request hazard lights. |
| Initial warning | Configured duration 50 ms; application loop sleeps 100 ms, so effective progression is loop-limited. |
| Non-child tolerance in initial warning | Ten policy checks before resetting, approximately one second at the nominal loop cadence. |
| Escalation interval | 1000 ms. |
| Total escalation duration | 30,000 ms. |
| Intervention delay | 1000 ms. |
| Intervention output | Door-unlock and light requests through public APIs. |
| Adult/no-passenger monitoring stop | 60 seconds from the monitoring state's entry time. |
| Driver-close helper | Below 200 cm for one return check; some reset logic uses the 250 cm activation threshold. |

The 60-second timer is elapsed monitoring-state time with an adult/no-passenger result at the check; it is not an implemented independent timer proving 60 uninterrupted seconds of an empty cabin. Buzzer calls are present as commented code and should not be described as a completed active output.

Some inherited comments describe the warning strategy as Euro NCAP compliant. The source provides an illustrative warning/intervention sequence, not compliance-test evidence. In particular, accelerated demonstration timing and a 100 ms application loop should be reported as the actual software behavior, without claiming certification.

The public state paths remain:

```text
Vehicle.Cabin.Seat.Row1.PassengerSide.Occupant.Identifier.RadarSession
Vehicle.Cabin.Seat.Row1.PassengerSide.Occupant.Identifier.Subject
```

This preserves the dashboard-facing contract even though the producer of `Subject` changes from the old external workflow to the integrated C++ service.

### 5.20 Stream liveness and recovery

The added `CirLivenessWatchdog` has two distinct timeouts:

- **First frame:** 3000 ms after arming without an accepted decoded frame.
- **Inter-frame:** 2000 ms since the latest accepted decoded frame.

Its states distinguish inactive, waiting for first frame, healthy, first-frame timeout, and inter-frame timeout. `CPDApp` records liveness when `SensorPipeline::Submit` accepts a correctly shaped decoded frame. It checks liveness in every active policy state.

On timeout, the service logs the reason, stops radar/source and processing, resets application state, clears the model result, and publishes STOP. That bounds a session in which radar-start control was accepted but measurements never arrived, as well as a session whose stream later stalls.

The watchdog measures **accepted ingress liveness**, not proof that every queued frame was processed or that the detector's result is scientifically accurate. Queue-age/overflow handling supplies the separate protection against old processing history. The default watchdog is a stop/reset policy; it is not a fully implemented autonomous reconnect/restart strategy.

### 5.21 Resource implications and remaining validation

Calculated from the data contract, one decoded `complex<float>` frame has 512 bytes of tap values; a full 256-frame queue contains about 128 KiB of sample storage before container/metadata overhead. A 1400-frame complex-double detector history contains about 1.37 MiB of tap values before overhead. The NUDFT performs work proportional to frequency candidates × taps × window samples, so retaining the 50-frame breathing cadence avoids doing the full spectrum for every incoming sample. These are estimates from array sizes and loop bounds, not profiler measurements.

At nominal 100 Hz, 264-byte CIR payloads alone are 26,400 bytes/s before application-envelope, ISO-TP, CAN, and other traffic overhead. Whether the complete pipeline sustains that load on the selected target must be checked with captures, queue statistics, and CPU/memory measurement.

The principal open questions are actual sample/timestamp rate, CIR scaling and AGC behavior, acceptance of secured messages/keys on the physical anchor, CAN-FD timing under load, and calibrated detection performance in the intended cabin. The implementation establishes the software path and testable contracts. It does not establish production false-negative/false-positive rates or a safety guarantee.

### 5.22 Report-ready description of task 7

> I integrated child-presence sensing into the main SDV runtime so the radar anchor could collect measurements while Orin or S32G3 controlled acquisition and performed processing. The work included diagnostic radar start/stop control, CAN-FD ISO-TP reassembly, decoding 64-tap complex CIR observations, bounded asynchronous buffering, and a C++ adaptation of the supplied signal-processing core. I aligned tap ranges, timestamps, filters, NUDFT/CFAR behavior, and thresholds with the new radar reference, then connected the resulting classification to the existing public CPD interface and warning policy. I also added history invalidation and stream watchdogs so interrupted sensing would not continue to present stale results. Numerical regression and transport checks supported the implementation, while real-cabin calibration and detection-performance validation remained separate work.

The strongest report examples are the planar byte-layout correction, using radar timestamps rather than host arrival cadence, the distinction between broker state and a loss-sensitive fragment stream, and the separation between diagnostic access, message authentication, algorithm regression, and detection accuracy.

## 6. Validation and the strength of the evidence

### 6.1 Checks rerun while preparing this reference

The following existing tests were compiled/run against the inspected source on 15 November 2026. These checks did not change project source or operate physical hardware. Executables and the isolated September snapshot were placed under `/tmp`.

| Check | Result | What it supports |
|---|---|---|
| `cpd_python_compatible_test` | **Passed** | Hardware-reference defaults, rejected tap-count mismatch, ignored uncalibrated taps, motion-window readiness, empty observation, motion/adult behavior, timestamp-aware breathing, and rejection of uncorrelated noise in synthetic cases. |
| `cpd_sensor_pipeline_test` | **Passed** | Start/stop/input validation, result callbacks, history reset behavior, configured gap tolerance, hardware-timestamp forwarding, and first/inter-frame watchdog boundaries. |
| `cpd_cir_transport_test` | **Passed** | 64-tap planar decoding, captured-layout byte-order expectations, diagnostic control/signature helpers, ISO-TP reassembly/segmentation, variable DLC carrier reconstruction, integer conversion, and bench defaults. |
| `development_anchor_security_test` | **Passed** | RFC 4493 CMAC vector, development bundles, protected-message round trips, tamper/replay rejection, shared freshness allocation, and epoch-boundary handling. |
| `CpdBenchBackboneProtocol_test` | **Passed** | CPD and ranging SysCtrl/TimeSync byte layouts and their distinct MAC/DLC behavior. |
| `RangingProtocol_test` | **Passed** | Common anchor target mask, four responders, bounded/zero-padded stop payload, and little-endian carrier-part conversion. |
| September `build_environment/tests/test_build_modes.py`, extracted from `3e5b4f36` | **9 tests passed** | Build/runtime command routing with stubbed external tools, argument preservation, selected paths/options, error propagation, and early prerequisite failure. |
| `Feeder/tests/test_atomic_frame_batching.py` | **Could not execute its assertions** | Import stopped because the current Python environment has no `cantools`. No feeder-test pass is claimed for this review. |
| Recorded Honda replay | **Not run** | External recording fixture directory is absent. Expected outputs and the conditional replay test were inspected. |

The focused C++ tests were built with C++20 and optimization enabled. Algorithm, pipeline, security, backbone, and ranging checks used warning flags including `-Wall -Wextra -Werror`. The CIR test links the existing cryptography/AES/logger sources and OpenSSL; deprecation warnings for the inherited OpenSSL calls were suppressed for that focused build. This is a focused host verification, not a build of the full dashboard/backend dependency graph.

### 6.2 Historical evidence versus rerun evidence

The repository's handover records earlier focused checks and a full CMake configure blocked by unavailable gRPC configuration plus a protobuf/generated-header mismatch. Those records explain why dependency consistency was an active maintenance concern. They should be cited as historical environment evidence, not reported as a fresh failure in the November review.

The May commit describing a built APK, July autostart milestone, and August commit describing a working direct CAN approach support a sequence of development milestones. Commit titles and checked-in binaries do not independently prove every hardware scenario. The detailed source establishes what was implemented; tests and captures establish particular observed behaviors.

The recorded-reference replay test is especially important to phrase accurately. Its expected numerical margins are encoded in the test, and the handover reports reference alignment. With recordings absent here, the present review confirms the **existence and intended oracle of the regression test**, not a newly observed replay result.

### 6.3 What each validation layer can and cannot establish

| Evidence layer | Valid conclusion | Conclusion it does not establish |
|---|---|---|
| Source/commit review | A particular behavior and change exist in the named snapshot. | The code executed successfully on every target. |
| Synthetic algorithm test | Implementation produces expected behavior for constructed inputs. | Accuracy across real occupants, postures, cabins, interference, or sensor units. |
| Recorded numerical replay | Port agrees with the chosen reference on available captures. | The reference's class label is correct or all relevant scenarios are covered. |
| Local security test | Crypto/framing/counter logic matches its local oracle and rejects tested alterations. | The physical anchor has matching keys or accepts the complete protocol. |
| Diagnostic positive response | The anchor accepted the particular diagnostic operation. | All later CIR data is authenticated or correctly calibrated. |
| Live CIR reception | Measurements traverse the physical path under observed conditions. | Detection accuracy, sustained-load capacity, or fault coverage. |
| Build-mode orchestration test | Script selects and forwards intended commands/options. | Real cross-compilation, image compatibility, APK installation, or device operation. |
| Full target demonstration | Observed features work in that tested arrangement. | Production readiness, broad hardware support, standards certification, or a safety guarantee. |

The final report can present the work confidently at the implementation and regression levels while explicitly separating the remaining calibration/interoperability work. This is more informative than either claiming complete validation or describing all work as untested.

## 7. Consolidated development timeline

Dates below use author dates unless a merge/integration date is explicitly given. Rebased/cherry-picked duplicates are grouped. The timeline is a technical development record, not a timesheet or proof of hours worked.

| Date / period | Milestone | Task(s) | Representative evidence and interpretation |
|---|---|---|---|
| Before the contribution | Modular SDV services, KUKSA APIs, dashboard, CAN feeder, K-Line SDK, and vendor-specific Python CPD workflow already exist. | Context | March baseline `3ceb1961` and earlier source/model history. These are the inherited system. |
| 21 Apr–3 May; integrated 22 May | Legacy dashboard support, COM-to-databroker router, route table, coherent localization presentation, and key-exchange progress gap filling. | 3 | `0b60367d`, `a73d3ef9`, `b2fb6ee5`, `5f43c5c2`, `4d9bbb33`, `b352614d`. Included as the requested task's routing foundation; do not rewrite their author dates. |
| **5 May** | Network setup for existing AIVI2 Wi-Fi/head-unit assumptions; socket launch defaults and vehicle-test option. | 3 | `0f100237`; later rebased copy `3c66210f`. |
| **6 May** | Reconnect watcher, automated head-unit route repair, and distributed feeder/service adjustments. | 3 | `ba5f47fe`; later `b4325fdb`. |
| **22 May** | Initial Qt-to-Android CMake client separation and manifest; build-path and generated-source fixes; first APK milestone. | 5 | `ec71a4da`, `574db04f`, `038fbcca`. Account names are consolidated under the author's attribution instruction. |
| **29 May** | Localization/proximity threshold alignment and optional CAN setup from the top-level runner. | 3 | `96473508`; later duplicates `272bfa01` / `72833e09`. |
| **8 Jun**, integrated 10 Jul | Native-service and feeder deployment support for S32G3. | 3; overlaps 6 | `ab29f304`; later `a4b72c22`. The earlier author date and later integration date are both meaningful. |
| **10–16 Jun** | Android/build cleanup, artifact version control, documentation, protobuf/gRPC regeneration compatibility, and stale-submodule cleanup. | 3, 5 | `bcb2cbfb`, `3eba191c`, `06ff0e07`, `407426ad`, `ea658b8e`, `ecafc74e`. Generated-code churn is grouped as compatibility work. |
| **3–10 Jul** | S32G feeder startup, autostart evolution, headless/head-unit artifact lookup, and Android/service logging integration. | 3, 5 | `9e800f6e`, `2a1be420`, `cf179e9d`, `ead366d3`, `21733654`, `d1be7533`. |
| **8 Jul**, integrated 9 Jul | Demonstration-oriented localization action-state changes and calibration. | 3 | `faf1ac31`; later `cb61ef02`. The commit explicitly names the G8 demonstration; it does not supply a full event report. |
| **9 Jul** | Android activity compatibility workaround and artifact relocation. | 5 | `4707a2c8`, `dd20e62a`. Use actual activity/source settings rather than the imprecise SDK wording in the title. |
| **26 Jul** | Initial CPD main-device architecture, shared master/security/freshness support, and transport/model separation; follow-up wiring and test additions. | 3, 7 | `690755be`, `8f1bee5e`. Earlier secured-ranging experiments belong here as related integration work. |
| **26 Jul**; duplicated in Aug | Bounded key-exchange receive/shared-key retries and runtime stop management. | 3 | `6d460970`, equivalent `8c35bb7d`, plus `7c6e9660`. |
| **29 Jul** | Fixed CPD target to the Honda test Anchor 1 and introduced/adjusted wake timing. | 3, 7 | `3e0df693`, `3a93b249`. |
| **31 Jul–1 Aug** | CPD-only bench path, direct CAN reception, diagnostic Bosch access and FE80 start/stop, feeder atomic frame publication, and revised session/history behavior. | 3, 7 | `6489dfc9`, `5e4f4ffa`. |
| **6 Aug**, integrated 13 Aug | Align initial C++ processing with the Python reference, then integrate the Honda hardware-aligned single-anchor detector and replay oracle. | 7 | `f53ea70d`, `8d65e431`. Author dates precede their final integration in this branch. |
| **9 Aug**, incorporated into multiple lines | Receive timeout/retry fixes and correct First Frame length reconstruction in the legacy helper line. | 3 | `5b1bf85d`, `3ad7af81`; related to the July correction rather than a separate new feature. |
| **10–11 Aug** | CPD-only launch shortcut, manual skeleton, ranging target/power/TimeSync compatibility work, and invalid-distance handling. | 3, 7 | `066ca789` / `9350e219`, `71a0a96c` / `c156ca2d`, `e0a0a89b`, `36fcf6b6`. |
| **12 Aug** | STM32 K-Line host client, gateway framing/session logic, and service success handling. | 3; interface to 4 | `4e5eba5a` / `d12b7775`; retained in the non-CPD development line. |
| **13 Aug** | Restore established ranging transport/profile; add CPD Adult threshold and CIR watchdog; update K-Line setup diagram. | 3, 7 | `5edd64ea`, `b6ef11db`, `932caeaa`. Do not describe removed secured-ranging modules as final active code. |
| **20 Aug** | Android/EMC adaptation merged into development. | 3, 5 | `7a95be57` merge. Integration milestone rather than duplicated implementation credit. |
| **12 Sep**, merged 24–25 Sep | Build/deploy orchestration consolidation, manual build/export/CI, headless runtime adjustments, and mode-routing tests. | 3, supports 5 | `3e5b4f36`, with integration merges such as `59633971` / `f2337576`. |
| **25 Sep** | Key-exchange enum/name alignment and bounded waiting adapted to the newer CAN-stack branch. | 3 | `ecdce123`, `dae9b650`. Carries the same reliability requirement across a newer transport architecture. |
| **14 Nov** | Local report-document stash objects. | Documentation context | The locally visible stash contains the two Word files; no additional task 3/5/7 implementation is inferred from it. |

### 7.1 How duplicated implementations are consolidated

| Repeated-looking material | Unified treatment in the report |
|---|---|
| Old socket dashboard and new Android dashboard client | One application-integration story: preserve the old contract, then own a buildable application. The UI variants are not counted as two original dashboard designs. |
| Legacy serial K-Line and STM32 host client | One vehicle-action compatibility boundary with different timing/transport ownership. Only inspected host behavior is described. |
| Hypothetical/shared adapter broker variants mentioned in the task context | Treat as alternative access arrangements serving hardware integration. The separate broker implementation is not present in inspected snapshots; do not invent its source details. |
| Python detector, generated C++ model, first C++ adaptation, and hardware-aligned C++ detector | One evolution from inherited processing to a main-device detector adapted to the new radar. Supplied algorithms retain their provenance. |
| Broker-based and direct CAN CIR sources | Two transport approaches for one acquisition contract, with direct CAN selected for the bench stream to address loss. |
| Secured CPD and diagnostic CPD | Two modes with different credentials and authentication guarantees; describe both without merging their guarantees. |
| Earlier secured ranging and restored ranging | An experiment followed by restoration of a known compatible profile, with the final state explicitly identified. |
| Rebased timeout fixes and September CAN-stack helper | One reliability requirement maintained across transport versions. |
| Workflow JSON build scripts and September shared build function | Successive forms of the same repeatable build/deploy workflow. |
| Generated `.pb` source and multiple VSS JSON files | Generated outputs from schemas/transforms. Explain generator compatibility and mapping logic once rather than treating each output as separate application work. |

## 8. Material mapped to the internship report sections

This section follows the headings and guidance in `Internship_report.docx`. It supplies report material without inventing meetings, personal reactions, performance numbers, or company policies that cannot be established from the technical evidence.

### 8.1 Introduction

**Suggested scope:** Explain the internship as a transition from university software development to maintaining a connected embedded demonstration in which interfaces, physical devices, build environments, and organizational ownership affect the result.

**Technical agenda:** Task 3 establishes the integration/maintenance foundation; task 5 makes the user-facing application independently buildable; task 7 moves a sensing feature's acquisition control and processing into the main SDV architecture.

**Possible prose:**

> These tasks gave me responsibility for software that crossed several execution environments: native Linux services, an Android dashboard, CAN-connected anchors, and a microcontroller gateway. My objective was to make the separate components operate as one demonstrable SDV system while its hardware and software evolved. The report focuses on how I identified incompatible assumptions, chose boundaries for adaptation, and checked the resulting behavior. It also distinguishes successful implementation and numerical regression from the hardware calibration and validation needed for a production system.

Keep the introduction shorter than the task chapters. Introduce the engineering questions and learning objective; reserve packet layouts, filter equations, and build-tool versions for the technical sections.

### 8.2 Overview of the Host Organization — Background

The evaluation identifies Bosch Global Software Technologies and the embedded software internship role. For these tasks, the useful project context is the team's Perfectly Keyless domain, anchor communication/sensing, and experimentation with an SDV arrangement.

Explain the difference between product-domain concepts and the internship implementation: the project borrows digital-key, UWB, diagnostic, and sensing concepts, while KeyKeeper is documented as a team experimentation platform. This avoids implying that every demonstration feature was a released customer product or certified vehicle function.

The other team's Android head unit provides a concrete example of an organizational boundary with technical consequences. The team could install an APK but did not control the earlier application build. The new pipeline changed application ownership without requiring control over the entire hardware/OS platform.

Broader company size, locations, customer relationships, and organizational structure are outside the repository evidence. They should come from the author's verified company references rather than be inferred from source paths or account names.

### 8.3 Motivation

The technical work supports a motivation centered on extending a CS background into embedded integration:

- University knowledge of programming, algorithms, operating systems, and networking becomes relevant to service threads, asynchronous protocols, sockets, queues, and cross-compilation.
- New engineering knowledge includes physical bus framing, ECU diagnostic state, serial timing, fixed-point/byte-order contracts, target-library ABI, and measured versus assumed sensor behavior.
- The desired progression is from implementing an isolated function to taking responsibility for the behavior of a system assembled from independently evolving components.

**Possible prose:**

> I wanted to apply my software background to systems whose correctness depends on more than the source code of one program. The SDV work made that objective concrete: a valid dashboard command still required a reachable endpoint, a correct CAN frame still required the anchor's expected session and timing, and a plausible detection algorithm still required correctly scaled measurements. These tasks helped me connect familiar software concepts with the hardware-facing constraints I had less experience with.

The author should add their own genuine comparison with prior coursework or alternative opportunities. The repository cannot establish personal motives or the circumstances of the hiring decision.

### 8.4 Workplace Challenges and Problems Identified

Use specific engineering problems rather than generalized complaints about complexity:

| Challenge | Concrete example | Response and reasoning |
|---|---|---|
| Components evolve under different owners | Existing Android app expected a legacy protocol/address. | Route the old contract to current APIs; later provide a team-controlled APK build. |
| The apparent failure is at a different layer | Correct messages fail after Android rebuilds its policy routes. | Automate route setup/reconnection and check actual route selection. |
| State storage is not event delivery | Key-exchange steps disappear between router polls. | Preserve display ordering while recognizing that reconstructed states are not an audit log. |
| Physical timing is tied to a platform | Host KWP exchange assumes Jetson UART/timing. | Move timing-sensitive work behind an STM32 command/session boundary. |
| New target introduces environment assumptions | Generated gRPC code and installed protobuf libraries disagree. | Regenerate with matching tools and make host/target package selection explicit. |
| Missing measurements look physically valid | A default zero distance appears as immediate proximity. | Use invalid sentinels and suppress vehicle actions without valid data. |
| A measurement stream differs from ordinary vehicle state | Missing ISO-TP fragments prevent complete CIR observations. | Preserve frame boundaries, remove transport throttling, and use direct CAN for the bench stream. |
| A working port can still have wrong numerical behavior | Interleaved/planar confusion, wrong clock, or changed logarithm changes the detector. | Establish a precise input contract and compare reference calculations. |
| A feature appears active after sensing stops | Accepted radar start but no frames, or later stream stall. | Separate first-frame and inter-frame watchdogs from algorithm readiness. |

The report template asks for reasonable causes and decision rationale. A strong discussion identifies the constraint, the information available at the time, the chosen tradeoff, and what further evidence was still needed. For example, direct CAN improves control of fragment reception but reduces reliance on the uniform broker path; retaining an interface around that source keeps the detector reusable.

### 8.5 Technologies, Instruments, Tools and Applications Utilized

Organize tools by what they enabled:

| Category | Used here | Practical purpose |
|---|---|---|
| Systems programming | C++, RAII, atomics, threads, mutexes, condition variables, `std::span`, complex numbers | Own sockets/workers safely, serialize operations, bound processing, and implement the detector. |
| Automation | Bash, Python, CMake, Ninja, Git | Configure/build/deploy variants, generate schemas, inspect history, and run regression checks. |
| Application | Qt Widgets, UI/resource compilation, Qt Android deployment, Java `QtActivity` | Reuse/adapt the dashboard and package it as Android software. |
| Android tooling | SDK, NDK, Java/Gradle, ADB, `apksigner`, vcpkg | Build target libraries, package/sign/install, and diagnose the head-unit application. |
| Service communication | KUKSA, VSS, gRPC, Protocol Buffers, JSON, WebSocket, Boost.Asio/Beast | Connect clients and services while preserving legacy compatibility. |
| Vehicle communication | SocketCAN, CAN-FD, DBC, ISO-TP, UDS, KWP/K-Line | Exchange multi-frame diagnostic/sensor traffic and control vehicle functions. |
| Gateway framing | USB CDC serial, COBS, CRC-16, claim/keepalive/session messages | Separate host commands from microcontroller timing ownership. |
| Security support | OpenSSL, P-256 signatures/ECDH, AES-CBC, AES-CMAC, freshness/replay counters | Support inherited key exchange and retained protected service contracts. |
| Sensing/processing | UWB CIR, high-pass/IIR filters, sample variance, NUDFT, CFAR | Derive motion/breathing observations from radar data. |
| Runtime | Docker, SSH/SCP, systemd, journals, logcat | Run infrastructure, move native services to S32G3, manage boot/startup, and observe failures. |
| Documentation/CI | Markdown, reStructuredText, Sphinx, GitHub Actions | Preserve build/run procedures and check orchestration/manual changes. |

Hardware should be named according to its role: Orin and S32G3 are execution platforms; the head unit displays the application; the STM32 gateway owns K-Line interaction; the radar anchor acquires CIR measurements; the earlier FT4222H/NCJ29D6 workflow provides historical context. Do not present an equipment specification, oscilloscope experiment, or Vector/CANoe activity as performed in these tasks unless the author has separate records.

### 8.6 Internship Tasks and Responsibilities

Use task chapters built around **problem → approach → implementation → checks → result/limits**. A focused order is:

1. **Task 3:** legacy interface mismatch; router; network repair; hardware/platform compatibility; vehicle-action and failure-recovery improvements.
2. **Task 5:** application ownership problem; client/backend split; host/Android toolchains; APK workflow and installation.
3. **Task 7:** old acquisition/processing arrangement; new main-device ownership; radar control/transport; detector adaptation; lifecycle and liveness.

Include one clear end-to-end flow in each chapter. A router example, build pipeline, and CPD data path are more useful than repeating the entire repository architecture three times. Refer back to the shared KUKSA/CAN explanation where responsibilities overlap.

The July G8-named commit supports mentioning demonstration preparation as a driver for calibration/action logic and reliable launch procedures. The code does not establish the audience, customer response, demonstration count, or schedule pressure; those should come from the author's own records.

### 8.7 Organizational Communication and Teamwork

The source supports the following collaboration themes:

- Agreeing the application contract with an external head-unit owner.
- Receiving a radar-control/precondition flow and algorithm/calibration reference, then preserving their assumptions during integration.
- Making deployment and service ownership explicit so another engineer can reproduce the working arrangement.
- Writing a handover that separates implemented behavior from calibration and target-validation work still outstanding.
- Keeping build/runtime procedures and their tests together as the project changes.

**Possible prose:**

> The most consequential interfaces were also coordination boundaries. The head-unit arrangement determined what we could install and which application behavior we could change. The radar reference determined what a valid input and comparable output meant. I translated those external constraints into explicit source, configuration, and build contracts so the integration could be reproduced and reviewed. Maintaining those contracts was as important as implementing the individual features.

Sprint planning, estimation practices, Agile meetings, hybrid work, and ASPICE activities are suggested in the report template, but this repository does not verify participation in them. Add concrete firsthand examples if available. Do not equate using automotive protocols or writing tests with having completed a formal ASPICE process.

### 8.8 Result Achieved and Professional Skills Developed

| Result | Supporting technical evidence | Skill demonstrated |
|---|---|---|
| Legacy dashboard could be connected through an explicit adaptation layer. | Named endpoints, route table, typed backend calls, state conversion, and launch/network automation. | Interface analysis and compatibility engineering. |
| Dashboard changes could follow a team-owned Android build path. | CMake client separation, host/target dependency resolution, generated RPC source, manifest/activity, APK workflow. | Cross-platform build engineering and dependency management. |
| S32G3 execution became a defined deployment/runtime option. | Staging, SSH/SCP, systemd units, readiness checks, environment file, single K-Line ownership, logs. | Reproducible deployment and operational thinking. |
| Selected failure paths became bounded and diagnosable. | Receive deadlines, pending-response handling, retry counts, invalid-distance suppression, frame watchdogs. | Failure-mode analysis and state-machine reasoning. |
| CPD processing became a main-device responsibility. | Raw CIR source, decoder, asynchronous pipeline, detector library, service result callback. | Architecture decomposition and integration. |
| Provided signal processing was translated into a testable C++ implementation. | Explicit calibration/timing/filter parameters and synthetic/reference-oriented tests. | Numerical reasoning and regression design. |
| Branch/dependency differences were made explicit. | Consolidated scripts, generation checks, manual, and orchestration tests. | Version-control discipline, technical writing, and maintainability. |

Avoid replacing these outcomes with unsupported percentages. Useful numerical facts already available are queue/time limits, algorithm parameters, packet sizes, and actual test outcomes; none is a substitute for measured field accuracy or elapsed development effort.

### 8.9 Lessons Learns and Personal Evaluation

The technical record supports several reflective lessons:

**A stable interface is an engineering asset.** The legacy router and Android remote-client architecture both preserve a meaningful boundary while implementations change. A temporary adapter can be the right choice when the other side cannot be modified immediately.

**A working snapshot and a maintainable integration solve different problems.** Freezing a version helps a demonstration, but hardware and dependencies continue to evolve. Explicit build variants, generated-source compatibility, configuration, and regression checks reduce the cost of moving forward. The branch differences in this repository illustrate why “latest” must identify a coherent configuration rather than a collection of individually recent files.

**Validity must be represented explicitly.** Invalid distance, NA classification, history-reset state, and missing first frame are not ordinary sensor values. Encoding them prevents the application from treating absent evidence as a physical measurement or preserving an obsolete result.

**Timing belongs to more than one clock.** Gateway serial timeouts, ECU pending-response windows, CAN fragment flow control, radar timestamps, local queue age, and UI/policy periods measure different things. Using the right clock and ownership boundary makes those concerns understandable and testable.

**Porting an algorithm means preserving assumptions.** Byte layout, signedness, tap indexing, initial state, chunk boundaries, logarithms, timestamp rate, and CFAR neighborhood all influence a result. A compile-successful translation can still differ substantially from the supplied model.

**Regression equivalence and useful detection are separate achievements.** Matching a reference output is valuable, including when that output misses a labelled simulator scenario. Real detection performance requires representative data, calibration, and measured error rates rather than confidence derived only from a familiar algorithm name.

**Operational responsibility affects development choices.** Repeatable startup, logs, safe ownership transfer, bounded waits, and documented prerequisites reduce the effort needed to prepare and diagnose demonstrations. These are part of delivering a feature in a shared system.

The author can connect these lessons to a specific incident or discussion from their notes. This reference supplies the technical basis; it does not invent personal feelings, supervisory feedback, or future employment outcomes.

## 9. Technical reference tables and terminology

### 9.1 Public application contract

| Signal / contract | Meaning |
|---|---|
| `Vehicle.Body.PK.KeyExchangeStatusAnchor` | Public key-exchange state. Enumeration naming differs between the old helper and later CAN-stack lines. |
| `Vehicle.Body.PK.KeyExchangeAnchorIdx` | Anchor associated with that exchange state. |
| `Vehicle.Body.PK.RangingServiceStatus` | Ranging start/stop/status. |
| `Vehicle.Body.PK.LocalizationServiceStatus` | Localization start/stop/status. |
| `Vehicle.Body.PK.DistanceAnchor2` through `DistanceAnchor5` | Public distance values corresponding to the four ranging anchors. |
| `Vehicle.Driver.Zone` | Localization zone for the application. |
| `Vehicle.Driver.ProximityDetected` | Public proximity in centimetres, used by vehicle-action and CPD scene logic. |
| `Vehicle.Body.PK.DoorsControlRequest` | Requested door action, consumed by K-Line. |
| `Vehicle.Body.PK.DoorsStatus` | Software-reported door state/action outcome. |
| `Vehicle.Body.PK.KlineServiceStatus` | K-Line initialization/running/stopped/error state. |
| `Vehicle.Body.PK.LightsControlRequest` | Requested light/hazard behavior. |
| `Vehicle.Body.PK.BuzzerControl` | Shared by the existing buzzer and passenger-welcome API helpers; the helper name does not imply a separate physical actuator. |
| `Vehicle.Cabin.Seat.Row1.PassengerSide.Occupant.Identifier.RadarSession` | Public CPD session command/status: Stop=0, Start=1. |
| `Vehicle.Cabin.Seat.Row1.PassengerSide.Occupant.Identifier.Subject` | Public CPD result: NA=0, NoPassenger=1, Child=2, Adult=3. |
| WebSocket `IVIClient` | Legacy dashboard client identity. |
| WebSocket `KeyExchangeService`, `RangingService`, `LocalizeService` | Legacy service identities provided by the router. |

### 9.2 Private data and coordination contract

| Signal family | Role |
|---|---|
| `Vehicle.Body.PK.Anchor2Uwb_Distance_A2M` through Anchor 5 | CAN-derived ranging measurements consumed by Localization. |
| `Vehicle.Body.PK.Anchor1Ble_A2M_Part0..Part9` | Retained broker transport representation of Anchor 1's received CAN-FD carrier. |
| `Vehicle.Body.PK.Anchor1Ble_M2A_Part0..Part9` | Transmit carrier, including broker-based flow-control support. |
| `Vehicle.Body.PK.MasterHi_M2A_Payload_Part0..Part7` | Eight 64-bit parts carrying a 64-byte master broadcast payload. |
| `Vehicle.Body.PK.TripCounter` / `ResetCounter` | Shared security epoch state. |
| `SecOcCpdRequest`, `SecOcCpdGrantRequest`, `SecOcCpdGrant` under `Vehicle.Body.PK` | CPD private freshness request/acknowledgement/token. |
| Corresponding `SecOcRanging...` values | Retained earlier coordination definitions; not proof of active secured ranging in the final restored path. |
| `CpdBenchBackboneControl` / `CpdBenchBackboneState` | CPD demand phase and acknowledgement. |
| `RangingBackboneControl` / `RangingBackboneState` | Ranging demand phase and acknowledgement. |

Private coordination values have no DBC mapping. They coordinate software; the feeder must not turn them into arbitrary physical CAN traffic.

### 9.3 Important values and distinctions

| Item | Exact distinction |
|---|---|
| KUKSA versus COM | KUKSA is the typed signal/RPC system; COM is the legacy WebSocket message dispatcher. |
| Public versus private | Logical roles and interfaces; “private” here is not evidence of a fully secured network boundary. |
| CAN-FD versus 64-byte frame | CAN-FD permits different payload lengths. Bench diagnostics deliberately send eight-byte data frames. |
| ISO-TP sequence versus CIR sequence | Four-bit fragment sequence checks a multi-frame transfer; 16-bit CIR acquisition sequence tracks measurements. |
| Host time versus radar ticks | Host steady time checks age/liveness; radar ticks define the breathing analysis time axis. |
| Signed CIR versus unsigned carrier | DBC carrier integers transport bytes; individual CIR real/imaginary samples are signed 16-bit values. |
| Router cache versus atomic sample | Router cache is latest valid value per slot, not synchronized acquisition. |
| `NA` versus NoPassenger | Missing/inadequate evidence versus a full-window negative detection. |
| Diagnostic unlock versus protected CIR | UDS security access permits a control operation; it does not authenticate the default bench measurement stream. |
| 20/30 motion score versus −7.4 breathing dB | Different score constructions. Motion uses a natural logarithm in the implementation; breathing uses base-10 power dB. |
| CFAR `1e-5` versus field false-positive rate | Algorithm threshold parameter versus measured end-to-end performance. |
| 3 BPM frequency grid versus accuracy | Search-bin spacing versus measured estimation error. |
| APK build versus release signing | Qt/Gradle artifact generation and a separate documented signing step. |
| Build-host generator versus target runtime | Executed build tool and linked Android/S32G library require different architecture/package selection. |

### 9.4 Abbreviations for report use

| Term | Meaning in this work |
|---|---|
| SDV | Software Defined Vehicle; architecture/platform context for software-owned functions. |
| PK | Perfectly Keyless project/domain terminology. |
| UWB | Ultra-wideband radio, used for ranging and radar sensing. |
| CPD | Child-presence detection. |
| CIR | Channel impulse response; complex samples describing the received channel/reflections across taps. |
| I/Q | In-phase and quadrature components, represented as real/imaginary complex values. |
| IIR | Infinite impulse response filter with recursive state/output dependence. |
| NUDFT | Non-uniform discrete Fourier transform, evaluated using actual measurement times. |
| CFAR | Constant false-alarm-rate detection; adaptive threshold from neighboring training energy. |
| CAN-FD | CAN with flexible data rate and larger supported data payloads. |
| BRS | Bitrate switching flag in CAN-FD; disabled for the transmitted bench diagnostic/FC frames here. |
| DLC | Data length code; maps to the actual CAN/CAN-FD data-field size. |
| ISO-TP | Segmentation/reassembly and flow control for payloads larger than one CAN frame. |
| UDS / NRC | Unified Diagnostic Services / negative response code. |
| KWP / K-Line | Diagnostic protocol and vehicle physical communication boundary used by the lock/light integration. |
| COBS | Consistent overhead byte stuffing, used for zero-delimited gateway packets. |
| CRC | Cyclic redundancy check for transport error detection. |
| SecOC | Secure onboard communication concepts: authenticators and freshness/replay handling in the retained development protocol. |
| CMAC | Cipher-based message authentication code, AES-based here. |
| ECDH / ECDSA | Elliptic-curve key agreement / digital signatures. |
| ABI | Application binary interface; architecture/runtime/library compatibility of compiled components. |
| SDK / NDK | Android application tooling / native C/C++ toolchain and sysroot. |
| ADB | Android Debug Bridge for connection, installation, launch, and logs. |
| VSS / DBC | Named vehicle-signal schema / CAN signal layout database. |
| RAII | C++ resource ownership through object lifetime, used for cleanup of resources and workers. |

### 9.5 Configuration, executable arguments, and version boundaries

The following records which settings can actually be changed and at what boundary. A value named in source is not automatically a runtime setting.

| Interface | Supported controls relevant to these tasks |
|---|---|
| Top-level older build entry point | `--default-ui`, `--socket-ui`, `--head-unit-lan`, `--android-dashboard`, `--databroker`, `--release`, `--debug`, `--no-docker`; workflow-driven. |
| September consolidated build entry point | Also expresses headless/S32G/RPi and standalone documentation modes through shared orchestration. `--head-unit-lan` aliases headless; these newer modes should be associated with that snapshot. |
| General run entry point | Select native/socket/head-unit/distributed arrangements; head-unit logging accepts `--logs` and `--adb-target`. |
| S32G runtime entry point | `--deploy`, `--run`, `--switch-kline`, `--kline-host s32g\|orin`, `--head-unit`, `--logs`, `--debug`, `--adb-target`, `--with-cpd`, `--config-can`. |
| Router executable | `--ws_ip`, `--ws_port`, `--addr_public`; standalone defaults are loopback WebSocket host and port 8090. Launcher/compile defaults can choose the legacy alias instead. |
| Dashboard native executable | `--addr_public`; APK normally relies on generated endpoint configuration. |
| Feature-service executables | Public/private address arguments; Localization additionally has config/geometry arguments; CPD additionally has `--can_interface`. |
| STM32 K-Line host | `KLINE_STM32_DEVICE` environment override for serial device, in the branch containing the gateway client. |
| Android build | Environment variables select kit/SDK/NDK/dependency prefix, endpoint, ABI, app metadata, parallelism, and extra CMake arguments. |
| CPD detector and source internals | Constructor/config-structure values; no general runtime parameter editor or complete CLI exposure. |

Important Android environment names and defaults are:

```text
KEYKEEPER_TOOLCHAIN_ROOT       default: $HOME/.keykeeper_sdv/toolchains
QT_VERSION                    installer default: 6.11.1
QT_ANDROID_CMAKE               Android kit's bin/qt-cmake
QT_HOST_PATH                   matching desktop Qt kit
ANDROID_SDK_ROOT / ANDROID_HOME
ANDROID_NDK_ROOT / ANDROID_NDK_HOME
VCPKG_ROOT
ANDROID_DASHBOARD_VCPKG_TRIPLET default: arm64-android
ANDROID_DASHBOARD_HOST_TRIPLET default: x64-linux or arm64-linux by host CPU
ANDROID_DASHBOARD_DEPS_PREFIX  installed target package prefix
PROTOC_HOST / GRPC_PLUGIN_HOST host generator executable paths
DATABROKER_ADDR_PUBLIC         full reachable host:port
ANDROID_DASHBOARD_BUILD_DIR    default: _builds/android_dashboard_<build-type>
ANDROID_DASHBOARD_ABI          default: arm64-v8a
ANDROID_DASHBOARD_JOBS         default: host processor count
ANDROID_DASHBOARD_CMAKE_ARGS   additional configure options
```

The selected package/application metadata can also be overridden through `ANDROID_DASHBOARD_PACKAGE_NAME`, `...APP_NAME`, `...MIN_SDK_VERSION`, `...TARGET_SDK_VERSION`, `...VERSION_CODE`, and `...VERSION_NAME`. The values supplied to CMake determine the generated package; they do not retroactively alter an already installed APK.

Native C++ dependencies, Android C++ dependencies, and feeder Python dependencies are separate environments. The feeder requirements record, for example, `python-can 4.3.1`, `cantools 38.0.2`, `kuksa-client 0.4.3`, `grpcio 1.63.0`, and Python protobuf `5.26.1`. They are not the Android C++ manifest's versions. Communicating over a compatible VAL schema does not require all languages/platforms to have numerically identical library package versions. Within each C++ target, however, generator/runtime/header ABI compatibility still matters.

The CAN setup helper's recorded defaults are arbitration bitrate **500,000 bit/s**, data bitrate **2,000,000 bit/s**, and arbitration/data sample points **0.8**, with CAN-FD enabled on `can0`. It takes the interface down, applies settings, and brings it up. Those are bench configuration values, not assumptions the detector derives from a received packet. Enabling a 2 Mbit/s data phase does not mean a particular outgoing frame uses BRS; the CPD direct transmitter sets its own frame flags to zero.

### 9.6 Self-contained build/run and observation examples

These are representative documented operations, included to explain how the deliverables fit together. They were not executed against hardware during this reference review. Address values describe the recorded bench; a different installation needs its own reachable addresses and prerequisites. Each recipe names its snapshot/role so the reader need not recover those assumptions from a launcher.

**Legacy compatibility arrangement: Orin-hosted COM/backend and an existing Android application.** The May route setup makes the hardcoded legacy subnet reachable; the socket/distributed runner selects the corresponding interface and remote feeder arrangement:

```bash
./setup_network.sh --aivi2-ip 192.168.8.139 \
  --orin-wifi-ip <Orin-WiFi-address> --wifi-iface <WiFi-interface>
./run_all.sh --run --socket-ui --distributed --no-docker
```

The important observation points are the Android `wlan0` route to `192.168.1.0/24`, host aliases `.105`/`.106`, COM port 8090, the reachable public broker, and `/tmp/aivi2_route_watcher.log`. The networking script performs persistent host/network changes and bench-specific ADB operations; this reference records that historical procedure rather than treating it as a generic APK prerequisite.

**Controlled Android client with Orin-hosted backend.** Use one matching public endpoint in both builds:

```bash
VDB_ADDRESS_PUBLIC=192.168.56.100 \
  ./build_all.sh --head-unit-lan --release
DATABROKER_ADDR_PUBLIC=192.168.56.100:55555 \
  ./build_all.sh --android-dashboard --release
```

The first produces headless service artifacts; the second produces APKs under `dist/android_dashboard_release`. The older workflow installs native headless artifacts under `_builds/dist/head_unit_lan_release`; Android artifacts use the root `dist` directory. September consolidation preserves the corresponding runtime lookup conventions. A private feeder/broker reachable by the native services is an additional prerequisite; the headless UI/client build does not by itself configure the physical CAN link.

After signing and installation as described in section 4.11:

```bash
VDB_ADDRESS_PUBLIC=192.168.56.100 \
  ./run_all.sh --run --head-unit-lan --logs \
  --adb-target 192.168.56.240:5555
```

The selected head-unit-LAN launcher starts public broker and native services without a local dashboard. Its recorded file logs are `_logs/head_unit_lan/databroker.log`, `key_exchange.log`, `ranging.log`, `localization.log`, `kline.log`, and `cpd_app.log`. Terminal mode needs a graphical terminal application on the Linux host; file-log mode does not. That older launcher does not contain every master-backbone step subsequently added to the S32G-specific flow, so it should not be claimed to start the final CPD prerequisites merely because it launches `CPD_app`.

**S32G3-hosted runtime, Android display, and one selected K-Line owner.** In the recorded S32G flow:

```bash
./run_s32g3.sh --deploy --with-cpd --kline-host s32g
./run_s32g3.sh --run --with-cpd --kline-host s32g \
  --head-unit --logs --adb-target 192.168.56.240:5555
```

The deployment uses the target in `S32G3_IP`, stages native services and infrastructure, and installs runtime units. The Android client must have been built for the board's public address (example `192.168.56.101:55555`). It is not rebuilt on the board. A mixed transitional arrangement uses `--kline-host orin`; `--switch-kline` transfers that ownership without restarting the complete stack. `--with-cpd` requests deployment/runtime inclusion of the native CPD service; the old Python-runtime-copy option remains a fallback artifact and is not the new detector's processing engine.

Useful recorded observations are:

```bash
ssh root@192.168.56.101 'systemctl status keykeeper-runtime.target --no-pager'
ssh root@192.168.56.101 'journalctl -b -u "keykeeper-*"'
ssh root@192.168.56.101 'docker logs --tail 200 sdv-keykeeper-feeder'
adb -s 192.168.56.240:5555 shell pidof com.neoslusion.keykeeperdashboard
```

These separate process startup, transport infrastructure, and app presence. An Android PID proves a process exists; it does not prove its broker calls work. A healthy service unit proves a running process; it does not independently prove live CIR or correct classification.

For diagnostic CPD, meaningful log/capture milestones are: backbone phase acknowledged; accepted `50 03`; accepted `67 62`; FE80 cleanup response correctly classified; accepted `6E FE 80`; first FlowControl on `0x401`; increasing A2 sequence/timestamps from `0x421`; pipeline accepted/processed/drop counts; and a model-result transition. The absence of one of these milestones locates the failed layer. No literal private key is needed to describe or interpret that evidence.

### 9.7 Worked end-to-end responsibility traces

**Trace A: dashboard ranging command.** `IVIClient` sends `start_ranging` to `RangingService`. COM forwards it to the router endpoint. The route table publishes public `RangingServiceStatus=1`; the native ranging service observes START and demands backbone cyclic phase 2. After phase acknowledgement it sends the established setup sequence through private master-carrier actuator targets. The feeder encodes/transmits the CAN messages. Received distances become private current values; Localization calculates/publishes application distances, proximity, and zone. The router converts those public values into `localize_param`. This trace makes clear where protocol adaptation stops and measurement/vehicle behavior begins.

**Trace B: proximity-triggered vehicle action.** A valid nearest range enters the `<=200 cm` branch. Localization compares observed door state and its last request before publishing `DoorsControlRequest=2`. The selected single K-Line service owner reads that request. In the STM32-enabled branch, it opens/claims the gateway, ensures a KWP session, sends the existing communication/unlock payload through a COBS/CRC packet, and waits for the matching result/event. A successful operation can update `DoorsStatus=2`; failure produces the relevant error behavior instead of the changed first-request branch blindly reporting success. The scalar status is software feedback on that exchange, not a newly added independent physical door sensor.

**Trace C: CPD from UI request to displayed result.** Clicking the controlled dashboard's sensing widget publishes `RadarSession=1` and clears the displayed result. `CPDApp` resets its pipeline and asks its source to start. The source requests NM wake, unlocks diagnostics, stops any stale radar state, starts FE80 acquisition, and enables frame delivery. CAN fragments are reassembled; the planar payload becomes a timestamped, sequenced 64-complex-tap observation. The queue/continuity policy validates it and the model fills its observation history. After sufficient data, a model decision is published as `Subject`; the dashboard's polling worker queues a GUI update. A broken stream instead trips liveness handling and resets state. Each stage has a different success criterion: accepted click, published request, accepted UDS command, received measurement, available model evaluation, and rendered UI result.

These traces are explanatory sequences using the branch-specific components described above. They do not assert that mixing an old launcher, a new enum schema, and a different branch's gateway binary is a tested combined deployment.

## 10. Source map and boundaries for the final report

### 10.1 Traceability map

All substantive explanations and values needed to draft these task chapters are included above. The paths below identify the evidence snapshot in case a reviewer later wants to audit a claim.

| Evidence area | Main source/document | Snapshot note |
|---|---|---|
| Evaluated responsibilities | `Internship Evaluation.docx` | Tasks 3, 5, 7; task 6 only as overlapping deployment context. |
| Report structure and writing intent | `Internship_report.docx` | Section mapping in chapter 8 follows its headings/guidance. |
| Project architecture | `docs/00_Introduction/index.rst`, `docs/02_Architecture/index.rst`, architecture PlantUML; `Readme.md` | Treat broad platform/production claims as context; follow source for actual Qt/CPD implementation. |
| Legacy protocol/server | `COM/COM.py`, `COM/validation.py`, `CDS/SDK/Websocket/src/websocket_router.*`, `websocket_interface.*` | Checked-out branch, with routing origins identified in the timeline. |
| Network repair | `setup_network.sh`, `build_environment/scripts/run/aivi2_route_watcher.sh` | May foundation retained in the checkout. |
| Localization | `CDS/Services/Localization/src/Localization_MainFunction.cpp`, `Localization_Algorithm_Default.cpp`, `Localization_Init.cpp`, `Localization.hpp`; calibration JSON | Checked-out branch includes later invalid-distance fixes. |
| Public signal APIs | `CDS/SDK/msg/src/msg_handler.cpp`, `msg_handler_typedef.hpp` | Exact paths/types/enums. |
| Earlier K-Line | `CDS/SDK/Kline/src/Kline.*`, `OBD9141.*`, K-Line defaults | Checked-out branch retains this older host-timed implementation. |
| STM32 host gateway | `CDS/SDK/Kline/src/Stm32KlineClient.*`, updated `Kline.*`, `KlineService.cpp` | Read at `4e5eba5a` / later `d12b7775`/development line; not in current CPD checkout. |
| Android pipeline | `build_environment/scripts/build_scripts/build_android_dashboard.sh`, `scripts/configure/install_android_dashboard_dependencies.sh`, `scripts/utils/android_dashboard_env.sh`, `build_environment/android_dashboard_build.rst` | Detailed pipeline in checked-out branch; later entry-point consolidation considered separately. |
| Android target definition | Root/CDS/SDK CMake; `App/KeykeeperDashboard/CMakeLists.txt`; Android manifest, activity, resources; `vcpkg.json` | Separates client graph and Android deployment metadata. |
| RPC generated source | `CDS/Proto/generate_protofiles.sh`, `ProtoFiles/kuksa/val`, `GenData/gRPC_cpp`, package discovery | June generation/compatibility work. |
| S32G3 deployment/runtime | `CrossCompile/s32g3_toolchain.cmake`, `CrossCompile/keykeeper_s32g_exec`, `run_s32g3.sh`, deploy/install/log scripts | Checked-out CPD branch includes shared backbone units. Other lines differ. |
| Legacy timeout fixes | `CDS/SDK/cantp/src/canTp.cpp`, old `KeyExchange_StateMachine.cpp` | July/August versions and their duplicate commits consolidated. |
| New CAN-stack timeout fix | `KeyExchange_Init.cpp`, `KeyExchange_StateMachine.cpp`, `KeyExchange.hpp` | `dae9b650`; state-name alignment at `ecdce123`. |
| Old CPD data flow | `CDS/Services/CPD_python/src/apps/testware/radar/rbd_main_breathing_rate_estimation_live.py`, its live config, NXP device/FT4222H drivers | Inherited vendor-specific acquisition/processing context. |
| Generated legacy model | `CDS/Services/CPD_cpp/src/rbdChildPresenceDetection*.cpp`, include files | Retained for comparison; not the new `cpd::algorithm` implementation. |
| Current detector | `CDS/Services/CPD_cpp/include/cpd_python_compatible.hpp`, `src/cpd_python_compatible.cpp`, tests | `932caeaa` lineage, including August hardware alignment/classification additions. |
| CPD source/transport/pipeline | `CDS/Services/CPD_app/src/CPD_databroker_source.*`, `CPD_cir_transport.*`, `CPD_sensor_pipeline.*`, `CPD_app*` | Current direct-CAN default and retained secured broker path. |
| Shared anchor platform/security | `CDS/Services/MasterBackbone`, `CDS/SDK/anchorcom` | Current source supersedes some older handover statements. |
| Current ranging wire contract | `CDS/Services/Ranging/src/RangingProtocol.*`, `Ranging_MainFunction.cpp`, tests | Final restored path after `5edd64ea`. |
| Feeder/mapping changes | `Feeder/dbcfeeder.py`, `dbcfeederlib/canreader.py`, `dbc2vssmapper.py`, `canmessage.py`, DBC and mapping JSON, `CDS/Tools/GenVSSFile` | Physical-frame publication, carrier reconstruction, regeneration. |
| Build/manual consolidation | `build_project.sh`, `build_environment/tests/test_build_modes.py`, standalone Sphinx config and CI workflow | `3e5b4f36`, read/tested from an isolated snapshot. |
| Historical decisions/validation | `ANCHOR_MASTER_SERVICES_HANDOVER.md` | Useful history; contains stale ranging/default-transport/key claims, reconciled above against code. |

### 10.2 Claims to preserve accurately when writing the full report

- The main contribution is **adaptation, integration, and maintainability** of an inherited SDV system. The original KUKSA platform, complete Qt UI, vendor radar stack, supplied algorithms, and generated Simulink model were not all created during these tasks.
- May 5 is the requested attribution starting point, while routing antecedents retain their earlier author dates. The printed evaluation end date does not exclude later relevant maintenance.
- Android work gives the team control over its APK build, not ownership of the other team's head-unit OS.
- CPD moves processing into the main-device runtime and delegates measurement collection to the anchor. The default bench measurement path is direct CAN and unauthenticated at the A2 CMAC level; the secured mode is a separate retained implementation.
- The final ranging code on the CPD branch restores an established profile and excludes CPD Anchor 1. Removed authenticated ranging modules should be described as an experiment, not a surviving guarantee.
- Numerical reference agreement, local crypto/transport tests, a working build, and real detection performance answer different questions. The final report should identify which evidence supports each claim.
- Current CPD has no learned classifier and no measured seat/direction inference from its single receive antenna. Fixed seat-path naming does not create spatial sensing capability.
- Timing constants, defaults, and configuration examples describe the inspected implementation. They do not establish standards certification, production safety, measured performance, or universal target compatibility.

### 10.3 Personal material that source code cannot supply

The technical chapters can be written from this reference without reopening the codebase. The remaining additions are personal/report evidence rather than missing source analysis: the author's own learning progression, real mentor discussions and feedback, team/sprint interactions, demonstration dates/audiences/outcomes, effort estimates, and any separately recorded target-board or cabin measurements. Those details should be added only from actual experience or records.

### 10.4 Coverage index for writing without the repository

Use this index to locate the technical explanation inside this document. Every row points to material already written here, rather than to an external file that must be read to understand the work.

| Report question / evaluation requirement | Material available in this reference |
|---|---|
| What was SDV trying to achieve before these changes? | Chapter 2: project purpose, inherited layers, architecture variants, device responsibilities, and before/after comparison. |
| What exactly did the contributor change rather than inherit? | Chapters 3–5 identify contributions, inherited components, evolution, and report-ready descriptions; chapter 7 records milestones. |
| How did the legacy dashboard reach the backend? | Section 3.2: identities, route table, input/output JSON, state conversion, cache behavior, and complete representative exchange. |
| What is the difference between WebSocket/JSON and gRPC/Protobuf here? | Sections 2.2/2.5 and 3.2: message forwarding versus typed VAL signal requests, schemas, target/current-value semantics, and asynchronous limitations. |
| Why were aliases, NAT, and Android routes needed? | Section 3.3: subnet mismatch, host/Android policy routing, persistence and reconnection; section 9.6 gives the recorded arrangement. |
| What changed in localization and vehicle actions? | Section 3.4: anchor geometry, thresholds, mean/history behavior, request suppression, retries, invalid sentinels, JSON contents and loading precedence. |
| How does the main host use the STM32 K-Line interface? | Section 3.5: old/new timing ownership, serial settings, packet fields, COBS/CRC, command IDs, claim/keepalive/event lifecycle, error behavior, and vehicle request bytes. |
| What software changes supported Orin/S32G3 compatibility? | Section 3.6: toolchain flags, staging, copy/rename, library/dependency concerns, containers, exact unit/endpoint roles, K-Line ownership, and logs. |
| What timeout/retry problem was fixed? | Section 3.7: incomplete/pending responses, length calculation, response validation, ECDH retry lifecycle, later CAN-stack wait helper, and both numeric state models. |
| How were shared anchor prerequisites managed? | Section 3.8: service phases, current versus earlier policies, profile cadences, NM/SysCtrl/TimeSync layouts, freshness and restoration of ranging compatibility. |
| Why was an Android pipeline needed? | Sections 4.1–4.3: external build ownership, remote-client architecture, and CMake dependency-graph separation. |
| What was needed to compile gRPC and Qt for Android? | Sections 4.4–4.7: host/target triplets, manifest versions, Qt/SDK/NDK/Java settings, package discovery, generation, proxy/cache issues. |
| How was the application packaged and installed? | Sections 4.8–4.11: manifest/activity, package metadata, endpoint configuration, APK generation, signing distinction and ADB procedure. |
| What did the dashboard actually do while running? | Dashboard behavior subsection in chapter 4: commands, polling, GUI-thread updates, result rendering, lifecycle, accessibility adaptation, and legacy CPD shortcut distinction. |
| How did the older CPD arrangement differ? | Section 5.2: device/FT4222/UCI workflow, Python data/process organization, old tap/window/FFT settings, result producer and generated model. |
| How is radar collection requested in the new integration? | Section 5.5: UDS requests/responses, exact FE80 bytes, Bosch access, pending/flow-control timing, secure A0/A5 payloads and prerequisites. |
| How are CAN-FD/ISO-TP measurements reconstructed? | Sections 5.6–5.9: socket setup, identifiers, SF/FF/CF behavior, FC/block size, length/sequence handling, variable DLC, atomic feeder publication and all byte layouts. |
| How are CIR samples represented and timed? | Sections 5.4/5.8/5.15: frame metadata, signed planar components, byte order, worked sample decoding, modular sequence/timestamps, local age versus radar time. |
| What does the algorithm calculate, with which settings? | Sections 5.12–5.17: full parameter table, filter initial state/recurrences/coefficient banks, motion statistics/logarithm, NUDFT equations, CFAR stencil/scale, thresholds and decision pseudocode. |
| How does processing fit the SDV service lifecycle? | Sections 5.11/5.19/5.20: queue and thread ownership, reset rules, counters, source start/stop, public result, policy states/timings and watchdog. |
| What outcomes were tested, and which claims remain unproven? | Sections 5.18/5.21 and chapter 6: exact reference-case expectations, synthetic/transport/security checks, test outcomes, unavailable fixtures, and calibration/interop limits. |
| What settings, commands, and operating values should be cited? | Chapter 9: complete application/private contracts, enums/distinctions, environment/CLI boundaries, dependency/CAN values, build/run examples, logs and three end-to-end traces. |
| How can duplicated versions be discussed coherently? | Section 1.2 and chapter 7: named snapshots, date/identity policy, consolidated timeline and unified treatment by purpose. |
| How should the technical facts fit the university report? | Chapter 8: material for every supplied report section, technical learning themes, example prose, and explicit boundaries around personal/organizational evidence. |

The report-writing record is complete for the inspected implementations of tasks 3, 5, and 7 at the level described by the evaluation: the source references are provenance. Missing external datasets, physical measurements, original third-party field specifications, or personal records remain identified as unavailable evidence; revisiting this same code snapshot would not supply those missing facts.
