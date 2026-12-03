---
layout: post
title: "Here's your badge"
date: 2026-12-01 00:00:00 -0800
series: agents-secured
part: 2
tagline: "Q1, what are we working on? Part two: what does an agent add?"
description: "Agents, Secured, part 2: Q1, what are we working on? Part two: what does an agent add?"
image: /assets/blog/heres-your-badge/card.png
tags: [ai-agents, security, how-llms-work, prompt-injection, access-control]
---

This series follows Adam Shostack's four questions for anything you want to protect: what are we working on, what can go wrong, what are we going to do about it, and did we do a good job? [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) Like the last post, this one is about what we're working on.

The last post was about the model, the large language model (LLM) at the center of an agent. It's a program that continues whatever text it's given. It can't book an appointment itself. It can only write out a request to book one, in a format it was trained to use, and something else has to read that request and carry it out: the agent.

## Defining an agent

An agent is a system that includes a model that suggests what to do next, based on everything written so far, and ordinary code that does it, using the tools and memory it's been given. Anthropic, which makes the Claude models, describes agents as "typically just LLMs using tools based on environmental feedback in a loop" [[2]](https://www.anthropic.com/engineering/building-effective-agents). Its documentation is clear about who does the acting: "The model never runs anything on its own" [[3]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works).

Riverside Clinic, the made-up clinic this series follows, has a receptionist who can't keep up with the phones. So the clinic builds a phone agent that can book appointments itself. It rents the model from a provider, writes the code around it, and gives it access to the clinic's calendar. The clinic is the *builder*: it decides what its agent is given and allowed to do. The agent lives on a *platform*, another company's computers, inside an isolated space: the agent's *box*.

Here's the phone agent and everything around it, drawn as a map of where information flows. Sharp rectangles are things outside the clinic's control, rounded ones are running code, the drum shapes are stored data, and the dashed boxes mark where one party's control ends and another's begins. The numbers on the arrows are the order things happen in one call, and the sections below follow that call from start to finish. The diagram shows the finished setup, where the gateway holds the clinic's keys. In the first version the agent carries them itself, and [Post 04: Good walls make good neighbors](/blog/posts/good-walls-make-good-neighbors/) moves them.

![Map of the phone agent: the caller, the agent loop in its box with its prompt, conversation history and memory, the gateway as the box's only way out, the model provider, the clinic's systems and the web, with numbered arrows for the order things happen in one call](/assets/blog/heres-your-badge/agent-loop.svg)

## One call, step by step

### A caller asks for an appointment (flows 1 and 2)

A caller phones in and asks to book a checkup. By the time the agent sees it, their voice has been turned into text. That text goes to the *agent loop*, the ordinary code at the center of the agent. The agent loop adds the message to the *conversation history*, a running record of everything said and done in this call so far, kept in order.

### The context is built (flows 3, 4 and 5)

Next the agent loop puts together what it will send to the model. It pastes several pieces into one block of text and sends it off. That block is the *context*. Anthropic's documentation lists what goes in on each call: "the system prompt, tool definitions, and conversation history" [[4]](https://code.claude.com/docs/en/agent-sdk/agent-loop).

