# Task 5 answers from repository and conversation history

These answers address T5-01 through T5-12 in [Questions_Tasks_3_5_7.md](Questions_Tasks_3_5_7.md), using the repository, local Git history, retained Codex and Copilot sessions, and attached runtime logs. The evaluation describes Task 5 as adapting the Linux C++/Qt dashboard to an Android automotive head unit and producing an APK. Its stated internship period is 2 April–28 August 2026. The May–July events below fall within that period.

The strongest newly recovered evidence is a successful May APK build log, your May installation output on a Raspberry Pi 5 running Android 16, your July confirmation of installation on the head unit, and runtime logs establishing the accessibility/OpenGL abort. Installation is established more strongly than the original technical reference indicates. Successful operation of every backend feature and stability after the final workaround remain unestablished.

**Evidence language:** “recorded” means retained command output, source, or a commit; “you confirmed” means your own historical message; “the assistant reported” preserves the weaker status of an earlier assistant's conclusion. Historical assistant diagnoses are not treated as independently verified facts. Dates below use Asia/Bangkok when a time is given. Original JSONL timestamps are UTC.

## T5-01 Original dependency and delivered scope

The source available for adaptation included the existing Qt Widgets dashboard, feature pages, forms, resources, SDK communication code, and Linux build infrastructure. Key-exchange visualization, ranging/localization displays, and CPD presentation were inherited features. The available records do not identify a particular UI source handoff, the other team's exact build instructions, or a formal acceptance agreement.

Your identifiable contributions include:

- `ec71a4da`, 22 May: Android dashboard/client build separation across root, CDS, SDK, dashboard, and package-discovery CMake files; an Android manifest; Qt deployment finalization; exclusion of host service dependencies from the Android path.
- `574db04f`, 22 May: the `--android-dashboard` build path, workflow files, deployment properties, package resources, and endpoint configuration.
- `407426ad`, 15 June: restored generated-source compatibility for the original development/native build and added generation to its preparation workflow.
- July commits under Minh: custom Android activity, packaging/build maintenance, signed-artifact relocation, and the head-unit LAN profile.

The May “built apk” commit `038fbcca` is authored by **Tran Tri Dung**. Attribute your platform adaptation and build-path work to you, and describe that commit's generator/compile fixes and APK milestone as a recorded collaborator contribution. The local sessions show you actively commissioning and iterating the fixes, but they do not justify rewriting Git authorship.

There were also Android JNI/build experiments in June 2025 (`9a1dc8ff`, `a2842092`). They are distinct from the 2026 Qt dashboard adaptation and should remain acknowledged as prior work.

The achieved scope includes a build pipeline and APK production, a signed installation on the Pi, and your confirmed installation on the head unit. It does not establish formal acceptance of every dashboard function. The pipeline and guide made further modification possible within the SDV project; a named engineer independently reproducing the complete workflow after handover is not recorded.

