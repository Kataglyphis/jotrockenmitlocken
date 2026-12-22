# A cat camera on RISC-V

My cat camera runs on a RISC-V chip, the SpacemiT K3. It reads a USB webcam, looks for cats with a neural network and streams the picture to a browser. One detection takes 0.6 seconds with my default setting, and 0.3 seconds with more threads. The faster setting is about as fast as a Raspberry Pi 5. The chip's AI cores could bring it down to 0.1 seconds, but the camera does not use them yet.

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
| In OmniAccelerANT | Runs everything | Measured, not used yet |

For software, the most important word in the datasheet is RVA23. It is a RISC-V profile, a fixed list of features that a chip must have, and vectors are on that list. A Linux distribution that targets RVA23 can rely on a vector unit.

## Three numbers that need a footnote

- **The clock.** SpacemiT's X100 page says 2.5 GHz and its K3 page says 2.4 GHz. The datasheet of 8 December 2026 says 2.2 GHz.
- **60 TOPS.** This counts INT4 calculations with sparse weights, on the A100 cores only.
- **"Like a Cortex-A76".** The Raspberry Pi 5 has that core. In a 7-Zip test on one thread, CNX Software measured 2736 MIPS on a K3 at 2.4 GHz. The Pi 5 reached 3136, so the K3 was 13 % slower. With all cores, a K3 was [almost twice as fast](https://www.cnx-software.com/2026/06/21/spacemit-k3-pico-itx-risc-v-chassis-kit-review-part-2-what-works-what-doesnt-in-bianbu-os-4-0/), because it has eight X100 cores and the Pi 5 has four.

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

My board is a K3 CoM260 with 16 GB of memory, and it runs Ubuntu 26.04. It needed little setup: access rights for the webcam, and open ports in the firewall for the page and the stream. The `.deb` package is built on the board itself in about 8 minutes.

## How fast it is

![Bar chart of one detection: Raspberry Pi 5 0.3 s, SpacemiT K3 0.6 s, Raspberry Pi 4 0.9 s, Raspberry Pi 3 B 2 s](detection-time.webp)

All of these boards run the model on their general-purpose cores, and each one gives it two threads. That is my default setting. For a cat camera, 0.6 seconds is enough, because a cat usually stays longer than that.

I also compared two models inside the service, again with two threads. The Pi 5 is 1.7 to 1.8 times as fast with both:

| One model run | SpacemiT K3 | Raspberry Pi 5 |
| --- | --- | --- |
| DEIM-D-FINE-N | 592 ms | 332 ms |
| YOLO26n | 404 ms | 233 ms |

YOLO26n is faster, but it carries the AGPL licence. That is why I use DEIM-D-FINE-N.

### Is that a fair comparison?

Only partly. Every board runs the same program, the same model and the same number of threads. But a Pi 5 has four cores, and the K3 has eight X100 cores. Two threads leave most of the K3 idle. So I also measured the K3 with more threads:

| DEIM-D-FINE-N in the service | Two threads | Best setting |
| --- | --- | --- |
| SpacemiT K3 | 597 ms | 281 ms with seven threads |
| Raspberry Pi 5 | 332 ms | 332 ms with two threads |

With equal threads the Pi 5 is 1.8 times as fast. With the best setting of each, the two boards are about level: the K3 is slightly ahead, but it needs almost all its X100 cores for that. On the Pi 5, four threads were no faster than two. The K3 values are new, so its 597 ms differ a little from the 592 ms above. I did not measure the Pi 5 again.

Two things are still open. The software is not equally tuned: my RISC-V build of ONNX Runtime uses faster convolution code, and the same option for Arm is off by default. I have not tried it yet, so the Pi 5 may still get faster. I have not measured the Pi 5's power, and I did not compare prices.

### What the AI cores can do

![Bar chart of one model run with eight threads: X100 232 ms, A100 204 ms, A100 with 16-bit numbers 100 ms](ai-cores.webp)

The A100 cores are 2.3 times as fast as the X100 cores, if the model uses 16-bit numbers. On my test photo it gives the same detections as before. This is a benchmark of the model alone, and it needs SpacemiT's own version of ONNX Runtime. My version runs on the A100 cores too, but it knows nothing about their AI instructions and needs 719 ms.

### What it draws at the wall

![Bar chart of the energy for one model run: X100 5.7 joules, A100 4.5, A100 with 16-bit numbers 2.2](energy.webp)

My K3 hangs on a smart plug that measures power. While the camera waits, the plug shows about 13 W for the whole board. With the model running on all X100 cores it shows 25 W, and with the A100 cores and 16-bit numbers 22 W. The A100 cores also finish much sooner, so one detection takes them less than half the energy.

![The plug's own page while the AI cores work, with its name replaced](smart-plug.webp)

Please compare these values, but don't take them as exact. The plug shows 295 V, and a socket has about 230 V, so it was never calibrated. The comparison still holds, because every value has the same error.

### What waiting and watching cost

Waiting for a cat costs little. A viewer costs more, because the service encodes the video once for each viewer. This table compares my setups, not only the chips: the K3 has a USB webcam, and the Pi 5 boards have Raspberry Pi cameras.

| Load of the service | SpacemiT K3 | Raspberry Pi 5 |
| --- | --- | --- |
| Idle, share of one core | 1 % | 3 to 4.5 % |
| One viewer, share of one core | 49 % | 18 to 19 % |
| Memory when idle | 245 MB | 180 to 190 MB |

## What comes next

- **Use the A100 cores in the camera.** SpacemiT's software for them works only with its own ONNX Runtime build, and my images ship mine. That should change: SpacemiT [says in its source code](https://github.com/spacemit-com/onnxruntime/commit/ce7a3f633390fe1b852d897cb538fb813a2c59f1) that the next version loads into a normal ONNX Runtime 1.31.1 as a plug-in. My build is set to the same version. The cores also need a long test first, because another owner of this board [reports stalls](https://github.com/spacemit-com/linux-6.18/issues/17) under full load.
- **Use the video unit.** The K3 can encode 4K video in hardware. That could take the largest cost of a viewer off the CPU.
- **Fix 4-bit models.** ONNX Runtime 1.31 crashes on them in its vector code. I have seen this in the QEMU emulator, but not checked it on the chip yet.
- **Build the package automatically.** GitHub offers no riscv64 runner, so I still build the package for the K3 by hand.

## Sources

The timings of my boards come from the OmniAccelerANT documentation. The Raspberry Pi values, the comparison of two models and the load of the service are from 14 October 2026. I measured the K3 with more threads, its AI cores and its power on 22 December 2026.

- [X100 core](https://www.spacemit.com/products/ai-compute-core/x100) and [K3 chip](https://www.spacemit.com/products/keystone/k3), SpacemiT
- [K3 datasheet V1.12](https://github.com/spacemit-com/docs-chip/blob/main/en/key_stone/k3/k3_docs/k3_ds.md), SpacemiT
- [K3 benchmarks](https://www.cnx-software.com/2026/01/23/spacemit-k3-16-core-risc-v-soc-system-information-and-early-benchmarks/) and [K3 review](https://www.cnx-software.com/2026/06/21/spacemit-k3-pico-itx-risc-v-chassis-kit-review-part-2-what-works-what-doesnt-in-bianbu-os-4-0/), CNX Software
- [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT) and [ANTfrastructure](https://github.com/Kataglyphis/ANTfrastructure), my projects

The slides are in the appendix below.
