# Clarification questions — Task 6: S32G3 migration

**Primary source:** [S32G3 migration technical reference](../Task_6_S32G3_Migration_Technical_Reference.md). Section numbers refer to that document unless otherwise stated. **Report sections supported:** all technical sections, teamwork, results and reflection. Answer shared attribution, dates, demonstrations and motivation through [Report-wide questions](Report_Wide_Questions.md), especially **R-01–R-04**.

**Already established:** the task customized an existing NXP Yocto BSP and deployed C++ vehicle services, rather than authoring the entire BSP. There are separate image and application builds, two KUKSA broker roles, a native-package broker option, and separate board/application startup layers. October ACM/preflight changes are later maintenance. Revision lists, reconstructed environment files, “buildable/working” commit titles and script completion messages do not establish the exact image or runtime used on a board.

The reference includes the source-defined package, signal and DBC inventories. There is no need to restate those inventories; the missing link is which configuration was actually built, deployed and exercised. See [README.md](README.md) for priorities and the answer format.

## Requirements, hardware and source identity

### T6-01 [P1] What migration objective and acceptance criteria were actually assigned?

**Reference:** §§1.1, 2.1–2.2, 4.1. **Gap:** Exploration and simplification are clear purposes, but the required functions and success threshold are unspecified.

- Why was S32G3 selected: available hardware, automotive gateway relevance, consolidation, a planned demo, or another reason? answer: hint - research on s32g3 on the NXP websites and promotion and or youtube for the SDV compatibility of this board, as well of this is a development board, make sense for a proof of concept project for SDV.
- Which existing Orin/Raspberry Pi functions had to run, and which were optional or explicitly excluded?
- Did completion require a buildable image, board boot, working CAN, migrated services, a dashboard demonstration or repeatable cold startup?
- Were resource, hardware-count, boot-time or performance targets actually set, or are these only possible benefits? answer: these were not set, it is to proof that the services running on the higher performance, micro processsor orin jetson nano sould be ran and startup automatically on the mircoprocessor that is the s32g3. the target for the s32g3 is also because the automatic start up of the service is closer to how the actual automotive devices and services are automatically available on startup. the performance is expected to be as smooth as the orin performance with further optimization on the data flow and service architecture that is still a goal not done yet.

### T6-02 [P0] What were the complete before-and-after physical arrangements?

**Reference:** §§2.1, 4.1, 7.1, 9.2. **Gap:** Hardware consolidation is a motivation; removed devices, adapters and cabling are not established.

- What roles did Orin Nano, Raspberry Pi, S32G3, the Android head unit, CAN adapter, STM32 gateway and radar anchor perform before and after migration?
- Which devices were actually removed, and which remained as build host, K-Line fallback, dashboard or acquisition hardware? hint: ideally, both the orin and the raspberry pie is removed and the UI is either running on an android UI app on a headunit subscribed to the public ip address of the databroker control the features, or hte orin could act as the UI by doing the same as the headunit
- Which vehicle/simulator and transceivers were connected, and through what interfaces? there is a CAN communication to the anchors and the kline communication with the odb2 port to the care using the usb port on the s32g3 via a custom stm32 board that was described in another task.
- Can one dated before/after diagram be embedded, labeling intended consolidation separately from physically realized changes? yes, not provided yet

### T6-03 [P0] Which board variant, BSP release and source set produced the working result? use the latest on from the code

**Reference:** §§7.2, 7.6, 12.3, 16.8. **Gap:** RDB3 is the migration target, while inherited instructions use EVB3/BSP 46 and current vendor metadata identifies a BSP 48 release candidate. 

- What exact board/revision and SoC were booted for the migration? use the latest one to answer from the code,the instructions or read me has not been updated
- Which BSP release, machine/device tree and layer revisions were active in that build?
- Did a board/BSP transition occur later, or are the EVB3 and newer BSP references unrelated inherited/current workspace material?
- Which documentation should be described as the successful procedure and which as historical lineage only? based on the code only, not the written documents, it needs to be cross check with the code and the truth is the code

### T6-04 [P0] Which platform changes were personally implemented versus inherited or supplied? use the code to answer

**Reference:** §§3, 7.3, 14.1. **Gap:** The main customization is attributable, but all setup/firmware scripts and vendor changes should not be claimed as original work.