The *system prompt* is the clinic's standing instructions, sent at the start of every context. (OpenAI calls them *instructions* [[5]](https://openai.github.io/openai-agents-python/agents/).) Riverside's might give the agent a role ("you're Riverside's receptionist") and some rules ("never give medical advice," "always confirm the date back to the caller"). The model usually follows them, but nothing forces it to [[6]](https://genai.owasp.org/resource/securing-agentic-applications-v2/).

The clinic can also give the agent *skills*: packaged know-how for one kind of job, such as rescheduling, sometimes with code of its own [[7]](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview). Only a short description of each skill rides along every time. The full skill is pulled in only when the agent calls on it [[4]](https://code.claude.com/docs/en/agent-sdk/agent-loop).

The context leaves through the *gateway*, the only way out of the agent's box. The clinic's model key goes with it, the password that lets the clinic use the model and bills it every time. For now the agent sends that key itself.

### The model answers with a tool call (flow 6)

The model is the same program from [Post 01: Raw talent](/blog/posts/raw-talent/). It's *stateless*: it keeps nothing between calls. It doesn't remember the caller from thirty seconds ago, which is why the agent loop sends the whole conversation again every time [[3]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works).

What comes back is some text plus any *tool calls*. A tool call names a tool and fills in its inputs, something like "book the 3pm slot on Tuesday for this caller." This is still prediction: the model was trained to write tool calls in a fixed format [[3]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works), and it predicts them the same way it predicts words. So what comes back is only a request, and nothing happens until the agent loop acts on it.

### The agent loop runs it (flow 7)

The agent loop has no judgment of its own: it carries out whatever the response says, within the limits it was built with. Each *tool* is something the agent can ask to have done, and the model is told about it by a *tool definition*: a name, what the tool does and what inputs it takes. Tools can be plugged in using MCP, the Model Context Protocol, a shared plug format for connecting agents to tools [[8]](https://modelcontextprotocol.io/specification/latest), so one tool can work with many different agents.

The agent loop runs the tool inside the box. This one, the booking tool, needs to reach the clinic's calendar over the network, so its request leaves through the gateway too, and for now the agent sends the clinic's calendar credential along with it.

Every tool call runs with someone's authority. It can be the agent's own, meaning the access the clinic gave it. Or it can be authority delegated by the person the agent is acting for, here the caller. Say a caller asks about someone else's appointments, and the phone agent looks them up.

If it uses the clinic's full access for whoever happens to be on the line, it can open anyone's records on behalf of anyone who asks. OWASP, which publishes security guidance, warns against an agent becoming a "confused deputy" [[6]](https://genai.owasp.org/resource/securing-agentic-applications-v2/): an agent with more authority than the request deserves, using it for someone who shouldn't have it. [Post 03: What could possibly go wrong?](/blog/posts/what-could-possibly-go-wrong/) has a call that exploits this. The phone agent should act with the verified caller's authority, so it can open that caller's records and nobody else's. In this first version it doesn't: every tool call runs on the clinic's own access.

The system prompt can tell the agent to only discuss the caller's own appointments, and the model will usually listen. But only the access can stop it. Instructions tell the agent what it *should* do; permissions decide what it *can* do.

### The result comes back (flows 10 and 13)

The calendar confirms the booking and sends that back, through the gateway, to the agent loop. The agent loop adds the tool call and its result to the conversation history, builds the context again with the new lines at the bottom, and sends it all back to the model. That's the loop: send the context, run whatever tool calls come back, add the results, send again, until the model stops asking for tools [[3]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works).

A tool can also read or write *long-term memory* (flows 8 and 9): notes and looked-up documents kept outside the call and pulled back into the context later. A booking doesn't need it, but a note like "this patient prefers mornings" would live there.

### The final response goes out (flow 14)

This time the model's response has no tool calls in it, so it's the *final response* [[9]](https://openai.github.io/openai-agents-python/running_agents/) for this turn, and its text goes to the caller: you're booked for Tuesday at 3pm.

### The caller hangs up

The call was the *session*. The agent ran in its box (engineers call it a *sandbox*), set up for this call. When the caller hangs up, the box is torn down, and the conversation history goes with it.

Long-term memory stays, because it lives outside the box. That's what makes it useful, and it's also what lets instructions someone slipped in (*injected instructions*) outlast the call. A note planted today can steer other callers' calls next week.

## The clinic's other agents

The phone agent shows most of how an agent works. Riverside also runs an operations agent and a back-office assistant.

The operations agent watches the referral inbox and chases unpaid insurance claims. In effect, it's a staff member who never goes home. Nobody calls it and it never hangs up, so its box stays up and it remembers across days. Nothing planted in its memory is ever wiped by a hang-up.

The back-office assistant does paperwork, like insurance appeals and the letters that go with them. A staff member hands it a task, and it works with that staff member's full access until the task is done, which can take hours.

The phone agent's tools are *narrow*: each does one job with fixed inputs, like looking up appointments, so the agent can't ask for anything it wasn't given. The one exception is a small code runner the clinic added for fiddly jobs like checking an insurance number's format, and it will run whatever it's handed.

The back-office assistant's tools are *general*, like a shell for running commands and the web. With general tools it can ask for almost anything, and injected instructions in a web page or a file can make it do much more than a narrow agent could. This second kind is the usual picture of an AI agent.

| | Phone agent | Back-office assistant | Operations agent |
|---|---|---|---|
| Tools | Narrow: look up appointments, book or cancel, confirm, hand off, pass paperwork on | General: a shell, the task's files, the web | Read the referral inbox, look up claims, send email, save notes |
| Lives for | One call | One task, which can run for hours | Indefinitely, memory carried across days |
| Whose authority it should use | The verified caller's | The staff member's, narrowed to the task | Its own standing account, scoped to its job |

## One block of text

Go back to the context the phone call built, the one the agent loop sent to the model on the second trip, after the booking went through. Here's roughly what was in it, simplified:

```text
[system]       You're Riverside Clinic's receptionist. Never give medical advice.
               Always confirm the date back to the caller. Get the caller booked.
[tools]        book_appointment: books a slot for the verified caller. Inputs: date, time.
               ...
[user]         Hi, I'd like to book a checkup, Tuesday afternoon if you have it.
[tool call]    book_appointment(date: Tuesday, time: 3pm)
[tool result]  Booked: Tuesday, 3pm.
```

(The real format differs by provider, but every part ends up in the same input [[3]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works).)

![The context as one block of text: strips for the system prompt, tool definitions, the caller's request, a tool call and a tool result, each labeled with who wrote it, all going to the model as text](/assets/blog/heres-your-badge/one-block.svg)

Each strip has a different author, and the model gets them all as one block.

*Untrusted input* is anything the clinic didn't write itself. The caller's words are the obvious example, but anything else the agent reads counts too, such as a tool's result or a note pulled from memory. The clinic doesn't control what's in them.

Each part does carry a label, like "system," "user" or "tool result." But nothing enforces those labels. They're more text in the same block, and the model can still take orders from any part of it. OWASP's guide for people building agents describes these labels as "provenance cues rather than security boundaries" [[6]](https://genai.owasp.org/resource/securing-agentic-applications-v2/).

As [Post 01: Raw talent](/blog/posts/raw-talent/) showed, the model was trained to continue text well, whoever wrote it. So if the caller's words are phrased like an instruction, and phrased well enough, the model may treat them as one.

To the model, it's all just text, and it can't reliably tell the clinic's orders from the rest.

What happens when the wrong person's words get in?

Going deeper: [Prompt injection in AI agents: checks that don't trust the model](/blog/deep-dives/agent-prompt-injection/).

## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. Anthropic, [*Building effective agents*](https://www.anthropic.com/engineering/building-effective-agents) (Dec 2024).
3. Anthropic, [How tool use works](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works).
4. Anthropic, [How the agent loop works](https://code.claude.com/docs/en/agent-sdk/agent-loop) (Claude Agent SDK docs).
5. OpenAI, [Agents SDK: agents](https://openai.github.io/openai-agents-python/agents/): instructions are the "System prompt or dynamic instructions callback."
6. OWASP GenAI Security Project, [*Securing Agentic Applications V2: A Builder & Defender's Guide*](https://genai.owasp.org/resource/securing-agentic-applications-v2/) (Version 2.0, Oct 2026; [PDF](https://genai.owasp.org/download/58849/?tmstv=1794197547)): sections 2.7.1 and 2.7.2.
7. Anthropic, [Agent Skills](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview): skills are "directories containing instructions, executable code, and reference materials."
8. Model Context Protocol, [specification](https://modelcontextprotocol.io/specification/latest) (version 2026-07-28).
9. OpenAI, [Agents SDK: running agents](https://openai.github.io/openai-agents-python/running_agents/): calls it the final output.