**Sources:** Git commits above; [C1](#conversation-and-log-sources), lines 737–899 and 1240–1316; [C4](#conversation-and-log-sources), line 411; technical reference §§4.1–4.3.

## T5-02 Actual Android targets and restrictions

Two environments must be distinguished:

| Environment | What the records establish | What remains unknown |
|---|---|---|
| Raspberry Pi 5 | You stated “I'm running android 16 on my pi”; the same deployment discussion ends with signed APK installation reporting `Success` on 22 May. | Android distribution/vendor image, screen, density, and successful application launch on this device. |
| EMC Android head unit | July commit `4707a2c8` identifies an EMC Android 14 head unit; you confirmed installation on 9 July; logs show the arm64 application starting. | Exact model/SoC, independently queried OS/API properties, resolution/density, and device-management policy. |

The application ABI is `arm64-v8a`, supported by generated deployment settings and runtime native-library paths. The head unit is identified as Android 14 by the commit description; the record does not establish that it runs **Android Automotive OS**. Separate AAOS/Yocto/Xen conversations concern another workstream and cannot supply this head unit's identity.

The Pi installation encountered no ADB device, refused network connections, an unsigned-package rejection, an unavailable signer command, and a missing signing keystore. Pairing/connection guidance appears in that session. The final successful install proves that a usable ADB path was eventually established; it does not identify an exact final wireless endpoint or prove every suggested step was followed.

No formal device-owner installation restriction or OS-image modification requirement is recorded. Do not equate an ordinary ADB setup problem with an organizational restriction.

**Sources:** C1 lines 1258–1316; C4 line 411; L1 and L2; `4707a2c8`; May generated deployment JSON.

## T5-03 Remote client architecture and preserved behavior

The selected architecture is an Android dashboard communicating directly with the public KUKSA databroker over gRPC/protobuf. Vehicle services, hardware ownership, and acquisition remain on the backend. The Android build retains client SDK pieces but excludes the full service graph, serial/hardware service dependencies, and unrelated backend targets.

This reuses the native dashboard's existing `msg`/KUKSA interfaces and avoids requiring Android to own CAN hardware or run the complete SDV backend. The legacy WebSocket bridge remains useful for the earlier externally built application. The controlled Qt client already speaks the backend contract directly, so using that path avoids the legacy translation layer. This is an architectural explanation supported by the build graph; a contemporaneous alternatives/decision meeting is not recorded.

Your May question about whether CPD was missing was answered by tracing its compiled feature directory and `GetStatusCPD`/`SetStatusCPD` calls. That establishes feature inclusion and communication wiring, rather than a new Android implementation of the detector. Key exchange, localization, and CPD page behavior were intended to be preserved; packaging, platform integration, endpoint configuration, and compatibility handling changed.

On 9 July, you clarified that the host profile must run **headless services and a databroker**, with the dashboard on a separate Android device controlling the system. The resulting `--head-unit-lan` path reflects that requirement. The Android client initiates its broker connection; the broker does not need the head unit's IP embedded as a callback destination.

**Sources:** `ec71a4da`; C1 lines 207–237; C4 lines 666–771; root/CDS/SDK CMake files; technical reference §§4.2–4.3.

## T5-04 Toolchain that actually produced the May APK

The May records establish substantially more than installer defaults:

| Item | Recovered May evidence |
|---|---|
| Host | Linux x86-64 tool paths; shell prompt `pk-sdv@DESKTOP-3VUJSFM`. The exact host OS/WSL release is not established by the successful Android build excerpt. |
| Qt | `6.11.1`, `android_arm64_v8a`, with matching `gcc_64` host tools, in the May deployment JSON and May session paths. |
| Android ABI | `arm64-v8a` / `aarch64-linux-android`. |
| NDK | `27.2.12479018`. |
| Compiler | Successful build output identifies Clang `18.0.3`. |
| SDK/build tools | SDK at `~/Android/Sdk`; build tools `36.0.0`; platform 36 is documented. |
| Application API declarations | May deployment JSON: minimum 28, target 36. July rebuilt package: target 35. |
| Gradle | Successful output links to the Gradle `9.3.1` manual; the preceding build output records downloading `gradle-9.3.1-bin.zip`. |
| Java / Android Gradle plugin | Exact versions for the successful May invocation were not recovered. Java 21 is the maintained documented environment, not independently proven for that invocation. |
| Protobuf | Configure reports `33.4.0`; regenerated C++ headers identify `6.33.4` and require `PROTOBUF_VERSION == 6033004`. Preserve both recorded naming forms. |
| gRPC | Configure reports `1.76.0`. Later attempts to add target codegen/reflection features are separate from the successful client build. |
| Abseil | Configure reports `20260107`; the exact resolved patch revision is not shown in that log. |
| Other libraries | OpenSSL `3.6.2`, nlohmann-json `3.12.0`; target dependency paths point to `vcpkg/installed/arm64-android`. |
| Host generators | `vcpkg/installed/x64-linux/tools/protobuf/protoc` and `.../grpc/grpc_cpp_plugin`; generation precedes the successful build. |
| vcpkg baseline | Current configuration fixes `22d9c655dc24ad24c6cac27607005e619ce46740`; no retained May resolution record proves the first successful APK used this exact baseline. |

**Qt 6.11.1 and the modern dependency versions were already in use in May**, rather than being exclusively post-internship maintenance. The May 22 user-posted log records `BUILD SUCCESSFUL in 15s` and APK copying to `dist/android_dashboard_release/`.

Generated-source history needs three separate entries: May regenerated `6.33.4`; June commit `407426ad` restores a checked-in `5.27.2` snapshot to match the development branch; the June 15 native verification session regenerated locally with `protoc 3.21.12` and gRPC `1.51.1`. A local verification snapshot is not necessarily the committed snapshot.

**Sources:** C1 line 897 and preceding build output at line 737; deployment JSON at `038fbcca:build_android_dashboard_client/App/KeykeeperDashboard/android-KeyKeeperDashboard-deployment-settings.json`; generated headers at `038fbcca` and `407426ad`; C3 lines 162–244.

## T5-05 Concrete failures and engineering decisions

The following are recorded incidents, rather than hypothetical examples:

| Failure | Evidence and resolution boundary |
|---|---|
| Incorrect CMake option names | May commands used `UI-BUILD`/`BUILD-CODE`; the project expected `UI_BUILD`/`BUILD_CODE`. Correct flags selected the intended client build. |
| Android protobuf packages not found | CMake could not find `protobufConfig.cmake`; user checks showed missing/placeholder dependency paths. Android-target vcpkg packages and explicit discovery hints were needed. |
| Android compiler discovery failed | The May session traced vcpkg's lookup to `ANDROID_NDK_HOME`; setting only differently named NDK variables had not satisfied it. Explicitly exporting the expected variable allowed compiler detection. |
| Host Qt tools missing from a cross-build configuration | A May error explicitly requests `QT_HOST_PATH` for the host installation. Matching desktop tools and Android libraries have separate roles. |
| Generated code incompatible with protobuf runtime | Checked-in `5.27.2` code met a newer Android runtime. Regeneration with the matching host vcpkg tools produced `6.33.4` headers and passed this stage. |
| C++20 and include propagation failures | The build then failed on `std::result_of` and `nlohmann/json.hpp`. The fixes used `std::invoke_result_t` and propagated the JSON target/include dependency to `common`. A missing `QElapsedTimer` include was also fixed. |
| Unavailable reflection target | Android package exports lacked `gRPC::grpc++_reflection`. Falling back to `gRPC::grpc++` allowed the client build. Attempts to rebuild with target codegen subsequently failed; those attempts do not invalidate the earlier APK milestone. |
| Packaging succeeded but wrapper failed | `quiet: unbound variable` occurred after APK creation. Safe logging defaults made the full script return success. |
| APK rejected for lack of certificates | ADB reported `INSTALL_PARSE_FAILED_NO_CERTIFICATES`. Signing was followed by a recorded successful install. |
| Further environment drift | The May 29 session records Qt discovery failures and an empty Android ABI list after earlier success. Proposed ABI fixes were followed by further errors; complete resolution is not demonstrated there. |

The May 29 error says the expected `Qt6WidgetsConfig.cmake` **exists**. Its assistant nevertheless called the file missing. Use the actual error as evidence of failed Qt component resolution, not proof that Widgets was uninstalled. Similarly, the session's C4996/Abseil explanation is not a verified cause of the Android gRPC failure.

The repository includes Gradle proxy handling, but a specific proxy-caused Task 5 download failure and successful recovery were not established. The May build actually downloaded Gradle successfully. Package discovery and environment-resolution work have concrete recorded motivations; the proxy code alone does not establish a particular incident.

**Sources:** C1 lines 105–318, 585–774, 897, 1294–1316; C2 lines 147–240; `038fbcca`.

## T5-06 APK artifacts and installation outcome

There are three distinct milestones:

1. **22 May, APK production.** Your posted build log records successful packaging and two output names: `KeyKeeperDashboard.apk` and `android-build-release-unsigned.apk`. Commit `038fbcca` contains both at `dist/android_dashboard_release/`, each recorded by Git as 22,558,720 bytes with blob ID `5cead3fa76f04070a2887f0bd43c3f204acf5ea2`. This identifies the historical committed artifact; it does not establish the identity of every later installed APK.
2. **22 May, signed installation on the Pi.** After the Android 16/Pi 5 discussion and unsigned-package failure, your ADB output at 21:26 Bangkok reports installation of `android-build-release-signed.apk`, `Success`, and completion in 5406 ms. The workflow discusses a development/debug-key procedure. No production release-signing process or successful replacement of an already installed version is established merely by the `-r` option.
3. **July, installation and startup on the head unit.** On 9 July you explicitly wrote that the dashboard was “successfully built and installed on the android head unit.” Retained logcat captures show the package loading Qt and running, followed by a runtime abort. The capture lines are dated `07-07`; they were supplied in the July 9 conversation. Preserve that distinction.

The July session reports several rebuilt APK sizes as mitigations evolved: 23,920,079, 23,920,867, and finally 23,920,371 bytes for the target-SDK-35 build. These are historical build reports, not an authenticated mapping from a final installed APK to a source hash. Commit `dd20e62a` removes an earlier root-level signed APK and `.idsig`; the signed APK's pre-deletion size is 23,934,730 bytes. It is a different artifact record.

The old committed APK was also inspected read-only during this review: its ZIP directory can be listed, but Python's ordinary ZIP member reading fails with an invalid offset. Its retained Git metadata supports the artifact milestone; do not treat that blob as a newly verified installable binary. No APK was rebuilt or installed during this review.

**Sources:** C1 lines 897, 1270, 1294, 1316; C4 lines 202–343 and 411; L1/L2; `038fbcca`, `dd20e62a`.

## T5-07 Backend features actually verified through Android

The records establish compilation of feature pages, client command/polling wiring, installation, and application startup. They do **not** contain a feature-by-feature Android acceptance test on Orin or S32G3.

| Feature | Supported statement | Unresolved validation |
|---|---|---|
| Key exchange | UI sends public commands and polls state/anchor through the existing SDK. | A completed exchange initiated from the installed Android client and correlated with backend/hardware. |
| Ranging/localization | Existing remote data reads and UI presentation are included. | Live ranging, calibrated localization, and vehicle actions driven through Android. |
| CPD | CPD sources are included; UI reads public status/result and writes radar session requests. | Actual acquisition/detection, measured breathing results, and compatibility with each historical backend CPD version. |
| K-Line | Backend services can be included in the host profile. | An identified Android control interaction resulting in a verified K-Line vehicle operation. |
| Lifecycle | Source contains worker flags, queued GUI updates, throttling, and joins. | Repeated-click, page-change, stop/reset, and shutdown tests while real work was active. |

Widget updates, a broker write, a service completing, and physical behavior are different evidence levels. The fixed front-passenger CPD overlay does not establish measured seat position. Avoid claiming all features worked simply because the APK packaged their UI code or the host profile could launch services.

**Sources:** C1 lines 207–237; C4 lines 411 onward; dashboard and SDK source; technical reference §4.14.

## T5-08 Accessibility and autofill workaround

The historical logs resolve the original question about whether a crash trace existed:

- L1 shows startup at `08:50:40`, then an abort at `08:52:41`. The warning says `QAndroidPlatformOpenGLWindow::eglSurface()` could not acquire its deadlock protector while already locked by `QtAndroidAccessibility::runInObjectContext()`. A fatal Qt message and `SIGABRT` follow.
- You stated that device accessibility was already off. The first mitigation added a `QtActivity` subclass hiding the view tree from Android accessibility traversal.
- L2 contains the custom activity's marker four times, proving that mitigation was active in that run. The same abort occurs about ten seconds after startup. **Java accessibility suppression alone did not fix the recorded failure.**
- Immediately before that abort, L2 includes `AutofillManager: requestHideFillUi(null)`. The assistant used this as a clue for a stronger mitigation; it is not proof that autofill caused the crash.
- The subsequent build added Java autofill suppression, a C++ `QAccessible::setActive(false)` guard checked every second, and changed target SDK 36 to 35. The historical session records successful packaging with target 35.

Both layers were used because the Java-only mitigation had been observed to fail while Qt's internal bridge was still involved. Reapplying Java flags on creation/resume/content/focus changes covers view-tree reconstruction; the timer reasserts the Qt backend setting.

Three variables changed together in the stronger build, so their individual effects were not isolated. Your later installation confirmation does not establish that this build remained stable, fixed the abort, or passed touch/navigation/accessibility checks. The defensible result is a reproduced runtime failure, an observed unsuccessful first workaround, and a successfully rebuilt stronger mitigation awaiting documented stability confirmation.

The C++ guard in the current `main.cpp` is conditioned on Qt accessibility support, rather than explicitly on Android. Its source scope therefore also deserves attention when describing impact on other dashboard targets.

**Sources:** L1 lines 40–43; L2 lines 21–48; C4 lines 132–343; current Java activity and `App/KeykeeperDashboard/main.cpp`.

## T5-09 Network selection and disconnection

The successful May build log configured the public endpoint as **`192.168.56.101:55555`**. By July you explicitly selected **`192.168.56.100:55555`**, and gave the head unit's address as **`192.168.56.240`**. Do not retroactively label every May APK with the July endpoint.

In July the assistant inspected the Android cache and packaged native libraries and reported that all three checked APK variants contained the public `.100:55555` address and private `.101:55555` address. This is historical inspection evidence. The client still uses the public endpoint; finding the private string in its library does not mean Android directly owns private-broker operations.

The intended head-unit workflow uses a common reachable `192.168.56.x` network, with the public broker listening on the backend host. You identified the router as TP-Link. A `/24` mask was discussed as a condition, not independently read from the device. The backend profile was corrected to run headlessly.

The ordinary APK workflow bakes the endpoint into generated configuration. Changing to a backend with another IP generally requires rebuilding and installing that APK unless an operational override is actually supplied. Reusing the same reachable broker IP can avoid that change. No broker settings screen or accepted procedure for switching Orin/S32G3 at runtime is recorded.

Wi-Fi loss, broker restart, unreachable endpoint, and blocked-RPC behavior were not exercised in a retained Android test. The inspected SDK uses synchronous RPC calls, and no `set_deadline` call was found in its client source. Nominal worker sleeps are not an upper bound on RPC duration or proof of recovery; a blocked call can delay polling and worker shutdown. No demonstrated disconnection banner or reconnect acceptance result was recovered.

**Sources:** C1 line 897; C4 lines 457–495, 675–834; generated network configuration; `StandardKuksaClientAPI` source.

## T5-10 Packaging updates and display behavior

Packaging and deployment received real iteration: May APK generation and signing, July replacement-build diagnostics, and a custom-activity log marker confirming that a rebuilt package ran on the device. This supports more than a purely theoretical first launch. It does not establish a controlled update-compatibility test with a retained source hash and signing identity.

The UI contains resolution presets and resize-aware components, and the activity handles several Android lifecycle callbacks. These are implementation provisions. Actual screen size/density, portrait/landscape testing, touch-target usability, suspend/resume, cold starts, process death, and long-running focus changes were not documented as completed tests.

Generated deployment configuration lists Qt platform, style, image, and icon plugins. Runtime logs show Qt starting on Android. These support native/Qt packaging, but do not establish a dependency audit for every feature or broad device portability.

Practical limitations include accessibility/autofill suppression, no normal endpoint selection screen, incomplete stability evidence after the stronger workaround, and no recorded release/update acceptance procedure.

**Sources:** May deployment JSON; L1/L2; C4 lines 202–343; technical reference §§4.8 and 4.14.

## T5-11 Reproducibility and preservation of Linux targets

The May reproduction script automated the specific successful machine's fixes, selected host generator tools, regenerated stubs, invoked the official Android workflow, and printed artifact paths. Your May 22 posted execution is a successful repeat build. It is **not** a clean-machine test or evidence that another engineer reproduced the result.

The workflow still depended on installed Qt Android and host kits, the Android SDK/NDK, Java/Gradle access, host and Android vcpkg products, correct environment variables and dependency paths, a reachable endpoint, and signing/ADB setup. The May 29 failures after earlier success demonstrate sensitivity to environment/configuration changes. Later installation and resolver automation should be described as improvements in setup coverage, not retrospective proof that the first pipeline provisioned every clean machine.

Linux compatibility received concrete follow-up on 15 June. The Codex session records:

- Fixing native discovery to accept distro `FindProtobuf` module packages while retaining strict Android-target discovery.
- Reproducing the `6.33.4` generated-code versus `3.21.12` runtime mismatch.
- Regenerating with native `protoc`/gRPC tools and successfully building the isolated `grpc_generated_files` target.
- Failure to complete the full dashboard check because local Qt was unavailable and Docker access was unavailable in that session.

You also reported that review for a proposed develop-branch PR required building/running all original paths. That establishes an actual review expectation, not that all of those paths passed. Commit `407426ad` is the corresponding retained compatibility work.

Shared generated files remain a reproducibility risk. A July 10 session records your explicit request to stop automatic Android regeneration and reports its removal from `full_build()`. **The current checkout still calls `regenerate_proto` from `full_build()`.** The session records work performed in a historical working tree; this branch does not currently contain that reported final state. Inspect the selected branch before following a no-regeneration assumption.

The maintained guide covers tool locations, dependency setup, endpoint selection, signing, ADB installation, and diagnostics. No named handover recipient or independently successful clean environment is recorded.

**Sources:** C1 lines 776–899; C2; C3 lines 65–244 and 299; C5; `407426ad`; current Android build script and guide.

## T5-12 Observed operational benefit

There is a concrete example of independent application iteration: after the initial port, the July head-unit crash investigation modified Java packaging and native startup behavior and repeatedly rebuilt APKs through the SDV repository's own toolchain. Your July confirmation establishes installation on the target head unit. No participation by the former application-building team is recorded in that iteration.

This supports the qualitative benefit that the SDV project could change, rebuild, and deploy its dashboard within its own workflow. It does not quantify time saved, prove that outside support was never needed, or establish adoption by a named colleague after handover. No before/after turnaround-time measurement or formal user feedback was recovered.

**Suggested report wording:** “I adapted the inherited Qt dashboard into a separately buildable Android client and established an APK workflow within the SDV repository. Retained records show successful APK production and signed installation on an Android 16 Raspberry Pi 5, followed by installation and runtime debugging on the Android head unit. The workflow supported later packaging and compatibility changes without relying on the previous application's build process. Validation of all backend features and stability after the final compatibility workaround remained separate follow-up work.”

**Sources:** C4; May/July commits above; technical reference §§4.1 and 4.12.

## Conversation and log sources

The Copilot session-store SQLite database exists but contains zero sessions and turns. Usable Copilot records were recovered from VS Code transcript JSONL files. The local search covered 27 Codex session/archive files and 37 Copilot transcripts, with focused reading of relevant dashboard sessions. Unrelated AAOS/Yocto sessions were excluded from head-unit claims.

Source references use 1-based JSONL line numbers. A transcript may span multiple dates despite its start date. These links point to the original local records and will require those files if the report is moved to another machine.

- **C1 — May Android build and deployment:** [Copilot session c5638918](/home/pk-sdv/.vscode-server/data/User/workspaceStorage/c3774f1a2f07902d434225ce9ae99d5c/GitHub.copilot-chat/transcripts/c5638918-1a1b-4498-bea7-e8afc012517a.jsonl:897). Successful build output is line 897; Pi/Android identity is line 1270; certificate rejection is line 1294; successful installation is line 1316. This session continues into May 25.
- **C1b — May host/Android configuration exploration:** [Copilot session 8f566c8f](/home/pk-sdv/.vscode-server/data/User/workspaceStorage/c3774f1a2f07902d434225ce9ae99d5c/GitHub.copilot-chat/transcripts/8f566c8f-bacc-449b-b868-8e5160c55398.jsonl:161). Includes the explicit `QT_HOST_PATH` error. Its native experiments and temporary stubs must not be mistaken for full production validation.
- **C2 — May 29 environment regressions:** [Copilot session fb6efc8b](/home/pk-sdv/.vscode-server/data/User/workspaceStorage/c3774f1a2f07902d434225ce9ae99d5c/GitHub.copilot-chat/transcripts/fb6efc8b-8092-4063-a3a6-efb202fdc912.jsonl:147). Records Qt resolution and empty-ABI errors; several assistant diagnoses were unsupported or contradicted by the actual messages.
- **C3 — June native protobuf recovery and review expectation:** [Codex June 15 session](/home/pk-sdv/.codex/sessions/2026/06/15/rollout-2026-06-15T13-14-11-019ec9ea-8868-7390-9084-0cac60710de1.jsonl:244). Final verification summary is line 244; the original-path review requirement is line 299.
- **C4 — July head-unit crash, rebuilds, installation confirmation, and LAN profile:** [Codex July 9 session](/home/pk-sdv/.codex/sessions/2026/07/09/rollout-2026-07-09T15-57-43-019f4618-df8d-74f3-ab8a-9110825db1d2.jsonl:411). Stronger mitigation build summary is line 343; your installation confirmation is line 411; head-unit address is line 795; APK endpoint inspection summary is line 834.
- **C5 — Request to stop automatic Android protobuf generation:** [Codex July 10 session](/home/pk-sdv/.codex/sessions/2026/07/10/rollout-2026-07-10T20-42-47-019f4c44-3b41-7dc1-91f4-f22f048e8fd5.jsonl:96). Historical completion claim differs from the current checked-out script.
- **L1 — Initial runtime capture:** [July 7 log supplied July 9](/home/pk-sdv/.codex/attachments/373912aa-e6c1-4f82-b67e-a3d3527c0761/pasted-text.txt:40). Shows target SDK 36, deadlock-protector failure, and abort.
- **L2 — Failed first workaround:** [Capture with activity markers and repeated abort](/home/pk-sdv/.codex/attachments/90b4941d-0a74-4ad5-bba4-8f4a6139f59e/pasted-text.txt:21). Marker lines 21, 23, 25, and 40; autofill line 44; abort path lines 45–48.

## Remaining questions requiring firsthand confirmation

1. Exact head-unit model, OS build/API identification, display resolution/density, and whether it was AAOS or another Android variant.
2. Whether the final SDK-35/autofill/native-guard build stopped the crash over a meaningful observation period.
3. Which Android-driven feature operations actually completed on Orin/S32G3, and which reached physical hardware.
4. Which source/configuration and signed APK corresponded to the final accepted installation.
5. Exact successful-build Java and Android Gradle plugin versions and the first APK's resolved vcpkg baseline.
6. Clean-machine reproduction, named handover/acceptance, usability/recovery testing, and measured operational benefit.

These are the remaining evidence boundaries; they should not be silently filled from implementation intent or earlier assistant suggestions.