- Which templates, recipes/appends, package selections, init scripts and build tools were written or materially adapted by the author?
- What prior Raspberry Pi strategy or team infrastructure was reused?
- Which firmware integration, driver/device-tree work or board preparation was performed by someone else?
- Which dependency fixes arose during this migration versus later work copied into the current reference?

### T6-05 [P0] What effective configuration actually built the image, given the generated/template divergence? use the code to answer

**Reference:** §§7.5, 12.2, 16.8. **Gap:** The current generated `bblayers.conf` omits `meta-custom`, concurrency differs, and historical source repositories included local changes.

- Was the successful image built from the versioned migration templates with `meta-custom` active?
- What effective machine, distro, image, layer set and package-group selection were used at that milestone?
- Were local/uncommitted modifications needed, and can their functional effects be summarized rather than giving only a dirty revision identifier?
- Is there an image manifest or equivalent retained record linking the build to the intended customizations? If not, state which part relies on firsthand confirmation.

## Image construction and board bring-up

### T6-06 [P0] What evidence links image build, provisioning and successful board boot?

**Reference:** §§7.5–7.6, 9.1, 13.6, 14.1. **Gap:** A “buildable” commit and documented flash flow are not a retained boot result.

- Which image output was actually generated and provisioned, on what approximate date and boot medium?
- What procedure selected the correct RDB3 bootloader/device tree/firmware and wrote the image?
- What console/board observation confirmed boot to the intended Linux image and availability of custom packages?
- Were later image updates used for the July working-autostart milestone, or was the original image retained with application updates only?

### T6-07 [P1] Which DDR, PFE and optional switch firmware inputs were actually used?

**Reference:** §7.6. **Gap:** The reference explains expected files and an inherited EVB3 helper, but not the exact successful RDB3 firmware path.

- Which compatible vendor firmware bundle/versions were supplied for DDR initialization and PFE Ethernet?
- Was the legacy EVB3 helper adapted, bypassed or used only as a reference?
- Was the PFE license-filename correction needed for an observed build failure, and did the corrected image load Ethernet firmware successfully?
- Was SJA1110 switch firmware actually integrated/exercised, or should its package presence remain an unused capability?

### T6-08 [P1] What build environment and reproducibility checks were used during the internship?

**Reference:** §§7.2–7.5, 7.18, 12.2–12.3. **Gap:** Current October preflight and template defaults should not substitute for the June build record.

- Which host OS/architecture, storage/RAM availability and build tools were used for Yocto, distinct from the Orin application build?
- Were full/clean and incremental builds completed, and which failures required manual intervention or pre-seeded downloads?
- Which checks existed before October, and which later checks must be described as continuation work?
- Was the build reproduced from the preserved configuration on a fresh build directory or another host?

### T6-09 [P1] Which Ethernet configuration actually provided persistent remote access?

**Reference:** §§7.7–7.8, 12.1, 16.1. **Gap:** Default `end0` and alternate `pfe0` setups differ, and editing `network.env` does not regenerate the built `.network` file.

- Which interface/address/subnet was used in the working board/PC/head-unit arrangement?
- Was the configuration static, DHCP, runtime-script driven or systemd-networkd managed in that image?
- How were conflicting `.network`/environment settings, resolver behavior and routes resolved?
- Were SSH access, reboot persistence and cable/link recovery checked, and what manual steps remained?

### T6-10 [P0] What physical CAN/CAN FD functionality was demonstrated on S32G3?

**Reference:** §§7.9, 7.21, 12.5, 13.4. **Gap:** Kernel/module support and accepted configuration do not establish external frame exchange.

- Which actual controllers/interfaces, transceivers, wiring, terminations and other nodes were used?
- Was native FlexCAN used, an external adapter, or both? Was LLCE unused as the reference suggests?
- What independent observation establishes bidirectional frames at the actual nominal/data bitrate, DLC and BRS settings?
- Did a test use a second physical node, rather than only local `candump` echo or a configuration-success message?

### T6-11 [P1] Which CAN configuration layer and environment overrides were effective at runtime?

**Reference:** §§7.7, 7.9, 7.21, 12.1, 12.5. **Gap:** Board init and application setup differ, and unexported variables do not reach helper subprocesses.

