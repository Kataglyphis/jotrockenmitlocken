# A cat camera on RISC-V

My cat camera runs on a RISC-V chip, the SpacemiT K3. It reads a USB webcam, looks for cats with a neural network and streams the picture to a browser. The chip also has eight cores made for AI, and my camera does not use them yet. So I tested them twice:

- **Computer vision.** The AI cores find my cats in 100 ms. The normal cores need 236 ms and three times the energy. The answers are just as good.
- **A language model as an agent.** I ask my camera questions, and a model on the K3 looks up the answers. The best of three models gets 22 of 26 answers right and needs 33 seconds for one.

The camera is called ObservANT. It is part of my open-source project [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT). This post shows the chip, what the software needed and both benchmarks. You can also download their data: the CSV files are below the text.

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

### What waiting and watching cost

Waiting for a cat costs little. A viewer costs more, because the service encodes the video once for each viewer. This table compares my setups, not only the chips: the K3 has a USB webcam, and the Pi 5 boards have Raspberry Pi cameras.

| Load of the service | SpacemiT K3 | Raspberry Pi 5 |
| --- | --- | --- |
| Idle, share of one core | 1 % | 3 to 4.5 % |
| One viewer, share of one core | 49 % | 18 to 19 % |
| Memory when idle | 245 MB | 180 to 190 MB |

## Benchmark 1: Computer vision

The first benchmark is the job my camera does all day: find the cat. It compares the two halves of the chip with the same model and the same picture. The X100 cores run my own build of ONNX Runtime. The A100 cores run SpacemiT's version, because only that one knows their AI instructions.

![Two cats, each with a box around it and the label cat](cats-found.webp)

These are Summy and Thundy, found by the AI cores.

![Load of the 16 cores: first the X100 cores are busy, then the A100 cores](cores-load.webp)

And this is how it looks on the board: the work moves from one half of the chip to the other.

### Speed

![Bar chart of one detection with eight threads: X100 236 ms, A100 203 ms, A100 with 16-bit numbers 100 ms](ai-cores.webp)

At their best, the A100 cores are 2.4 times as fast. That needs two things: SpacemiT's software, and a model with 16-bit numbers instead of 32-bit ones. My own build runs on the A100 cores too, but it needs 719 ms there.

The A100 cores are also steadier. 95 % of their runs stay under 103 ms. On the X100 cores that value is 552 ms, because my live camera works there at the same time.

### Energy

![Bar chart of the energy for one detection: X100 5.9 joules, A100 4.4, A100 with 16-bit numbers 1.9](energy.webp)

My K3 hangs on a smart plug that measures power. While the camera waits, the plug shows about 13 W for the whole board. With the model on all X100 cores it shows 25 W, and with the A100 cores and 16-bit numbers 19 W. The A100 cores also finish much sooner, so one detection takes them a third of the energy.

