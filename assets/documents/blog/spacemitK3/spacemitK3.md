# A cat camera on RISC-V

My cat camera runs on a RISC-V chip, the SpacemiT K3. It reads a USB webcam, looks for cats with a neural network and streams the picture to a browser. One detection takes 0.6 seconds. That is faster than a Raspberry Pi 4 and half the speed of a Raspberry Pi 5, with half of the chip's cores still unused.

The camera is called ObservANT. It is part of my open-source project [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT). This post shows what the chip offers, what the software needed and how fast it is.

## The chip

![Overview of the SpacemiT K3: eight X100 cores for general software, eight A100 cores for AI, memory, graphics, video and links](k3-overview.webp)

Two names are easy to mix up. The K3 is the whole chip, and the [X100](https://www.spacemit.com/products/ai-compute-core/x100) is its CPU core. The K3 has eight X100 cores for ordinary software and eight A100 cores for AI. Both are RISC-V cores with the standard vector extension.

| | X100 | A100 |
| --- | --- | --- |
| Made for | General software | AI models |
| Vector length | 256 bit | 1024 bit |
| L1 cache per core | 64 KB + 64 KB | 32 KB + 32 KB |
| L2 cache per cluster | 4 MB | 1 MB, plus 1.5 MB scratchpad |
| Hypervisor extension | Yes | No |
| In OmniAccelerANT | Runs everything | Not used yet |

For software, the most important word in the datasheet is RVA23. It is a RISC-V profile, a fixed list of features that a chip must have, and vectors are on that list. A Linux distribution that targets RVA23 can rely on a vector unit.

## Three numbers that need a footnote

- **The clock.** SpacemiT's X100 page says 2.5 GHz and its K3 page says 2.4 GHz. The datasheet of 8 December 2026 says 2.2 GHz.
- **60 TOPS.** This counts INT4 calculations with sparse weights, on the A100 cores only.
- **"Like a Cortex-A76".** The Raspberry Pi 5 has that core. In a 7-Zip test on one thread, CNX Software measured 2736 MIPS on a K3 at 2.4 GHz. The Pi 5 reached 3136, so the K3 was 13 % slower.

## One image for every board

![Four steps: cross-build on amd64, publish one tag, pull on the K3, build there](one-image.webp)

I don't build a special system for the K3. My build project [ANTfrastructure](https://github.com/Kataglyphis/ANTfrastructure) compiles one container image for amd64, arm64 and riscv64 and publishes it under one tag. The K3 pulls the same tag as a Raspberry Pi 5 and gets its own architecture. GStreamer, ONNX Runtime and OpenCV are already inside.

The hard part was the vector unit. Setting the compiler's default covers C and C++, but several projects have a switch of their own:

| Project | Switch for riscv64 |
| --- | --- |
| GCC | `--with-arch=rv64gcv…` |
| OpenCV | `CPU_BASELINE=RVV`, `WITH_HAL_RVV=ON` |
| ONNX Runtime | `onnxruntime_USE_RVV=ON` |
| Rust | `target-feature=+v,+zvl128b` |
| gst-plugins-rs | A patch that keeps `RUSTFLAGS` |

A forgotten switch does not break the build. The program just runs without vector code and is slower. That is why a test reads the finished libraries and fails if they contain no vector code.

## From the webcam to the browser

![Five steps: webcam, GStreamer, ONNX Runtime, WebRTC, browser](camera-pipeline.webp)

One Rust service does all the work. GStreamer reads the webcam, a Logitech C270. ONNX Runtime runs the model DEIM-D-FINE-N on the X100 cores, and WebRTC sends the stream to the browser. The page also lists the visits of the last 30 days. The last five arrivals keep a picture and a 10-second video.

The board needed little setup: access rights for the webcam, and open ports in the firewall for the page and the stream. The `.deb` package is built on the board itself in about 8 minutes.

## How fast it is

![Bar chart of one detection: Raspberry Pi 5 0.3 s, SpacemiT K3 0.6 s, Raspberry Pi 4 0.9 s, Raspberry Pi 3 B 2 s](detection-time.webp)

All of these boards run the model on their general-purpose cores. For a cat camera, 0.6 seconds is enough, because a cat usually stays longer than that.

I also compared two models inside the service. The Pi 5 is 1.7 to 1.8 times as fast with both:

| One model run | SpacemiT K3 | Raspberry Pi 5 |
| --- | --- | --- |
| DEIM-D-FINE-N | 592 ms | 332 ms |
| YOLO26n | 404 ms | 233 ms |

YOLO26n is faster, but it carries the AGPL licence. That is why I use DEIM-D-FINE-N.

Waiting for a cat costs little. A viewer costs more, because the service encodes the video once for each viewer:

| Load of the service | SpacemiT K3 | Raspberry Pi 5 |
| --- | --- | --- |
| Idle, share of one core | 1 % | 3 to 4.5 % |
| One viewer, share of one core | 49 % | 18 to 19 % |
| Memory when idle | 245 MB | 180 to 190 MB |

## What comes next

- **Use the A100 cores.** The open question is how fast the same model runs on the AI cores, against 592 ms on the X100 cores. SpacemiT has its own ONNX Runtime build for them, and I still have to bring it together with mine.
- **Use the video unit.** The K3 can encode 4K video in hardware. That could take the largest cost of a viewer off the CPU.
- **Fix 4-bit models.** ONNX Runtime 1.31 crashes on them in its vector code. I have seen this in the QEMU emulator, but not checked it on the chip yet.
- **Build the package automatically.** GitHub offers no riscv64 runner, so I still build the package for the K3 by hand.

## Sources

The timings of my boards come from the OmniAccelerANT documentation. The two tables under "How fast it is" were measured on 14 October 2026.

- [X100 core](https://www.spacemit.com/products/ai-compute-core/x100) and [K3 chip](https://www.spacemit.com/products/keystone/k3), SpacemiT
- [K3 datasheet V1.12](https://github.com/spacemit-com/docs-chip/blob/main/en/key_stone/k3/k3_docs/k3_ds.md), SpacemiT
- [K3 benchmarks](https://www.cnx-software.com/2026/01/23/spacemit-k3-16-core-risc-v-soc-system-information-and-early-benchmarks/), CNX Software
- [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT) and [ANTfrastructure](https://github.com/Kataglyphis/ANTfrastructure), my projects

The slides are in the appendix below.