- Which script last configured the tested interface, and what effective settings resulted after both startup layers?
- Were `S32G_CAN_*` and UART overrides exported through a service/other mechanism, or did only the default values work?
- Did classic-CAN fallback occur, and did it leave any FD-dependent application unusable?
- Were bus-off restart/error reporting retained after the application setup, and was recovery observed rather than inferred?

## Containers, schemas and application compatibility

### T6-12 [P1] What Docker capability was actually verified in the delivered image?

**Reference:** §§7.11–7.12. **Gap:** Kernel/package selections and socket activation describe provisioning, not the working daemon/storage/network configuration.

- Did Docker start and run the required ARM64 container on the target after a cold boot?
- Which daemon storage driver, cgroup setup and networking arrangement actually worked?
- Was the private feeder image transferred by archive and loaded successfully, or built/pulled another way?
- What image version/digest or retained build description identifies the demonstrated container? If unknown, do not treat `latest` as an immutable identity.

### T6-13 [P0] Which KUKSA build and deployment path was actually used?

**Reference:** §§7.12–7.13. **Gap:** A native Yocto package and a container-copied application Rust build exist, both pinned to the same source, but actual runtime selection is missing.

- Did the demonstrated public/private pair run from the feeder container image, the Yocto-native binary or a mixture?
- Which broker/API version, schema and bound address/port were active for each role?
- Was the native package only an available alternative, or was it tested too?
- What client operation established correct gRPC/data-model behavior beyond a listening TCP socket?

### T6-14 [P0] How was the private broker schema versus internal feeder mapping mismatch resolved in the working system?

**Reference:** §§7.10, 16.3. **Gap:** The launcher selects one-based private chunk paths while the default internal mapping uses zero-based paths; the feeder checks registration.

- What exact `VSS_FILE`, `MAPPING_FILE` or INI override was used in the working container?
- Were the schemas/mappings regenerated or patched for that deployment, and what path convention resulted?
- What evidence confirms all required datapoints registered and a diagnostic request/response traversed the feeder?
- If the runtime correction cannot be recovered, what claim should rely on the evaluation/firsthand result and what source-visible mismatch must remain explicit?

### T6-15 [P0] Which value/actuator-target and byte-order contract made real CAN transmission and reception work?

**Reference:** §§7.10, 16.3; Tasks 3/5/7 §§2.5, 5.9. **Gap:** `SetMessageToCan` uses actuator targets, while an inspected CAN-stack path uses value/feed; request/response carrier conversions also differ.

- Which transport/library branch did the deployed services use, and which field did that feeder subscribe to for outgoing CAN?
- Was any bridge or alternate provider needed for value-based transport requests?
- Was one complete diagnostic payload checked from service bytes through VSS/DBC values to on-wire bytes and back?
- Which feeder generation used per-observation batches, and which used atomic physical-frame batches? Do not merge the older migration and later CPD descriptions.

### T6-16 [P0] What made Orin-built service binaries compatible with the actual Yocto userspace?

**Reference:** §§7.15, 14.4. **Gap:** Both machines being AArch64 does not establish loader, glibc, libstdc++, OpenSSL or gRPC compatibility; no board sysroot is specified.

- Which compiler and host development-library versions produced the working binaries?
- Which target loader/runtime/shared libraries were required, copied or already included in the image?
- Was a target SDK/sysroot used outside the documented toolchain, or was compatibility established empirically on the board?
- What runtime checks or observed successful service startup support the specific combination, without claiming generic ARM64 binary portability?

### T6-17 [P1] What artifact set was actually copied and kept consistent during deployment?

**Reference:** §7.15. **Gap:** Missing binaries are skipped, shared libraries/configurations transfer separately, and the installed signal-config tree is not copied by the normal deployment script.

- Which executables, libraries, calibration and signal configuration files reached the board for the working run?
- Were compiled signal defaults sufficient, or were missing configuration files supplied manually?
- How were already running systemd-supervised processes stopped while replacing binaries and libraries?
- Was a partial deployment or rollback ever exercised, and what version record linked the final files to the build?

### T6-18 [P0] How does the migration's deployment inventory relate to the later shared-backbone CPD architecture?

