---
layout: post
title: "Raw talent"
date: 2026-11-28 00:01:00 -0800
series: agents-secured
part: 1
tagline: "Q1, what are we working on? Part one: what is a model?"
description: "Agents, Secured, part 1: Q1, what are we working on? Part one: what is a model?"
image: /assets/blog/raw-talent/card.png
tags: [ai-agents, security, how-llms-work]
---

The last post set the goal. Nobody can promise an AI agent will never be fooled, so "safe" means a small blast radius: when it's fooled or goes wrong, it can't reach, do or spend much that matters.

This post starts on the first of the four questions [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf), what are we working on, with the part at the center of every agent: the model.

## Switches

Every app on your phone runs on billions of tiny on/off switches called transistors (Apple's A14 chip alone has 11.8 billion [[2]](https://www.apple.com/newsroom/2020/09/apple-unveils-all-new-ipad-air-with-a14-bionic-apples-most-advanced-chip/)). A photo, a text message and a map are all switches flipping in patterns someone designed. Most people couldn't explain the details, but nobody finds it mysterious once they know that's what's underneath.

AI can feel different, as if something in there is thinking. By the end of this post I'd like it to feel the way your phone does: a huge number of simple parts, doing something you can describe.

## Many kinds of models

A *model* is any program whose behavior was learned from examples instead of written out by hand. Your email's spam filter is a model. So are the fraud checks on your credit card, the feature that finds every photo of your dog, voice transcription, the voice that reads directions aloud, and image generators. They don't all work the same way, but most modern ones are *neural networks*, built from a simple part I'll describe below.

This series is about one kind of neural network, the *large language model*, or LLM. It reads and writes text, and AI agents are built around it.

The clinic from the last post, Riverside Clinic, runs a phone agent that answers calls and books appointments. That agent uses three models. Speech-to-text turns the caller's voice into text, the LLM decides what to say and do, and text-to-speech reads the reply aloud. From here on, "the model" means the LLM.

## What an LLM does

Given some text, an LLM predicts the next word, adds it, and predicts the next one, until it's done.

You've seen a small version of this already. When you type on your phone, the keyboard suggests the next word. An LLM does the same kind of thing at a vastly larger scale. It looks at whole passages, not just the last few words, and what it predicts can include a request to use a tool, like "look up this caller's appointments." But the model can't act on that request itself. The next post picks that part up.

## One perceptron

The basic part of a neural network is the *perceptron*, which Frank Rosenblatt introduced in the late 1950s [[3]](https://doi.org/10.1037/h0042519). It plays the role for AI that the switch plays for your phone.

A perceptron answers one yes-or-no question. Take this one: should I bring an umbrella?

![One perceptron](/assets/blog/raw-talent/raw-talent-1.svg)

It starts with inputs, the facts it gets to look at. Is it cloudy? What does the forecast say? Is it March in Seattle? Each one becomes a number, say 1 for yes and 0 for no.

Each input has a *weight*, which is how much it counts. The forecast counts a lot. The month counts a little. The perceptron multiplies each input by its weight and adds them up.

Then it adds a *bias*, which is the perceptron's own lean before it's seen anything. A cautious person brings an umbrella on less evidence than someone who doesn't mind getting wet. Each perceptron has its own bias.

Finally it decides. If the total clears the bar, the answer is yes. If not, no.

That's the whole thing: multiply, add, decide. It works like a weighted vote, where each input votes and its weight decides how loudly.

## Wire them together

One perceptron answers one small question. The useful part comes from connecting them. Feed the answers from a column of perceptrons into the next column, and that column can answer bigger questions built out of the smaller ones. Feed those into another column, and so on.

![Layers](/assets/blog/raw-talent/raw-talent-2.svg)

Each column is called a *layer*. When you hear "deep learning," the "deep" just means many layers.

## Learning is nudging the weights

Nobody sets the weights by hand. There are far too many of them, and nobody would know what to set them to.

Instead, training starts with random weights. You show the model some text, let it guess the next word, and measure how wrong the guess was. Then you nudge every weight a tiny bit in the direction that would have made it less wrong. Then you do it again, with more text, an enormous number of times. The method for working out which way to nudge each weight is called backpropagation, and it was popularized in 1986 [[4]](https://doi.org/10.1038/323533a0).

Rosenblatt's perceptron decided with a hard yes or no [[3]](https://doi.org/10.1037/h0042519), and a hard step gives training no slope to follow, because nudging a weight slightly almost never changes the answer. So the step was replaced with an S-shaped curve [[4]](https://doi.org/10.1038/323533a0) and later with simple ramps [[5]](https://papers.nips.cc/paper/4824-imagenet-classification-with-deep-convolutional-neural-networks), where a small change in a weight makes a small change in the answer.

## It's mostly scale

The weights and biases together are the model's *parameters*, its knobs. When you see a model described as "8B," that means 8 billion knobs. Large models have hundreds of billions. DeepSeek-V3, for example, has 671 billion [[6]](https://arxiv.org/abs/2412.19437), and the largest, such as Moonshot's Kimi K2, have a trillion [[7]](https://github.com/MoonshotAI/Kimi-K2). More knobs usually means a smarter model, and a slower and more expensive one to run.

The design of the layers also changed. In 2017, a team at Google published a design called the *transformer* [[8]](https://arxiv.org/abs/1706.03762). In LLMs built on it, each word looks back at every word before it, all at once, to work out which ones matter for predicting what comes next. It's a wiring pattern, with the same multiply, add, decide underneath.

## Any well-written text can steer it

Every knob in the model was nudged toward one goal: continue the text well. Nothing in that training asked who wrote the text.

We know exactly what the model computes, because it's multiply, add and decide, billions of times over. We still can't predict what it will say, because no one can trace billions of knobs by hand. What it was trained for is plain: it continues whatever text it's given, and text written well enough steers it, whoever wrote it. A clinic's instructions and a stranger's words on a phone call are both text for it to continue.

## Why GPUs

Running a model means doing the same multiply-and-add billions of times, and the hardware built for that is a GPU, a graphics chip. A regular processor (a CPU) has a few cores, each good at complicated, varied work. A GPU has thousands of simple cores that all do the same arithmetic side by side [[9]](https://developer.nvidia.com/blog/nvidia-hopper-architecture-in-depth/). AlexNet, trained on GPUs, won the 2012 ImageNet challenge by a wide margin [[5]](https://papers.nips.cc/paper/4824-imagenet-classification-with-deep-convolutional-neural-networks).

## A file of numbers

Months of training on GPUs produce one thing: a big file of weights. That file is the model. Running it means loading the file and doing the arithmetic.

Some makers let you download that file and run it on your own machines. Others keep it on their own machines and rent out access.

## The clinic's model

Riverside Clinic rents a closed model from OpenAI. It never sees the file. When the phone agent needs the model, it sends the text to OpenAI, the model runs on OpenAI's machines like any other program, and the answer comes back.

The model keeps nothing between calls. Each time, it gets the clinic's instructions, the descriptions of its tools and the whole conversation so far, fed to it again from the start [[10]](https://code.claude.com/docs/en/agent-sdk/agent-loop) [[11]](https://developers.openai.com/api/docs/guides/conversation-state). Anything it seems to remember was sent back to it. The word for this is *stateless*.

Renting comes with a password called an API key, which this series calls the clinic's model key. Every time it's used, the clinic is billed, and whoever holds it can use the clinic's model as the clinic. In the setup we're starting with, the phone agent carries that key itself.

## Weighted votes all the way down

A computer is billions of transistors, and each one is a switch. An LLM is a huge number of perceptrons with billions of knobs, and each perceptron is a weighted vote. It's switches all the way down for a computer, and weighted votes all the way down for an LLM. Put together, an LLM continues whatever text it's given.

That also tells you what a model can't do. It can't book an appointment. It can only produce text, and part of that text can be a request to book one, written in a format it was trained to use [[12]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works). Something else has to read that request and carry it out.

## A few asides

These aren't needed for the rest of the series, but people ask.

### The nested names

Each name below sits inside the one above it, so an LLM is also generative AI, deep learning, machine learning and AI.

- AI: computers doing things that would take intelligence if a person did them. It's the widest term, and it includes programs that learn nothing. ELIZA, in the timeline below, followed rules people wrote, and so does a chess program that picks moves by searching with hand-written rules.
- Machine learning: programs that learn their behavior from examples, which is how this post defined a model. Early spam filters counted which words showed up in emails people had marked as spam, which is machine learning with no neural network at all.
- Deep learning: machine learning with neural networks that have many layers, like the ones above. The photo search that finds your dog and voice transcription are deep learning. It took off after AlexNet in 2012.
- Generative AI: deep learning models that produce new text, images, audio or code. Earlier models mostly answered with a label, such as "spam," or a score, such as how likely a charge is to be fraud. Image generators and the clinic's text-to-speech voice are generative.
- Large language models: generative models trained on huge amounts of text to predict the next word, with billions of knobs or more. GPT, Claude, Gemini and Llama are LLMs. "Large" has no fixed cutoff. It refers to the number of knobs and the amount of training text.

When people say "AI" today, they usually mean the innermost one. Some models also take images or audio as input, and those are called multimodal. The clinic's LLM gets the caller's words as text, and turning voice into that text is the job of speech-to-text.

### A short timeline

- 1958: Rosenblatt publishes the perceptron [[3]](https://doi.org/10.1037/h0042519).
- 1966: ELIZA, a chatbot that only matched patterns and learned nothing [[13]](https://doi.org/10.1145/365153.365168). People confided in it anyway [[14]](#sources).
- 1986: backpropagation, the knob-nudging method, is popularized [[4]](https://doi.org/10.1038/323533a0).
- 1997: long short-term memory, a network design that can keep track of longer sequences [[15]](https://doi.org/10.1162/neco.1997.9.8.1735).
- 2012: AlexNet, trained on GPUs, wins an image contest by a wide margin [[5]](https://papers.nips.cc/paper/4824-imagenet-classification-with-deep-convolutional-neural-networks).
- 2013 and 2014: networks that make new images instead of labeling them [[16]](https://arxiv.org/abs/1312.6114).
- 2017: the transformer, which reads a whole passage at once and fits GPUs well [[8]](https://arxiv.org/abs/1706.03762).
- November 2022: ChatGPT [[17]](https://openai.com/index/chatgpt/).

### Open weight

Some makers publish the file so you can download it and run it yourself, such as Meta's Llama [[18]](https://github.com/meta-llama/llama3), Mistral [[19]](https://mistral.ai/news/announcing-mistral-7b), DeepSeek [[6]](https://arxiv.org/abs/2412.19437), Qwen [[20]](https://github.com/QwenLM/Qwen3) and OpenAI's gpt-oss [[21]](https://openai.com/index/introducing-gpt-oss/). Your data stays on your machines, but you do the running. Open weight isn't the same as open source: you usually get the finished file, not the training data or the code that produced it, and licenses vary. Some projects, such as AI2's OLMo, release everything [[22]](https://allenai.org/olmo). A model you can download also can't be recalled once it's out, while a closed provider controls updates.

### Who made it versus where it runs

A model's hosted service sends your text to wherever that company's servers are. The same model's downloaded file runs entirely on your hardware and sends nothing home, but it still carries whatever its training built in.


## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. Apple, [*Apple unveils all-new iPad Air with A14 Bionic*](https://www.apple.com/newsroom/2020/09/apple-unveils-all-new-ipad-air-with-a14-bionic-apples-most-advanced-chip/) (Sept 2020): "A14 Bionic is packed with 11.8 billion transistors".
3. Frank Rosenblatt, ["The Perceptron: A Probabilistic Model for Information Storage and Organization in the Brain"](https://doi.org/10.1037/h0042519) (*Psychological Review*, 1958).
4. Rumelhart, Hinton and Williams, ["Learning representations by back-propagating errors"](https://doi.org/10.1038/323533a0) (*Nature*, 1986).
5. Krizhevsky, Sutskever and Hinton, ["ImageNet Classification with Deep Convolutional Neural Networks"](https://papers.nips.cc/paper/4824-imagenet-classification-with-deep-convolutional-neural-networks) (NeurIPS 2012).
6. DeepSeek-AI, [*DeepSeek-V3 Technical Report*](https://arxiv.org/abs/2412.19437) (Dec 2024): 671B total parameters, 37B active.
7. Moonshot AI, [Kimi K2](https://github.com/MoonshotAI/Kimi-K2) (2025): 1 trillion total parameters, 32 billion active.
8. Vaswani et al., ["Attention Is All You Need"](https://arxiv.org/abs/1706.03762) (NeurIPS 2017).
9. NVIDIA, [NVIDIA Hopper Architecture In-Depth](https://developer.nvidia.com/blog/nvidia-hopper-architecture-in-depth/): 16,896 FP32 CUDA cores per H100 SXM5.
10. Anthropic, [Claude Agent SDK: the agent loop](https://code.claude.com/docs/en/agent-sdk/agent-loop): each call sends the system prompt, tool definitions and conversation history.
11. OpenAI, [Conversation state](https://developers.openai.com/api/docs/guides/conversation-state): "each text generation request is independent and stateless".
12. Anthropic, [How tool use works](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works): the model's output can include `tool_use` requests; "The model never runs anything on its own."
13. Joseph Weizenbaum, ["ELIZA"](https://doi.org/10.1145/365153.365168) (*Communications of the ACM*, 1966).
14. Joseph Weizenbaum, *Computer Power and Human Reason* (W. H. Freeman, 1976).
15. Hochreiter and Schmidhuber, ["Long Short-Term Memory"](https://doi.org/10.1162/neco.1997.9.8.1735) (*Neural Computation*, 1997).
16. Kingma and Welling, ["Auto-Encoding Variational Bayes"](https://arxiv.org/abs/1312.6114) (2013); Goodfellow et al., ["Generative Adversarial Nets"](https://arxiv.org/abs/1406.2661) (2014).
17. OpenAI, [*Introducing ChatGPT*](https://openai.com/index/chatgpt/) (Nov 2022).
18. Meta, [Llama 3](https://github.com/meta-llama/llama3).
19. Mistral AI, [Mistral 7B](https://mistral.ai/news/announcing-mistral-7b) (Apache 2.0).
20. Qwen, [Qwen3](https://github.com/QwenLM/Qwen3).
21. OpenAI, [gpt-oss release](https://openai.com/index/introducing-gpt-oss/) (Aug 2025).
22. AI2, [OLMo](https://allenai.org/olmo) (fully open model releases).
