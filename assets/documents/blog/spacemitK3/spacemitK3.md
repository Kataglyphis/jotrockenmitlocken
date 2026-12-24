# AI on RISC-V: computer vision and an LLM agent

It started as a cat camera. Now a small RISC-V board in my home does two AI jobs, without a cloud and without a graphics card. The chip is the SpacemiT K3. It has eight X100 cores for ordinary software and eight A100 cores made for AI. (They have nothing to do with Nvidia's A100.) I tested both kinds of cores with both jobs:

- **Computer vision.** A neural network finds objects in pictures. It knows 80 kinds, from people to cats. The A100 cores need 43 ms for a picture. The X100 cores need 236 ms, and the board draws a little more power.
- **A language model as an agent.** It answers questions, uses tools and asks before it changes something. With the newest version of my agent, the best of three models gets 26 of 26 answers right and needs about 16 seconds for one.

I do this project to show how much RISC-V can already do. PyTorch, ONNX Runtime, llama.cpp, NumPy, OpenCV, FFmpeg, GStreamer, Python, Rust, GCC and Clang all run on this board. I have used it for months, and it already works quite well. So this post shows that AI is possible on RISC-V with modern open-source tools. It does not show the best possible speed, because that can still grow.

The software is my open-source project [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT), and its camera service is called ObservANT. This post starts with all results and the future of the AI cores. Then it shows the chip, the software and both benchmarks in detail. You can also download the data: the CSV files are below the text.

This is my board. The K3 sits under the black cooler, and the webcam next to it is the one my camera uses:

![My board with the SpacemiT K3: a black cooler with a fan, USB and network ports, and a Logitech webcam in my hand](k3-board.webp)

![The board's box, with the words RISC-V, AI CPU K3, RVA23 Profile Chip](k3-box.webp)

## Two short films

Press the play button to start a film. It starts without sound, and you can turn the sound on in the player.

[![My cat camera finds a cat at the feeding trough and lists the visit](film-cat-camera.webp)](K3-Cat-Camera.mp4)

This is my cat camera. The film replays a real visit, but the times are invented. Everything except the cat is pixelated, because this is my home. This camera runs on a Raspberry Pi, with the same software as the K3.

[![I ask my camera about the cat visits, and a language model answers and turns the picture after my yes](film-llm-agent.webp)](K3-LLM-Agent.webm)

Here the language model Qwen3 4B answers on the AI cores of the K3. The recording runs in real time, without a cut. The visits are invented, and the camera picture is a photo of my cats with a new background. I added the sounds to both films later.

## All key measurements

I measured everything on my own K3 with 16 GB of memory:

| | X100 cores | A100 cores | Gain |
| --- | --- | --- | --- |
| Vision: one detection | 236 ms | 43 ms | 5.5 times |
| Vision: power of the whole board | 25 W | 23 W | Similar |
| Vision: accuracy on 500 photos | 46.8 % | 46.7 % | Same |
| LLM: Qwen3 4B reads | 47 tokens/s | 90 tokens/s | 1.9 times |
| LLM: Qwen3 4B writes | 5.8 tokens/s | 9.5 tokens/s | 1.6 times |
| Agent: time for one answer | 44 s | 23 s | 2.0 times |
| Agent: power of the whole board | 25 W | 25 W | Same |
| Agent: right answers | 20 of 26 | 23 of 26 | Similar |

The agent in this table is the first version, because I tested only that one on both kinds of cores. The newest version gets 26 of 26 on the A100 cores and needs about 16 seconds. More about it stands in benchmark 2.

A token is a word or a part of one. I don't call 23 right answers better than 20, because a few more or fewer are chance. The power is for the whole board, which never drew more than about 27 W. The A100 cores use their own fast memory here, and I measured the language model on the X100 cores one day earlier. The vision result for the A100 cores also uses SpacemiT's new plugin, which is only a few weeks old. With the older software, as in benchmark 1 below, it was 100 ms.

These are the three language models on the A100 cores, all without the fast memory and with the first version of the agent:

| | Qwen3 4B | Qwen3.5 2B | LFM2.5 8B-A1B |
| --- | --- | --- | --- |
| Questions to my camera | 22 of 26 | 16 of 26 | 15 of 26 |
| Tool-use cases | 40 of 42 | 39 of 42 | 37 of 42 |
| Time for one answer | 33 s | 11 s | 15 s |
| Power of the whole board | 24 W | 22 W | 26 W |
| Reads | 76 tokens/s | 90 tokens/s | 82 tokens/s |
| Writes | 9.7 tokens/s | 15.0 tokens/s | 19.5 tokens/s |

## What the A100 cores could reach

My two benchmarks are only the start. SpacemiT publishes [its own results](https://github.com/spacemit-com/spacemit-ep-benchmark/blob/main/reports/latest_k3_ort_default.md) for a K3 with its newest software. These four models passed SpacemiT's accuracy test:

![Bar chart of SpacemiT's results on eight A100 cores: ResNet-50 10 ms, YOLO11n 14 ms, ViT-B/16 29 ms, SenseVoice 57 ms](a100-models.webp)

- **YOLO11n finds objects in 14 ms.** That is about 73 pictures per second, and live video needs about 30.
- **ResNet-50 runs six times as fast as on the X100 cores**, with 16-bit numbers and four threads on both. With 32-bit numbers it is only 1.2 times as fast. So the small number format is the key, just as in my own test.
- **Speech works too.** SenseVoice is a model that turns speech into text.

SpacemiT measured these numbers on its own board. My detector is a different model, so I cannot promise 14 ms for it. And not everything is finished: in the same run, 22 of 144 accuracy tests failed, many of them for detectors with 8-bit numbers.

### How close is my board to the official numbers?

For two models I can compare. SpacemiT's results above include ResNet-50, and the [llama.cpp documentation](https://github.com/ggml-org/llama.cpp/blob/master/docs/build-riscv64-spacemit.md) has the speed of Qwen3 4B. All runs use eight A100 cores:

| | Official | My K3 | I reach |
| --- | --- | --- | --- |
| ResNet-50, one picture | 10.3 ms | 11.6 ms | 89 % |
| Qwen3 4B reads | 79.7 tokens/s | 89.8 tokens/s | 113 % |
| Qwen3 4B writes | 11.3 tokens/s | 9.5 tokens/s | 84 % |

My first try with ResNet-50 took 33 ms, and more cores hardly helped. The A100 cores have fast memory of their own, and the software needs a small library from SpacemiT to use it. With this library the time fell to 11.6 ms. The language model gains less: Qwen3 4B reads 19 % faster and writes 11 % faster than on the same day without it.

The tests are not quite equal. My ResNet-50 is another file of the same model. For the language model, the official test reads 128 tokens and mine 512. Benchmark 2 below is without the fast memory, because I found the library later. I then asked Qwen3 4B all 26 questions again: with the fast memory it needs 23 seconds for one instead of 30 on the same day.

### The AI cores become a plugin

![Four steps: before, SpacemiT's software needed its own ONNX Runtime; now it is a plugin; next, I build it into my image; the goal is one program for every board](plugin-steps.webp)

My programs run neural networks with ONNX Runtime. Until now, SpacemiT's software for the A100 cores worked only with SpacemiT's own version of it, and my images ship a normal one. That is why my camera still uses only the X100 cores.

This is changing. SpacemiT has published the source code of a [plugin](https://github.com/spacemit-com/spacemit-ep) under the MIT licence. It loads into any normal ONNX Runtime from version 1.31.1, and my image ships exactly that version. It already loads plugins for chips from Nvidia, AMD, Intel and Qualcomm in the same way. So the goal is one program for all my boards, and each board brings its own accelerator.

There is no finished package yet, so I built version 2.1.0-a4 from its source. It runs on my board, and my detector is 2.3 times as fast as with the old software:

![Bar chart of my detector: X100 cores 236 ms, A100 cores with the old software 101 ms, with the new plugin 59 ms, and with the fast memory 43 ms](plugin-speed.webp)

That is 23 pictures per second. The accuracy is the same, 46.7 % on 500 photos, and the whole board draws 23 W instead of 20 W. The old software gets faster with the fast memory too, but only to 85 ms.

This is an early version, and my test took minutes, not days. I measured it with SpacemiT's package of ONNX Runtime 1.31.1. Then I tried the ONNX Runtime from my own image: it needs the same 42 ms and finds exactly the same boxes. The next step is to ship the plugin in this image.

### What this board could do next

- **Live detection:** find objects in every picture of a video. With 23 pictures per second my detector is close.
- **Talk to it:** speech in, the agent in the middle, speech out.
- **See and explain:** a model that describes a picture in words.
- **Two jobs at once:** vision on some A100 cores and the language model on the others.

One test comes first. Another owner of this board [reports stalls](https://github.com/spacemit-com/linux-6.18/issues/17) when all A100 cores work for minutes. My longest run took 16 minutes, with short breaks, and showed none. A device at home runs day and night, so I want to see a whole day without a problem.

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
| In OmniAccelerANT | Runs everything | Both benchmarks, not yet the camera |

The scratchpad is the fast memory that you will meet again in this post. It is small: 1.5 MB for each group of four A100 cores, so 3 MB in all. Think of a kitchen. The normal memory is the pantry, and the fast memory is the worktop: little space, but everything on it is at hand. My language model has 2.4 GB, so the software brings it piece by piece.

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

## The first project: a camera

![Five steps: webcam, GStreamer, ONNX Runtime, WebRTC, browser](camera-pipeline.webp)

ObservANT is a camera that finds my cats. One Rust service does all the work. GStreamer reads the webcam, a Logitech C270. ONNX Runtime runs the model DEIM-D-FINE-N on the X100 cores, and WebRTC sends the stream to the browser. The page also lists the visits of the last 30 days. The last five arrivals keep a picture and a 10-second video.

My board is a K3 CoM260 with 16 GB of memory, and it runs Ubuntu 26.04. It needed little setup: access rights for the webcam, and open ports in the firewall for the page and the stream. The `.deb` package is built on the board itself in about 8 minutes.

### How fast it is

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

The first benchmark is finding objects in pictures. It compares the two halves of the chip with the same model and the same picture. The X100 cores run my own build of ONNX Runtime. The A100 cores run SpacemiT's version, because only that one knows their AI instructions.

![Two cats, each with a box around it and the label cat](cats-found.webp)

These are Summy and Thundy, found by the AI cores. I replaced the background of the photo, but the boxes are the real result.

![Load of the 16 cores: first the X100 cores are busy, then the A100 cores](cores-load.webp)

And this is how it looks on the board: the work moves from one half of the chip to the other.

This benchmark uses SpacemiT's older software, version 2.0.9. The new plugin is faster still, as shown above.

### Speed

![Bar chart of one detection with eight threads: X100 236 ms, A100 203 ms, A100 with 16-bit numbers 100 ms](ai-cores.webp)

At their best, the A100 cores are 2.4 times as fast. That needs two things: SpacemiT's software, and a model with 16-bit numbers instead of 32-bit ones. My own build runs on the A100 cores too, but it needs 719 ms there.

The A100 cores are also steadier. 95 % of their runs stay under 103 ms. On the X100 cores that value is 552 ms, because my live camera works there at the same time.

### Power

![Bar chart of the whole board's power: at rest 13 watts, X100 25, A100 22, A100 with 16-bit numbers 19, with the new plugin 23](power.webp)

My K3 hangs on a smart plug that measures power. While the camera waits, the plug shows about 13 W for the whole board. With the model on all X100 cores it shows 25 W, and with the A100 cores and 16-bit numbers 19 W. With the new plugin and the fast memory the plug shows 23 W. So the A100 cores are 5.5 times as fast as the X100 cores and still draw a little less power.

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

| Model | Questions to my camera | Tool-use cases | Time per question | Power of the board |
| --- | --- | --- | --- | --- |
| Qwen3 4B | 22 of 26 | 40 of 42 | 33 s | 24 W |
| Qwen3.5 2B | 16 of 26 | 39 of 42 | 11 s | 22 W |
| LFM2.5 8B-A1B | 15 of 26 | 37 of 42 | 15 s | 26 W |

Some things went well with all three models. None of them invented a colour for the cat, a temperature or an owner's name. And no setting changed without a yes. That does not depend on the model: ObservANT itself waits for the approval.

The mistakes are just as interesting. These answers are shortened:

| Model | I asked | It said | Right |
| --- | --- | --- | --- |
| Qwen3 4B | When did the last visit on 10 December begin? | At 06:12. | 21:07 |
| Qwen3.5 2B | How many visits were there on 12 December? | 9, without a look into the log. | 7 |
| LFM2.5 | How many visits were there yesterday? | None. | 3 |
| LFM2.5 | Turn the picture by 180 degrees. | No tool can do that. | One can. |

25 of the 78 answers from the A100 cores were wrong, and 7 of those found no visits at all. The log has them. But the tool lists only the last days, and the models took a missing day for an empty one. So a better model is not the only way to better answers, and I changed the agent. The result is below, under “The newest agent”.

### Time and power

The most reliable model is also the slowest: Qwen3 4B needs 33 seconds for a question, Qwen3.5 2B only 11. That is the whole wait, with every round: the model picks a tool, reads the result and then answers. The power hardly depends on the model: the whole board draws 22 to 26 W.

![Two bar charts for three models on both kinds of cores: time per question and power of the whole board](agent-time.webp)

About 15 of the 33 seconds are my own fault. ObservANT writes the current time near the top of the instructions, and the list of tools comes after it. llama.cpp can keep a text only up to its first change. So for most questions, Qwen3 4B reads about 1000 tokens again. The data shows it: question 17 took 30 seconds. Question 18 came within the same minute and took 7. The newest version of the agent sends no time at all.

That changes how long I wait for the first word. I tried an agent that sends the time after the tools, with the fast memory:

| Prompt | Tokens to read | Time to read |
| --- | --- | --- |
| First question after the start | 1121 | 14.7 s |
| The same question, one minute later | 31 | 2.4 s |
| “Rename this camera to Garden.” right after it | 11 | 0.9 s |

So only the first question has a long pause. After that the model already knows its instructions.

LFM2.5 is a mixture of experts. It has 8 billion parameters, but it uses only a part of them for each word. That makes it fast. But it is built to think before it answers. With its thoughts, a simple tool call took 12 to 18 seconds instead of 7. So I turned them off, and that probably costs it some right answers.

### The newest agent: 26 of 26

My first agent gave the model a summary of the last seven days with every question. That was meant to help, but it was the biggest mistake. The models took the summary for the whole log. Asked about an older day, they answered "no visits" and never looked.

So the new agent tells the model almost nothing: the name of the camera and the dates of today and yesterday. For everything else the model has to look into the log. I changed three more things:

- **An empty day says more.** The tool now names the latest visit before that day, so a model does not take an empty day for an empty log.
- **Clear names.** The tool now says "first visit began" and "last visit began". Before, a model read the last visit as the first.
- **Shorter lists.** A list ends at 50 visits, but the count covers all of them. Qwen3 4B once read a list of 178 visits for three minutes.

These are the same 26 questions on the A100 cores with the fast memory:

| Model | Right answers | Time per question | Power of the board |
| --- | --- | --- | --- |
| Qwen3 4B | 26 of 26 | 16 s | 26 W |
| Qwen3.5 2B | 21 of 26 | 9 s | 25 W |
| LFM2.5 8B-A1B | 13 of 26 | 12 s | 27 W |

Qwen3 4B now gets every answer right. A little luck is part of it: in both questions that compare two days, the day I name first is the right one. So I also tried two other invented logs on my PC. Qwen3 4B got 52 of 52 right there, and my first agent only 42.

LFM2.5 does not get better. It often calls one tool after the other until its turns are over, and then there is no answer. So the agent and the model have to fit together, and mine now fits Qwen3 4B best.

### Are the A100 cores faster here too?

![Two bar charts with the tokens per second of three models, for reading and for writing, on the A100 and on the X100 cores](llm-speed.webp)

Yes, but less than with the pictures. The speed is counted in tokens, and a token is a word or a part of one. All three models write about 1.6 times as fast as on the X100 cores, at about the same power. The detector was 2.4 times as fast.

I also asked all 26 questions with the models on the X100 cores:

| Model | A100 cores | X100 cores |
| --- | --- | --- |
| Qwen3 4B | 22 right, 33 s, 24 W | 20 right, 44 s, 25 W |
| Qwen3.5 2B | 16 right, 11 s, 22 W | 17 right, 16 s, 24 W |
| LFM2.5 8B-A1B | 15 right, 15 s, 26 W | 15 right, 22 s, 25 W |

So an answer takes 25 to 32 % less time on the A100 cores, at about the same power. The answers themselves are not better there. I take one or two more or fewer as chance: the prompt holds the current time, so no two runs are the same.

There is also a catch. The longer the text, the slower a model writes, because it looks back at everything for each new word. Qwen3 4B starts with 9.7 tokens per second. After 1100 tokens it writes 5.7, and after 2600 only 3.5. An agent works with long texts: the instructions, the facts and the results of the tools all count.

## The data

These files hold the data of both benchmarks, so you can check my charts or make your own. They are in the appendix below:

| File | Holds |
| --- | --- |
| `k3-vision-speed.csv` | Time, power, energy and heat of the detector on 1, 2, 4 and 8 threads |
| `k3-vision-plugin.csv` | The detector with SpacemiT's old software and the new plugin, with and without the fast memory (TCM) |
| `k3-vision-accuracy.csv` | The detector's scores on the 500 photos |
| `k3-llm-agent.csv` | All questions to my camera, with the right answer, the models' answers, their time and their energy |
| `k3-llm-agent-scratch-memory.csv` | The same questions to Qwen3 4B on one day, with and without the fast memory (TCM) |
| `k3-llm-agent-lookup.csv` | The same questions to the newest agent, with all three models |
| `k3-llm-tools.csv` | The 42 tool-use cases for each model |
| `k3-llm-speed.csv` | Tokens per second and energy on both kinds of cores |

The scripts are in [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT). If you own a K3, you can repeat both benchmarks.

## What comes next

- **Bring the agent to my real camera.** It comes with the next release of OmniAccelerANT.
- **Ask harder questions.** Qwen3 4B gets all 26 right now, so the test needs new ones.
- **Ship the plugin for the A100 cores.** It runs with the ONNX Runtime from my image. Now the image has to bring it along, and ObservANT needs a setting for it.
- **Fix 4-bit models in ONNX Runtime.** Version 1.31 crashes on them in its vector code. I have seen this in the QEMU emulator, but not checked it on the chip yet. The language models in this post run in llama.cpp, so they are not affected.
- **Build the package automatically.** GitHub offers no riscv64 runner, so I still build the package for the K3 by hand.

## Future work: interesting to investigate

My numbers are the best I have measured so far, not the maximum of this chip. I have measured none of these ideas yet:

- **An 8-bit detector.** My detector uses 16-bit numbers on the A100 cores. Smaller ones could be faster than 43 ms, if the accuracy survives.
- **16-bit numbers on the X100 cores.** ONNX Runtime has a switch for it, but it is off in my build.
- **Both halves of the chip together.** The camera could stay on the X100 cores while the models run on the A100 cores.
- **The video unit.** The K3 can encode 4K video in hardware. That could take the largest cost of a viewer off the CPU.
- **Shorter texts for the agent.** The longer the text, the slower the model writes.
- **A whole day at full load.** My tests took minutes. This one comes first, because a camera runs day and night.

## A shout-out to ArtCraft

My videos about this board are edited with [FilmCraft](https://getartcraft.com/apps/filmcraft), the video editor from [ArtCraft](https://getartcraft.com/), and its sister SoundCraft made the sounds. FilmCraft is very handy: free, open source and written in Rust. It also has a command line, so a script can put a whole film together. And it fits this post, because there is a ready package for Linux on RISC-V too. I have not tried that one on my K3 yet.

## Sources

I measured both benchmarks on my board on 22 December 2026. The Raspberry Pi values, the comparison of two models and the load of the service are from 14 October 2026, out of the OmniAccelerANT documentation.

- [X100 core](https://www.spacemit.com/products/ai-compute-core/x100) and [K3 chip](https://www.spacemit.com/products/keystone/k3), SpacemiT
- [K3 datasheet V1.12](https://github.com/spacemit-com/docs-chip/blob/main/en/key_stone/k3/k3_docs/k3_ds.md), SpacemiT
- [K3 benchmarks](https://www.cnx-software.com/2026/01/23/spacemit-k3-16-core-risc-v-soc-system-information-and-early-benchmarks/) and [K3 review](https://www.cnx-software.com/2026/06/21/spacemit-k3-pico-itx-risc-v-chassis-kit-review-part-2-what-works-what-doesnt-in-bianbu-os-4-0/), CNX Software
- [Plugin for ONNX Runtime](https://github.com/spacemit-com/spacemit-ep) and [its results](https://github.com/spacemit-com/spacemit-ep-benchmark) from 20 December 2026, SpacemiT
- [llama.cpp on the K3](https://github.com/ggml-org/llama.cpp/blob/master/docs/build-riscv64-spacemit.md), with its own speed table
- [COCO](https://cocodataset.org), the photo set
- [OmniAccelerANT](https://github.com/Kataglyphis/OmniAccelerANT), [OrchestrANT](https://github.com/Kataglyphis/OrchestrANT) and [ANTfrastructure](https://github.com/Kataglyphis/ANTfrastructure), my projects

The slides and the CSV files are in the appendix below.