**Reference:** §§7.15–7.16, 7.19; Tasks 3/5/7 §§3.6, 3.8, 5.4. **Gap:** The migration's default copied binary/unit set lacks the later `master_backbone` described as required by the CPD checkout.

- Was the July migration run based on an earlier service architecture that did not need that executable?
- When the later CPD branch was used on S32G3, how was the backbone built, deployed and started?
- Which runtime target/unit set belongs to each milestone, and were the later assets ever exercised on the board?
- Should optional CPD under Task 6 describe the legacy application only, rather than implying the final Task 7 pipeline was already running there?

## Startup, peripheral ownership and observed outcomes

### T6-19 [P0] What startup behavior was observed over an actual reboot sequence?

**Reference:** §§7.7, 7.16, 9.1, 12.4, 13.6. **Gap:** Enabled oneshots, TCP prechecks and “first working autostart” history do not establish repeated feature-ready cold starts.

- Which board-init, Docker, broker/feeder and native services started after power-on without host intervention?
- What readiness evidence was checked: IP/link, Docker process, gRPC request, schema, CAN exchange and working dashboard feature?
- How many reboot/power-cycle trials were observed, if recorded, and what failures/manual steps remained?
- Did tolerated init failures, weak CAN dependencies or active-but-unhealthy containers produce misleading successful status?

### T6-20 [P1] How were startup failure, recovery and full shutdown verified?

**Reference:** §§7.16, 12.4, 12.6. **Gap:** Docker restart, native restart, service-internal retry and target shutdown have different lifecycle semantics.

- What happened when the broker was late/unavailable, the feeder exited, CAN setup failed or a native service crashed?
- Were services recovered without leaving conflicting processes/containers or stale vehicle commands?
- Did the full-stop helper stop every required unit, rather than only stopping the target?
- Were optional CPD enable/disable and installer-versus-run choices checked when a service was already active?

### T6-21 [P0] Where did K-Line run, and how does in-period USB gateway use relate to October ACM support?

**Reference:** §§7.18–7.20, 16.1; Tasks 3/5/7 §3.5.

- Was the working in-period vehicle connection direct Orin UART, Orin-to-STM32 USB/UART, or S32G3-to-STM32?
- Was USB CDC ACM already supported by the actual flashed image before the October append, or was another interface/fallback used?
- How was one-owner switching verified, and did the old process remain stopped under systemd supervision?
- Which hardware remained necessary because K-Line had not yet moved fully onto the S32G3 arrangement?

### T6-22 [P1] Which supporting package/peripheral integrations were built, exercised or merely provisioned?

**Reference:** §§7.4, 7.13–7.14, 7.17. **Gap:** Package presence does not establish actual SciPy/FTDI, UART, SPI, DDS, PTP or switching use.

- Which Rust/Protobuf, SciPy/OpenBLAS, D2XX/FTDI, package-name and fetch fixes resolved real image-build failures?
- Which packages were tested at runtime, and which remained compatibility provisions for possible application paths?
- Were UART/SPI tests connected to real devices or only generated helpers/enumeration checks?
- Which capabilities should be omitted from the achievements to avoid equating available recipes with exercised board functionality?

### T6-23 [P2] What measurable migration or simplification benefit can be reported?

**Reference:** §§2.2, 9.2, 12.7. **Gap:** No actual hardware-count, boot-time, CPU/memory, power or latency comparison is retained.

- Is there a before/after device/cable/power-supply inventory for the completed configuration?
- Are actual image/build/deploy/startup durations or repeated manual-step counts available?
- Was feature behavior or throughput compared under a defined workload on Orin and S32G3?
- If not, state the demonstrated software provisioning/deployment benefit qualitatively and retain hardware consolidation as the objective to the extent it was not realized.

### T6-24 [P1] What handover, review and final acceptance account can the report include?

**Reference:** §§8, 9.1, 10.7, 11.3, 14.4. **Gap:** The evaluation records migration, while the references lack demo-specific logs, reviewer feedback and actual handover details.

- Who used or reviewed the image/deployment workflow, and what functions were accepted?
- What documentation, image/application package, known limitations and recovery steps were handed over?
- What specific board/dependency/startup incident best demonstrates the author's learning and coordination with others?
- Which later Xen/Android/virtualization ideas were only proposed or continued afterward, rather than achieved by this migration task?