![The plug's own page while the AI cores work, with its name replaced](smart-plug.webp)

Please compare these values, but don't take them as exact. The plug shows 295 V, and a socket has about 230 V, so it was never calibrated. The comparison still holds, because every value has the same error.

### Accuracy

A fast answer is worth nothing if it is wrong. So both halves of the chip looked at the same 500 photos of [COCO](https://cocodataset.org), a public photo set with marked objects. The score is COCO's average precision. It says how many objects the model finds and how well its boxes fit:

| Cores | All objects | Cats only |
| --- | --- | --- |
| X100 | 46.8 % | 86.2 % |
| A100 | 46.8 % | 86.2 % |
| A100 with 16-bit numbers | 46.7 % | 85.5 % |

The fast setting costs 0.1 points. My PC reaches 46.8 % with the same model.

### Is the K3 faster than a Raspberry Pi 5?

That depends on the setting. My camera gives the model two threads on every board, and then the Pi 5 is 1.8 times as fast. But a Pi 5 has four cores, and the K3 has eight X100 cores, so two threads leave most of the K3 idle. I also measured the K3 with more threads:

| DEIM-D-FINE-N in the camera service | Two threads | Best setting |
| --- | --- | --- |
| SpacemiT K3, X100 cores | 597 ms | 281 ms with seven threads |
| Raspberry Pi 5 | 332 ms | 332 ms with two threads |

With the best setting of each, the two boards are about level. On the Pi 5, four threads were no faster than two. I measured the K3 again for this table, so its 597 ms differ a little from the 592 ms above. With the A100 cores the K3 would be clearly ahead, but my camera does not use them yet.

Two things are still open. The software is not equally tuned: my RISC-V build of ONNX Runtime uses faster convolution code, and the same option for Arm is off by default. I have not tried it yet, so the Pi 5 may still get faster. I have not measured the Pi 5's power either, and I did not measure its speed again.

## Benchmark 2: A language model as an agent

My camera can also talk. I ask it something, for example how many visits there were yesterday, and a language model answers. It is a small agent: the model picks a tool, ObservANT looks into its visit log, and the model reads the result. A change, such as a new name for the camera, needs my approval.

![Five steps: question, the language model picks a tool, ObservANT looks into its log, the model answers, I approve changes](agent-flow.webp)

In this benchmark everything runs on the K3: the camera service on the X100 cores, and the language model on the A100 cores with [llama.cpp](https://github.com/ggml-org/llama.cpp). No cloud, no graphics card. The agent is newer than my last release, so the camera in my room does not have it yet. I tested a second copy of ObservANT on the same board. This is how it looks in the browser:

![The model explains which tool it needs and then answers: there were 7 visits on 12 December 2026](agent-answer.webp)

When I ask for a change, the page first shows what the model wants to do:

![I ask for a new camera name, and the page shows the buttons Deny and Approve](agent-approve.webp)

I tested three open models, and each one had to pass two tests:

- **26 questions to my camera.** They ask for counts, times and comparisons, for things the log does not know, and for changes of settings. Three of them are in German. The visits are invented, because my real log shows when I am at home. A script checks every answer against the log.
- **42 tool-use cases** from my project [OrchestrANT](https://github.com/Kataglyphis/OrchestrANT). Does the model call the right tool with the right values? And does it leave the tools alone when it needs none?

### Right answers

![Right answers in percent: Qwen3 4B 85 and 95, Qwen3.5 2B 62 and 93, LFM2.5 8B-A1B 58 and 88](agent-right.webp)

| Model | Questions to my camera | Tool-use cases | Time per question | Energy per question |
| --- | --- | --- | --- | --- |
| Qwen3 4B | 22 of 26 | 40 of 42 | 33 s | 790 J |
| Qwen3.5 2B | 16 of 26 | 39 of 42 | 11 s | 236 J |
| LFM2.5 8B-A1B | 15 of 26 | 37 of 42 | 15 s | 393 J |

Some things went well with all three models. None of them invented a colour for the cat, a temperature or an owner's name. And no setting changed without a yes. That does not depend on the model: ObservANT itself waits for the approval.

The mistakes are just as interesting. These answers are shortened:

| Model | I asked | It said | Right |
| --- | --- | --- | --- |
| Qwen3 4B | When did the last visit on 10 December begin? | At 06:12. | 21:07 |
| Qwen3.5 2B | How many visits were there on 12 December? | 9, without a look into the log. | 7 |
| LFM2.5 | How many visits were there yesterday? | None. | 3 |
| LFM2.5 | Turn the picture by 180 degrees. | No tool can do that. | One can. |

25 of the 78 answers from the A100 cores were wrong, and 7 of those found no visits at all. The log has them. But the tool lists only the last days, and the models took a missing day for an empty one. So a better model is not the only way to better answers. The tool has to say what it leaves out, and that is on my list now.

### Time and energy

The most reliable model is also the slowest: Qwen3 4B needs 33 seconds for a question, Qwen3.5 2B only 11. That is the whole wait, with every round: the model picks a tool, reads the result and then answers. One question to Qwen3 4B costs 790 joules at the wall. A 10-watt lamp needs as much in 79 seconds.

![Two bar charts for three models on both kinds of cores: time per question and energy per question](agent-time.webp)

About 15 of the 33 seconds are my own fault. ObservANT writes the current time near the top of the instructions, and the list of tools comes after it. llama.cpp can keep a text only up to its first change. So for most questions, Qwen3 4B reads about 1000 tokens again. The data shows it: question 17 took 30 seconds. Question 18 came within the same minute and took 7. The time has to move behind the tools, and that is on my list too.

LFM2.5 is a mixture of experts. It has 8 billion parameters, but it uses only a part of them for each word. That makes it fast. But it is built to think before it answers. With its thoughts, a simple tool call took 12 to 18 seconds instead of 7. So I turned them off, and that probably costs it some right answers.

### Are the A100 cores faster here too?

![Two bar charts with the tokens per second of three models, for reading and for writing, on the A100 and on the X100 cores](llm-speed.webp)

Yes, but less than with the pictures. The speed is counted in tokens, and a token is a word or a part of one. All three models write about 1.6 times as fast as on the X100 cores, and each token takes about 40 % less energy. The detector was 2.4 times as fast.

I also asked all 26 questions with the models on the X100 cores:

| Model | A100 cores | X100 cores |
| --- | --- | --- |
| Qwen3 4B | 22 right, 33 s, 790 J | 20 right, 44 s, 1117 J |
| Qwen3.5 2B | 16 right, 11 s, 236 J | 17 right, 16 s, 394 J |
| LFM2.5 8B-A1B | 15 right, 15 s, 393 J | 15 right, 22 s, 544 J |

So an answer takes 25 to 32 % less time on the A100 cores, and 28 to 40 % less energy. The answers themselves are not better there. I take one or two more or fewer as chance: the prompt holds the current time, so no two runs are the same.

There is also a catch. The longer the text, the slower a model writes, because it looks back at everything for each new word. Qwen3 4B starts with 9.7 tokens per second. After 1100 tokens it writes 5.7, and after 2600 only 3.5. An agent works with long texts: the instructions, the facts and the results of the tools all count.

## The data

These files hold the data of both benchmarks, so you can check my charts or make your own. They are in the appendix below:

| File | Holds |
| --- | --- |
| `k3-vision-speed.csv` | Time, power, energy and heat of the detector on 1, 2, 4 and 8 threads |
| `k3-vision-accuracy.csv` | The detector's scores on the 500 photos |
| `k3-llm-agent.csv` | All questions to my camera, with the right answer, the models' answers, their time and their energy |
| `k3-llm-tools.csv` | The 42 tool-use cases for each model |
| `k3-llm-speed.csv` | Tokens per second and energy on both kinds of cores |

The scripts are in [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT). If you own a K3, you can repeat both benchmarks.

## What comes next

- **Bring the agent to my real camera.** It comes with the next release of OmniAccelerANT.
- **Make the agent faster and better.** The current time has to stand after the tools, and the list of visits has to say which days it leaves out.
- **Use the A100 cores in the camera.** SpacemiT's software for them works only with its own ONNX Runtime build, and my images ship mine. That should change: SpacemiT [says in its source code](https://github.com/spacemit-com/onnxruntime/commit/ce7a3f633390fe1b852d897cb538fb813a2c59f1) that the next version loads into a normal ONNX Runtime 1.31.1 as a plug-in. My build is set to the same version. The cores also need a long test first, because another owner of this board [reports stalls](https://github.com/spacemit-com/linux-6.18/issues/17) under full load.
- **Use the scratch memory of the A100 cores.** They have fast memory of their own. llama.cpp has faster code for it, but that code needs a library from SpacemiT that I have not installed yet. It could help the agent most, because the agent works with long texts.
- **Use the video unit.** The K3 can encode 4K video in hardware. That could take the largest cost of a viewer off the CPU.
- **Fix 4-bit models in ONNX Runtime.** Version 1.31 crashes on them in its vector code. I have seen this in the QEMU emulator, but not checked it on the chip yet. The language models in this post run in llama.cpp, so they are not affected.
- **Build the package automatically.** GitHub offers no riscv64 runner, so I still build the package for the K3 by hand.

## Sources

I measured both benchmarks on my board on 22 December 2026. The Raspberry Pi values, the comparison of two models and the load of the service are from 14 October 2026, out of the OmniAccelerANT documentation.

- [X100 core](https://www.spacemit.com/products/ai-compute-core/x100) and [K3 chip](https://www.spacemit.com/products/keystone/k3), SpacemiT
- [K3 datasheet V1.12](https://github.com/spacemit-com/docs-chip/blob/main/en/key_stone/k3/k3_docs/k3_ds.md), SpacemiT
- [K3 benchmarks](https://www.cnx-software.com/2026/01/23/spacemit-k3-16-core-risc-v-soc-system-information-and-early-benchmarks/) and [K3 review](https://www.cnx-software.com/2026/06/21/spacemit-k3-pico-itx-risc-v-chassis-kit-review-part-2-what-works-what-doesnt-in-bianbu-os-4-0/), CNX Software
- [llama.cpp on the K3](https://github.com/ggml-org/llama.cpp/blob/master/docs/build-riscv64-spacemit.md), with its own speed table
- [COCO](https://cocodataset.org), the photo set
- [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT), [OrchestrANT](https://github.com/Kataglyphis/OrchestrANT) and [ANTfrastructure](https://github.com/Kataglyphis/ANTfrastructure), my projects

The slides and the CSV files are in the appendix below.
