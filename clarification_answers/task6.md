# Task 6 — S32G3 migration: answers for the latest implementation

These answers describe the current BSP and the S32G3 build, deployment and run paths in `../keykeeper_sdv`. They focus on the resulting system, without reconstructing individual milestones. The achievement is the customized Yocto platform and the vehicle-service deployment/startup integration described in the supplied evaluation. Implementation details below come from the current code.

**Working setup assumption:** one S32G399A-RDB3 runs the native C++ vehicle services, both KUKSA broker roles and the CAN feeder; an Android head unit provides the dashboard; anchors connect through native CAN FD; the custom STM32 K-Line gateway connects by USB. This is the baseline to build and refine. Assumed cabling and network assignments are identified where relevant; they are not presented as newly tested hardware results.

**Main references:** [technical reference](Task_6_S32G3_Migration_Technical_Reference.md), [evaluation](Internship%20Evaluation.docx), [S32G3 runner](../keykeeper_sdv/build_environment/scripts/run/run_s32g3.sh), [application deployment](../keykeeper_sdv/build_environment/scripts/deploy/deploy_services_to_s32g3.sh), and [autostart installer](../keykeeper_sdv/build_environment/scripts/deploy/install_s32g3_autostart.sh). Current code takes precedence over stale configuration statements in the technical reference.

## Objective and hardware

### T6-01 — What is the migration objective and resulting achievement?

The objective is to demonstrate that the vehicle-function services previously hosted on Jetson Orin can run on the automotive S32G3 platform and become available automatically at startup. S32G3 also takes over the Raspberry Pi's CAN/feeder role, simplifying the runtime arrangement while keeping the dashboard on a separate client.

The resulting implementation combines a customized NXP Yocto image, Ethernet/SSH access, CAN FD setup, Docker support, C++ service deployment and systemd startup. The default application set is key exchange, ranging, localization and K-Line; CPD is optional. The Android dashboard communicates with the S32G3 public broker.

