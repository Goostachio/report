# Task 6 — S32G3 SDV Migration: Detailed Internship Report Reference

**Purpose:** A self-contained technical reference for writing the Task 6 portions of the internship report, including the motivation, engineering decisions, implementation, results, limitations, and lessons. Configuration values, service interfaces, deployment steps, signal definitions, implementation behavior, and relevant source-history findings are reproduced or explained in this document. Source links provide provenance; opening them is not required to understand or write about the documented work.

**Prepared:** 15 November 2026.

**Primary implementation examined:** `S32G399ARDB3_linux`, commit `dd94c4fa215baa9416fbf711bfea3391397ba9bf`.

**Main internship implementation milestone:** `d28d2e6dfdf10a20ac89e804ac673cafde74f63e`, 24 June 2026.

**Target:** NXP S32G3, specifically the S32G399A-RDB3 Linux profile, machine identifier `s32g399ardb3`.

**Application sources included:** The adjacent `keykeeper_sdv` checkout, inspected at `dae9b6509f9a881ed70c5aa3c62643cc720f0318`, with the internship-period S32G deployment and startup history checked at `ab29f304` (8 June 2026) and `d1be7533` (10 July 2026). Later build-script refactoring is identified separately. The application checkout was inspected read-only.

## Contents

1. [Scope, evidence, and how to use this reference](#1-scope-evidence-and-how-to-use-this-reference)
2. [Introduction: purpose and scope of the work](#2-introduction-purpose-and-scope-of-the-work)
3. [Overview of the host organization: relevant project context](#3-overview-of-the-host-organization-relevant-project-context)
4. [Motivation](#4-motivation)
5. [Workplace challenges and problems identified](#5-workplace-challenges-and-problems-identified)
6. [Technologies, instruments, tools and applications utilized](#6-technologies-instruments-tools-and-applications-utilized)
7. [Internship tasks and responsibilities: detailed implementation](#7-internship-tasks-and-responsibilities-detailed-implementation)
8. [Organizational communication and teamwork](#8-organizational-communication-and-teamwork)
9. [Result achieved and professional skills developed](#9-result-achieved-and-professional-skills-developed)
10. [Lessons learnt and personal evaluation](#10-lessons-learnt-and-personal-evaluation)
11. [Consolidating related versions and adjacent tasks](#11-consolidating-related-versions-and-adjacent-tasks)
12. [Technical caveats and evidence boundaries](#12-technical-caveats-and-evidence-boundaries)
13. [Operational reference: defaults, commands, and troubleshooting](#13-operational-reference-defaults-commands-and-troubleshooting)
14. [Chronology, source register, and report-writing guidance](#14-chronology-source-register-and-report-writing-guidance)
15. [Glossary](#15-glossary)
16. [Embedded application configuration and signal inventory](#16-embedded-application-configuration-and-signal-inventory)

## 1. Scope, evidence, and how to use this reference

### 1.1 Task definition

Task 6 in `Internship Evaluation.docx` states:

> Migrated vehicle-function services from NVIDIA Jetson Orin to NXP S32G3 by building a Yocto Linux image with custom Ethernet, CAN, and Docker configurations, compiling C++ services on Orin using CMake, deploying binaries over SSH/SCP, and configuring systemd boot startup with a Docker-hosted KUKSA databroker.

The project purpose supplied for this draft is to **explore the capability of the S32G3 for an SDV architecture, using the applications and CAN communication setup previously associated with the Jetson Orin Nano and Raspberry Pi, and simplify the hardware and software setup**.

The evaluation records the migration outcome. This repository provides detailed implementation evidence for the Linux platform supporting that outcome. These two sources complement each other: the evaluation establishes the assigned work and reported accomplishment, while the code explains how the board environment was constructed.

### 1.2 Relationship to the existing report

`Internship_report.docx` provides an outline and writing notes rather than a completed technical account. This draft follows its principal sections: introduction, organization background, motivation, challenges, technologies, tasks, communication, results, and lessons. Its recurring instruction is to explain the reasons for decisions and how problems were approached, rather than merely enumerate tools or code changes.

Accordingly, the technical sections below connect each change to the integration problem it addressed. Reflective points are supplied as technically grounded material to adapt; private feelings, conversations, sprint estimates, and management decisions are not invented.

### 1.3 Evidence categories

| Category | Meaning in this draft | Examples |
| --- | --- | --- |
| Evaluation-recorded | Explicitly stated in the supplied internship evaluation | Orin-to-S32G3 service migration; CMake builds on Orin; SSH/SCP deployment; Docker-hosted KUKSA |
| Code-supported | Directly visible in the inspected source, configuration, recipes, or scripts | CAN timings, static IP, package selection, systemd unit, Docker daemon defaults |
| History-recorded | Found in commit history or historical project notes | 24 June migration commit; later USB ACM change; external application-repository revision |
| Engineering interpretation | An explanation of why a design is useful or what a technical constraint implies | Reducing manual bring-up; separating vehicle signals from physical transport; ABI compatibility considerations |
| Illustrative procedure | A procedure supplied for explanation or future validation, distinct from a historical run log | CAN exercises and target observation commands; actual deployment values are embedded where recovered |

An illustrative command is not a recovered deployment log. An engineering interpretation is not a measured result.

### 1.4 Coverage and remaining evidence limits

This reference combines the BSP with the adjacent application repository. The BSP supplies the image configuration, support packages, initialization scripts, and build tooling. The application supplies the actual CMake/toolchain configuration, native service targets, deployment scripts, container startup, systemd units, CAN/DBC feeder, VSS definitions, calibration data, and head-unit/K-Line orchestration. Their relevant technical behavior and values are captured below rather than left as instructions to consult the code.

A historical dependency snapshot identifies application revision `407426ad9753f551648d95bbc501b0dbb15adc1a`, with local changes recorded at that time. The inspected application HEAD is a later revision. To keep the report's chronology accurate, the June deployment and July startup assets were also inspected in Git history. The S32G toolchain and board-side runtime assets match the July milestone in the inspected comparison; September consolidates the build helper and relocates the host runtime entry point.

The external STM32 firmware/TCP adapter-sharing implementation is not present in these inspected task sources. Its established role is explained under the related-task boundary, without inventing its exact protocol or measured performance. Runtime measurements, physical wiring changes, and the exact image/container digest used during a particular demonstration are also unavailable. These are evidence limits, rather than technical explanations deferred to another file.

The evaluation lists the internship period as 2 April–28 August 2026. The current branch also contains changes dated October 2026, and the workspace contains later Android/virtualization artifacts. Those are distinguished from the main internship migration. They should not be silently presented as work completed within the evaluated period.

No board was connected, no image was rebuilt or flashed, and no live CAN or application tests were performed while preparing this reference. Results below identify whether they come from the evaluation, source, commit messages, or historical notes.

## 2. Introduction: purpose and scope of the work

### 2.1 Project purpose

The work investigated whether the NXP S32G3 could host the Linux vehicle-service environment used by an existing software-defined vehicle proof of concept. The existing project involved applications on NVIDIA Jetson Orin Nano and Raspberry Pi, vehicle communication over CAN/CAN-FD, and a signal-oriented software layer using KUKSA. The practical objective was to transfer the required vehicle functions onto an S32G3 platform while reducing the effort needed to assemble, configure, and restart the demonstration system.

The migration was therefore both an application-portability task and a platform-integration task. Copying a program to a different board would not be sufficient if Ethernet access, CAN controllers, runtime libraries, the signal broker, and boot startup were missing or inconsistent. The operating-system image had to supply the environment in which the services could run.

### 2.2 Working objectives

The work can be expressed through five linked objectives:

1. Establish a reproducible Linux image for the S32G399A-RDB3 using the NXP Yocto BSP and a local customization layer.
2. Provide Ethernet access for development, remote deployment, and communication between SDV components.
3. Establish a Linux CAN/CAN-FD environment compatible with the existing vehicle-data acquisition approach.
4. Supply Docker, KUKSA, and application dependencies needed by the vehicle-service stack.
5. Make platform preparation and the recorded application startup repeatable at boot, reducing manual demonstration setup.

These are capability and integration objectives. The available evidence does not establish quantified improvements in power consumption, throughput, latency, boot time, cost, or physical device count.

### 2.3 Suggested introduction paragraph

> One of my integration tasks was to migrate vehicle-function services from the NVIDIA Jetson Orin environment to the NXP S32G3. The purpose was to explore the S32G3 as a platform for the existing SDV proof of concept and simplify a setup that involved applications on Orin Nano and Raspberry Pi together with CAN communication hardware. I built a customized Yocto Linux environment for the S32G399A-RDB3, integrated Ethernet, CAN/CAN-FD, Docker, and application dependencies, and supported deployment of the C++ services built on Orin. The work connected application development with board bring-up, operating-system configuration, and boot-time service management.

## 3. Overview of the host organization: relevant project context

The supplied documents identify the host organization as Bosch Global Software Technologies and the position as Embedded Software Intern in the EAE context. For Task 6, the useful organizational background is the relationship between automotive feature development, a proof-of-concept SDV demonstration, and the embedded platform needed to run that demonstration.

The report notes describe a broader team context involving vehicle access and mobile-device-related functionality, while the internship work applied related ideas in an SDV proof of concept. Task 6 concerns the computing and communication platform supporting vehicle functions. It should be described at that level without implying that this migration was a released production ECU, an approved safety architecture, or a complete AUTOSAR implementation.

The technical system crosses several ownership boundaries:

- NXP provides the base board support, machine configuration, boot components, kernel integration, and firmware interfaces.
- Yocto/OpenEmbedded layers provide package recipes and the image-building framework.
- The project-specific layer selects dependencies and defines how the board is prepared at boot.
- The application project supplies vehicle-function services and data feeders.
- KUKSA provides a vehicle-signal interface between producers and consumers.
- Peripheral firmware and adapters provide access to the physical vehicle communication path where required.

This context explains why an intern working on a vehicle feature also needed to understand Linux networking, dependencies, firmware placement, deployment, and startup ordering.

## 4. Motivation

### 4.1 Why investigate the S32G3?

The project question was whether the existing service-oriented demonstration could run on the S32G3 with a manageable, repeatable platform setup. Rather than tying the vehicle functions permanently to the original development board, the migration exercised the separation between application behavior and the underlying hardware environment.

The choice also provided a way to investigate consolidation. If the vehicle-service environment, broker access, and CAN communication could be brought together on the S32G3, fewer independently configured software environments might be needed. The code supports that consolidation direction; it does not prove that every Orin or Raspberry Pi role was physically removed.

The exploration focused on Linux services and communications. It does not demonstrate migration of GPU-specific workloads, CUDA acceleration, all Raspberry Pi peripherals, or every feature running elsewhere in the SDV system.

### 4.2 Educational motivation

This task connects a computer-science background in software structure, networking, and build systems to embedded integration. The challenge is that correctness depends on several layers at once: source code, machine architecture, runtime libraries, kernel drivers, firmware, network configuration, communication hardware, and service lifecycle.

Useful reflective material for the report is the shift from asking whether an application compiles to asking whether the complete system can be reproduced, deployed, started, observed, and recovered. This is supported by the scope of the work; the author should add their own actual experience when turning it into a personal narrative.

## 5. Workplace challenges and problems identified

### 5.1 An application depends on a platform contract

Moving the vehicle-function services required more than a source-code change. The target needed a Linux userspace with the expected libraries and Python modules, reachable Ethernet, SSH access, CAN interfaces, and the broker environment. A mismatch in any of these could appear to an application developer as a service failure even though the application logic itself was unchanged.

The implementation responds by defining the platform contract in a local Yocto layer and a machine-specific package group. The package list and initialization behavior make the expected board environment explicit.

### 5.2 Similar application architecture does not imply identical hardware setup

The Raspberry Pi-style runtime approach could be reused conceptually, but S32G Ethernet interfaces, firmware requirements, serial-device names, and CAN-controller configuration differ. The CAN setup script explicitly says it mirrors the Raspberry Pi 5 profile's strategy: load the stack, inspect controllers, prefer CAN-FD, fall back to classic CAN, enable recovery, and write reference configuration.

This is reuse of an integration method. It is not evidence that the Raspberry Pi BSP, peripheral wiring, or device-tree configuration was copied unchanged.

### 5.3 Ethernet firmware and address configuration are separate dependencies

PFE Ethernet requires suitable firmware packaging, while an operational remote-development connection also requires interface state, IP addressing, routes, DNS where needed, and SSH. Treating these as separate layers makes troubleshooting more precise: an IP address cannot compensate for missing firmware or a missing driver, and a working link does not imply correct routing.

### 5.4 CAN support has several independent success conditions

The system must have a controller exposed by the kernel and device tree, a suitable transceiver and physical bus, matching bit timing, and application access through the correct transport. Installing `can-utils` supplies userspace tools; it does not itself expose a controller or establish electrical communication. Likewise, successful CAN-FD configuration does not prove that the connected network is sending valid CAN-FD frames.

### 5.5 Dependency integration was a substantial part of the migration

The custom layer includes fixes for Rust/Protobuf builds, Python scientific packages, OpenBLAS, binary FTDI libraries, package naming, and firmware-license filenames. These changes show that the difficult boundary was often between an upstream package's build assumptions and Yocto's isolated host/target build environment.

### 5.6 Boot automation needs observable readiness

The board-init service reduces repeated manual commands, but a boot service finishing does not necessarily mean Ethernet has a carrier, the broker accepts gRPC connections, or the application has reached its working state. Several hardware-init commands tolerate failures so that optional interfaces do not block the entire boot. The report should therefore distinguish automated preparation from verified application readiness.

### 5.7 Version control is part of system reproducibility

The BSP depends on several source-layer repositories and externally supplied firmware, while the application has its own repository and deployment state. The inspected checkout also has generated build configuration that differs from the versioned migration template. A known-good state therefore involves more than the top-level commit: source revisions, local changes, firmware, image packages, deployed applications, and container versions all matter.

## 6. Technologies, instruments, tools and applications utilized

| Technology or tool | Concrete role in Task 6 | Detail to retain for report writing |
| --- | --- | --- |
| NXP S32G399A-RDB3 | Target Linux platform | Yocto machine `s32g399ardb3`; target-specific bootloader, device tree, packages, and initialization |
| NVIDIA Jetson Orin / Orin Nano | Original application environment and recorded C++ build host | C++ services compiled there with CMake, then transferred to S32G3 |
| Raspberry Pi | Existing SDV/CAN setup and runtime-configuration reference | CAN script explicitly reuses the Pi 5 setup strategy |
| Yocto Project / OpenEmbedded | Builds the target operating-system image | Recipes, layers, task dependencies, target sysroots, package creation, image assembly |
| NXP Auto Linux BSP | Vendor platform foundation | `fsl-auto` distribution and `fsl-image-auto` image; README describes BSP 46 setup, while current source synchronization differs |
| Scarthgap | Declared Yocto layer compatibility series | `LAYERSERIES_COMPAT_custom = "scarthgap"` |
| BitBake | Executes recipe tasks and evaluates metadata | Image build, package integration, dependency graph, later preflight checks |
| `repo` manifests / Git | Tracks the BSP's multiple source repositories and local changes | Manifest synchronization and exact revisions are distinct from the top-level Git branch |
| `meta-custom` | Project-specific operating-system customization | Layer priority 99; recipes and appends for board support and application dependencies |
| Bash | Build orchestration and board setup | Common build command, versioned templates, runtime CAN/Ethernet/Docker/UART/SPI setup |
| systemd | Boot preparation and application startup | Board-init oneshot; `keykeeper-runtime.target`; broker/feeder oneshots; native service units with TCP prechecks and restart policies |
| Linux networking / `iproute2` | Ethernet and CAN interface configuration | Link state, static addresses, routes, CAN bit timings |
| `systemd-networkd` | Persistent static-network configuration | Build-time generated `.network` file for the selected interface |
| OpenSSH, SSH, SCP | Remote access and binary deployment | Supports iterative application deployment separately from rebuilding the complete image |
| SocketCAN | Linux network-interface API for CAN | Applications use names such as `can0`; this is distinct from serial-device access |
| CAN-FD | CAN transport with separate arbitration/data timing | Defaults of 500 kbit/s arbitration and 2 Mbit/s data, subject to controller and physical-bus support |
| `can-utils`, `libsocketcan` | CAN development and diagnosis | `candump`, `cansend`, `cangen`, `canplayer`, `canlogserver` |
| STM32 USB-to-CAN adapter / TCP broker | Related vehicle-access infrastructure from other tasks | USB framing/adapter sharing is separate from KUKSA vehicle-signal brokering |
| Docker Moby, containerd, runc | Container runtime environment | Docker-hosted KUKSA recorded by evaluation; daemon defaults and activation supported by BSP code |
| KUKSA Databroker | Vehicle-signal broker | Local recipe builds a pinned KeyKeeper fork of release 0.5.0; gRPC/VSS role |
| VSS | Vehicle Signal Specification | Semantic names/types above raw CAN; public catalog, private families, mapping rules and indexing differences embedded in Section 16 |
| gRPC / Protocol Buffers | Broker/client communication and typed messages | Python runtime packages; native Protobuf build tooling for the Rust broker |
| C++ / CMake / Ninja | Vehicle-function service implementation/build | AArch64 GNU toolchain; C++20; Cortex-A53 tuning; real service targets, build/install directories, and runtime link paths captured below |
| Python CAN/scientific libraries | Feeder and application dependency support | `python-can`, `cantools`, J1939, KUKSA client, NumPy, SciPy, expression evaluation, serial/USB support |
| PFE firmware / switching tools | S32G Ethernet support | Firmware packaging and boot-media deployment; no measured offload result established |
| UART, SPI, I2C, GPIO tools | Bring-up and peripheral diagnostics | Inventory and test tools; their presence does not prove every bus or peripheral was exercised |
| `ethtool`, `tcpdump`, `iperf3`, `strace`, journals | Observation and diagnosis | Link, network, process, and startup checks |

The image deliberately contains broad diagnostic and scientific support. It should be described as a development/PoC image with useful dependencies, rather than a demonstrated minimal production image.

## 7. Internship tasks and responsibilities: detailed implementation

### 7.1 Architecture and the simplification objective

The service architecture can be explained at three levels:

1. **Physical communication:** vehicle CAN/CAN-FD traffic, native CAN controllers or a suitable external adapter, and any associated serial/USB connection.
2. **Vehicle-data/service layer:** providers/feeders and C++ vehicle-function services, with KUKSA exposing vehicle signals.
3. **Consumers:** applications or a dashboard that read signals, subscribe to changes, and request functionality through the project's service interfaces.

The following diagram consolidates the application configuration. It captures process ownership and data flow rather than connector pin assignments.

```text
Vehicle CAN / CAN-FD network
          ^
          |  S32G native CAN / SocketCAN can0 in host configuration
          v
S32G: sdv-keykeeper-feeder container, host networking
      +-- Python DBC feeder, CAN <--> VSS mapping
      +-- private KUKSA broker, 127.0.0.1:55555
                         ^
                         | low-level signal values / actuator targets
                         v
S32G native C++ services: key_exchange, ranging, localization, KlineApp
                         ^                                  [CPD_app optional]
                         | public results / control commands
                         v
S32G: sdv-keykeeper-public-databroker container, host networking
      public KUKSA broker, 192.168.56.101:55555
                         ^
                         | gRPC / Protocol Buffers
                         v
Android head-unit dashboard (separate device)

Physical K-Line owner: either S32G KlineApp OR Orin KlineApp.
Orin fallback uses the S32G public broker; the dashboard stays on Android.

Related external-adapter option:
CAN <--> STM32 USB adapter <--> host backend / shared TCP connection
This is related infrastructure, not proof that the native S32G path needs it.

Development path:
Orin/build host: CMake + AArch64 GNU toolchain --> SSH/SCP --> S32G3 runtime

Platform provisioning path:
Yocto metadata + firmware --> target image --> board boot --> hardware-init service
```

The simplification comes from making the target environment reproducible and moving suitable application roles onto it. Native CAN offers a potential route to reduce reliance on an external bridge for suitable connections. The available evidence does not establish that an external adapter became unnecessary in every demonstration or that all device roles were consolidated.

### 7.2 Establishing the S32G399A-RDB3 Yocto profile

The migration introduces a single explicit board profile under `conf-templates/s32g399ardb3/`. The two key files have different responsibilities:

- `local.conf` selects the machine, distribution, image features, concurrency, caches, firmware root, and Docker feature/provider.
- `bblayers.conf` selects the metadata layers available to BitBake, including the NXP BSP/SDK, OpenEmbedded collections, virtualization/security layers, Rust support, and `meta-custom`.

The complete layer composition is three Poky layers (`meta`, `meta-poky`, `meta-yocto-bsp`); nine `meta-openembedded` collections (`meta-oe`, `meta-multimedia`, `meta-python`, `meta-networking`, `meta-gnome`, `meta-filesystems`, `meta-webserver`, `meta-perl`, `meta-xfce`); `meta-virtualization`, `meta-security`, `meta-freescale`, and `meta-rust-bin`; NXP `meta-alb-bsp` and `meta-alb-sdk`; and the local `meta-custom` layer. All paths are relative to the workspace through `${TOPDIR}/../sources/...`, except `${TOPDIR}/../meta-custom`. This broad metadata set supports the selected dependencies; inclusion of a layer does not install every recipe from it. The later `meta-sdv-s32g` experimental directory is not included in this migration template.

The important configuration is:

```bitbake
MACHINE ??= "s32g399ardb3"
DISTRO ?= "fsl-auto"
EXTRA_IMAGE_FEATURES ?= "debug-tweaks package-management"
BB_NUMBER_THREADS = "8"
PARALLEL_MAKE = "-j 8"
DL_DIR = "${TOPDIR}/../downloads"
SSTATE_DIR = "${TOPDIR}/../sstate-cache"
ACCEPT_FSL_EULA = "1"
NXP_FIRMWARE_LOCAL_DIR = "${TOPDIR}/../nxp-firmware"
DISTRO_FEATURES:append = " docker virtualization"
PREFERRED_PROVIDER_virtual/docker = "docker-moby"
```

`MACHINE` controls the board-specific configuration. The NXP machine definition selects the S32G399A-RDB3 platform for Trusted Firmware-A, the `s32g399ardb3_defconfig` U-Boot configuration, the `s32g399ardb3_qspi_defconfig` flash configuration, and the `freescale/s32g399a-rdb3.dtb` Linux device tree. These identifiers are important because RDB3 and EVB3 configurations are not interchangeable.

`DISTRO` selects the distribution policy above the board configuration. `fsl-auto` requires the Poky distribution configuration. Poky defaults to RPM packaging, and the project installs `rpm` and `dnf`; the platform document therefore correctly describes an RPM/dnf image. The package-management image feature retains package-management support in the target filesystem.

The thread settings provide a conservative build concurrency of eight BitBake threads and eight make jobs. They are configuration choices, not measured optimal values. The common downloads and shared-state directories let repeated builds reuse fetched sources and task outputs. Shared state speeds development but must be distinguished from the versioned source/configuration needed to reproduce a result.

The disk monitor stops new tasks as free storage/inodes approach configured thresholds and halts at more severe thresholds. For the main build/cache locations, the template uses 1 GB/100,000 inodes for `STOPTASKS` and 100 MB/1,000 inodes for `HALT`; `/tmp` has its own smaller byte thresholds. These checks reduce the chance of running a large image build until the filesystem is exhausted.

`debug-tweaks` is appropriate context for a development image. The README also describes a root login without a password. This should not be characterized as a hardened deployment configuration.

### 7.3 Separating project changes from vendor metadata

The custom layer has the collection name `custom`, priority `99`, and Scarthgap compatibility. Its file patterns discover `.bb` recipes and `.bbappend` extensions below `recipes-*` directories.

The main division of responsibility is:

```text
NXP/OpenEmbedded metadata
    bootloader, kernel, board definitions, standard package recipes
                    |
                    v
meta-custom
    additional recipes + selected overrides + runtime setup
                    |
                    v
packagegroup-s32g399ardb3-support
    required board/application packages
                    |
                    v
fsl-image-auto.bbappend
    installs package group and places PFE firmware in image outputs
```

This keeps the project integration visible as a small set of changes above the vendor BSP. Appends adapt existing recipes without duplicating their full upstream definitions. Layer priority is a recipe-selection mechanism where relevant; it does not by itself prove that every chosen setting overrides all other configuration.

The package group sets `PACKAGE_ARCH = "${MACHINE_ARCH}"` **before** inheriting `packagegroup`. The comment explains why: the class decides whether to inherit `allarch` at inheritance time. This group has architecture-dependent dependencies, so allowing it to be treated as universally architecture-independent would be misleading.

The package dependencies and image additions are qualified for `s32g399ardb3`. This confines the migration profile to the intended target instead of silently applying it to all machines.

### 7.4 Image package selection and its relationship to the application

The package group is the main record of what the S32G3 runtime was expected to provide.

| Dependency group | Explicitly selected packages | Integration purpose |
| --- | --- | --- |
| Ethernet platform support | `pfe`, `pfe-firmware`, `libfci-cli`, `sja1110`, `mdio-proxy`, `aquantia-firmware-utility` | Platform firmware, interface/switch/PHY configuration and diagnosis |
| Network setup and measurement | `iproute2`, `ethtool`, `bridge-utils`, `dhcpcd`, `dnsmasq`, `iptables`, `avahi-daemon`, `linuxptp`, `chrony`, `iperf3`, `tcpdump`, `netcat`, `curl`, `wget` | Addressing, routing, discovery, bridges, timing tools, network observation |
| CAN | `can-utils`, `libsocketcan` | Configure, send, capture, replay, and diagnose CAN traffic |
| Containers | `docker-moby`, `containerd-opencontainers`, `runc-opencontainers` | Run the containerized broker and supporting container workloads |
| Remote administration | `openssh`, `openssh-keygen`, `openssh-sshd`, `sudo`, `git` | Access, deployment, administration, source/configuration handling |
| Peripheral access | `i2c-tools`, `spitools`, `libgpiod`, `libgpiod-tools`, `libusb1`, `libftd2xx`, `minicom`, `picocom`, `setserial`, `socat`, `usbutils` | UART/SPI/I2C/GPIO/USB bring-up and compatible existing interfaces |
| Vehicle-data Python support | `python3-can`, `python3-cantools`, `python3-j1939`, `python3-kuksa-client`, `python3-py-expression-eval`, `python3-pyserial`, `python3-crcengine` | CAN access/decoding, mapping expressions, signal publishing, serial data and CRC support |
| Python communication/configuration | `python3-grpcio`, `python3-protobuf`, `python3-websockets`, `python3-requests`, `python3-pyyaml`, `python3-jsonschema`, `python3-docker` | Broker protocols, configuration handling, client/container integration |
| Scientific and utility Python support | `python3-numpy`, `python3-scipy`, `python3-matplotlib`, `python3-pillow`, `python3-tabulate`, `python3-more-itertools`, `python3-colorlog`, `python3-pip`, `python3-setuptools`, `python3-modules`, `python3` | Existing analysis, data handling, logging, and application dependencies |
| Board preparation and maintenance | `s32g399ardb3-init-scripts`, `dnf`, `rpm`, `init-nfs-boot`, `linux-qspi-tool`, `htop`, `strace`, `logrotate`, `screen`, `tmux`, `tree` | Initialization, updates, flashing/support, and troubleshooting |
| Vehicle-signal broker | `kuksa-databroker` | Yocto-built broker binary available alongside the container capability |

This dependency selection is broader than the narrow act of moving a C++ executable. Recipe descriptions connect J1939 and expression evaluation to the DBC feeder, and connect SciPy, CRC support, and FTDI access to the child-presence/radar subsystem. In Task 6 these are platform-compatibility provisions. They should not be counted as new radar-processing algorithms or new adapter firmware developed under the migration task.

The image append installs the package group and deploys PFE firmware into boot/flash image outputs. It does not package the external C++ vehicle-service project or define the recorded application-specific startup units.

### 7.5 Build and configuration workflow

The build tooling provides a single front end with default machine `s32g399ardb3` and default image `fsl-image-auto`:

```bash
./build.sh setup s32g399ardb3
./build.sh config show s32g399ardb3
./build.sh config validate s32g399ardb3
./build.sh build s32g399ardb3 fsl-image-auto
```

The setup helper checks for `sources/poky/oe-init-build-env`, invokes the NXP environment setup with the machine argument, then copies the versioned templates into `build_s32g399ardb3/conf/`. It also writes `SOURCE_THIS`, which re-enters the Poky environment for that build directory. The scripts temporarily relax unset-variable checking while sourcing vendor setup because vendor environment scripts do not necessarily follow the wrapper's strict Bash assumptions.

Other supported operations include listing the platform, showing tracked customization versions, listing custom-layer files, and reporting source-manifest projects. Configuration updates back up the old `local.conf` and `bblayers.conf` before copying the templates. This makes deliberate updates recoverable. Ordinary setup also copies the templates; it should not be described as preserving every ad hoc edit to generated configuration.

The current build operation performs these steps:

1. Run host preflight checks.
2. Prepare/update the build configuration.
3. Run metadata/dependency preflight checks.
4. Source the build environment.
5. Execute `bitbake -c cleanall fsl-image-auto`.
6. Execute `bitbake fsl-image-auto`.

The preflight stages were added in October, after the evaluated internship period. The original June wrapper already supplied setup and image-building automation. Also, cleaning the image recipe is not equivalent to deleting every dependency cache or rebuilding the entire toolchain from scratch.

### 7.6 Firmware and boot-media preparation

Two firmware concerns appear in the project: DDR initialization and PFE Ethernet support.

**DDR firmware.** The older setup helper copies `ddr_fw_ecc_off.bin`, `ddr_fw_ecc_on.bin`, and `license.txt` from an extracted NXP BSP binary package into `nxp-firmware/ddr-firmware/fsl-auto/`, and configures `NXP_FIRMWARE_LOCAL_DIR`. The relative directory matters because recipes locate the vendor inputs through their search paths rather than through application code.

The old helper and flash-package script are hard-coded for `s32g399aevb3` and BSP 46 binary-package paths. They are inherited setup infrastructure and need to be described as such. Their presence is not evidence that the RDB3 migration should use an EVB3 device tree or DDR firmware interchangeably.

**PFE Ethernet firmware.** The vendor firmware recipe expects `s32g_pfe_class.fw` and `s32g_pfe_util.fw`, installs them into the firmware directory, and deploys them for image generation. The local append adapts the license filename from the upstream expectation `license.htm` to the BSP bundle's `license.txt`, with the associated checksum and license-file declaration.

The image append also makes the classifier firmware available in boot outputs:

```bitbake
SDCARDIMAGE_BOOT_EXTRA_FILES:append:s32g399ardb3 = " pfe-firmware:s32g_pfe_class.fw"
FLASHIMAGE_EXTRA2:s32g399ardb3 = "pfe-firmware"
FLASHIMAGE_EXTRA2_FILE:s32g399ardb3 = "s32g_pfe_class.fw"
FLASHIMAGE_EXTRA2_OFFSET:s32g399ardb3 = "${FLASHIMAGE_PFE_OFFSET}"
```

The practical lesson is that firmware must be integrated into the image and boot flow at the place where it is needed. Installing Ethernet administration tools in the root filesystem does not satisfy a firmware requirement used earlier in boot.

Optional SJA1110 firmware variables are commented in the standard template. Package selection for SJA1110 support should not be reported as proof that every optional switch firmware binary was supplied and exercised.

The README describes a complete `.sdcard` image containing boot and filesystem content, with serial-console boot observation at 115200 baud, 8N1, and no handshake. The inherited flash-package helper additionally collects boot, kernel, device-tree, rootfs, and manifest outputs into an archive for its EVB3 target. These establish the provisioning workflow but do not constitute fresh evidence of an RDB3 flash performed for this draft.

### 7.7 Packaging board initialization as a systemd service

The recipe `s32g399ardb3-init-scripts` installs five main executables under `/usr/bin`: the hardware-init, CAN, UART, and SPI scripts and the system-information utility. It also installs the unit, log-file tmpfiles rule, network environment, generated network configuration, and board version/feature information. The recipe is restricted to `s32g399ardb3`, inherits `systemd`, and automatically enables the hardware-init unit.

The unit's important properties are:

```ini
[Unit]
After=local-fs.target systemd-modules-load.service
Before=multi-user.target
DefaultDependencies=false

[Service]
Type=oneshot
ExecStart=/usr/bin/s32g399ardb3-hardware-init.sh
RemainAfterExit=yes
StandardOutput=journal
StandardError=journal
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
```

The oneshot runs board preparation as the system reaches multi-user operation. `RemainAfterExit=yes` keeps the unit considered active after the initialization program exits; it does not mean the program continues running as a daemon. The 300-second value is a startup timeout, not a measured boot duration.

The main script performs the following sequence:

1. Create the log directory and read `/etc/s32g399ardb3/network.env` if present.
2. Record a startup banner and device-tree model.
3. Find the first available SSH unit among `sshd.service`, `sshd.socket`, and `ssh.service`, then attempt to enable/start it.
4. Bring up existing `pfe0`, `pfe1`, `pfe2`, and `end0` interfaces.
5. Apply the configured static address, route, and resolver entries.
6. Disable/stop selected nonessential services if installed: Bluetooth, `hciuart`, and `triggerhappy`.
7. Enable available resolver/time services: `systemd-resolved`, `chronyd`, and `chrony` variants.
8. Execute the CAN, UART, and SPI setup helpers when installed.
9. Provision Docker defaults and enable/start socket activation, or the daemon if a socket unit is absent.
10. Attempt to place root in relevant device/container groups and log completion.

Supporting multiple SSH and chrony unit names makes the script tolerant of package/service naming differences. Optional-service checks keep absent desktop or peripheral services from becoming unconditional failures.

The script writes `/var/log/s32g399ardb3-hardware-init.log`, and its systemd output also goes to the journal. The tmpfiles rule provisions the log directory/file. These are the main observation points for boot preparation.

The recipe masks `systemd-networkd-wait-online.service` by installing a link to `/dev/null`. This avoids waiting on that unit, but the hardware-init unit consequently must not be treated as a guarantee that all network-dependent applications can immediately connect to their peers.

### 7.8 Ethernet, IP addressing, and remote access

The implementation supports both the PFE-named interfaces and `end0`, bringing each up only when it exists. This accommodates differences in which Ethernet paths are available without making missing ports fatal.

The shipped runtime environment contains:

```bash
S32G_PRIMARY_IFACE="end0"
S32G_STATIC_IP="192.168.56.101/24"
S32G_STATIC_GATEWAY="192.168.56.1"
S32G_STATIC_DNS="1.1.1.1 8.8.8.8"
```

The recipe generates `/etc/systemd/network/10-s32g399ardb3-end0.network` from these defaults during installation. Its intended content is:

```ini
[Match]
Name=end0

[Network]
DHCP=no
Address=192.168.56.101/24
Gateway=192.168.56.1
DNS=1.1.1.1
DNS=8.8.8.8
```

At runtime the hardware-init script also uses `ip addr replace`, brings the selected interface up, optionally installs a default route with `ip route replace`, and writes one `nameserver` line per configured DNS server to `/etc/resolv.conf`. The `replace` operations make reapplying the same address/route more predictable than repeatedly adding duplicates.

The platform guide supplies a separate direct-PC/WSL example using `pfe0`, `192.168.50.2/24`, and empty gateway/DNS fields. This is an alternative configuration for a different connection arrangement, not the shipped default. A report should not merge the two subnets or imply both addresses are active by default.

Ethernet is relevant to more than broker traffic. It also provides the control channel for SSH login, SCP application updates, and remote diagnostics. Including OpenSSH in the image and attempting to start an available SSH unit supports a shorter edit/build/deploy cycle than reflashing for every application change.

A persistence detail matters: editing `network.env` at runtime changes what the init script reads, but the script does not regenerate the `.network` file produced at image-build time. Descriptions of persistent changes should account for both configuration locations. The source also enables resolver-service support while directly writing `resolv.conf`; the exact resolver behavior depends on the installed image's file/service arrangement.

### 7.9 CAN and CAN-FD initialization

The CAN helper is the central link between the S32G Linux image and the vehicle bus. It is written around SocketCAN interfaces exposed below `/sys/class/net/can*`.

Classic CAN carries up to eight payload bytes per data frame; CAN-FD extends that maximum to 64 bytes and permits a faster data phase when bit-rate switching is requested. This is why the script distinguishes nominal and data timings, and why its 64-byte generator example exercises an FD-specific capability rather than ordinary classic CAN traffic. The physical bus, controller, transceiver, and receiving nodes must be compatible with the selected mode.

**Configured default timings**

| Parameter | Value | Meaning |
| --- | --- | --- |
| Arbitration bitrate | `500000` bit/s | Nominal/arbitration phase timing |
| Arbitration sample point | `0.8` | Requested sampling position within the nominal bit period |
| Data bitrate | `2000000` bit/s | Faster CAN-FD data phase where supported and used |
| Data sample point | `0.8` | Requested data-phase sampling position |
| Bus-off restart | `100` ms | Driver restart delay after bus-off when supported |
| Error reporting | Enabled in setup request | Makes controller error reporting available for diagnosis |

The helper attempts to load `can`, `can-raw`, `can-bcm`, `can-gw`, `can-dev`, `slcan`, and `flexcan`. Errors are tolerated, which accommodates built-in support or optional missing modules. Loading `slcan` does not itself attach an external serial CAN adapter, and loading `flexcan` does not replace the required device-tree/controller configuration.

For every detected `can*` interface, it obtains the driver name from the sysfs driver link, or the modalias as a fallback, logs the result, brings the interface down, and first attempts:

```bash
ip link set "$iface" type can \
    bitrate 500000 sample-point 0.8 \
    dbitrate 2000000 dsample-point 0.8 \
    fd on berr-reporting on restart-ms 100
ip link set "$iface" up
```

If the CAN-FD request fails, it attempts classic CAN at 500 kbit/s with error reporting and the same restart delay. If both attempts fail, it logs the configuration failure. If no `can*` interface exists at all, the message points to device-tree configuration, kernel configuration, and transceiver power as investigation areas.

The fallback is a compatibility mechanism. It should not be described as equivalent success for an application that actually requires CAN-FD payloads or data-phase behavior. It also responds to configuration acceptance/failure, rather than proving that a live bus is electrically healthy.

The script's own reference notes say native FlexCAN controllers are expected for `can0`/`can1`, and that LLCE CAN is not enabled without additional kernel/firmware changes. This is the intended baseline, not a captured device inventory. The presence of other S32G communication capabilities is not evidence that the migration used them.

The helper writes `/etc/can/interfaces` as a human-readable runtime reference, including timings and useful commands. This file is not consumed by a demonstrated independent network manager; the helper's `ip` commands perform the actual configuration.

The code also attempts permissions on `/dev/can*` and creates `/dev/can_primary` and `/dev/can_secondary` links. Normal SocketCAN access uses network interfaces such as `can0`, rather than these character-device paths. The aliases therefore should not be presented as the application's established CAN API, and they can be dangling links where `/dev/can0` and `/dev/can1` do not exist.

### 7.10 CAN-to-signal integration and the role of the feeder

The application code supplies both directions of the CAN-to-VSS bridge. This is important because the feeder is not only a passive logger: it can encode requested vehicle values into outgoing CAN frames.

```text
Receive: CAN frame --> DBC decode --> mapping/filter/transform --> private VSS value
Transmit: private VSS actuator target --> inverse mapping --> DBC encode --> CAN frame
Service: private low-level data <--> C++ vehicle function <--> public results/commands
```

**Configuration resolution.** The container starts `python3 dbcfeeder.py` in `/app`. The feeder searches for configuration at `/config/dbc_feeder.ini`, `/etc/dbc_feeder.ini`, and then `config/dbc_feeder.ini`; the image includes the last location. Its INI selects `server_type=kuksa_databroker`, enables both `dbc2val=True` and `val2dbc=True`, uses `PK_BB_CAN.dbc`, and disables J1939 by default. `j1939` is an available alternative, not the selected baseline protocol.

The significant overrides are:

| Setting | Resolution in application code | S32G container configuration |
| --- | --- | --- |
| Broker host/port | `KUKSA_ADDRESS` / `KUKSA_PORT`, otherwise INI | Passed as private broker address/port, normally `127.0.0.1:55555` |
| CAN interface | `--canport`, then `CAN_PORT`, then INI | Host defaults supply `can0`; standalone board helper defaults to `can1` |
| DBC source | `--dbcfile`, then `DBC_FILE`, then INI | `PK_BB_CAN.dbc` |
| Mapping source | `--mapping`, then `MAPPING_FILE`, then INI | INI: `mapping/vss_5.0/vss_dbc_internal.json` |
| Default signal values | CLI, then `DBC_DEFAULT_FILE`, then INI | `dbc_default_values.json` |
| Broker schema | Used by the broker start command, not by the feeder's mapping resolver | `VSS_FILE=/app/mapping/vss_5.0/vss_dbc_private.json` |
| FD receive/transmit bus mode | Feeder invokes `start(..., can_fd=True)` | FD enabled in the Python SocketCAN bus configuration |

`VSS_FILE` and `MAPPING_FILE` are different settings. The startup script supplies the former to the broker but does not automatically supply the latter to the mapper. The schema variants have an indexing difference documented in Section 16; therefore identical file purpose must not be mistaken for identical contents.

**Receive implementation.** The mapper builds a whitelist of relevant CAN IDs from the DBC/mapping. The reader opens `python-can` with `interface="socketcan"`, the selected channel, whitelist filters, and FD support. It decodes messages with `cantools`, allows truncated payloads, and handles ordinary and container-message forms. Numeric values outside the DBC signal minimum/maximum are discarded. Each mapped signal is checked against its configured time condition; eligible observations enter a queue carrying DBC name, VSS path, raw value, and reception time.

The receiver waits for broker connectivity, checks that required datapoints exist, then collects up to 200 queued observations per processing batch. It applies mapping-table or mathematical transforms and optional on-change filtering, then submits the eligible values as a batch through the KUKSA client. A missing required datapoint causes the feeder to stop rather than silently inventing a new signal definition. The configured `interval_ms` values, often 1 ms in the private schema, are eligibility limits in the mapper; they are not measured delivery intervals or hard scheduling guarantees. The code's message counter uses a fixed batch-size term, so its printed count should not be treated as an exact measurement of transmitted observations for partial batches.

**Transmit implementation.** A separate asynchronous subscription consumes `actuator_target` updates for VSS-to-DBC entries. Updated values are transformed and cached. The feeder finds all affected DBC messages, obtains the full signal-value dictionary, encodes the payload, selects its payload length, and sends it through another SocketCAN client. Defaults supply fields in a frame that have no fresh mapped value. Ordinary `value` observations and `actuator_target` commands are distinct fields; changing one does not inherently request the behavior associated with the other.

`CANClient.send()` sets `is_fd=True` and chooses a standard or extended identifier according to whether the ID exceeds `0x7FF`. It does not explicitly set `bitrate_switch=True`. The existence of 2 Mbit/s data timing therefore does not prove that this sender requests BRS on every FD frame. This is a source-level distinction, not a measured performance result.

**C++ interface to this bridge.** `msg::SetMessageToCan()` uses `SetMultipleSignalAPI_v1()`, which writes `FIELD_ACTUATOR_TARGET`; `FeedVehicleAPI()` uses the feed API, which writes `FIELD_VALUE`. The inspected CAN-stack `CanIf_Transmit()` also uses the feed/value form. These interfaces must be described accurately: the explicit actuator-target path is what the Python feeder subscribes to for transmission, while a value-based test/transport path needs its corresponding integration. Current code alone does not prove that every historical transport variant used identical field semantics.

The private schema has 567 leaf entries, 555 with CAN-to-VSS mappings and 555 with VSS-to-CAN mappings. The public schema has 20 leaf entries and no direct DBC mappings. Public updates and commands are handled by the vehicle services. Section 16 embeds the full public catalog and consolidates the private families and diagnostic-frame layout, so this distinction can be explained without opening the JSON or DBC files.

### 7.11 Docker runtime integration

The Yocto profile enables `docker` and `virtualization`, chooses `docker-moby` as the virtual Docker provider, and installs Docker Moby, containerd, and runc. The NXP kernel recipe conditionally appends `docker.config` when the Docker distribution feature is present. In the inspected vendor metadata this fragment enables container-related support including memory/cgroup options, virtual Ethernet, bridge netfilter, connection tracking, NAT, and iptables components.

This connects package selection to kernel support. Installing the Docker command alone would not establish the complete runtime environment.

The Docker append sets automatic systemd enablement for the package. At boot the hardware-init script checks for `docker.service`, writes `/etc/docker/daemon.json` only if it is absent, and enables/starts `docker.socket` where available. If no socket unit exists, it enables/starts the daemon service directly.

The generated defaults are:

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "max-concurrent-downloads": 3,
  "max-concurrent-uploads": 3,
  "default-runtime": "runc"
}
```

The log limits rotate the JSON logs managed under these defaults, with three files and a 10 MB size setting. They do not place a 30 MB cap on all system logs or total container storage. The concurrency settings limit simultaneous image-transfer operations. Preserving an existing daemon file avoids overwriting local choices on every boot.

Socket activation allows the daemon to start when a Docker client first needs it. An inactive daemon service before a first request is therefore not necessarily an error if the socket is active. The system-information utility itself invokes `docker ps`, which can cause such a first request.

These BSP changes provision Docker. Application-side launchers then create the public/private containers using the image, address bindings, insecure API configuration and startup checks detailed in Sections 7.12 and 7.16.

### 7.12 KUKSA: containerized deployment and Yocto-built package

The application deploys two brokers with different roles, using one container image, and the BSP additionally offers a directly packaged broker binary.

| Runtime instance | Container/image | Endpoint in the installed S32G profile | Data definition and role |
| --- | --- | --- | --- |
| Public broker | Container `sdv-keykeeper-public-databroker`, image `sdv-keykeeper-feeder:latest` | `192.168.56.101:55555` | `/app/mapping/vss_5.0/vss_dbc_public.json`; service results, dashboard commands and status |
| Private broker plus feeder | Container `sdv-keykeeper-feeder`, same image | `127.0.0.1:55555` | `/app/mapping/vss_5.0/vss_dbc_private.json`; low-level CAN-backed values, with Python feeder in the same container |

Both use host networking. Their default TCP port can be the same because they bind different local addresses. Binding the public broker to `0.0.0.0` with the same port would need to account for the private listener; it is not equivalent to the explicitly bound installed configuration. Here, “public/private” means application role and address exposure, not separate physical networks or an implemented access-control policy.

The public launcher overrides the image's normal command:

```bash
docker run -d --name sdv-keykeeper-public-databroker \
    --net=host --restart unless-stopped sdv-keykeeper-feeder:latest \
    databroker --insecure \
    --vss /app/mapping/vss_5.0/vss_dbc_public.json \
    --address=192.168.56.101 --port=55555
```

The private launcher uses `--net=host --privileged --restart unless-stopped`, optionally exposes `/dev/net/tun` if present, and supplies `VDB_ADDRESS`, `VDB_PORT`, matching `KUKSA_ADDRESS`/`KUKSA_PORT`, `START_DATABROKER=true`, `VSS_FILE`, `CAN_PORT`, and `LOG_LEVEL`. Its default command starts the broker in the background, waits two seconds, then executes the Python feeder in the foreground. SocketCAN interfaces are visible through the host network namespace; they are not passed as `/dev/can0` character devices. The scripts request privileged operation for this PoC rather than specifying a minimal capability set.

Both launchers remove an existing container of the same name before recreating it when the launcher itself is invoked. Normal host `--run` uses `systemctl start` and avoids restarting an already active unit. Docker operations have a configurable 120-second timeout when `timeout` is installed. `--insecure` is explicit, and the feeder INI sets `tls=False` with no active token path; describe the demonstrated API configuration accordingly.

**Container construction.** `Dockerfile.Feeder` has Python 3.10 slim Bookworm builder/runtime stages. The builder installs `cantools==39.4.5`, `kuksa_client==0.4.3`, `py_expression_eval==0.3.14`, `j1939`, and `pyserial` into a temporary prefix. Runtime installs CA certificates and `iproute2`, copies that prefix, the feeder, DBC/configuration/mappings, common/start scripts, and a prebuilt broker from `_builds/databroker/release/databroker` to `/usr/local/bin/databroker`. A `feederuser` account is created, but its `USER` directive is commented; the image runs as root by default. The container's isolated Debian userspace is separate from the Yocto host userspace, although it shares the host kernel and network namespace.

The image build therefore requires a suitable broker binary before Docker packaging. The native Rust build path is `cargo build --bins --release --target-dir <project>/_builds/databroker`; its output must match the ARM64 runtime image. The selected feeder-image build requests `linux/arm64`. The existing `latest` tag is not an immutable record of the image used at a particular demonstration; no digest was recovered.

**BSP package:** The custom layer also supplies a recipe that builds the KeyKeeper KUKSA fork at release 0.5.0. It pins:

```text
Repository: https://github.com/KeyKeeperPK/kuksa-databroker
Branch: release/0.5.0
Revision: 30e5c13abc496d0b39aaa6c25acebb088b9902e3
Installed executable: /usr/bin/databroker
Runtime dependency explicitly declared: libssl
```

The recipe describes the broker as a gRPC service for vehicle data points/signals arranged using COVESA VSS. It inherits Cargo support, includes an explicit Rust-crate dependency list, and restricts the workspace build to the `databroker` package.

The BSP recipe installs only its native executable and does not itself install an application startup unit or VSS tree. The application-side systemd units and container configuration supply the deployment described above. The application `Databroker` submodule is also checked out cleanly at `30e5c13abc496d0b39aaa6c25acebb088b9902e3`, and its package manifest reports version 0.5.0. Thus both source-build paths reference the same broker source revision in the inspected state. The container copies its executable from the application Rust build; a matching source pin still does not establish the digest or exact binary contents of an earlier demonstration container.

For the report, describe one signal-broker integration with two application roles and an additional native-package option. The configured public/private pair is intentional; it is distinct from the unrelated TCP broker used to share a physical adapter connection.

### 7.13 Rust, Protobuf, and fetch integration for the broker

The broker build required several targeted adaptations:

1. **Native Protobuf compiler:** `protobuf-native` is a build dependency. `PROTOC` points to the native staging `protoc`, and `PROTOC_INCLUDE` points to the native include directory. Code generators run on the build host even though their output is used in target software.
2. **Explicit crate inputs:** `kuksa-databroker-crates.inc` records crate fetch inputs for the Yocto build. This places dependencies under the build system's fetch model rather than relying on unrecorded developer-machine state.
3. **Packaging owns stripping:** The recipe changes `strip = true` to `strip = false` in the Cargo release configuration. This leaves binary stripping/debug-symbol handling to Yocto's package tasks instead of allowing an upstream build to strip the executable prematurely.
4. **Host versus target compiler selection:** A `protobuf-src`/Rust-autotools path could infer an incorrect host tuple from Yocto's compiler-wrapper name. The recipe exports `CC_<normalized RUST_BUILD_SYS>`, `CXX_<...>`, and `AR_<...>` from `BUILD_CC`, `BUILD_CXX`, and `BUILD_AR`, plus `HOST_CC`, `HOST_CXX`, and `HOST_AR`, so the native part uses the build-machine tools.
5. **Crate mirror workaround:** The template records that the crates.io API download endpoint returned HTTP 403 in the development environment. A `MIRRORS` rule redirects matching crate requests to the corresponding `static.crates.io` payload location. This is an environment-specific fetch adaptation, not a general claim that crates.io was unavailable everywhere.

These are examples of distinguishing the machine that executes a tool from the machine that will execute the resulting software. That distinction is central to embedded image builds.

### 7.14 Scientific Python and related compatibility work

The custom layer supplies pinned recipes for dependencies not adequately available in the selected BSP setup:

| Recipe | Version | Application relationship recorded by recipe |
| --- | --- | --- |
| `python3-crcengine` | `0.4.0.post1` | CRC generation/verification for the child-presence/radar service |
| `python3-j1939` | `2.0.12` | J1939 support above python-can for the DBC feeder |
| `python3-kuksa-client` | `0.4.3` | gRPC client for the feeder and child-presence service |
| `python3-py-expression-eval` | `0.3.14` | Signal-mapping expressions |
| `python3-scipy` | `1.11.1` | Scientific/signal-processing functions, including filters |
| `libftd2xx` | `1.4.34` | ARM64 direct USB support for an FT4222H USB-to-SPI radar interface |

**SciPy build.** The recipe uses `python_mesonpy` and depends on target/native NumPy, native Cython, pybind11, and OpenBLAS. A local `pyproject.toml` patch relaxes upper bounds on meson-python, Cython, pybind11, and wheel to accept the tools available in the Yocto environment. It removes Pythran from the build requirements and passes `-Duse-pythran=false`, because that optional dependency is absent from the selected layers.

The recipe adds `numpy-include-dir` to the target Meson cross file, pointing at NumPy staged in the target sysroot. This prevents a cross-build from discovering host NumPy and deriving numerical-library paths from the wrong installation.

**OpenBLAS adaptation.** The layer adds the recipe-local Fortran option `-fallow-argument-mismatch` for the legacy LAPACK sources bundled with OpenBLAS 0.2.18, whose argument mismatches are rejected by newer gfortran behavior. It also installs an `openblas.pc` pkg-config file so dependent builds can obtain the correct include/library flags. The exception is local to the package rather than weakening every compiler invocation.

**FTDI binary library.** The D2XX recipe accepts only `aarch64-.*` hosts, verifies the archive checksum, installs the versioned shared library and development artifacts/headers, and accounts for a vendor binary that is already stripped. Its comments describe pre-seeding the archive into the downloads cache when the vendor endpoint's Cloudflare protection interferes. This is support for an existing USB-to-SPI path; it is not the STM32 USB-to-CAN protocol implementation.

**Package naming compatibility.** The libgpiod append supplies `RPROVIDES:${PN} += "libgpiod2"` because the BSP's runtime package naming and a generated dependency could differ. This resolves a package-provider name mismatch without pretending a different library implementation was introduced.

**Pinned OpenDDS source.** The OpenDDS append pins revision `58d1c0ca1c74986507773d50cce88fa1c8afb435` and branch `branch-DDS-3.14`, matching the BSP's 3.14.1 recipe, to avoid parse-time network access from `AUTOREV`. This is a build-reproducibility measure; the append alone does not show that the migrated application used DDS.

### 7.15 Building C++ services on Orin and deploying to S32G3

The evaluation records CMake compilation on Orin and SSH/SCP deployment to S32G3. The companion application identifies the exact build configuration and deployment set. The June/July deployment script performs the configure/build/install sequence directly; the September refactor delegates it to `build_all.sh --s32g`. This is the same deployment purpose with a reorganized host build entry point.

There are two separate builds:

- **Platform build:** Yocto constructs the S32G-targeted operating-system image from a configured BSP and package recipes.
- **Application build:** CMake/Ninja uses the selected GNU AArch64 toolchain and installed host development packages to build service executables for deployment to S32G3.

**Toolchain configuration.** `CrossCompile/s32g3_toolchain.cmake` sets `CMAKE_SYSTEM_NAME=Linux`, `CMAKE_SYSTEM_PROCESSOR=aarch64`, and the `aarch64-linux-gnu` compiler/binutils prefix. C and C++ use `aarch64-linux-gnu-gcc` and `aarch64-linux-gnu-g++`; linker, archiver, symbol, object-copy, object-dump, ranlib, and strip tools use the same prefix. C/C++ flags are `-fPIC -march=armv8-a+crc -mtune=cortex-a53`. The application requires C++20. The root project adds installed RPATH `$ORIGIN/../lib` and enables use of linked library paths in the install RPATH.

The file does not set a board-specific `CMAKE_SYSROOT`. Program lookup uses `NEVER` for root-path restriction, while library/include/package lookup uses `BOTH`, allowing host/multiarch search locations. Despite its optimistic introductory comment about shared AArch64 ABI, this does **not** guarantee arbitrary host-library compatibility with the Yocto target. Correct architecture, loader, glibc/C++ symbol requirements, OpenSSL/gRPC libraries, and instruction support must still agree. On an AArch64 Orin host this is a target-oriented toolchain configuration for another AArch64 board; it is not evidence that the Yocto SDK provided the application compiler or dependencies.

**Build dependencies and generated code.** The host checks for CMake, Ninja, `protoc`, `grpc_cpp_plugin`, and the AArch64 C/C++ compilers; deployment additionally requires SSH/SCP. Protobuf and gRPC generators must come from the same directory/package set. Generated headers are inspected for modern `grpcpp/ports_def.inc` requirements to catch an installed-header mismatch. The default API selection is `GRPC_KUKSA_VAL_VERSION=1`; the generator accepts 1, 2, or `databroker`, but the inspected generated-library CMake lists source files for VAL v1/v2. Generator acceptance alone does not establish a working build for every API choice.

The generator reads `CDS/Proto/ProtoFiles/kuksa/val/v1` for the default and writes Protobuf classes and gRPC stubs under `CDS/Proto/GenData/gRPC_cpp/`. `grpc_generated_files` and `kuksa_client_api` are static position-independent libraries linked into service dependency graphs. Native generation tools execute on the build host; the generated C++ is compiled for the application target.

Package discovery requires Protobuf, gRPC with reflection, Boost.System, nlohmann JSON, OpenSSL, and Abseil. For AArch64, the inspected package logic specifies `/usr/lib/aarch64-linux-gnu/libcrypto.so` and `libssl.so` with `/usr/include/openssl`; this is another reason to preserve the build host's compatible development-package state. It does not rebuild every dependency from source automatically. Release options include `-O3`, function/data sections and link garbage collection; Debug adds `-O0 -g3 -ggdb`. Ccache is used if available, and mold/lld linker selection is probed.

The internship-period configure/build/install sequence is reproduced below. Run it from the application checkout with `PROJECT_ROOT` set to that checkout and the desired endpoint variables set; these are recorded script operations rather than invented service names:

```bash
cmake -S "$PROJECT_ROOT" -B "$PROJECT_ROOT/_builds/s32g3_services" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$PROJECT_ROOT/CrossCompile/s32g3_toolchain.cmake" \
    -DCMAKE_BUILD_TYPE=Release -DUI_BUILD=OFF -DBUILD_CODE=ON \
    -DBUILD_DOCS=OFF -DBUILD_DATABROKER=OFF \
    -DDATABROKER_ADDR_PUBLIC="${VDB_ADDRESS_PUBLIC}:${VDB_PORT_PUBLIC}" \
    -DDATABROKER_ADDR_PRIVATE="${VDB_ADDRESS_PRIVATE}:${VDB_PORT_PRIVATE}"
cmake --build "$PROJECT_ROOT/_builds/s32g3_services" -j "$(nproc)"
cmake --install "$PROJECT_ROOT/_builds/s32g3_services" \
    --prefix "$PROJECT_ROOT/dist/s32g3_services"
```

The current equivalent is `./build_all.sh --s32g --release`. The common helper additionally passes `SINGLE_BUILD=OFF`, `UI_SOCKET_BUILD=OFF`, and an explicit API version. A service build does not build the Rust broker because `BUILD_DATABROKER=OFF`; the feeder-container prerequisite is a separate build.

**Actual deployment inventory.** The default binary set is `key_exchange`, `ranging`, `localization`, and `KlineApp`; `--with-cpd` adds `CPD_app`. CMake builds additional targets in the selected service graph, but only this list is copied by the S32G service deployment script. Files are staged under `dist/s32g3_services/bin` and `lib`, and deployed to:

```text
/home/pk_sdv/keykeeper_s32g_exec/
  bin/            key_exchange, ranging, localization, KlineApp; optional CPD_app
  lib/            shared libraries copied from dist/s32g3_services/lib
  config/         localization calibration JSON files
  script/         board-side launch, stop, wait, container and install helpers
  systemd/        eight service units and keykeeper-runtime.target
  docker_images/  transferred feeder image archive during deployment
  CPD_python/     optional Python radar runtime
  logs/           legacy launcher logs/PID files
```

The deployment script creates the directories, attempts to stop previous legacy processes, then uploads each binary to a hidden temporary filename such as `.key_exchange.new.<host-pid>`. A remote `mv -f` places it at the final path and `chmod +x` sets executable permission. This reduces partial exposure of an individual file during SCP; it is not a transaction across the complete deployment or a rollback mechanism. Missing binaries are logged as skipped, not fatal. Shared libraries are copied separately, localization files come from `CDS/Services/Localization/config/calib_json/`, and all board-side helper scripts are copied. Optional CPD deployment also copies the Python runtime and `requirements-services.txt`.

The CMake install rules include key-exchange and ranging signal JSON under `etc/key_exchange` and `etc/ranging`. The service deployment script does not copy this `dist/.../etc` tree and the systemd units do not pass `--signal_config`; those services use their compiled default signal paths in that startup mode. The application supports signal-file overrides, but the existence of an install rule is not proof the file reached the board.

Host deployment output is captured in `_logs/deploy/deploy_services_to_s32g3_<timestamp>.log`, with an error trap recording the failing command and line. The current script calls the unified build before transfer; the July version embeds its own build step. The legacy stop helper and `pkill` fallback do not establish that all systemd restart supervision was stopped, because the explicit systemd-stop block is commented in the inspected script. Preserve this limitation when describing update robustness.

Separating application deployment from the image build makes iteration practical: a service binary can be updated over Ethernet while the board retains the prepared OS environment. This is an explanation of the method's value, not a measured deployment-time reduction.

### 7.16 Application startup and dependency ordering

There are two startup layers: the Yocto-packaged `s32g399ardb3-hardware-init.service` prepares the platform, and the application installs `keykeeper-runtime.target` plus eight units. The application runtime assets exist at the 10 July internship milestone, whose commit message records the first working S32G3 autostart with the head unit.

The application installer copies the units into `/etc/systemd/system/`, runs `systemctl daemon-reload`, writes `/etc/keykeeper-s32g.env`, and enables `keykeeper-runtime.target` for `multi-user.target`. It enables or disables K-Line and CPD according to the selected ownership/feature flags. These are external application deployment steps, rather than additional files installed by the BSP's board-init recipe.

| Unit | Type and lifecycle | Concrete dependencies and action |
| --- | --- | --- |
| `keykeeper-runtime.target` | Boot target | Requires public broker and feeder; wants CAN, key exchange, ranging, localization; ordered after network-online, Docker and brokers |
| `keykeeper-can.service` | oneshot, remain active | After network-online; before feeder; runs `configure_can_native.sh setup --interface ${CAN_PORT}` |
| `keykeeper-public-databroker.service` | oneshot, remain active | Requires Docker, wants network-online; invokes public launcher; stop removes container; startup/stop limits 300/120 s |
| `keykeeper-feeder.service` | oneshot, remain active | Requires Docker; wants CAN and runs after it; invokes feeder/private broker launcher; stop removes feeder; limits 300/120 s |
| `keykeeper-key-exchange.service` | simple, `Restart=on-failure`, delay 2 s | Requires and runs after both broker units; TCP precheck; executes `bin/key_exchange` |
| `keykeeper-ranging.service` | same native policy | Same broker dependencies/precheck; executes `bin/ranging` |
| `keykeeper-localization.service` | same native policy | Same broker dependencies/precheck; executes `bin/localization` with config and geometry |
| `keykeeper-kline.service` | same native policy; selectively enabled | Executes `bin/KlineApp`; enabled for S32G ownership and disabled/stopped for Orin ownership |
| `keykeeper-cpd.service` | same native policy; optional | Checks that `bin/CPD_app` exists; executes only that C++ application, not the Python radar process |

Every native service reads `/etc/keykeeper-s32g.env`, uses working directory `/home/pk_sdv/keykeeper_s32g_exec`, and sets `LD_LIBRARY_PATH=/home/pk_sdv/keykeeper_s32g_exec/lib:/usr/local/lib`. Key exchange, ranging, K-Line and CPD receive `--addr_public <host:port>` and `--addr_private <host:port>`. Localization additionally receives `--config .../config/${CONFIG_FILE} --height ${HEIGHT} --width ${WIDTH}`. Section 16 reproduces the installed environment values and their precedence.

The actual readiness sequence is:

```text
board boot / filesystem / kernel modules
  --> platform preparation and application network/Docker dependencies
  --> keykeeper-can + public broker + private broker/feeder launchers
  --> native ExecStartPre: wait for public TCP, then private TCP
  --> native executable: shared Service::Run connection/init/start lifecycle
  --> vehicle-function logic and public signal updates
  --> Android dashboard client
```

`wait_for_databrokers.sh` attempts a one-second Bash `/dev/tcp/<host>/<port>` connection, then sleeps/retries. Each endpoint has a default counter limit of 30 iterations; the public endpoint is checked before the private endpoint. It is a TCP reachability gate, not a gRPC health/schema check. Because attempts and sleeps each take time, the configured number should not be described as a precise measured wall-clock deadline.

The native base `Service::Run()` then checks the public broker using the application's KUKSA client. On an error it waits 50 seconds before retrying; once connected it calls `Init()` and `OnStart()` and waits on its stop condition. This is distinct from systemd's two-second process-restart delay. The common code does not independently check the private broker in the same connection-check method; the pre-start script supplies the initial dual-endpoint reachability check.

Docker applies `unless-stopped` to both containers, while systemd restarts failed native processes. Broker/feeder units themselves are oneshots representing a successful launch operation, not continuous container-health monitors. CAN is a `Wants` dependency of the feeder, so its dependency strength is weaker than Docker's `Requires`. Native prechecks do not prove usable CAN traffic.

Enabling/installing the target does not start it immediately; the install helper prints a separate start command. Host `--run` starts the base units explicitly and starts selected optional services. Omitting `--with-cpd` from a later run does not itself stop an already active CPD unit; the installation path handles enabling/disabling according to its feature setting. Also, stopping a target is not automatically equivalent to stopping every wanted unit without reverse lifecycle links; the install helper's `stop` action explicitly names all runtime units. This is why the full-stop command in Section 13 uses that helper.

### 7.17 UART, SPI, and general board diagnostics

These helpers are supporting work for a usable embedded development environment, rather than the primary service-migration result.

**UART:** The helper scans `/dev/ttyLF*`, `/dev/ttyS*`, `/dev/ttyAMA*`, and `/dev/serial*`, sets detected devices to 115200 baud, 8 data bits, no parity, one stop bit, raw mode, no echo, and no hardware flow control where accepted, and creates `/dev/uart0...N` convenience links. It writes `/etc/uart/interfaces`, records `/etc/s32g399ardb3/uart-devices`, and generates `uart-test`, which sends a timestamped test line and reads from the selected device. Enumeration-based aliases can vary with discovered devices; they are not guaranteed permanent hardware identities.

**SPI:** The helper scans existing `/dev/spidev*` nodes, adjusts permissions, and creates aliases of the form `/dev/spiB_C` for `/dev/spidevB.C`. It writes `/etc/spi/interfaces` and an inventory under `/etc/s32g399ardb3/spi-devices`. It generates `spi-test`, which sends `AA 55 FF 00` through `spi-pipe` when available, and `spi-speed-test`, which requests rates from 100 kHz to 20 MHz using the tooling. A successful configuration request is not a measured signal-integrity limit, throughput benchmark, or peripheral response test. The scripts operate on nodes already exposed by the kernel; they do not create a missing SPI controller/device-tree description.

**System information:** `s32g399ardb3-system-info` reports hostname, time/uptime, kernel, device-tree model, memory, interface state/addresses, Ethernet link properties, CAN details, Docker status/container count, peripheral-node counts, storage, and selected systemd units. It gives a useful first snapshot for remote troubleshooting. Several values are parsed heuristically; full `ip -details` and service logs remain the stronger evidence when the summary reports `unknown`.

### 7.18 Later maintenance: USB CDC ACM and build preflight

These changes are retained here for completeness but are dated after the evaluation's internship end.

**5 October 2026 — USB ACM:** A machine-specific kernel append adds `usb-acm.cfg` through `DELTA_KERNEL_DEFCONFIG`. The fragment enables `CONFIG_USB=y`, `CONFIG_TTY=y`, and `CONFIG_USB_ACM=y`. This supports USB CDC ACM serial devices such as a compatible external microcontroller interface. It does not itself implement adapter framing, attach SLCAN, create a native SocketCAN controller, or prove CAN-FD operation through a custom USB protocol.

**7 October 2026 — preflight:** A Python checker and Bash entry point were added to fail earlier on host/BSP setup problems. Host checks cover baseline tools, compiler versions, Python modules, locales, environment contamination, filesystem behavior, storage, source-layer presence, and native C/C++ compile/link/run probes. It also records facts useful for comparing host changes across upgrades.

The metadata stage runs `bitbake -e <image>` to inspect effective configuration/sanity, checks the requested machine and relevant directories, and runs `bitbake -n <image>` for the dependency/task graph. `--fetch` optionally runs `bitbake --runall=fetch`; it is not the default. JSON reports and comparisons record changes; `--strict` turns warnings into failure status. Exit codes are 0 for pass, 1 for check failure/strict warnings, and 2 for argument errors.

The 100 GiB free-disk and 8 GiB RAM notices are planning thresholds, not established minimum requirements for the image. Preflight does not install packages, validate firmware correctness, guarantee recipe compilation, or prove board operation. It is useful later maintenance context and should not replace evidence about the June migration.

### 7.19 Migrated service roles and preserved interfaces

The migration preserves separate executables rather than turning all vehicle functions into one board-specific program. Their common broker-address command-line contract allows the same service logic to connect to the S32G runtime without embedding every deployment choice into the implementation.

| Executable | Role visible in application source | Dependencies relevant to moving it |
| --- | --- | --- |
| `key_exchange` | Handles the key-exchange service/state machine; publishes `KeyExchangeStatusAnchor` and `KeyExchangeAnchorIdx`; uses private diagnostic request/response signal families for anchors | Common service/client libraries, crypto/OpenSSL, UDS/CAN stack, thread pool, signal configuration |
| `ranging` | Controls ranging state, sends UWB/time-sync/key-related messages through the private broker, publishes distances for anchors 2–5 and ranging status through the public broker | Common service/client, message/data interface, CAN stack, thread pool, signal configuration; TimeSync sources are part of its target |
| `localization` | Consumes ranging/distance/status inputs, runs selected localization behavior, publishes zone/proximity and issues door/light/welcome requests | Calibration JSON, common service/client, message/data interface, Kalman/filter support, thread pool |
| `KlineApp` | Consumes public vehicle-control requests and manages the physical K-Line interface, including door/light actions and status | USB/serial device access, K-Line and UART libraries, common service/client, message/data interface |
| `CPD_app` | Optional C++ application connected to public/private brokers for the CPD feature | Common service/client and UART/data support; distinct from the optional Python radar-processing program and the separately built `cpd` target |

These feature descriptions establish what was moved, not a claim that their algorithms were newly written under Task 6. Cryptography belongs primarily to Task 1, adapter firmware to Task 2, platform compatibility to Task 3, K-Line firmware to Task 4, and radar algorithms to Task 7.

The common `Service` class stores the public/private addresses and supplies connection checking, initialization/start callbacks, and a stop condition. Derived services implement the feature logic. SDK components such as the KUKSA client, messages, thread pool, CAN stack and data interface are shared rather than duplicated in each deployment script. CMake links most of these internal libraries statically; the deployed `lib` directory accommodates shared libraries such as `libcryptography.so` and any additional installed runtime dependencies.

**Localization data.** The deployed default file is `config/car_config.json`. Its recorded values are `RANGE_THRESHOLD=200.0`, `ANGLE_THRESHOLD=135.0`, `PI=3.14159265358979323846`, `WIDTH=180`, `HEIGHT=260`, `ANCHOR_COUNT=4`, `ZONECOUNT=5`, `LOCALIZE_TASK_CYCLE=10`, `FREQ_GET_DISTANCE_CNT=4`, `ERROR_DISTANCE_VALUE=65521`, `FREQ_FILLTER_KALMA=19`, `Q=50`, `P=1000`, and `R=10000`.

The main program loads selected numeric values from the JSON, then applies command-line `--height` and `--width` overrides. The installed service passes `HEIGHT=195.0` and `WIDTH=90.0` by default, so those runtime values take precedence over the file's 260/180 geometry in that launch mode. The inspected main asks for the spelling `FREG_FILLTER_KALMA`, whereas the JSON contains `FREQ_FILLTER_KALMA`; it also requests several optional keys absent from this file. Its lookup lambda uses zero when a requested key is missing. These facts should be retained rather than describing every JSON field as necessarily applied. No physical unit for every calibration number is established by this task's migration configuration, so do not invent one.

**Signal configuration files.** Key exchange exposes two public status/index paths and private request/response chunk paths for anchors 2–5; its `can_mapping` selects `can0` and request/response IDs `0x702/0x722`, `0x703/0x723`, `0x704/0x724`, `0x705/0x725`. Ranging's file defines its public status and four distance paths plus private anchor-2 request/response chunks. Both entry points accept `--signal_config`; the standard installed units omit that argument and use the default path definitions. Section 16 retains the actual path families and byte-layout relationship.

### 7.20 Container deployment, ownership switching, and client startup

**Feeder image transfer.** The host feeder-deployment script builds `sdv-keykeeper-feeder:latest` with the native-Docker path targeting `linux/arm64`, saves it as `sdv-keykeeper-feeder.tar`, compresses it with gzip, and copies it to the board's `docker_images/` directory. The remote sequence stops/removes the old feeder container and image, prunes unused image state, uncompresses the archive, and calls `docker load`. It prints a sentinel `IMAGE_LOAD_OK` or `IMAGE_LOAD_FAILED`; the host captures output in `docker_load_s32g3.log` and requires the success sentinel before proceeding. The transferred tar is removed after the load attempt. This is a concrete mechanism for moving a prebuilt container to the board without requiring the board to build the image or pull it from a registry.

The script starts the private feeder with address `127.0.0.1`, the configured private port, CAN interface and log level. Its final `docker ps -a` check establishes that a container with the expected name exists; it does not prove the process is healthy or that frames are passing. The public launcher subsequently reuses the same image with the broker command override.

**Installation orchestration.** `run_all.sh --s32g --deploy` dispatches service deployment, feeder-image deployment, then autostart installation. `--with-cpd` propagates optional CPD deployment/enabling. `install_s32g3_autostart.sh` transfers the runtime scripts, units and native CAN configurator, checks the required scripts are executable, and invokes the board installer with explicit environment values. Merely changing host defaults after installation does not rewrite the existing `/etc/keykeeper-s32g.env` until an installation/configuration step applies them.

**K-Line ownership.** The runtime supports `--kline-host s32g` and `--kline-host orin`, plus `--switch-kline` to change only this ownership. The S32G path stops any local Orin `KlineApp`, then unmasks/enables/starts `keykeeper-kline.service`. The Orin path disables/stops the remote unit, attempts a remote `pkill`, and refuses to proceed unless no remote `KlineApp` remains. It waits for the S32G public TCP endpoint, stops an existing local instance, finds a native Orin executable, and launches it with the S32G public endpoint. Its private-address argument defaults to that same public endpoint because S32G loopback is not remotely reachable. An explicit `KLINE_DATABROKER_ADDR_PRIVATE` can override this choice.

Orin fallback logs and PID state are `_logs/kline_orin.log` and `_logs/kline_orin.pid`. Optional `KLINE_RUN_WITH_SUDO=true` uses `sudo -n` with the required library path. This choice reflects physical interface ownership: moving other services does not require pretending the K-Line cable/device has moved. The default K-Line SDK device is `/dev/ttyACM0` at 115200 baud, with configured retry and flow delays of 300 ms and 50 ms. Protocol-byte sequences belong to Task 4 rather than being a new Task 6 result.

**Android client.** The dashboard remains on the Android head unit. The documented example compiles its remote endpoint using `VDB_ADDRESS_PUBLIC=192.168.56.101 ./build_all.sh --head-unit-lan --release`. Runtime `--head-unit --adb-target 192.168.56.240:5555` waits for the public broker, connects ADB where the target is a network serial, checks `pidof com.neoslusion.keykeeperdashboard`, and launches it through Android's launcher category only when it is not already running. This helper does not rewrite an installed APK's compiled broker address. The ADB address/port is an example client-control endpoint, separate from KUKSA port 55555.

**Logs.** `--debug` combines remote `journalctl -f -u 'keykeeper-*'`, logs from both named containers, optional local Orin K-Line output, and dashboard `adb logcat --pid=<dashboard-pid>`. `--logs` opens separate `gnome-terminal` windows for individual units and sources. The ADB follower reacquires a changed dashboard PID after restart. This provides an observation path across all machines involved in the selected demonstration configuration.

### 7.21 Relationship between board-level and application-level CAN setup

The image helper scans all available `can*` controllers, prefers FD, has a classic fallback, and requests error reporting/bus-off restart. The application installs a separate `configure_can_native.sh` used by `keykeeper-can.service`. It configures only the selected interface and explicitly requests 500 kbit/s nominal, 2 Mbit/s data and sample points 0.8/0.8 with `fd on`. Unlike the image helper, this path uses `set -e`, has no classic fallback, and does not explicitly include the image helper's error-reporting or restart options. These are related startup layers with different behavior, not interchangeable descriptions of one script.

The application's configurator checks root privileges and `ip`; if `cansend`/`candump` are missing it attempts Debian `apt-get` installation. The intended Yocto image already supplies `can-utils` through its package group and uses RPM/dnf, so that fallback is not a demonstrated Yocto package-installation method. The script's `loopback` command records a local `candump`, transmits `7FF#DEADBEEFCAFEBABE`, and searches the capture. It does not itself enable controller internal-loopback mode; a passing capture is not independent proof of physical transmission to a second node.

Both startup paths should be discussed as configuration and diagnostic mechanisms. Evidence for actual external CAN-FD communication remains a separate acceptance stage. The inspected feeder explicitly opens an FD-capable bus and sends FD frames, so a silent fallback to classic CAN at the board level would not by itself satisfy this application configuration.

## 8. Organizational communication and teamwork

### 8.1 What this task demonstrates about integration responsibilities

The migration connects board support, application development, peripheral access, and demonstration deployment. A useful teamwork discussion should explain the information exchanged at these boundaries:

| Boundary | Information required for successful integration | Why it matters |
| --- | --- | --- |
| Application to platform | Executable architecture, library requirements, Python modules, configuration paths, broker API expectations | An image can boot successfully while still lacking an application dependency |
| Platform to hardware setup | Board variant, Ethernet interface, CAN channel, timing, transceiver/adapter path, power and cabling | Software configuration must refer to the physically connected interface |
| Build to deployment | Known-good source state, exact executable/configuration set, installation paths, ownership, startup method | Prevents a successful developer build from being mistaken for a reproducible target deployment |
| Broker to consumers | Signal definitions, endpoint/security configuration, API/protocol version, startup and reconnect expectations | A running container is insufficient if clients use incompatible configuration |
| Development to demonstration | Image version, application snapshot, container version, startup instructions, diagnostic evidence | Repeated demonstrations depend on a stable whole-system configuration |

These are integration contracts implied by the technical work, not evidence of particular meetings or assigned team ownership.

### 8.2 Evidence-based discussion for the report

The existing report notes mention agile/sprint communication, progress reporting, and responsibility for maintaining the SDV demonstration. Task 6 offers concrete technical examples for that discussion: agreeing on a target board profile, making dependencies explicit, separating OS-image changes from application deployment, and explaining whether a failure belongs to the physical CAN connection, Linux setup, broker, or service.

The source does not record sprint ceremonies, estimates, demo dates, reviewer feedback, or communication channels. These details should be supplied from the author's actual experience. A suitable technical lesson is that progress can be reported by observable milestones—image builds, board boots, interface appears, frames pass, broker accepts a client, service behaves correctly—instead of the broad statement that the port is “almost done.”

Avoid implying that this PoC followed a particular ASPICE process or safety approval solely because those subjects appear in the report outline. The source supports an integration workflow; process-compliance claims need separate evidence.

## 9. Result achieved and professional skills developed

### 9.1 Results with their supporting evidence

| Result | Evidence available | Appropriate level of claim |
| --- | --- | --- |
| Vehicle-function services migrated from Orin to S32G3 | Task 6 in the evaluation | Report the migration as an evaluated accomplishment |
| Dedicated S32G399A-RDB3 image profile | Versioned machine templates, custom layer, image append, package group | Describe the concrete platform configuration and how it is built |
| Buildable migration milestone | 24 June commit message explicitly says “buildable,” with the major customization files introduced together | Identify a recorded build milestone; do not invent an associated benchmark or attach nonexistent raw logs |
| Ethernet and SSH preparation | Network environment, generated networkd configuration, interface/SSH startup code | Explain implemented addressing and remote-deployment support |
| CAN/CAN-FD setup | Module loading, controller discovery, explicit timings, fallback and restart logic | Explain the runtime configuration capability; actual frame exchange needs target evidence |
| Docker runtime prepared | Feature/provider selection, runtime packages, kernel support path, daemon defaults and activation | Report provision of the container environment |
| Docker-hosted KUKSA used with boot startup | Evaluation plus actual public/private launchers and application units; 10 July working-autostart milestone | Describe the two broker roles, image, explicit binds, TCP gates and native restart policies |
| C++ build/deployment workflow | Evaluation plus AArch64 toolchain, CMake targets, June/July deployment scripts and later unified helper | Explain actual executable names, compiler flags, installed/deployed paths and source-defined dependencies |
| Feeder/radar-related dependency support | Custom Python, scientific-library, USB-library recipes and package selection | Present as runtime compatibility support under Task 6 |
| Board diagnostics and repeatable preparation | Packaged init scripts, logs, system-information utility | Explain how this supports troubleshooting and repeated setup |
| Simplification of the platform setup | Consolidated image profile and boot preparation; stated project purpose | Describe the concrete software simplification and consolidation direction |
| Quantified hardware/performance benefit | No before/after measurements or full hardware inventory in the examined material | Leave unquantified; do not claim a measured reduction |

### 9.2 What “simplified setup” means concretely

The strongest supported simplification is **software provisioning and bring-up**:

- Required board and application packages are selected in one machine-specific group rather than left as an undocumented list of manual installations.
- Ethernet addressing and boot preparation are defined in versioned files.
- CAN setup is repeated through a helper that scans available controllers and applies a consistent policy.
- Docker defaults and activation are part of the target setup.
- A standard entry point prepares and builds the image; configuration backups and templates help recover a known configuration.
- SSH/SCP allows application iteration without rebuilding the entire image for every executable update.
- A single application runtime target starts the brokers and native services; explicit K-Line ownership avoids two hosts competing for the same physical interface.
- The same feeder image supplies both broker roles, and an image archive transfers it to the board without a target-side build.
- The diagnostic utility collects the main platform observations in one place.

Hardware simplification is the stated motivation and a potential consequence of moving suitable roles and native CAN access onto S32G3. The final report can explain that objective, but should not state a specific number of removed computers, adapters, cables, or power supplies from this evidence alone.

### 9.3 Technical and professional skills supported by the work

| Skill | Concrete supporting example | Report discussion |
| --- | --- | --- |
| Embedded Linux integration | Target-specific packages, firmware, systemd, interfaces | Learning to reason across the application/OS/hardware boundary |
| Build-system engineering | Yocto recipes, appends, native/target tools, Cargo/Meson integration | Treating dependencies and tool execution contexts as part of implementation |
| Application portability | CMake build on one board and deployment to another | Separating API-level portability from architecture and binary compatibility |
| Automotive communications | CAN/CAN-FD timings, SocketCAN tools, feeder dependencies | Connecting bus data to higher-level service interfaces |
| Linux networking | Static IP, routes, DNS, PFE firmware, remote access | Diagnosing link, address, route, service, and application layers separately |
| Service lifecycle management | Board-init unit, Docker activation, startup sequence | Designing repeatable boot preparation and understanding readiness limits |
| Reproducibility | Source revisions, templates, checksums, package pins | Recording the system state needed to reproduce a working demonstration |
| Troubleshooting | Driver discovery, link inspection, logs, peripheral inventories | Converting a vague “system does not work” into testable subsystem checks |
| Scope management | Separating migration support from radar, adapter, and Android feature development | Explaining contribution boundaries without counting shared infrastructure repeatedly |
| Technical communication | Explicit dependency and configuration contracts | Communicating what changed, what was verified, and what remains uncertain |

## 10. Lessons learnt and personal evaluation

### 10.1 A working service is the product of several compatible layers

Task 6 shows why embedded development cannot be evaluated only at the source-code level. The C++ service may compile while the target lacks a compatible runtime library, the broker may run while clients point to the wrong address, or CAN tools may exist while no controller is exposed. A useful personal reflection is the development of a habit of checking these layers independently and joining the evidence into a complete system explanation.

### 10.2 Reuse should preserve the method while adapting the assumptions

The CAN helper explicitly reuses the Raspberry Pi runtime strategy. That is a good example of reuse at the right abstraction: the sequence of discovering controllers, configuring timing, and recording state remains valuable, while the board-specific interface names, firmware, and drivers must be adapted. Copying a working setup from another board is a starting point for analysis, not proof of compatibility.

### 10.3 Automation reduces manual variation but needs meaningful success checks

Packaging initialization makes repeated bring-up easier. However, the source tolerates many individual errors and can log completion even if an optional component failed. The lesson is to pair automation with checks that match the intended result: a visible network interface, valid link state, CAN frames, a broker request, and application behavior. A green systemd status for a oneshot is one observation among several.

### 10.4 Reproducibility includes external and generated state

The project uses a top-level repository, several BSP source repositories, vendor firmware, generated build configuration, an external application repository, and container/runtime state. The historical dependency snapshot even records dirty repositories. A revision list is useful, but a dirty checkout requires the changes themselves to be preserved if the state is to be reproduced exactly.

The current source/template divergence is also instructive: the versioned migration profile can be correct while a generated build directory still reflects another setup. For the report, the broader lesson is to identify which configuration actually produced a result and preserve that system snapshot deliberately.

### 10.5 Broad compatibility and minimum footprint are different stages

The migration image intentionally provides many libraries and diagnostic tools to support existing applications. That reduces dependency friction during exploration. It also means the delivered configuration is not evidence of a minimal filesystem or optimized boot. Dependency pruning, package-size measurement, and production hardening would require a later, separately validated effort.

### 10.6 Architectural abstraction helps future platform changes

The separation between CAN transport, decoded vehicle signals, KUKSA access, and higher-level services provides a useful way to reason about portability. Hardware access can change while consumers continue to use a signal-level contract, provided the actual protocol and data model remain compatible. The task illustrates that principle but does not establish that every service was entirely hardware-independent.

### 10.7 Keep personal evaluation specific

When adapting this draft, connect a lesson to an event the author actually experienced: a missing runtime dependency, an incorrect interface assumption, a successful boot after a firmware change, a deployment that exposed an ABI mismatch, or the preparation of a demonstration. The code supplies credible technical contexts, but it does not prove that every possible failure occurred. Avoid turning hypothetical troubleshooting examples into autobiographical claims.

## 11. Consolidating related versions and adjacent tasks

### 11.1 Group related variants by purpose

Use one main narrative for **vehicle-bus access and sharing**, then explain the layers or experimental variants within it. This avoids treating each STM32/STM-broker naming variant as an unrelated feature while preserving the technical distinctions that matter.

| Component or variant | Common purpose | Distinct responsibility | How to discuss under Task 6 |
| --- | --- | --- | --- |
| STM32 USB-to-CAN firmware variants | Connect the host to the vehicle bus | USB CDC and CAN/CAN-FD bridging; SLCAN/custom binary protocol according to Task 2 | Existing communication infrastructure that the new platform may need to support |
| Host adapter backend | Make adapter data usable by applications | Serial/protocol decoding and connection handling | Required software compatibility when retaining the external adapter path; exact backend absent here |
| STM TCP broker variants | Share one adapter connection between applications | Own the physical connection and relay traffic to clients | Part of the same access/sharing workstream, rather than another vehicle-signal broker |
| Native S32G SocketCAN path | Connect the host to the vehicle bus | Kernel-exposed CAN interfaces with Linux bit-timing configuration | Platform-native communication option implemented by the board setup |
| KUKSA Databroker in Docker or as a Yocto package | Expose vehicle data through a signal-oriented API | Brokers semantic vehicle data over gRPC | One signal-broker capability with different packaging/deployment forms |

STM32 firmware and a TCP broker can serve the same overall integration goal while occupying different layers. They should be consolidated by purpose, not incorrectly described as identical programs. KUKSA performs a different abstraction role from sharing an adapter's raw traffic.

The current BSP does not contain two inspectable STM application versions to compare line by line. Therefore, no particular variant is claimed to be faster, more stable, or the final chosen implementation.

### 11.2 Boundaries with other evaluation tasks

| Related task | Relevant connection | Keep the detailed contribution there |
| --- | --- | --- |
| Task 2: STM32 USB-to-CAN FD adapter and TCP broker | Provides an existing CAN-access route and shared-connection infrastructure | Firmware framing, Flash settings, protocol commands, broker implementation |
| Task 3: Cross-platform SDV compatibility | Overlaps with feeders, service interfaces, deployment, and platform adaptation | WebSocket/gRPC coexistence, localization and key-exchange changes unless directly evidenced for this migration |
| Task 4: K-line diagnostics | May share USB/serial host infrastructure | KWP, COBS, CRC framing and diagnostic firmware implementation |
| Task 5: Android dashboard | A possible consumer of the vehicle-service/broker architecture | Qt/NDK/CMake Android packaging and APK deployment |
| Task 7: Radar child-presence processing | Explains SciPy, CRC and FTDI dependency requirements | CIR processing, filters, transforms, CFAR and detection algorithms |

Task 6 should remain the account of moving and preparing the execution platform. Refer to the other tasks for the feature-specific algorithms and peripheral implementations, instead of counting their development again as separate S32G3 migration features.

### 11.3 Virtualization and Android continuation

Other branches and remaining workspace artifacts concern Xen, AAOS/Android guests, virtual devices, and later SDV experiments. Historical notes include a proposed architecture that keeps C++/KUKSA services as a backend and explores Android/VHAL integration. These notes are design material and must not be treated as proof that such an adapter was implemented.

The report outline itself mentions subsequent work in virtualization. Task 6 can conclude that the Linux platform provided a useful foundation for later exploration. Avoid claiming that Android boot, VHAL integration, VM isolation, SOME/IP, or a completed virtualized architecture was an outcome of the base migration unless separately documented.

## 12. Technical caveats and evidence boundaries

This section preserves implementation nuances that could otherwise become inaccurate statements in a later report. These are observations from inspection, not a record that each issue was encountered or repaired during the internship.

### 12.1 CAN/UART override propagation

`network.env` contains `S32G_CAN_*` and `S32G_UART_BAUD` assignments. The hardware-init shell sources the file, but then launches the CAN/UART scripts as separate processes. The supplied assignments are not exported, and the child scripts do not source the environment file themselves.

In the normal clean service environment, changing only those unexported values will therefore not propagate them to the helpers; the helpers use their own defaults unless the variables are exported through another mechanism. The shipped values happen to match the helper defaults. Static networking is different because it is applied in the same parent shell that sourced the file.

A small shell-only check during preparation of this draft confirmed the process-inheritance principle: an unexported parent `S32G_CAN_BITRATE=123456` still resulted in the child expression `${S32G_CAN_BITRATE:-500000}` resolving to `500000`. No target interface was changed. This documents the limitation without claiming a fix was made.

### 12.2 Generated configuration and the checked-out template differ

The inspected `build_s32g399ardb3/conf/bblayers.conf` does not list `meta-custom`, while the versioned migration template does. Its `local.conf` also contains generated settings such as 32 BitBake threads and 24 make jobs, rather than the template's eight/eight settings. Consequently, that existing generated directory must not be cited as proof that an image currently contains the custom migration packages.

The report's technical description is based on the versioned migration profile and its main June commit. Rebuilding from that profile would require ensuring the intended templates/layers are actually active. The draft preparation did not overwrite this generated directory.

### 12.3 BSP release and board-variant ambiguity

The README and inherited firmware scripts describe BSP 46 and EVB3-related examples. The versioned migration target is RDB3. Meanwhile, the current `sources/meta-alb` checkout is revision `c26a81021f4f56d1b4d861efc20b820d4f843778`, whose commit message identifies a BSP 48.0 release-candidate update. The top-level migration baseline references `ff4d84b23d5887aaff3a18043e4322e9ee3fa7ab` instead.

Therefore avoid asserting that every artifact in this workspace belongs to one release or one board variant. Keep the concrete RDB3 identifiers in Section 7.2 and describe the README's BSP 46 instructions as the documented setup lineage.

### 12.4 Completion messages are weaker than end-to-end checks

The hardware-init script frequently uses `|| true` or suppresses command errors, and it logs actions after attempting them. That is useful for boot tolerance, but a message such as “enabled and started” can describe an attempted action rather than independently verified service readiness. The scripts do not establish a strict all-or-nothing startup transaction.

Likewise, the CAN helper's final completion log can appear after a failed per-interface configuration. Status, logs, and an actual communication check need to be interpreted together.

### 12.5 CAN-FD detection and fallback limitations

The helper's `supports_can_fd` function checks textual `ip -details` output for `fd`, `dbitrate`, or `dberr`. This is a useful heuristic, not an exhaustive validation of controller capability or live traffic mode. Controller acceptance of an `ip link` configuration and valid data exchange are separate observations.

The classic-CAN fallback request does not explicitly include `fd off`. Do not describe the source as a fully verified mode-reset procedure for every prior interface state. The clear implemented behavior is an attempted FD configuration followed by a reduced classic-CAN request if that fails.

### 12.6 Development-oriented access and startup scope

The image enables development convenience features and scripts attempt broad peripheral permissions. The reported work is a PoC integration, not evidence of a reviewed access-control policy or production hardening. This is a scope distinction relevant to an accurate internship report, not an additional task performed in this draft.

The board-init unit performs platform preparation. The separate recovered application units add dual-broker TCP checks and `Restart=on-failure` with a two-second delay for native services. Neither TCP reachability nor a successful container-launch oneshot is a full vehicle-function health check. These distinct validation levels should remain separate in the report.

### 12.7 No performance or full-capability characterization

No inspected evidence quantifies bus load, dropped frames, end-to-end latency, CPU/memory use under the vehicle-service workload, power, boot time, or maximum stable SPI rate. Package presence does not demonstrate use of every feature, including PTP synchronization, DDS, switching offloads, LLCE, or accelerated processing.

The defensible outcome is exploration and migration of a usable Linux service platform, with the evaluated application outcome. Claims about real-time guarantees, safety qualification, production readiness, or complete S32G3 capability exploration would exceed the evidence.

## 13. Operational reference: defaults, commands, and troubleshooting

### 13.1 Consolidated configuration reference

| Item | Recorded value or location |
| --- | --- |
| Target machine | `s32g399ardb3` |
| Distribution / image | `fsl-auto` / `fsl-image-auto` |
| Custom layer / compatibility | `meta-custom` / `scarthgap` |
| Main package group | `packagegroup-s32g399ardb3-support` |
| Template directory | `conf-templates/s32g399ardb3/` |
| Intended build directory | `build_s32g399ardb3/` |
| Build caches | `downloads/` and `sstate-cache/` relative to workspace root |
| Firmware root | `nxp-firmware/` |
| Versioned build parallelism | Eight BitBake threads; `make -j 8` |
| Runtime environment | `/etc/s32g399ardb3/network.env` |
| Shipped primary Ethernet | `end0`, `192.168.56.101/24` |
| Shipped gateway | `192.168.56.1` |
| Shipped DNS entries | `1.1.1.1`, `8.8.8.8` |
| Alternative guide example | `pfe0`, `192.168.50.2/24`, no gateway/DNS |
| CAN defaults | 500,000 bit/s nominal; 2,000,000 bit/s FD data; sample points 0.8/0.8; restart 100 ms |
| UART defaults | 115200 baud, 8N1, no hardware flow control |
| Board-init unit | `s32g399ardb3-hardware-init.service` |
| Main runtime log | `/var/log/s32g399ardb3-hardware-init.log` |
| Networkd output | `/etc/systemd/network/10-s32g399ardb3-<interface>.network` |
| Human-readable bus references | `/etc/can/interfaces`, `/etc/uart/interfaces`, `/etc/spi/interfaces` |
| Board inventories/version | `/etc/s32g399ardb3/uart-devices`, `spi-devices`, `version` |
| Diagnostic entry point | `s32g399ardb3-system-info` |
| Docker defaults | `/etc/docker/daemon.json`; socket activation preferred |
| Directly packaged KUKSA binary | `/usr/bin/databroker`, recipe version 0.5.0 |
| Application public/private broker image | `sdv-keykeeper-feeder:latest`; actual flags and roles in Section 7.12; demonstration digest unknown |
| Application runtime/configuration | `keykeeper-runtime.target`; `/etc/keykeeper-s32g.env` |
| Application deployment root | `/home/pk_sdv/keykeeper_s32g_exec` |
| Application public/private endpoints | `192.168.56.101:55555` / `127.0.0.1:55555` in the installed profile |

### 13.2 Build workflow reference

These commands document supported tooling. They were not executed as an image build during draft preparation. Setup/update can overwrite generated configuration, so this is a procedural reference rather than a record of a non-mutating check.

```bash
# June migration workflow:
./build.sh platform list
./build.sh setup s32g399ardb3
./build.sh config show s32g399ardb3
./build.sh config validate s32g399ardb3
./build.sh build s32g399ardb3 fsl-image-auto

# Configuration maintenance:
./build.sh config backup s32g399ardb3
./build.sh config update s32g399ardb3
./build.sh versions manifest

# Later October preflight additions:
./build.sh preflight --host-only
./build.sh preflight s32g399ardb3 fsl-image-auto
./build.sh preflight s32g399ardb3 fsl-image-auto --fetch
./build.sh preflight --report /tmp/s32g-preflight.json
```

For the image, the intended deployment output directory is `build_s32g399ardb3/tmp/deploy/images/s32g399ardb3/`. Exact filenames and kernel/rootfs versions should come from the image built from the selected effective metadata, rather than being inferred from EVB3 examples or later Android artifacts.

### 13.3 Target observation commands

The following are useful checks for explaining a reproducible validation procedure. They are not historical test results:

```bash
# Board identity, storage, and the collected summary:
uname -a
tr -d '\0' </proc/device-tree/model
df -h
s32g399ardb3-system-info

# Startup and logs:
systemctl status s32g399ardb3-hardware-init.service --no-pager
journalctl -u s32g399ardb3-hardware-init.service -b --no-pager
cat /var/log/s32g399ardb3-hardware-init.log

# Ethernet/addressing:
ip -br link
ip -br addr
ip route
ethtool end0
ethtool pfe0

# CAN controller state and counters:
ip -details -statistics link show can0
ip -details link show type can
candump can0

# Container runtime and deployed broker:
systemctl status docker.socket docker.service --no-pager
docker info
docker ps -a
docker logs sdv-keykeeper-public-databroker
docker logs sdv-keykeeper-feeder

# Actual application target and units:
systemctl status keykeeper-runtime.target --no-pager
systemctl list-dependencies keykeeper-runtime.target
systemctl status keykeeper-ranging.service --no-pager
journalctl -u keykeeper-ranging.service -b --no-pager
cat /etc/keykeeper-s32g.env
```

Interface names must match the deployed physical arrangement. Container and application unit names above are recovered project names. `docker info` and other client requests can activate the daemon. Observation commands do not replace a vehicle-function acceptance check.

The application-side operational sequence, run from its checkout on Orin/the build host, is:

```bash
# Current build/deploy entry point; S32G3_IP is root@192.168.56.101 in defaults.env:
./build_all.sh --s32g --release
./run_all.sh --s32g --deploy --kline-host s32g
./run_all.sh --s32g --run --kline-host s32g

# Select optional CPD during deployment/run when its hardware is available:
./run_all.sh --s32g --deploy --with-cpd --kline-host s32g

# Keep other services on S32G and use the physically attached Orin K-Line:
./run_all.sh --s32g --switch-kline --kline-host orin

# Launch the already configured Android dashboard and collect all log sources:
./run_all.sh --s32g --run --kline-host orin --head-unit --logs \
    --adb-target 192.168.56.240:5555

# Explicitly stop all application units through the installed board helper:
ssh root@192.168.56.101 \
    /home/pk_sdv/keykeeper_s32g_exec/script/install_systemd.sh stop
```

At the July milestone the host runtime entry point was `./run_s32g3.sh` with the same relevant runtime flags. September relocated it beneath `build_environment/scripts/run/` and exposed it through `run_all.sh --s32g`. These procedures reproduce source-defined operations; they are not a claim that this draft preparation deployed or stopped anything.

### 13.4 CAN exercise examples from the installed reference

The helper records examples for a controlled test bus:

```bash
# Classic CAN example:
cansend can0 123#DEADBEEF

# CAN-FD example; flag 1 requests bit-rate switching:
cansend can0 123##1DEADBEEF

# Capture traffic:
candump can0

# Generate 64-byte CAN-FD test frames at a requested 10 ms gap:
cangen can0 -g 10 -f -D i -L 64
```

The last generator example selects CAN-FD framing; it does not explicitly add the `-b` bit-rate-switch flag. Therefore the presence of a configured 2 Mbit/s data timing should not be mistaken for proof that every generated FD frame used that faster phase.

These are transmitting commands to use when intentionally exercising the appropriate demonstration/test network. They were not run while preparing this document. Useful recorded evidence from such a test would include interface configuration, physical connection, sent/received frame logs, error counters, and the application-level effect.

### 13.5 Troubleshooting map

| Symptom | First layer to examine | Reasoning and relevant evidence |
| --- | --- | --- |
| Board does not reach Linux | Board/boot/firmware | Confirm actual RDB3 image/DTB, DDR inputs, boot medium, serial output; do not start with application code |
| Ethernet interface absent | Driver/device tree/firmware | Compare expected interface names with `ip link`, kernel output, and firmware placement |
| Interface exists but SSH unreachable | Physical link and IP path, then SSH | Inspect carrier with `ethtool`, subnet/address/routes with `ip`, and actual installed SSH unit |
| Direct-PC setup loses connectivity | Configuration mismatch | Do not combine the shipped `192.168.56.*` defaults with the guide's separate `192.168.50.*` example |
| Address changes do not remain consistent | Runtime and networkd configuration | Check both `network.env` and the generated `.network` file |
| No `can0` or `can1` | Controller exposure | Check kernel/device tree, driver, transceiver setup; installed CAN tools cannot create the hardware interface |
| CAN-FD attempt falls back | Driver/timing support | Inspect full interface capabilities and setup logs; fallback may not meet an FD-dependent application's needs |
| CAN enters error or bus-off state | Physical bus and timing | Compare nominal/data timings, sample points, termination, transceiver power, and error counters; restart is recovery, not a wiring fix |
| Changed CAN/UART environment value has no effect | Process environment | The child helpers do not automatically inherit unexported assignments from the parent script |
| STM32 appears as serial but no CAN data | Adapter/backend path | CDC ACM supplies a serial interface, not the adapter protocol or SocketCAN attachment |
| Multiple applications compete for adapter access | Connection ownership | The related TCP broker's role is to share the adapter connection; its implementation is outside this BSP |
| Docker daemon initially inactive | Activation state | Check `docker.socket` and make a client request before treating the inactive daemon as failure |
| Docker works but clients cannot reach broker | Container/API configuration | Public binds board IP:55555, private binds loopback:55555; inspect both named containers and the installed environment |
| Feeder reports undefined datapoints | Mapping/schema agreement | `MAPPING_FILE` differs from `VSS_FILE`; internal frame indices 0–7 differ from private schema indices 1–8 |
| Public/private broker fails to bind | Address/port collision | Both use host networking; a wildcard public bind can collide with the loopback listener on port 55555 |
| Native broker exists but container behavior differs | Deployment selection/version | Distinguish the Yocto-built executable from the container used by the deployment |
| Binary fails with loader/library error | ABI/dependencies | Inspect architecture and dynamic dependencies; copying from Orin does not guarantee target library compatibility |
| Build fails fetching crates or FTDI archive | Fetch inputs/network/cache | Inspect mirror rule, checksums, archive cache and vendor download behavior before changing application code |
| Scientific package cross-build finds host paths | Build sysroot | Check Meson target NumPy path and native/target dependencies |
| Unit shows active but feature unavailable | Readiness/application | Inspect service/broker/CAN evidence beyond the board-init oneshot state |

### 13.6 A complete validation chain for report evidence

To describe the migration as a tested system, distinguish these milestones:

1. **Metadata:** the intended layers and machine resolve, and package dependencies are available.
2. **Image:** recipes compile/package and the image is assembled, with its manifest retained.
3. **Boot:** the selected image reaches Linux on the identified target board.
4. **Connectivity:** Ethernet configuration and SSH access work in the demonstration arrangement.
5. **Bus:** CAN/CAN-FD frames are exchanged on the intended hardware path with documented timings.
6. **Broker:** the actual KUKSA deployment accepts the required client operation using the selected data model.
7. **Application:** the deployed C++ services exhibit the intended vehicle-function behavior.
8. **Repeatability:** a reboot restores the required preparation and startup without undocumented interventions.

The evaluation supports the overall migration accomplishment. This draft supplies implementation detail for interpreting those stages, but does not invent missing logs for them. The later preflight test suite covers checker behavior such as error propagation and fetch opt-in; it is not a substitute for these board/application milestones.

## 14. Chronology, source register, and report-writing guidance

### 14.1 Chronology and attribution

| Date / revision | Recorded change | Relevance and attribution |
| --- | --- | --- |
| 29 November 2025, `cdef57d` | Initial NXP meta-layout/setup | Inherited BSP foundation predating the internship |
| 19 December 2025, `57ca781` | BSP 46 setup and firmware helper | Inherited setup lineage, not a new Task 6 contribution |
| 25 May 2026, `b911c70` | Firmware/setup and flash-package changes | Existing team infrastructure; do not assume every file was authored by the intern |
| 8 June 2026, application `ab29f304` | Deploy services and feeder to S32G3 | CMake/toolchain, transfer and application-integration evidence in the companion repository |
| 24 June 2026, `d28d2e6` | “buildable commit - similar setup to rasp bringup with additional python and kuksa packages” | Main directly relevant milestone: templates, custom layer, package group, initialization, broker/dependencies, build/configuration tools |
| 25–26 June notes; 26 June `328881b` on another branch | First buildable virtualization-oriented setup and dependency snapshot | Adjacent experimental continuation; notes are secondary evidence and may describe reported results rather than raw logs |
| 3 July 2026, application `9e800f6e`; 7 July `2a1be420` | Feeder integration and initial autostart work | Intermediate application runtime milestones |
| 10 July 2026, application `d1be7533` | First working S32G3 autostart with head unit | Internship-period evidence for runtime units, ownership switching, client startup and diagnostics |
| 28 August 2026 | Evaluation internship end | Boundary for attributing work to the evaluated period |
| 12 September 2026, application `3e5b4f36` | Build/entry-point cleanup and documentation | Later shared build helper and relocated host runtime path; same integration purpose |
| 5 October 2026, `5168d04` | USB ACM kernel support | Later maintenance; identify separately |
| 7 October 2026, `dd94c4f` | Build preflight and associated tests/docs | Later maintenance; current checked-out branch head |
| October–November workspace/other branches | Android/Xen artifacts and SDV experiments | Follow-on material, outside the core Task 6 migration account |

The main June commit adds the project customizations above an existing NXP integration. A fair contribution statement is “I configured and extended the existing BSP for the migrated service environment,” followed by the specific integration work. Avoid implying personal authorship of NXP's BSP, all inherited firmware scripts, or third-party libraries.

### 14.2 Source register

The substantive information from these sources is already captured above. Paths are retained for provenance and optional later verification; the draft does not depend on the reader following them to understand Task 6.

| ID | Source | Information captured in this draft |
| --- | --- | --- |
| E1 | [Internship Evaluation.docx](<Internship Evaluation.docx>) | Task 6 definition, evaluated migration outcome, related-task boundaries, internship dates |
| E2 | [Internship_report.docx](Internship_report.docx) | Report section structure and guidance to explain decisions, challenges, results, and reflection |
| P1 | [README.md](README.md) | Documented BSP setup lineage, firmware inputs, image build/SD-card/serial boot workflow |
| P2 | [PLATFORM_CONFIG.md](meta-custom/PLATFORM_CONFIG.md) | Board profile, runtime setup, direct-network example, build/preflight behavior |
| B1 | [local.conf](conf-templates/s32g399ardb3/local.conf) | Machine/distro/features, concurrency, cache paths, firmware root, crate mirror, Docker |
| B2 | [bblayers.conf](conf-templates/s32g399ardb3/bblayers.conf) | Layer composition and inclusion of `meta-custom` |
| B3 | [layer.conf](meta-custom/conf/layer.conf) | Layer collection, priority, recipe discovery, Scarthgap compatibility |
| B4 | [Board support package group](meta-custom/recipes-core/packagegroups/packagegroup-s32g399ardb3-support.bb) | Complete selected package/dependency categories and machine architecture handling |
| B5 | [Image append](meta-custom/recipes-fsl/images/fsl-image-auto.bbappend) | Package group inclusion and boot/flash PFE firmware deployment |
| R1 | [Init-scripts recipe](meta-custom/recipes-core/s32g399ardb3-init-scripts/s32g399ardb3-init-scripts.bb) | Installed files, automatic unit enablement, generated networkd file, wait-online mask |
| R2 | [Hardware-init service](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-hardware-init.service) | systemd ordering, oneshot lifecycle, timeout, journal output |
| R3 | [Hardware-init script](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-hardware-init.sh) | SSH/interface preparation, static networking, optional services, helper invocation, Docker defaults |
| R4 | [Runtime network defaults](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-network.env) | Actual default interface/IP/gateway/DNS, CAN/UART assignments |
| R5 | [CAN setup](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-can-setup.sh) | Pi-style strategy, timings, controller scan, FD/classic attempt, recovery, limitations |
| R6 | [UART setup](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-uart-setup.sh) | Serial configuration, aliases, inventory, test utility |
| R7 | [SPI setup](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-spi-setup.sh) | Device discovery, aliases, inventories, generated test tools |
| R8 | [System-information utility](meta-custom/recipes-core/s32g399ardb3-init-scripts/files/s32g399ardb3-system-info) | Runtime observation surfaces and diagnostic limits |
| D1 | [Docker append](meta-custom/recipes-containers/docker/docker-moby_%.bbappend) | Package systemd auto-enable setting |
| D2 | [KUKSA recipe](meta-custom/recipes-support/kuksa-databroker/kuksa-databroker_0.5.0.bb) | Pinned broker source, Cargo package, Protobuf/native compiler handling, installed binary |
| D3 | [KUKSA crate inputs](meta-custom/recipes-support/kuksa-databroker/kuksa-databroker-crates.inc) | Explicit Rust dependency fetch inputs |
| D4 | [SciPy recipe](meta-custom/recipes-devtools/python/python3-scipy_1.11.1.bb) and [build-requirements patch](meta-custom/recipes-devtools/python/files/0001-relax-build-requirements.patch) | Meson build, Pythran omission, relaxed tool constraints, target NumPy cross property |
| D5 | [OpenBLAS append](meta-custom/recipes-extended/libopenblas/libopenblas_%.bbappend) | Fortran compatibility exception and pkg-config metadata |
| D6 | [FTDI recipe](meta-custom/recipes-support/libftd2xx/libftd2xx_1.4.34.bb) | ARM64 binary-library integration, checksum, packaging, radar-interface relationship |
| D7 | [J1939 recipe](meta-custom/recipes-devtools/python/python3-j1939_2.0.12.bb), [KUKSA client](meta-custom/recipes-devtools/python/python3-kuksa-client_0.4.3.bb), [expression evaluator](meta-custom/recipes-devtools/python/python3-py-expression-eval_0.3.14.bb), [CRC engine](meta-custom/recipes-devtools/python/python3-crcengine_0.4.0.post1.bb) | Custom application/feeder dependencies and declared purpose |
| D8 | [libgpiod append](meta-custom/recipes-support/libgpiod/libgpiod_%.bbappend) and [OpenDDS append](meta-custom/recipes-extended/opendds/opendds_git.bbappend) | Runtime provider alias and source pin |
| F1 | [PFE append](meta-custom/recipes-kernel/pfe/pfe-firmware_1.0.0.bbappend) and [vendor PFE recipe](sources/meta-alb/meta-alb-bsp/recipes-kernel/pfe/pfe-firmware_1.0.0.bb) | Firmware/license input naming and install/deploy responsibilities |
| F2 | [Firmware setup helper](setup_nxp_firmware.sh) and [flash-package helper](prepare-flash-package.sh) | Inherited EVB3/BSP 46 firmware and packaging workflow; target caveat |
| T1 | [build.sh](build.sh), [setup helper](scripts/setup-build.sh), [CLI core](scripts/cli-core.sh), [configuration CLI](scripts/cli-config.sh), [platform CLI](scripts/cli-platform.sh), [version helper](scripts/platform-version-manager.sh) | Build workflow, template copying, backups, platform/version display |
| T2 | [Preflight checker](scripts/preflight-build.py), [entry point](scripts/preflight-build.sh), [tests](scripts/tests/test_preflight.py) | Later host/metadata/fetch checks, reporting and failure handling |
| T3 | [Kernel append](meta-custom/recipes-kernel/linux/linux-s32_%.bbappend) and [ACM fragment](meta-custom/recipes-kernel/linux/files/usb-acm.cfg) | Later USB CDC ACM enablement |
| V1 | [RDB3 machine definition](sources/meta-alb/meta-alb-bsp/conf/machine/s32g399ardb3.conf), [distribution](sources/meta-alb/meta-alb-sdk/conf/distro/fsl-auto.conf), [vendor image](sources/meta-alb/meta-alb-sdk/recipes-fsl/images/fsl-image-auto.bb) | Target identifiers, inherited policy and image support; inspected vendor state differs from baseline |
| V2 | [Vendor kernel integration](sources/meta-alb/meta-alb-bsp/recipes-kernel/linux/linux-s32.inc) and [Docker kernel fragment](sources/meta-alb/meta-alb-bsp/recipes-kernel/linux/linux-s32/build/docker.config) | Feature-driven Docker kernel configuration |
| H1 | Git commit `d28d2e6` and its files | Main June migration milestone and separation from later changes |
| H2 | Git commit `328881b`, historical `dependency-snapshots/source-revisions.txt` | External application repository/revision, BSP source revisions and dirty-state caveat |
| H3 | Historical `integration_direction.txt`, `build-fix-notes-20260625.txt`, `second-build-notes-20260625.txt` at `328881b` | Existing-service architecture context, proposed future direction and secondary build notes; no unverified proposal treated as implementation |
| A1 | Application checkout `../keykeeper_sdv`, HEAD `dae9b6509f9a881ed70c5aa3c62643cc720f0318`; June `ab29f304`, July `d1be7533` | Actual application sources plus internship-period migration/startup history; inspected read-only |
| A2 | [S32G toolchain](../keykeeper_sdv/CrossCompile/s32g3_toolchain.cmake), [application CMake](../keykeeper_sdv/CMakeLists.txt), [build helper](../keykeeper_sdv/build_environment/scripts/build_scripts/build_project.sh) | Compiler/binutils, flags, standard, RPATH, build variants and generation-tool checks |
| A3 | [Application variables](../keykeeper_sdv/build_environment/cmake_common/variables.cmake), [package lookup](../keykeeper_sdv/build_environment/cmake_common/package_find.cmake), [compiler options](../keykeeper_sdv/build_environment/cmake_common/compiler_option.cmake), [Protobuf generator](../keykeeper_sdv/CDS/Proto/generate_protofiles.sh) | Defaults, dependency discovery, release/debug options and generated-code workflow |
| A4 | [Service deployment](../keykeeper_sdv/build_environment/scripts/deploy/deploy_services_to_s32g3.sh), [feeder transfer](../keykeeper_sdv/build_environment/scripts/deploy/deploy_feeder_to_s32g3.sh), [autostart installation](../keykeeper_sdv/build_environment/scripts/deploy/install_s32g3_autostart.sh) | Actual copy/build/install inventory, image transfer, error capture and runtime configuration |
| A5 | [Runtime units](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/systemd), [board install helper](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/script/install_systemd.sh), [broker wait](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/script/wait_for_databrokers.sh) | Unit dependency matrix, startup environment, TCP gates, restart and explicit stop semantics |
| A6 | [Public launcher](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/script/run_public_databroker.sh), [private launcher](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/script/setup_feeder_docker.sh), [legacy service launcher](../keykeeper_sdv/CrossCompile/keykeeper_s32g_exec/script/run_services.sh) | Real container options, separate roles and legacy/PID-based operation |
| A7 | [Feeder Dockerfile](../keykeeper_sdv/Dockerfiles/Dockerfile.Feeder), [container entry point](../keykeeper_sdv/Dockerfiles/SetupScripts/start_feeder.sh), [image builder](../keykeeper_sdv/build_environment/scripts/build_scripts/functions/setup_feeder_docker.sh) | Image stages, dependencies, broker-copy prerequisite and target architecture |
| A8 | [Feeder application](../keykeeper_sdv/Feeder/dbcfeeder.py), [CAN reader](../keykeeper_sdv/Feeder/dbcfeederlib/canreader.py), [mapper](../keykeeper_sdv/Feeder/dbcfeederlib/dbc2vssmapper.py), [CAN sender](../keykeeper_sdv/Feeder/dbcfeederlib/canclient.py), [INI](../keykeeper_sdv/Feeder/config/dbc_feeder.ini) | Both mapping directions, queues/batches, configuration precedence, FD/BRS distinction and schema validation |
| A9 | [Signal definitions](../keykeeper_sdv/Feeder/mapping/vss_5.0), [project DBC](../keykeeper_sdv/Feeder/PK_BB_CAN.dbc) | Embedded public/private catalogs, transforms, variant indexing and complete message inventory |
| A10 | [Host defaults](../keykeeper_sdv/build_environment/config/defaults.env), [runtime entry point](../keykeeper_sdv/build_environment/scripts/run/run_s32g3.sh), [runtime guide](../keykeeper_sdv/build_environment/s32g3_runtime.rst) | Endpoint overrides, K-Line owner selection, supported deployment/run modes |
| A11 | [Head-unit launcher](../keykeeper_sdv/build_environment/scripts/run/run_head_unit_s32g3.sh), [combined log helper](../keykeeper_sdv/build_environment/scripts/run/tail_s32g3_logs.sh) | ADB endpoint/application handling and cross-device logging |
| A12 | [Shared service lifecycle](../keykeeper_sdv/CDS/SDK/service/src/service.cpp), [KUKSA APIs](../keykeeper_sdv/CDS/SDK/StandardKuksaClientAPI/src/kuksaclient.cpp), [message bridge](../keykeeper_sdv/CDS/SDK/msg/src/msg_handler.cpp), [CAN interface](../keykeeper_sdv/CDS/SDK/Canstack/src/CanIf.cpp) | Connection retries, lifecycle, value/actuator-target distinction and transport representation |
| A13 | [Localization configuration](../keykeeper_sdv/CDS/Services/Localization/config/calib_json/car_config.json), [localization entry point](../keykeeper_sdv/CDS/Services/Localization/src/Localization_Main.cpp), [service enum definitions](../keykeeper_sdv/CDS/SDK/msg/src/msg_handler_typedef.hpp) | Geometry/parameter precedence, key-spelling caveat and public control/status meanings |
| A14 | [Key-exchange signal file](../keykeeper_sdv/CDS/Services/KeyExchange/config/signal_config.json), [ranging signal file](../keykeeper_sdv/CDS/Services/Ranging/config/signal_config.json), [application CAN setup](../keykeeper_sdv/build_environment/scripts/configure/configure_can_native.sh) | Actual request/response paths, CAN IDs and separate application-level CAN behavior |
| A15 | [Application broker manifest](../keykeeper_sdv/Databroker/databroker/Cargo.toml) and application `Databroker` Git submodule | Version 0.5.0 and the same clean pinned source revision as the BSP broker recipe |

### 14.3 Report-writing guidance by section

| Final report section | Material to draw from here | Suggested emphasis |
| --- | --- | --- |
| Introduction | Sections 1–2 | Explore S32G3 and simplify the existing SDV/CAN setup; state bounded objectives |
| Organization background | Section 3 | Explain the PoC's role without unsupported customer/production detail |
| Motivation | Section 4 | Portability, platform consolidation, and the bridge from CS to embedded integration |
| Challenges | Section 5 and relevant Section 12 observations | Explain why platform and application layers must be integrated; distinguish actual incidents from potential failure modes |
| Technologies | Section 6 and glossary | Introduce only the terms needed to understand the implementation |
| Tasks/responsibilities | Section 7 | Main technical account; select depth according to report space |
| Communication/teamwork | Section 8 | Add genuine examples of progress reporting and coordination |
| Results and skills | Section 9 | Pair each outcome with the evidence level; retain unquantified claims where measurements are absent |
| Lessons/personal evaluation | Section 10 | Add the author's real experiences and how their method changed |
| Cross-task references | Section 11 | Consolidate duplicated variants and avoid repeating adapter/radar/Android feature development |
| Detailed application appendix | Section 16 | Embedded configuration, complete public/private signal catalog, transforms, CAN messages and status values |

For a compact Task 6 account, prioritize the objective, architecture, local Yocto layer, Ethernet/CAN setup, Docker/KUKSA, CMake/SSH deployment, and repeatable startup. For a technical appendix, use the dependency fixes, exact defaults, lifecycle details, and troubleshooting map. The source register preserves provenance; it need not be reproduced in full in the internship report.

### 14.4 Remaining unknowns and the standalone-reference boundary

The executable names, service roles, relevant CMake settings, toolchain flags, target paths, container names/options, address selection, schema/mapping families, calibration defaults, systemd behavior, deployment steps and diagnostic workflow are embedded in this document. Source-register links are optional provenance, not prerequisites for writing the report.

The remaining unknowns are facts that source inspection cannot reconstruct reliably: the STM32/TCP firmware variant physically used for a particular demonstration, its external implementation details, the immutable container digest and final flashed image manifest for that demonstration, complete before/after wiring and removed-device counts, complete target-library versions, measured performance and raw acceptance logs, and personal meeting/demo details. They are explicitly unspecified rather than delegated to another source file or replaced by guesses.

Some checked-in application executables are recognized as AArch64 ELF files but the inspection tools report missing section headers, preventing a complete dependency inventory from those copies. The available `libcryptography.so` declares OpenSSL 3, C++ runtime, GCC support and libc dependencies. Those artifacts are useful context, not proof of a complete runnable deployment or a recovered target root filesystem. The source-defined deployment inventory and compatibility constraints above are the basis for the report.

Within these evidence boundaries, this file is intended to be the single technical reference for Task 6. It preserves what was implemented, the reasons for the design, the exact source-defined configuration, the differences between related versions, and the limits of the demonstrated outcome.

## 15. Glossary

| Term | Meaning in this task |
| --- | --- |
| SDV | Software-defined vehicle; here, a PoC organized around software services and vehicle-data interfaces |
| BSP | Board support package: board-specific boot, kernel, configuration, firmware integration, and supporting metadata |
| Yocto layer | A collection of recipes and configuration added to the image-building system |
| Recipe / append | A `.bb` package/build definition; a `.bbappend` extends an existing recipe |
| Sysroot | Staged headers/libraries used to build for a particular execution environment |
| Native tool | A build-time program that runs on the machine performing the build, such as `protoc` |
| Target software | Software intended to execute on the embedded board |
| ABI | Binary-level compatibility contract covering architecture, calling conventions, loader and library requirements |
| PFE | Packet Forwarding Engine; the Ethernet-related platform path whose firmware/tools are integrated here |
| PHY / MDIO | Ethernet physical-layer device and its management interface |
| CAN | Controller Area Network, used for vehicle frame exchange |
| CAN-FD | CAN with flexible data rate; supports a larger data field and an optional faster data phase |
| BRS | Bit-rate switching flag used to request the faster CAN-FD data phase |
| SocketCAN | Linux networking API for CAN interfaces such as `can0` |
| FlexCAN / LLCE | Distinct controller/support paths referenced by the S32G setup; the helper expects native FlexCAN and explicitly defers LLCE enablement |
| Bus-off | CAN controller state after excessive errors; the helper requests a timed restart where supported |
| SLCAN | Serial-line CAN command/interface family; not equivalent to automatic support for a custom CAN-FD binary protocol |
| USB CDC ACM | USB serial-device class support; supplies a tty interface, not the application protocol carried over it |
| DBC | CAN message/signal description format used by decoders/feeders |
| J1939 | Higher-layer CAN protocol supported by the feeder's selected Python dependency |
| VSS | Vehicle Signal Specification; semantic vehicle-data model used by the broker layer |
| KUKSA Databroker | Vehicle-signal service exposing an API to producers/consumers; distinct from a TCP adapter-sharing broker |
| gRPC / Protobuf | RPC framework and structured message/interface definitions used by broker/client components |
| systemd oneshot | A service that runs a preparation command to completion instead of maintaining a continuously running process |
| Socket activation | Starts a service when its socket receives a request; used for Docker in this configuration |
| Shared-state cache | Yocto cache of reusable task outputs; accelerates builds but does not replace source provenance |
| CPD | Child-presence detection; explains some radar/scientific dependencies selected by the migration image |
| FTDI D2XX / FT4222H | Vendor USB access library and USB-to-SPI device path supported for the radar subsystem; separate from the STM32 CAN adapter |
| VHAL / AAOS | Android Vehicle HAL / Android Automotive OS; related future-integration context rather than a demonstrated result of this base migration |

## 16. Embedded application configuration and signal inventory

This appendix preserves the source-defined application data needed to explain Task 6 without reopening the application checkout. Repeated anchor and frame definitions are combined into indexed families. These are configured capabilities and data definitions, not a claim that every listed signal or CAN message was exercised in a demonstration.

### 16.1 Installed runtime environment and precedence

The normal host autostart installer derives the public address by removing the `user@` part of `S32G3_IP`, rather than copying the general host default public address. With the inspected defaults, its generated board environment is:

```ini
DEPLOY_DIR=/home/pk_sdv/keykeeper_s32g_exec
VDB_ADDRESS_PUBLIC=192.168.56.101
VDB_PORT_PUBLIC=55555
VDB_ADDRESS_PRIVATE=127.0.0.1
VDB_PORT_PRIVATE=55555
CAN_PORT=can0
LOG_LEVEL=info
HEIGHT=195.0
WIDTH=90.0
CONFIG_FILE=car_config.json
WAIT_TIMEOUT_SECONDS=30
DOCKER_TIMEOUT=120
KLINE_HOST=s32g
CPD_ENABLED=false
```

This content is a reconstruction of the installer with its defaults, not a file read from a connected board. It is installed as `/etc/keykeeper-s32g.env`, mode 0644. Unit paths remain hard-coded to the deployment root, so changing only `DEPLOY_DIR` does not relocate every unit.

| Configuration context | Public endpoint | Private endpoint | CAN interface | Meaning |
| --- | --- | --- | --- | --- |
| Host `defaults.env` | `192.168.56.100:55555` | `192.168.56.101:55555` | `can0` | General/legacy project defaults; SSH target is `root@192.168.56.101` for both RPi/S32G variables |
| Normal S32G autostart installation | `192.168.56.101:55555` | `127.0.0.1:55555` | `can0` passed by host | Concrete board runtime produced by the host installer |
| Direct board installer with no overrides | First `hostname -I` address, falling back to `0.0.0.0`, port 55555 | `127.0.0.1:55555` | `can1` | Standalone helper defaults; not identical to the host-installed profile |
| Direct feeder launcher with no arguments | Not applicable | `127.0.0.1:8090` | `can1` | Legacy/local helper defaults; unit arguments replace these |
| Orin K-Line fallback | S32G public address:55555 | Same public endpoint unless `KLINE_DATABROKER_ADDR_PRIVATE` overrides it | Physical K-Line serial interface | Remote Orin cannot reach the board's loopback address |

The host installer accepts `S32G3_VDB_ADDRESS_PUBLIC`, `S32G3_VDB_ADDRESS_PRIVATE`, `S32G3_VDB_PORT_PUBLIC`, `S32G3_VDB_PORT_PRIVATE` and `S32G3_DOCKER_TIMEOUT` overrides. The normal `run_all` selection supplies `KLINE_HOST` and `CPD_ENABLED`. Native services' `--addr_public`/`--addr_private` override their compile-time endpoint macros. Localization CLI geometry overrides its JSON values. `DASHBOARD_PORT=8080` and `COM_PORT=8090` in general defaults belong to other application/communication modes; they are not the installed S32G private broker port.

### 16.2 Complete public signal catalog

All entries below have source type `actuator`; the name alone should not be used to infer a different declared schema type. They contain no direct DBC mappings in this public schema. Services publish results and consume requested controls using the KUKSA value/actuator-target APIs described in Section 7.10.

| Full VSS path | Datatype | Source description |
| --- | --- | --- |
| `Vehicle.Body.PK.KeyExchangeStatusAnchor` | `uint32` | Public signal Status of key exchange Anchor with the driver. |
| `Vehicle.Body.PK.KeyExchangeAnchorIdx` | `uint32` | Public signal Index of key exchange Anchor is running. |
| `Vehicle.Body.PK.RangingServiceStatus` | `uint32` | Public signal Status of ranging service with the driver. |
| `Vehicle.Body.PK.LocalizationServiceStatus` | `uint32` | Public signal Status of localization service with the driver. |
| `Vehicle.Body.PK.DistanceAnchor2` | `uint32` | Public signal Distance from anchor 2 to the driver in meters. |
| `Vehicle.Body.PK.DistanceAnchor3` | `uint32` | Public signal Distance from anchor 3 to the driver in meters. |
| `Vehicle.Body.PK.DistanceAnchor4` | `uint32` | Public signal Distance from anchor 4 to the driver in meters. |
| `Vehicle.Body.PK.DistanceAnchor5` | `uint32` | Public signal Distance from anchor 5 to the driver in meters. |
| `Vehicle.Body.PK.DoorsControlRequest` | `uint32` | Doors control request. |
| `Vehicle.Body.PK.LightsControlRequest` | `uint32` | Signal light request. |
| `Vehicle.Body.PK.WellComePassenger` | `uint32` | Signal Wellcome passenger. |
| `Vehicle.Body.PK.DoorsStatus` | `uint32` | Doors status response. |
| `Vehicle.Body.PK.KlineServiceStatus` | `uint32` | K-Line service overall status. |
| `Vehicle.Body.PK.BuzzerControl` | `uint32` |   Control Buzzer. |
| `Vehicle.Cabin.Door.Row1.DriverSide.IsOpen` | `boolean` | Indicates if the driver side door is open. |
| `Vehicle.Cabin.Door.Row2.DriverSide.IsOpen` | `boolean` | Indicates if the driver side door is open. |
| `Vehicle.Cabin.Seat.Row1.PassengerSide.Occupant.Identifier.Subject` | `uint32` | Identifier of the occupant subject. |
| `Vehicle.Cabin.Seat.Row1.PassengerSide.Occupant.Identifier.RadarSession` | `uint32` | Radar start signal for the occupant. |
| `Vehicle.Driver.ProximityDetected` | `uint32` | Indicates the distance to the driver. |
| `Vehicle.Driver.Zone` | `uint32` | Zone of driver. |

### 16.3 Schema variants, diagnostic transport, and byte layout

| Definition | Leaf count | CAN-to-VSS mappings | VSS-to-CAN mappings | Selection/relationship |
| --- | --- | --- | --- | --- |
| `vss_dbc_public.json` | 20 | 0 | 0 | Public broker schema; 20 high-level entries |
| `vss_dbc_private.json` | 567 | 555 | 555 | Private broker schema; one-based diagnostic chunk path names |
| `vss_dbc_internal.json` | 567 | 555 | 555 | Feeder INI mapping default; zero-based diagnostic chunk names |
| `vss_dbc_s32g_full.json` | 576 | 555 | 555 | Expanded alternative; not selected by the inspected normal launchers |

The private and internal files share the broad low-level signal scope but are not interchangeable copies. For anchors 1–5, the private schema names diagnostic chunks `TesterPhysicalReqAnchor{a}_Frame1` through `_Frame8` and response equivalents; these map to DBC fields `_Frame0` through `_Frame7`. The internal mapper instead names its VSS paths `_Frame0` through `_Frame7` and maps them to matching zero-based DBC fields. The private schema uses `Vehicle.Driver.ProximityDetected` / `Vehicle.Driver.Zone`, while the internal file places those under `Vehicle.Cabin.Driver`. The expanded S32G file also uses zero-based diagnostic chunk names and a top-level Driver branch.

Consequently, the normal launcher combination of a private broker schema and the INI's internal mapper contains a source-visible naming mismatch. The feeder checks datapoint registration, so the report must not assume the combination is reconciled merely because the two filenames appear to describe the same data. The checkout does not establish the runtime correction used in a particular working demonstration. This is preserved as a concrete integration limitation, not a claim that the evaluated migration failed.

The deployed service signal files use these one-based VSS families for anchors 2–5:

```text
Vehicle.Body.PK.TesterPhysicalReqAnchor{a}_Frame{f}
Vehicle.Body.PK.TesterPhysicalResAnchor{a}_Frame{f}
a = 2,3,4,5; f = 1,2,3,4,5,6,7,8; each value is uint64.
```

| Anchor | Request CAN ID | Response CAN ID | DBC payload for each direction |
| --- | --- | --- | --- |
| 1 | `0x701` | `0x721` | 64 bytes |
| 2 | `0x702` | `0x722` | 64 bytes |
| 3 | `0x703` | `0x723` | 64 bytes |
| 4 | `0x704` | `0x724` | 64 bytes |
| 5 | `0x705` | `0x725` | 64 bytes |
| 6–9 | `0x706`–`0x709` | `0x726`–`0x729` | 8 bytes; single uint64 mapped entries rather than eight chunks |

For the inspected anchor-2 request, the DBC defines eight unsigned little-endian 64-bit fields with starts `0,64,128,192,256,320,384,448`, scale 1 and offset 0. The anchor-2 response defines eight unsigned big-endian 64-bit fields with DBC Motorola start bits `7,71,135,199,263,327,391,455`, scale 1 and offset 0. In the private VSS schema, chunk `f` maps to DBC field index `f-1`. Thus eight uint64 entries represent a 64-byte CAN-FD payload; a path ending in `_Frame8` is a chunk of one bus frame, not necessarily an eighth separate bus frame.

The current C++ CAN-interface receive path obtains uint64 response values, emits eight bytes most significant first, and concatenates them. Request/response endianness, path-index conventions and selection of value versus actuator-target API fields are therefore part of compatibility, not incidental naming details. The exact currently inspected code must not be projected onto every earlier test variant without checking its recorded revision.

### 16.4 Complete private signal inventory consolidated by indexed family

The following table accounts for every leaf in `vss_dbc_private.json`, including the 12 entries without CAN mappings. Prefix `PK.` means `Vehicle.Body.PK.`; other paths are written in full. `{a}` is an anchor index, `{f}` a VSS chunk index, `{p}` a part index, `{u}` a user-byte index, and `{r}` a row index. The Members column gives the exact observed sets; combinations are listed explicitly where the group is not a full Cartesian product. Literal `A2M`, `M2A`, and `N2NR` tokens retain their original meaning and spelling.

For mapped rows, both directions exist. Unless a different field is shown, the DBC field name equals the VSS leaf name. `Frame{f-1}` explicitly records the private-schema index offset. All source-declared types and all transform-table references are retained. The interval is the receive-side `interval_ms`; a dash means no CAN mapping. The table's member counts sum to 567 rather than counting repeated anchor definitions as separate implementation changes.

| VSS family | Members | Count | Datatype / schema type | DBC field / directions | Receive interval (ms) | Receive / transmit transform |
| --- | --- | --- | --- | --- | --- | --- |
| `PK.Anchor{a}Status_AncIntPwrMode` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | T2 / T7 |
| `PK.Anchor{a}Status_AncPwrMode` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | T2 / T7 |
| `PK.Anchor{a}Status_UwbPwrMode` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | T2 / T7 |
| `PK.Anchor{a}Status_PwrModeDbg` | a=1–9 | 9 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Status_D_ES` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Status_Health` | a=1–9 | 9 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Status_MAC` | a=1–9 | 9 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.SysPwrMode` | single entry | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | T1 / T8 |
| `PK.AncPwrMode` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TripCounter` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.ResetCounter` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Authenticator` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.PwrModeDbg` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.AuthenticatorUwb` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MAC` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Type_Sync_Anchor{a}` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.CrcSync_Anchor{a}` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TimeDomain_Sync_Anchor{a}` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.ScSync_Anchor{a}` | a=1,2,3,4,5,6,8 | 7 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.UserByte{u}_Anchor{a}` | a=1,2,3,4,5,7,8,9; u=0 | 8 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.SyncTimeSec_Anchor{a}` | a=1–9 | 9 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.ScSync_anchor{a}` | a=7 | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.UserByte{u}_anchor{a}` | a=6; u=0 | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.AnchorFUwbXcpResponse` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.AnchorFUwbXcpRequest` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.AnchorFBleXcpResponse` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.AnchorFBleXcpRequest` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterFunctional_Req` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbXcpResponse` | a=1–9 | 9 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbXcpRequest` | a=1–9 | 9 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_A2M` | a=6–9 | 4 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_PCI_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_PduId_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_EncryptFlag_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbPing_TimeStamp_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}N2NRComplete_Data_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_RequestPduId_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_RangingBlock_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}KeyFob_KeyfobId_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}N2NRComplete_MAC_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_Response_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_UwbSessionId_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_MessageBitMask_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}KeyFob_BlockId_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_WakeUpReason_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbPing_FixedValue_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}KeyFob_Distance_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_Distance_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_UwbTagState_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_TimeSynchronised_A` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_RangingBlockStartT` | a=1–5 | 5 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbPing_MAC_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_UWBSessionId_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_QualitiFactor_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_HopFlag_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_DeviceRef_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_UssLastUsedStsIdx_` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_CenterFrequencyDiff_A` | a=1–5 | 5 | `int8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_CurrentRoundIdx_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_NextRoundIdx_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_PrePollRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}UwbAck_MAC_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_UwbTagState_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_PollRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_RangingBlockStartTime` | a=1–5 | 5 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_ResponseTxError_A2` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_FinalRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_FinalDataRxError_A` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Keyfob_MAC_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_PrePollRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_PollRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_ResponseTxError_A2M` | a=1–5 | 5 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_FinalRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_FinalDataRxError_A2M` | a=1–5 | 5 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_MAC_A2M` | a=1–5 | 5 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Uwb_M2A` | a=1–9 | 9 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}BleXcpResponse` | a=1–9 | 9 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}BleXcpRequest` | a=1–9 | 9 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MasterUwbXcpResponse` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MasterBleXcpResponse` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MasterUwbXcpRequest` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MasterBleXcpRequest` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterPhysicalResMasterBle` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterPhysicalReqMasterBle` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterPhysicalResAnchor{a}` | a=6–9 | 4 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterPhysicalReqAnchor{a}` | a=6–9 | 4 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterPhysicalReqAnchor{a}_Frame{f}` | a=1–5; f=1–8 | 40 | `uint64` / `actuator` | `TesterPhysicalReqAnchor{a}_Frame{f-1}`; both directions | 1 | identity / identity |
| `PK.AutosarNMControlAnchor{a}` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.WakeupReason_Anchor{a}` | a=1–9 | 9 | `uint8` / `actuator` | same leaf; both directions | 1 | T4 / T6 |
| `PK.Anchor{a}Ble_M2A` | a=8,9 | 2 | `int16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Hi_A2M_Payload` | a=1–9 | 9 | `int16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MasterHi_M2A_Payload_Part{p}` | p=0–7 | 8 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Ble_A2M` | a=8,9 | 2 | `int16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Type_Sync_Master` | single entry | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.UserByte{u}_Master` | u=0,1 | 2 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.ScSync_Master` | single entry | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TimeDomain_Sync_Master` | single entry | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.SyncTimeSec_Master` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.MAC_Sync` | single entry | 1 | `uint32` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.AutosarNMControl` | single entry | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.PMMode` | single entry | 1 | `uint8` / `actuator` | same leaf; both directions | 1 | T3 / T5 |
| `PK.MasterNm` | single entry | 1 | `uint64` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Ble_M2A` | a=1–7 | 7 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.Anchor{a}Ble_A2M` | a=1–7 | 7 | `uint16` / `actuator` | same leaf; both directions | 1 | identity / identity |
| `PK.TesterPhysicalResAnchor{a}_Frame{f}` | a=1–5; f=1–8 | 40 | `uint64` / `actuator` | `TesterPhysicalResAnchor{a}_Frame{f-1}`; both directions | 1 | identity / identity |
| `PK.KeyExchangeStatusAnchor` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `PK.KeyExchangeAnchorIdx` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `PK.RangingServiceStatus` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `PK.LocalizationServiceStatus` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `PK.WellComePassenger` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `Vehicle.Cabin.Door.Row{r}.DriverSide.IsOpen` | r=1,2 | 2 | `boolean` / `actuator` | no CAN mapping | — | — |
| `Vehicle.Cabin.Door.Row{r}.PassengerSide.IsOpen` | r=1 | 1 | `boolean` / `actuator` | no CAN mapping | — | — |
| `Vehicle.Cabin.Seat.Row{r}.PassengerSide.Occupant.Identifier.Subject` | r=1 | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `Vehicle.Cabin.Seat.Row{r}.PassengerSide.Occupant.Identifier.RadarSession` | r=1 | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `Vehicle.Driver.ProximityDetected` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |
| `Vehicle.Driver.Zone` | single entry | 1 | `uint32` / `actuator` | no CAN mapping | — | — |

**Complete enum transformations used by this private schema:** `identity` means no explicit transform. Each table is a direct value mapping; spelling/capitalization are preserved.

| ID | Exact value mapping |
| --- | --- |
| T1 | `INVALID` → `5`; `LOCALISING_BLE` → `4`; `STANDBY` → `3`; `LOCALISING_UWB` → `2`; `SEARCHING` → `1`; `STOPPED` → `0` |
| T2 | `LOCALISING_UWB` → `4`; `LOCALISING_BLE` → `3`; `STANDBY` → `2`; `SEARCHING` → `1`; `STOPPED` → `0` |
| T3 | `Stopped` → `0`; `Searching` → `1`; `Localising` → `2`; `Standby` → `3`; `Invalid` → `4` |
| T4 | `Threshold Crossed` → `2`; `New Connection Request` → `1`; `No Wakeup` → `0` |
| T5 | `0` → `Stopped`; `1` → `Searching`; `2` → `Localising`; `3` → `Standby`; `4` → `Invalid` |
| T6 | `2` → `Threshold Crossed`; `1` → `New Connection Request`; `0` → `No Wakeup` |
| T7 | `4` → `LOCALISING_UWB`; `3` → `LOCALISING_BLE`; `2` → `STANDBY`; `1` → `SEARCHING`; `0` → `STOPPED` |
| T8 | `5` → `INVALID`; `4` → `LOCALISING_BLE`; `3` → `STANDBY`; `2` → `LOCALISING_UWB`; `1` → `SEARCHING`; `0` → `STOPPED` |

### 16.5 Complete project DBC message inventory

The table embeds all 142 `BO_` definitions from the project DBC, consolidating each message to its ID, name, payload size and declared transmitter. It captures the available bus model rather than a list of messages proven to have appeared in a live capture. The mapping-family catalog above supplies the signal-level relationships; the diagnostic example additionally preserves the byte layout needed to explain the migration's frame/chunk handling.

| CAN ID (hex) | ID (decimal) | DBC message name | Bytes | Declared transmitter |
| --- | --- | --- | --- | --- |
| `0x50` | 80 | `TimeSync_Master` | 64 | `MasterMcu` |
| `0x61` | 97 | `TimeSync_Anchor1` | 8 | `Anchor1` |
| `0x62` | 98 | `TimeSync_Anchor2` | 8 | `Anchor2` |
| `0x63` | 99 | `TimeSync_Anchor3` | 8 | `Anchor3` |
| `0x64` | 100 | `TimeSync_Anchor4` | 8 | `Anchor4` |
| `0x65` | 101 | `TimeSync_Anchor5` | 8 | `Anchor5` |
| `0x66` | 102 | `TimeSync_Anchor6` | 8 | `Anchor6` |
| `0x67` | 103 | `TimeSync_Anchor7` | 8 | `Anchor7` |
| `0x68` | 104 | `TimeSync_Anchor8` | 8 | `Anchor8` |
| `0x69` | 105 | `TimeSync_Anchor9` | 8 | `Anchor9` |
| `0x161` | 353 | `Anchor1Hi_A2M` | 64 | `Anchor1` |
| `0x162` | 354 | `Anchor2Hi_A2M` | 64 | `Anchor2` |
| `0x163` | 355 | `Anchor3Hi_A2M` | 64 | `Anchor3` |
| `0x164` | 356 | `Anchor4Hi_A2M` | 64 | `Anchor4` |
| `0x165` | 357 | `Anchor5Hi_A2M` | 64 | `Anchor5` |
| `0x166` | 358 | `Anchor6Hi_A2M` | 64 | `Anchor6` |
| `0x167` | 359 | `Anchor7Hi_A2M` | 64 | `Anchor7` |
| `0x168` | 360 | `Anchor8Hi_A2M` | 64 | `Anchor8` |
| `0x169` | 361 | `Anchor9Hi_A2M` | 64 | `Anchor9` |
| `0x170` | 368 | `MasterHi_M2A` | 64 | `MasterMcu` |
| `0x350` | 848 | `SysCtrl_M2A` | 64 | `MasterMcu` |
| `0x351` | 849 | `Anchor1Status_A2M` | 64 | `Anchor1` |
| `0x352` | 850 | `Anchor2Status_A2M` | 64 | `Anchor2` |
| `0x353` | 851 | `Anchor3Status_A2M` | 64 | `Anchor3` |
| `0x354` | 852 | `Anchor4Status_A2M` | 64 | `Anchor4` |
| `0x355` | 853 | `Anchor5Status_A2M` | 64 | `Anchor5` |
| `0x356` | 854 | `Anchor6Status_A2M` | 64 | `Anchor6` |
| `0x357` | 855 | `Anchor7Status_A2M` | 64 | `Anchor7` |
| `0x358` | 856 | `Anchor8Status_A2M` | 64 | `Anchor8` |
| `0x359` | 857 | `Anchor9Status_A2M` | 64 | `Anchor9` |
| `0x401` | 1025 | `Anchor1TpBle_M2A` | 64 | `MasterMcu` |
| `0x402` | 1026 | `Anchor2TpBle_M2A` | 64 | `MasterMcu` |
| `0x403` | 1027 | `Anchor3TpBle_M2A` | 64 | `MasterMcu` |
| `0x404` | 1028 | `Anchor4TpBle_M2A` | 64 | `MasterMcu` |
| `0x405` | 1029 | `Anchor5TpBle_M2A` | 64 | `MasterMcu` |
| `0x406` | 1030 | `Anchor6TpBle_M2A` | 64 | `MasterMcu` |
| `0x407` | 1031 | `Anchor7TpBle_M2A` | 64 | `MasterMcu` |
| `0x408` | 1032 | `Anchor8TpBle_M2A` | 64 | `MasterMcu` |
| `0x409` | 1033 | `Anchor9TpBle_M2A` | 64 | `MasterMcu` |
| `0x421` | 1057 | `Anchor1TpBle_A2M` | 64 | `Anchor1` |
| `0x422` | 1058 | `Anchor2TpBle_A2M` | 64 | `Anchor2` |
| `0x423` | 1059 | `Anchor3TpBle_A2M` | 64 | `Anchor3` |
| `0x424` | 1060 | `Anchor4TpBle_A2M` | 64 | `Anchor4` |
| `0x425` | 1061 | `Anchor5TpBle_A2M` | 64 | `Anchor5` |
| `0x426` | 1062 | `Anchor6TpBle_A2M` | 64 | `Anchor6` |
| `0x427` | 1063 | `Anchor7TpBle_A2M` | 64 | `Anchor7` |
| `0x428` | 1064 | `Anchor8TpBle_A2M` | 64 | `Anchor8` |
| `0x429` | 1065 | `Anchor9TpBle_A2M` | 64 | `Anchor9` |
| `0x441` | 1089 | `Anchor1TpUwb_M2A` | 64 | `MasterMcu` |
| `0x442` | 1090 | `Anchor2TpUwb_M2A` | 64 | `MasterMcu` |
| `0x443` | 1091 | `Anchor3TpUwb_M2A` | 64 | `MasterMcu` |
| `0x444` | 1092 | `Anchor4TpUwb_M2A` | 64 | `MasterMcu` |
| `0x445` | 1093 | `Anchor5TpUwb_M2A` | 64 | `MasterMcu` |
| `0x446` | 1094 | `Anchor6TpUwb_M2A` | 64 | `MasterMcu` |
| `0x447` | 1095 | `Anchor7TpUwb_M2A` | 64 | `MasterMcu` |
| `0x448` | 1096 | `Anchor8TpUwb_M2A` | 64 | `MasterMcu` |
| `0x449` | 1097 | `Anchor9TpUwb_M2A` | 64 | `MasterMcu` |
| `0x461` | 1121 | `Anchor1TpUwb_A2M` | 64 | `Anchor1` |
| `0x462` | 1122 | `Anchor2TpUwb_A2M` | 64 | `Anchor2` |
| `0x463` | 1123 | `Anchor3TpUwb_A2M` | 64 | `Anchor3` |
| `0x464` | 1124 | `Anchor4TpUwb_A2M` | 64 | `Anchor4` |
| `0x465` | 1125 | `Anchor5TpUwb_A2M` | 64 | `Anchor5` |
| `0x466` | 1126 | `Anchor6TpUwb_A2M` | 64 | `Anchor6` |
| `0x467` | 1127 | `Anchor7TpUwb_A2M` | 64 | `Anchor7` |
| `0x468` | 1128 | `Anchor8TpUwb_A2M` | 64 | `Anchor8` |
| `0x469` | 1129 | `Anchor9TpUwb_A2M` | 64 | `Anchor9` |
| `0x470` | 1136 | `MasterNm` | 8 | `MasterMcu` |
| `0x471` | 1137 | `Anchor1Nm` | 64 | `Anchor1` |
| `0x472` | 1138 | `Anchor2Nm` | 64 | `Anchor2` |
| `0x473` | 1139 | `Anchor3Nm` | 64 | `Anchor3` |
| `0x474` | 1140 | `Anchor4Nm` | 64 | `Anchor4` |
| `0x475` | 1141 | `Anchor5Nm` | 64 | `Anchor5` |
| `0x476` | 1142 | `Anchor6Nm` | 8 | `Anchor6` |
| `0x477` | 1143 | `Anchor7Nm` | 8 | `Anchor7` |
| `0x478` | 1144 | `Anchor8Nm` | 8 | `Anchor8` |
| `0x479` | 1145 | `Anchor9Nm` | 8 | `Anchor9` |
| `0x600` | 1536 | `MasterBleXcpRequest` | 8 | `Tester` |
| `0x601` | 1537 | `Anchor1BleXcpRequest` | 8 | `Tester` |
| `0x602` | 1538 | `Anchor2BleXcpRequest` | 8 | `Tester` |
| `0x603` | 1539 | `Anchor3BleXcpRequest` | 8 | `Tester` |
| `0x604` | 1540 | `Anchor4BleXcpRequest` | 8 | `Tester` |
| `0x605` | 1541 | `Anchor5BleXcpRequest` | 8 | `Tester` |
| `0x606` | 1542 | `Anchor6BleXcpRequest` | 8 | `Tester` |
| `0x607` | 1543 | `Anchor7BleXcpRequest` | 8 | `Tester` |
| `0x608` | 1544 | `Anchor8BleXcpRequest` | 8 | `Tester` |
| `0x609` | 1545 | `Anchor9BleXcpRequest` | 8 | `Tester` |
| `0x60F` | 1551 | `AnchorFBleXcpRequest` | 8 | `Tester` |
| `0x620` | 1568 | `MasterBleXcpResponse` | 8 | `MasterMcu` |
| `0x621` | 1569 | `Anchor1BleXcpResponse` | 8 | `Anchor1` |
| `0x622` | 1570 | `Anchor2BleXcpResponse` | 8 | `Anchor2` |
| `0x623` | 1571 | `Anchor3BleXcpResponse` | 8 | `Anchor3` |
| `0x624` | 1572 | `Anchor4BleXcpResponse` | 8 | `Anchor4` |
| `0x625` | 1573 | `Anchor5BleXcpResponse` | 8 | `Anchor5` |
| `0x626` | 1574 | `Anchor6BleXcpResponse` | 8 | `Anchor6` |
| `0x627` | 1575 | `Anchor7BleXcpResponse` | 8 | `Anchor7` |
| `0x628` | 1576 | `Anchor8BleXcpResponse` | 8 | `Anchor8` |
| `0x629` | 1577 | `Anchor9BleXcpResponse` | 8 | `Anchor9` |
| `0x62F` | 1583 | `AnchorFBleXcpResponse` | 8 | `AnchorF` |
| `0x640` | 1600 | `MasterUwbXcpRequest` | 8 | `Tester` |
| `0x641` | 1601 | `Anchor1UwbXcpRequest` | 8 | `Tester` |
| `0x642` | 1602 | `Anchor2UwbXcpRequest` | 8 | `Tester` |
| `0x643` | 1603 | `Anchor3UwbXcpRequest` | 8 | `Tester` |
| `0x644` | 1604 | `Anchor4UwbXcpRequest` | 8 | `Tester` |
| `0x645` | 1605 | `Anchor5UwbXcpRequest` | 8 | `Tester` |
| `0x646` | 1606 | `Anchor6UwbXcpRequest` | 8 | `Tester` |
| `0x647` | 1607 | `Anchor7UwbXcpRequest` | 8 | `Tester` |
| `0x648` | 1608 | `Anchor8UwbXcpRequest` | 8 | `Tester` |
| `0x649` | 1609 | `Anchor9UwbXcpRequest` | 8 | `Tester` |
| `0x64F` | 1615 | `AnchorFUwbXcpRequest` | 8 | `Tester` |
| `0x660` | 1632 | `MasterUwbXcpResponse` | 8 | `MasterMcu` |
| `0x661` | 1633 | `Anchor1UwbXcpResponse` | 8 | `Anchor1` |
| `0x662` | 1634 | `Anchor2UwbXcpResponse` | 8 | `Anchor2` |
| `0x663` | 1635 | `Anchor3UwbXcpResponse` | 8 | `Anchor3` |
| `0x664` | 1636 | `Anchor4UwbXcpResponse` | 8 | `Anchor4` |
| `0x665` | 1637 | `Anchor5UwbXcpResponse` | 8 | `Anchor5` |
| `0x666` | 1638 | `Anchor6UwbXcpResponse` | 8 | `Anchor6` |
| `0x667` | 1639 | `Anchor7UwbXcpResponse` | 8 | `Anchor7` |
| `0x668` | 1640 | `Anchor8UwbXcpResponse` | 8 | `Anchor8` |
| `0x669` | 1641 | `Anchor9UwbXcpResponse` | 8 | `Anchor9` |
| `0x66F` | 1647 | `AnchorFUwbXcpResponse` | 8 | `AnchorF` |
| `0x700` | 1792 | `TesterPhysical_Req_PK_MasterBle` | 8 | `Tester` |
| `0x701` | 1793 | `TesterPhysical_Req_PK_Anchor1` | 64 | `MasterMcu` |
| `0x702` | 1794 | `TesterPhysical_Req_PK_Anchor2` | 64 | `MasterMcu` |
| `0x703` | 1795 | `TesterPhysical_Req_PK_Anchor3` | 64 | `MasterMcu` |
| `0x704` | 1796 | `TesterPhysical_Req_PK_Anchor4` | 64 | `MasterMcu` |
| `0x705` | 1797 | `TesterPhysical_Req_PK_Anchor5` | 64 | `MasterMcu` |
| `0x706` | 1798 | `TesterPhysical_Req_PK_Anchor6` | 8 | `MasterMcu` |
| `0x707` | 1799 | `TesterPhysical_Req_PK_Anchor7` | 8 | `MasterMcu` |
| `0x708` | 1800 | `TesterPhysical_Req_PK_Anchor8` | 8 | `MasterMcu` |
| `0x709` | 1801 | `TesterPhysical_Req_PK_Anchor9` | 8 | `MasterMcu` |
| `0x720` | 1824 | `TesterPhysical_Res_PK_MasterBle` | 8 | `MasterMcu` |
| `0x721` | 1825 | `TesterPhysical_Res_PK_Anchor1` | 64 | `Anchor1` |
| `0x722` | 1826 | `TesterPhysical_Res_PK_Anchor2` | 64 | `Anchor2` |
| `0x723` | 1827 | `TesterPhysical_Res_PK_Anchor3` | 64 | `Anchor3` |
| `0x724` | 1828 | `TesterPhysical_Res_PK_Anchor4` | 64 | `Anchor4` |
| `0x725` | 1829 | `TesterPhysical_Res_PK_Anchor5` | 64 | `Anchor5` |
| `0x726` | 1830 | `TesterPhysical_Res_PK_Anchor6` | 8 | `Anchor6` |
| `0x727` | 1831 | `TesterPhysical_Res_PK_Anchor7` | 8 | `Anchor7` |
| `0x728` | 1832 | `TesterPhysical_Res_PK_Anchor8` | 8 | `Anchor8` |
| `0x729` | 1833 | `TesterPhysical_Res_PK_Anchor9` | 8 | `Anchor9` |
| `0x750` | 1872 | `TesterFunctional_Req_PK` | 8 | `MasterMcu` |
| `0x14003800` | 2483042304 | `MasterNm` | 8 | `MasterMcu` |

### 16.6 Standalone coverage check

| Information needed when writing Task 6 | Embedded location |
| --- | --- |
| Purpose, original platforms, scope and contribution | Sections 1–5 |
| Actual image target, layer structure, packages and firmware | Sections 7.2–7.6 |
| Ethernet configuration and board boot behavior | Sections 7.7–7.8 and 13.1 |
| CAN timing, FD behavior, selected interface and diagnostic distinctions | Sections 7.9–7.10, 7.21 and 13.4 |
| Real broker roles, image content, commands and endpoints | Section 7.12 and 16.1 |
| Dependency fixes and host/target build separation | Sections 7.13–7.15 |
| Executables, CMake flags, install/copy paths and update behavior | Sections 7.15 and 7.19 |
| Application unit names, dependencies, readiness, restart and shutdown | Section 7.16 and 13.3 |
| Optional CPD, K-Line ownership, Android head-unit launch and logging | Sections 7.19–7.20 |
| Calibration settings, runtime defaults and configuration precedence | Sections 7.19 and 16.1 |
| Public data model, private mapping families, byte layout and CAN identifiers | Sections 16.2–16.5 |
| Results, rationale, skills, lessons and duplicate-task boundaries | Sections 8–11 |
| Source-visible limitations and evidence still unavailable | Sections 12 and 14.4 |
| Chronology and optional provenance | Section 14 |

This reference is a report-writing knowledge base. It preserves the technical account without requiring access to either repository. It does not claim to replace source code for rebuilding the system, vendor electrical documentation for wiring hardware, or measurements that were never recorded.

### 16.7 Service control and status values

These values are extracted from the inspected application's `msg_handler_typedef.hpp`. They explain how scalar public signals carry commands/state without depending on the reader opening a header. They describe the inspected snapshot; the later branch includes key-exchange naming/retry changes, so they do not establish that every historical build used identical internal state names. Schema wire types such as `uint32` can be wider than the local C++ enum's `uint8_t` underlying type.

| Enumeration | Numeric values and source names |
| --- | --- |
| `Status` | 0=`MSG_SUCCESS`; 1=`MSG_ERROR`; 2=`MSG_PENDING` |
| `RangingStatus` | 0=`RANGING_INIT`; 1=`RANGING_START`; 2=`RANGING_STOP`; 3=`RANGING_RESET`; 4=`RANGING_ERROR` |
| `LocalizationStatus` | 0=`LOCALIZE_INIT`; 1=`LOCALIZE_START`; 2=`LOCALIZE_STOP`; 3=`LOCALIZE_RESET`; 4=`LOCALIZE_ERROR` |
| `CPDStatus` | 0=`CPD_STOP`; 1=`CPD_START` |
| `CPDResult` | 0=`CPD_NA`; 1=`CPD_NOPASSENGER`; 2=`CPD_CHILD`; 3=`CPD_ADULT` |
| `BuzzerControl` | 0=`OFF`; 1=`ON` |
| `KeyExchangeState` | 0=`KEYEXCHANGE_INIT`; 1=`KEYEXCHANGE_START`; 2=`KEYEXCHANGE_STOP`; 3=`KEYEXCHANGE_RESET`; 4=`REQUEST_DEFAULT_SESSION`; 5=`CHECK_DEFAULT_SESSION`; 6=`REQUEST_EXTENDED_SESSION`; 7=`CHECK_EXTENDED_SESSION`; 8=`REQUEST_GETSEED_INCAR1`; 9=`CHECK_SEED_INCAR1`; 10=`REQUEST_UNLOCK_INCAR1`; 11=`CHECK_UNLOCK_INCAR1`; 12=`CREATE_SHAREKEY`; 13=`CHECK_RESPONSE_SHAREKEY`; 14=`SEND_ENCRYPTEDKEY`; 15=`CHECK_RESPONSE_ENCRYPTEDKEY`; 16=`REQUEST_ECU_RESET`; 17=`CHECK_ECU_RESET`; 18=`KEYEXCHANGE_COMPLETE`; 253=`KEYEXCHANGE_FAIL` |
| `DoorsControlRequest` | 0=`DOORS_NONE`; 1=`DOORS_LOCK`; 2=`DOORS_UNLOCK` |
| `LightsControlRequest` | 0=`LIGHTS_NONE`; 1=`LIGHTS_ON` |
| `WellcomeZoneRequest` | 0=`WELLCOME_UNKOWN`; 1=`WELLCOME_ON`; 2=`WELLCOME_OFF` |
| `DoorsStatus` | 0=`DOORS_STATUS_INIT`; 1=`DOORS_LOCKED`; 2=`DOORS_UNLOCKED`; 3=`DOORS_ERROR` |
| `KlineServiceStatus` | 0=`KLINE_INIT`; 1=`KLINE_START`; 2=`KLINE_STOP`; 3=`KLINE_RESET`; 4=`KLINE_ERROR` |
| `AnchorIdx` | 0=`NotDefined`; 2=`Anchor2`; 3=`Anchor3`; 4=`Anchor4`; 5=`Anchor5` |
| `SDVZone` | 0=`FRONT_RANGE_0`; 1=`FRONT_RIGHT_RANGE_0`; 2=`BACK_RIGHT_RANGE_0`; 3=`BACK_RANGE_0`; 4=`BACK_LEFT_RANGE_0`; 5=`FRONT_LEFT_RANGE_0`; 6=`FRONT_RANGE_1`; 7=`FRONT_RIGHT_RANGE_1`; 8=`BACK_RIGHT_RANGE_1`; 9=`BACK_RANGE_1`; 10=`BACK_LEFT_RANGE_1`; 11=`FRONT_LEFT_RANGE_1`; 12=`DEAD_ZONE_RANGE` |
| `SDVRange` | 0=`RANGE0`; 1=`RANGE1` |

The shared lifecycle has a separate `service::EServiceState`: START=0, STOP=1, RESET=2, ERROR=3. It should not be confused with the public feature statuses. Public distances use `uint32` and the localization output includes zone/proximity signals; the configured values alone do not establish a measured physical accuracy.

### 16.8 Source-revision set for reproducibility context

The main BSP migration commit records these source Git revisions. They identify the integration's source lineage without requiring access to the historical manifest file:

| Source directory | Revision recorded by BSP migration commit `d28d2e6` |
| --- | --- |
| `sources/meta-alb` | `ff4d84b23d5887aaff3a18043e4322e9ee3fa7ab` |
| `sources/meta-freescale` | `62423c69631d7f7cffe2bd20997412d76caa94ef` |
| `sources/meta-openembedded` | `e621da947048842109db1b4fd3917a02e0501aa2` |
| `sources/meta-qoriq` | `533e78f92774326d48f15adb5982a516fe114ee7` |
| `sources/meta-rust-bin` | `63d677de912551b8f5606ce459748532c6ae529d` |
| `sources/meta-security` | `bc865c5276c2ab4031229916e8d7c20148dfbac3` |
| `sources/meta-virtualization` | `af1db2042caf8021d767dce1b26c08b59b96f3d1` |
| `sources/poky` | `ec220ae083dba35c279192b2249ad03fe238446e` |

The historical 26 June dependency snapshot records `meta-alb` as dirty and also records local changes in the external application checkout. Revisions alone therefore do not encode every local modification used at that moment. The inspected current `meta-alb` HEAD differs from this baseline, and the generated build directory does not match the migration templates, as explained in Section 12. These distinctions are retained to keep configuration intent, source history and actual build evidence separate.

The inspected application HEAD is `dae9b6509f9a881ed70c5aa3c62643cc720f0318`; its broker submodule is clean at `30e5c13abc496d0b39aaa6c25acebb088b9902e3` (package version 0.5.0). For the internship-period runtime, `d1be7533` preserves the same S32G toolchain and board-side runtime directory in the checked comparison; later changes move host orchestration and consolidate the build helper. These source identities complement the BSP layer revisions above.

The source sets, configuration values and inventories in this document support an accurate report about the migration. They do not supply an unrecorded benchmark or convert a historical “working” commit message into a fresh hardware test result.