S32G3 fits this proof of concept because it targets automotive vehicle networking, service-oriented gateways and domain control, with CAN FD and Ethernet interfaces ([NXP RDB3 description](https://www.nxp.com/design/design-center/development-boards-and-designs/S32G-VNP-RDB3)). No CPU, memory, power, boot-time or hardware-count acceptance targets were set. Orin-like smoothness and further optimization of data flow and service architecture remain project goals.

### T6-02 — What physical arrangement should be used?

Use the following assumed baseline, which matches the S32G3 deployment and run scripts:

```mermaid
flowchart LR
    Host["Development host / Orin"] -->|"SSH / SCP"| LAN["Lab Ethernet LAN"]
    UI["Android head-unit dashboard"] <-->|"gRPC: 192.168.56.101:55555"| LAN
    LAN <--> NIC["S32G3 end0: 192.168.56.101/24"]
    subgraph S32G["S32G399A-RDB3"]
        NIC <--> Public["Public KUKSA broker"]
        Public <--> Services["Native C++ vehicle services"]
        Services <--> Private["Private broker + DBC feeder"]
        Private <--> CAN["SocketCAN can0"]
        Services <--> USB["USB host / ttyACM0"]
    end
    CAN <-->|"CAN FD bus"| Anchors["UWB / keyless-entry anchors"]
    USB <-->|"USB CDC"| STM["Custom STM32 K-Line gateway"]
    STM <-->|"K-Line through OBD-II"| Car["Vehicle ECU"]
```

| Device or connection | Role in the assumed setup |
| --- | --- |
| S32G399A-RDB3 | Runs the brokers, feeder and native vehicle services. |
| Android head unit | Runs the dashboard and sends commands/subscribes to results through the public broker. |
| Orin or another development host | Builds/deploys software and collects logs; it can be disconnected after provisioning and startup configuration. |
| Raspberry Pi | Its feeder/CAN-host role is consolidated onto S32G3; it is not required in this baseline. |
| Native S32G CAN FD connection | Connects the anchor network to `can0`; an external USB-to-CAN adapter is not required by this path. |
| Custom STM32 gateway | Bridges S32G3 USB CDC to the vehicle's K-Line interface at OBD-II. |
| Ethernet switch or existing lab LAN | Provides a shared network for S32G3, the development host and the head unit. A direct link is possible when only two devices need connecting. |
| Optional radar hardware | Added only for the selected CPD implementation; it is not a prerequisite for the base service migration. |

Assume the head unit and host have unique addresses in `192.168.56.0/24`; for example, host `.100` and head unit `.102`. Those two assignments are proposed values. The board address `.101` is defined by the code. Orin can alternatively serve as a UI client, but the current `--s32g --head-unit` workflow specifically launches the Android application. Orin K-Line ownership is an explicit fallback, not part of the baseline.

### T6-03 — Which board, BSP and device tree define the current target?

The current target is **S32G399A-RDB3**, using `MACHINE=s32g399ardb3`, `DISTRO=fsl-auto`, **NXP BSP 46.0 / Scarthgap**, kernel **6.6.99** in the retained image metadata, and device tree `freescale/s32g399a-rdb3.dtb`.

These values come from the RDB3 templates, current vendor layer configuration and generated image testdata. The current vendor layer sets `RELEASE_BASE=release/bsp46.0`; the reference's BSP-48 description does not apply to this checkout. The RDB3 profile is the procedure to follow. EVB3-specific paths in `prepare-flash-package.sh` are stale for this target. No exact PCB revision is needed for this report answer; connector and boot-switch selection should follow the physical RDB3 in use.

### T6-04 — What was customized, and what was reused?

The project work customizes the NXP BSP through `meta-custom`: RDB3 configuration templates, the support packagegroup, image extensions, boot initialization, Ethernet/CAN/UART/SPI helpers, Docker configuration, the native KUKSA recipe and application-support dependencies. Build helpers automate applying the configuration and invoking BitBake. USB CDC ACM support is included in the current kernel customization for the STM32 gateway.

The method reuses the Raspberry Pi bring-up approach: keep project changes in a separate custom layer and provision the application platform through recipes and startup scripts. NXP supplies the underlying BSP, drivers, device trees and firmware. Existing team setup scripts and the shared application repository supply additional infrastructure. The report can claim BSP customization, dependency integration and service deployment/startup work; vendor platform development and all team-authored application assets should not be claimed as individual original work.

### T6-05 — What effective configuration builds the image?

Both the versioned templates and the current generated configuration include `meta-custom`. They select `s32g399ardb3`, `fsl-auto`, `fsl-image-auto`, Docker/virtualization distro features, `docker-moby`, and `packagegroup-s32g399ardb3-support`. Both currently use eight BitBake workers and `-j 8` make parallelism, with shared `downloads` and `sstate-cache` directories.

The layer set combines Poky, OpenEmbedded layers, virtualization/security, Freescale, Rust and NXP `meta-alb-bsp`/`meta-alb-sdk`, plus `meta-custom`. The previous questions about an omitted custom layer and differing thread counts are resolved by the current files. The generated image manifest confirms inclusion of the board-init package, Docker, native KUKSA, SciPy and FTDI support. A build depends on the actual working tree, including any local appends, so those changes belong with the configuration when sharing the build.

## Image construction and board use

### T6-06 — How is the Linux image built, provisioned and then used?

There are two deployment stages: provision the operating-system image onto the board's boot medium, then deploy the application binaries/container and install application startup units over Ethernet.

For this baseline, **assume SD-card boot**. From the BSP repository root, the code supports:

```bash
./build.sh setup s32g399ardb3
./setup_nxp_firmware.sh
source build_s32g399ardb3/SOURCE_THIS
bitbake fsl-image-auto
```

Supply the vendor firmware inputs described in T6-07 before the image build. The resulting deploy directory is `build_s32g399ardb3/tmp/deploy/images/s32g399ardb3/`. Use its complete `fsl-image-auto-s32g399ardb3.sdcard` image to provision the whole SD card, for example from a Linux host:

```bash
# Replace /dev/SD_CARD_DEVICE with the identified whole SD-card device.
sudo dd if=build_s32g399ardb3/tmp/deploy/images/s32g399ardb3/fsl-image-auto-s32g399ardb3.sdcard \
    of=/dev/SD_CARD_DEVICE bs=4M conv=fsync status=progress
```

Insert the card, select the RDB3's SD boot configuration and boot with a serial console available. Use the matching RDB3-generated boot components and device tree; the complete image avoids manually mixing board variants. The existing EVB3 flash-package script should not be used unchanged for this procedure.

Once Linux is up, access `root@192.168.56.101` and follow T6-17 for application deployment. Service/configuration updates normally use SSH/SCP and Docker image transfer; image/kernel changes require rebuilding and reprovisioning the OS. Console login, `/etc/os-release`, interface enumeration and the board-init log provide the basic bring-up checks.

### T6-07 — What firmware inputs does the build need?

Use compatible NXP S32G3 BSP46 firmware. The current firmware helper takes RDB3 DDR files from `nxp-firmware/s32g3_linuxbsp_46.0_binaries/s32g399ardb3/` and installs `ddr_fw_ecc_off.bin`, `ddr_fw_ecc_on.bin` and `license.txt` under `nxp-firmware/ddr-firmware/fsl-auto/`. `NXP_FIRMWARE_LOCAL_DIR` points the build to that local firmware directory.

PFE Ethernet integration uses `s32g_pfe_class.fw`, `s32g_pfe_util.fw` and the appropriate license. The custom PFE append corrects the expected license filename to `license.txt`. SJA1110 microcontroller/switch firmware paths are optional template settings and should be enabled when the binaries and corresponding switch use are required.

The baseline uses `end0` for SSH and dashboard networking, avoiding a dependency on switched/PFE ports for the basic application link. That choice does not remove firmware dependencies already selected by image recipes. Exact firmware hashes are unnecessary for the report narrative, but the supplied firmware must match the selected BSP/board.

### T6-08 — What build environment and repeatability measures are used?

The Yocto image is built on the x86_64 Ubuntu 24.04/WSL2 development environment. The preserved build output identifies BitBake 2.8.0 and an `aarch64-fsl-linux` target. Application construction is a separate CMake/AArch64 build path; Orin is the assumed ARM64 application/container build host for this setup.

Repeatability comes from versioned board templates and recipes, pinned dependencies where defined, shared download/sstate caches, host-tool checks, firmware preparation and retained manifests. Dependency work addresses fetching, package names, licensing/SPDX, scientific Python and Rust/Protobuf integration. The build tooling supports configuration setup, inspection and rebuilding. No numerical host RAM/storage requirement or independent clean-host reproduction result is claimed here.

### T6-09 — How does the board get persistent Ethernet and remote access?

Use the code's default `end0` configuration: `192.168.56.101/24`, gateway `192.168.56.1`, DNS `1.1.1.1` and `8.8.8.8`. The init recipe installs a systemd-networkd `.network` file, and the board-init script also applies the configured address, route and resolver settings and enables SSH.

For the assumed lab LAN, the host and head unit use separate addresses in the same subnet. The `.1` gateway must correspond to an actual router or routing host if Internet access is needed; a local dashboard/SSH link does not require Internet routing. If there is no gateway, leave that field blank in both the intended build configuration and installed network configuration.

Keep `/etc/s32g399ardb3/network.env` and the installed `10-s32g399ardb3-*.network` file consistent. Changing only the environment file does not regenerate a file created during image construction. The main access command is `ssh root@192.168.56.101`; choose a different interface consistently if the physical board connection uses a PFE port.

### T6-10 — How should CAN FD connect to the anchors?

Assume the native S32G controller exposed as `can0` connects through the board's appropriate CAN FD transceiver/connector to the anchor bus. Connect CAN-H, CAN-L and the appropriate reference ground, with correct termination at the two ends of the bus; identify the connector-to-controller relationship on the actual board rather than assuming a pin number from the Linux interface name. A separate node or analyzer can share the bus during bring-up.

The application profile selects **500 kbit/s nominal**, **2 Mbit/s data**, and **0.8 nominal/data sample points**, with CAN FD enabled. Every communicating node must use compatible settings. The feeder sends FD frames; its current send path does not explicitly set BRS, so the configured data bitrate alone is not a claim that transmitted frames use bitrate switching.

Native FlexCAN/SocketCAN is the baseline; LLCE and the external STM32 USB-to-CAN adapter are not required by this selected software path. The expected function is bidirectional diagnostic/control and anchor data exchange. Actual frame captures, connector verification and error recovery remain hardware bring-up checks rather than invented test results.

### T6-11 — Which CAN configuration controls the application?

Board initialization loads/configures the available controllers. The application then runs `keykeeper-can.service`, which invokes `configure_can_native.sh setup --interface ${CAN_PORT}`. Normal host installation writes `CAN_PORT=can0` into `/etc/keykeeper-s32g.env`; that explicit value overrides standalone helpers that default to `can1`.

The application helper uses the timing values in T6-10. The board helper additionally requests error reporting and `restart-ms=100` and can fall back to classic CAN. The application helper does not explicitly set those recovery options, so the final configuration should be inspected with `ip -details -statistics link show can0`. The FD feeder requires a usable FD configuration; classic fallback alone is insufficient for that workload.

For the baseline, use the matching default timings in both layers. To customize them, make the application helper/unit and board helper agree. Board environment variables also need exporting to reach child helper scripts; merely sourcing a file in the parent does not pass custom overrides automatically.

## Containers and application compatibility

### T6-12 — How is Docker used on S32G3?

Docker runs the KUKSA/feeder components while the C++ vehicle services run natively. Board initialization configures Docker logging defaults and starts/enables socket activation where available. Application broker/feeder units require `docker.service`.

The deployment builds `sdv-keykeeper-feeder:latest` for `linux/arm64`, saves it to a compressed Docker archive, transfers it over SCP and loads it on S32G3 with `docker load`. The same image provides two container roles: public broker and private broker/feeder. Both use host networking; the feeder is privileged for access to the host SocketCAN interface. Container restart policy is `unless-stopped`.

Assume the image is built on ARM64 Orin, including the prebuilt broker copied into it. On another host architecture, that broker must also be built for ARM64; selecting an ARM64 container base does not convert an incompatible executable. Docker storage/cgroup behavior is left to the image's working daemon configuration, since the scripts do not pin a storage driver. `latest` is the current local tag, not an immutable version identifier.

### T6-13 — Which KUKSA deployment path and endpoints are used?

The normal S32G runtime uses the broker executable packaged in the feeder Docker image for both roles:

| Role | Container | Endpoint | Schema |
| --- | --- | --- | --- |
| Public application/UI broker | `sdv-keykeeper-public-databroker` | `192.168.56.101:55555` | `/app/mapping/vss_5.0/vss_dbc_public.json` |
| Private CAN-facing broker and feeder | `sdv-keykeeper-feeder` | `127.0.0.1:55555` on S32G3 | `/app/mapping/vss_5.0/vss_dbc_private.json` |

The public address is the board's LAN address; “public” here does not mean an Internet-facing public IP. The private endpoint is only reachable locally. Both can use port 55555 because they bind distinct IP addresses; changing the public bind to `0.0.0.0` would conflict with the private bind on the same port.

The source integration uses KUKSA databroker 0.5.0, with gRPC/Protocol Buffers and insecure local/lab connections. The installed runtime environment supplies the addresses and ports instead of the standalone feeder defaults of port 8090. A Yocto-native databroker package is also available, but it is an alternative to the selected container runtime. Functional bring-up should include a client Get/Set/Subscribe operation, not only checking that a port listens.

### T6-14 — Which private schema and feeder mapping should be used together?

Use the private schema selected by the S32G container launcher and a DBC mapping with the same VSS paths. The current feeder defaults to `mapping/vss_5.0/vss_dbc_internal.json`; the launcher does not explicitly pass `MAPPING_FILE`. The diagnostic chunk names in that mapping and the private schema have the one-based/zero-based mismatch identified in the technical reference.

For this assumed setup, keep the launcher's private schema and align the mapping's VSS chunk paths to it, preserving the corresponding DBC signal names. Then select that mapping explicitly through `MAPPING_FILE` or the feeder INI configuration. This is an integration correction to make during the build, not a change already applied by these answers. Passing `MAPPING_FILE` from the board also requires the Docker launcher to forward it into the container.

The intended outcome is that every required datapoint passes registration and one diagnostic request/response traverses service → private broker → feeder → CAN → response. Without that alignment, container startup can succeed while the feeder exits because required datapoints are missing.

### T6-15 — What value/actuator and byte-order contract does the feeder require?

The current feeder subscribes to **actuator targets** for outgoing CAN. It converts those values through the VSS-to-DBC mapping and uses DBC encoding to create the CAN payload. Incoming CAN observations are decoded/transformed and published as current **values**. The application's `SetMessageToCan` actuator-target path fits that model.

Use that contract for the assumed deployment. A transport that publishes outgoing requests through value/feed updates needs adaptation or an explicit provider bridge, since the current transmitter does not use current-value updates as commands. Diagnostic chunks must also agree on byte packing between the C++ transport, scalar VSS values and DBC signal layout; CPU endianness alone does not establish that agreement.

The inspected feeder batches queued signal observations; it does not promise one indivisible update per physical CAN frame. The setup therefore needs an end-to-end known-payload check before claiming byte-exact diagnostics or the separate frame-atomic behavior described for another CPD architecture.

### T6-16 — How are the C++ services built for the Yocto target?

`build_all.sh --s32g` invokes CMake/Ninja with `CrossCompile/s32g3_toolchain.cmake`, the `aarch64-linux-gnu` toolchain, ARMv8-A/Cortex-A53 flags, UI disabled and the separate broker build disabled. It checks the host tools and regenerates Protobuf/gRPC code with the selected tool pair. Results are installed under `dist/s32g3_services`.

For this setup, Orin is the assumed application build host, consistent with the evaluation. The board receives the native service binaries and project shared libraries, and systemd sets `LD_LIBRARY_PATH` to the deployed `lib` directory plus `/usr/local/lib`. The image provides the remaining userspace libraries.

The checked-in toolchain does not specify a Yocto SDK/sysroot. Compatibility therefore depends on the actual loader and glibc/libstdc++/OpenSSL/gRPC dependencies, not just AArch64 architecture. Use `file`, `readelf` and target-side dependency/startup checks when building; use a matching target SDK/sysroot if the host-built artifacts require incompatible library versions. Exact compiler/library version claims are unnecessary without those outputs.

### T6-17 — What is deployed, and what commands are used?

The service deployment installs the following under `/home/pk_sdv/keykeeper_s32g_exec`:

| Destination | Contents |
| --- | --- |
| `bin/` | `key_exchange`, `ranging`, `localization`, `KlineApp`; optional `CPD_app`. |
| `lib/` | Shared libraries from the application installation. |
| `config/` | Localization calibration JSON files. |
| `script/` | Board run/stop scripts, systemd installer and native CAN configurator. |
| `systemd/` | Application service and target units, then installed into `/etc/systemd/system`. |
| `CPD_python/` | Optional Python CPD runtime files. |
| `/etc/keykeeper-s32g.env` | Installed endpoint, CAN, calibration, timeout and optional-service settings. |

From `~/sandboxes/keykeeper_sdv`, with the ARM64 broker built and the board reachable:

```bash
./build_all.sh --databroker
./run_all.sh --s32g --deploy --kline-host s32g
./run_all.sh --s32g --run --kline-host s32g
```

The first command supplies the broker executable copied into the feeder image. `--deploy` builds/copies native services, builds/transfers/loads the feeder image, and installs/enables autostart. `--run` starts the installed runtime. Add `--with-cpd` only when the corresponding software and hardware are ready.

Executable transfers use a temporary file followed by rename, but the overall update is not a transactional release. The copier can skip missing binaries and does not transfer the separate signal-config tree automatically. Use compiled defaults where intended, or explicitly deploy the required signal configuration. Before replacing a systemd-managed installation, use the full systemd stop action in T6-20; the current deployment script's process-stop fallback alone can race with service restart.

### T6-18 — How is CPD included in this S32G3 setup?

CPD is an optional addition to the base deployment. `--with-cpd` copies `CPD_app` and the Python CPD runtime and enables `keykeeper-cpd.service`; the service starts the executable if present. The deployment comments associate the Python path with FT4222/NCJ29D6 radar hardware and additional target Python dependencies.

The current S32G deployment/unit inventory does not install or start `master_backbone`. Describe the available optional CPD path as it exists; do not assume that a separate shared-backbone/radar pipeline is deployed by this command. If that architecture is selected, its executable, configuration, dependencies and startup unit must be added explicitly. The core Task 6 result is the platform/service migration; radar signal processing belongs to the CPD task.

## Startup and operating behavior

### T6-19 — What starts automatically, and how is the dashboard used?

The image enables `s32g399ardb3-hardware-init.service` to prepare networking, SSH, CAN/peripheral configuration and Docker activation. Application installation enables `keykeeper-runtime.target` for boot. Its units arrange CAN setup, the public broker and private feeder/broker, then key exchange, ranging and localization. K-Line is enabled when S32G3 owns it; CPD is enabled when requested.

Native units wait for both broker TCP endpoints before starting and use `Restart=on-failure` with a two-second delay. Containers use Docker restart policies. The achieved integration is automatic board-side service startup; it does not depend on running the host deployment command at each boot.

The head unit remains a separate client configured for `192.168.56.101:55555`. The host can launch its installed dashboard after broker readiness:

```bash
./run_all.sh --s32g --run --kline-host s32g \
    --head-unit --adb-target HEAD_UNIT_ADB_SERIAL
```

Replace the final argument with the head unit's ADB serial or reachable ADB `host:port`. This helper launches the Android application; it prints the required broker endpoint but does not configure it inside the app. Dashboard startup on the head unit's own power-on is a separate Android configuration, not supplied by the board's systemd target. No repeated power-cycle count or measured feature-ready time is claimed.

### T6-20 — How are failure, recovery and full shutdown handled?

The implementation combines broker TCP waits, native-process restart policies and Docker container restart policies. The run command starts required units without intentionally restarting already active ones. K-Line ownership switching stops/disables the remote service before using the Orin fallback, or stops the host instance before enabling the board service.

For a full board runtime stop, use the installer action that explicitly stops all application units:

```bash
ssh root@192.168.56.101 \
    'bash /home/pk_sdv/keykeeper_s32g_exec/script/install_systemd.sh stop'
```

Use `./run_all.sh --s32g --run --kline-host s32g` to start the normal services again. Stopping only the target or killing a process is insufficient for a reliable full stop. The legacy `stop_services.sh` has different behavior and currently leaves public-broker removal commented out.

A listening TCP port or an active oneshot is not full application health. During bring-up, inspect `journalctl` and `docker logs`, check broker operations and verify real CAN/vehicle behavior. Fault-injection recovery, stale-command prevention and rollback are not treated as completed tests by this answer.

### T6-21 — Where does K-Line run, and how is the STM32 connected?

For the assumed latest setup, **K-Line runs on S32G3**. Connect the custom STM32 gateway to an S32G3 USB host port; Linux exposes it as `/dev/ttyACM0`, and `KlineApp` uses the STM32 client at 115200 baud. The STM32 performs the K-Line electrical/protocol handling toward the vehicle OBD-II connection. USB is the S32G-to-STM32 interface; the S32G UART is not wired directly to vehicle K-Line in this topology.

The current kernel customization requests USB CDC ACM support. Rebuild/use an image with that support for this baseline. If enumeration changes with multiple USB devices, the client accepts `KLINE_STM32_DEVICE`; provide a stable device path through the service environment as needed.

Use `--kline-host s32g` for normal deployment/run. The existing `--kline-host orin` and `--switch-kline` paths allow the gateway and ownership to remain on Orin when needed. That fallback requires the gateway to be accessible to Orin and keeps Orin in the runtime; it is not required for the fully consolidated baseline. Only one host should own the gateway at a time.

### T6-22 — Which supporting integrations matter to this result?

The image integrates the packages needed for a viable application platform: CAN tooling, networking/SSH, Docker, the native KUKSA alternative and supporting libraries/Python packages. Actual dependency work includes crate fetching, Rust/Protobuf compiler selection, broker packaging, SciPy/OpenBLAS build integration, FTDI packaging, licensing/SPDX corrections and runtime package-name fixes.

UART/SPI setup helpers, FTDI libraries, scientific Python, OpenDDS, PTP and switch-related packages provide additional platform capabilities. They should be described as provisioned support unless the selected service path uses them. In this baseline, Ethernet, native CAN FD, USB CDC and Docker are the directly relevant interfaces. There is no need to claim an independent hardware demonstration of every included package or peripheral.

### T6-23 — What migration or simplification benefit can be stated?

The main benefit is a single automotive board hosting the vehicle-service backend and CAN/feeder platform, with an Ethernet-connected dashboard client. It replaces the need to keep Orin and Raspberry Pi running for those backend roles in the assumed consolidated setup. An external development host remains useful for builds, deployment and logs but is not the board's normal runtime service host.

Versioned image configuration, SSH/SCP application transfer and systemd startup reduce repeated manual setup and move the proof of concept closer to an embedded automotive device whose services are available at power-on. These are qualitative architectural and workflow benefits. No measured power, performance, latency, boot-time or cable-count improvement is claimed, and optimization toward Orin-like smoothness remains open.

### T6-24 — What can the report say about delivery, teamwork and learning?

The report can describe delivery of an integrated platform consisting of the custom Yocto layer/profile, firmware setup, board-init configuration, native service build/deployment scripts, Docker feeder/broker image path, systemd units and dashboard connection workflow. The supplied evaluation explicitly describes the service migration, CMake compilation, SSH/SCP deployment and boot startup with Docker-hosted KUKSA.

The work demonstrates adapting existing infrastructure across platforms, resolving build/runtime dependencies and separating hardware preparation from application startup. A concrete lesson is that enabling a service is only part of startup integration: Docker socket activation, stable addressing, broker availability and peripheral ownership must agree. Describe shared setup and application infrastructure as team work where appropriate. Named reviewer feedback or formal handover acceptance should only be added from the author's own account. Xen/AAOS integration is outside this selected Linux vehicle-service deployment.

## Items to resolve when building this baseline

These are current implementation checks, not missing historical milestones:

1. Keep the generated network file, board network environment and physical Ethernet port consistent; use a real gateway only when needed.
2. Match the private VSS schema to the feeder mapping and pass any explicit mapping override into the container.
3. Use actuator targets for outgoing CAN commands and verify diagnostic chunk byte order with a known payload; align any value-based transport before using it.
4. Build the container's embedded broker for ARM64 and verify native service library compatibility with the Yocto userspace.
5. Stop systemd-managed services through the full stop action before replacing application files; ensure all required binaries/configuration are deployed.
6. Verify the selected CAN connector, FD settings, USB gateway enumeration and head-unit endpoint on the assembled hardware. Add optional CPD dependencies/startup assets only for the architecture actually chosen.

## Source map

- **Board/image configuration:** [local.conf](conf-templates/s32g399ardb3/local.conf), [bblayers.conf](conf-templates/s32g399ardb3/bblayers.conf), [board-init recipe](meta-custom/recipes-core/s32g399ardb3-init-scripts/s32g399ardb3-init-scripts.bb), [network defaults](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-network.env), [kernel append](meta-custom/recipes-kernel/linux/linux-s32_%25.bbappend), and generated image manifest/testdata under `build_s32g399ardb3/tmp/deploy/images/s32g399ardb3/`.
- **Image build/firmware:** [build.sh](build.sh), [setup-build.sh](scripts/setup-build.sh), [setup_nxp_firmware.sh](setup_nxp_firmware.sh), and the PFE firmware append in `meta-custom/recipes-kernel/pfe/`.
- **Application configuration/build:** [defaults.env](../keykeeper_sdv/build_environment/config/defaults.env), [build_all.sh](../keykeeper_sdv/build_all.sh), [build_project.sh](../keykeeper_sdv/build_environment/scripts/build_scripts/build_project.sh), and [S32G toolchain](../keykeeper_sdv/CrossCompile/s32g3_toolchain.cmake).
- **Deployment/runtime:** [service deployment](../keykeeper_sdv/build_environment/scripts/deploy/deploy_services_to_s32g3.sh), [feeder deployment](../keykeeper_sdv/build_environment/scripts/deploy/deploy_feeder_to_s32g3.sh), [autostart installation](../keykeeper_sdv/build_environment/scripts/deploy/install_s32g3_autostart.sh), [runtime units](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/systemd), and [board scripts](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/script).
- **CAN/UI/K-Line:** [CAN configurator](../keykeeper_sdv/build_environment/scripts/configure/configure_can_native.sh), [S32G runner](../keykeeper_sdv/build_environment/scripts/run/run_s32g3.sh), [head-unit launcher](../keykeeper_sdv/build_environment/scripts/run/run_head_unit_s32g3.sh), and `CDS/SDK/Kline` in the application repository.
- **Container/schema/transport:** [feeder Dockerfile](../keykeeper_sdv/Dockerfiles/Dockerfile.Feeder), [container startup](../keykeeper_sdv/Dockerfiles/SetupScripts/start_feeder.sh), [feeder implementation](../keykeeper_sdv/Feeder/dbcfeeder.py), [feeder configuration](../keykeeper_sdv/Feeder/config/dbc_feeder.ini), and `Feeder/mapping/vss_5.0/`.
- **Context:** the supplied evaluation and previously searched local Codex/Copilot sessions support the migration objective, reuse of the Raspberry Pi strategy and dependency troubleshooting. Individual session dates and commit milestones are omitted from these answers.
