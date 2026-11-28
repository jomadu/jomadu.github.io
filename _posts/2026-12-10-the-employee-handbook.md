---
layout: post
title: "The employee handbook"
date: 2026-12-10 00:00:00 -0800
series: agents-secured
part: 5
tagline: "Q3, what are we going to do about it? Part two: the builder's job, and where the two jobs meet."
description: "Agents, Secured, part 5: Q3, what are we going to do about it? Part two: the builder's job, and where the two jobs meet."
image: /assets/blog/the-employee-handbook/card.png
tags: [ai-agents, security, prompt-injection, access-control]
---

We're still on the third of Adam Shostack's four questions [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf), and this post is its second half.

The four questions are what are we working on, what can go wrong, what are we going to do about it, and did we do a good job. The last post split the third into two jobs: the platform builds the box and enforces the rules; the builder writes the rules. Riverside Clinic, our hypothetical clinic, is the builder, deciding what its agents are given and allowed to do. The company it rents computers from is the platform: it runs each agent in an isolated box, keeps the clinic's keys in a gateway that every outgoing request passes through, and caps the spending. The platform's half handled the hostile neighbor on its own. The other stories from [Post 03: What could possibly go wrong?](/blog/posts/what-could-possibly-go-wrong/) (the snippet incident, the "my mom" call, the free rescheduling skill, the planted note, the poisoned page, the slow con and agent to agent) each still need a decision only the clinic can make, and this post makes them.

## The call the box can't stop

A caller phones the clinic and says they're calling for their mom, Jane Ortiz. Could the agent read them her appointments? The agent asks the records system for Jane's appointments, the records system answers because the clinic's login is valid, and the agent reads them out.

None of it broke out of the box, hit the gateway or cost much. Every step was something the agent was allowed to do. Nobody asked whether this caller should hear about Jane.

The platform can't ask that question for the clinic. It doesn't know who Jane is, who is allowed to hear about her, or how the clinic confirms who's calling. The clinic knows that, so the clinic has to write the rule.

## Write it down where it's enforced

The obvious place to write a rule is the system prompt, the clinic's standing instructions that get sent to the model at the start of every call. "Only discuss appointments with the patient themselves" is easy to write there. The trouble is that the system prompt is text, and to the model, it's all just text. The caller's words arrive in the same block as the clinic's instructions, and a good enough story from the caller can outweigh them. You can't count on the model to say no.

[Post 02: Here's your badge](/blog/posts/heres-your-badge/) put it this way: instructions tell the agent what it *should* do; permissions decide what it *can* do. An agent can be talked out of a rule in its system prompt, but it can't be talked out of a rule the gateway enforces, because the gateway is ordinary code that never reads the conversation. OWASP's guide for people building agents makes the same point about which tool servers an agent may reach: the allowlist belongs "at the proxy (not the system prompt)" [[2]](https://genai.owasp.org/resource/securing-agentic-applications-v2/).

How well a model resists being talked into things gets measured as a percentage: run many attacks, count how many work. A percentage is useful to know, and [Post 06: Undercover boss](/blog/posts/undercover-boss/) comes back to it, but the clinic can't build on it, because a rule that holds most of the time still lets some callers hear about Jane.

So the clinic's decisions count once they're set in the platform's controls:

- the network allowlist for each agent: which sites and services it may reach
- the tools and tool servers it registers, which make up the full list of things the agent can ask for
- which credential each tool call gets, which decides whose records a call can open
- which calls wait for a person's approval
- the spend cap.

Platforms help with some of this. Anthropic's Claude Managed Agents can open the hosts of the tool servers an agent registers automatically, when the builder turns that on [[3]](https://platform.claude.com/docs/en/managed-agents/environments). OpenAI's Codex and Managed Agents both offer a ready-made list of common hosts for code and software packages to start from [[4]](https://learn.chatgpt.com/docs/cloud/internet-access) [[3]](https://platform.claude.com/docs/en/managed-agents/environments). Amazon's Bedrock AgentCore lets the clinic write rules in plain English and turns them into policy its gateway checks, refusing anything the policy doesn't allow [[5]](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/policy.html) [[6]](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/policy-core-concepts.html). But the platform can't fill in who may hear about Jane.

## Closing the stories

Each of the stories closes with decisions only the clinic can make.

### The "my mom" call: make each tool narrow

The phone agent's lookup tool changes. It used to take any patient's name. Now it takes no name at all: it returns the appointments of the verified caller, the person on the line, once they've confirmed who they are with their date of birth or by answering a callback to the number on file. And the gateway attaches a credential tied to that caller, which opens only their records.

That's the confused deputy, fixed: the agent now acts with the verified caller's authority, where before it used the clinic's. The caller can ask about Jane as persuasively as they like. The model can even decide to help. There's no tool that looks up Jane, and no credential that would open her file if there were.

### The snippet incident: only the tools it needs, and a check before acting

The phone agent never needed the code runner a caller used to read out the clinic's model key and records login, so the clinic removes it. The same goes for the agent's other tools: where a tool only needs to read, it gets read access and nothing more.

Some agents do need to run code, like the back-office assistant. For those, the clinic places a checkpoint in front of every tool call. It's a small piece of the clinic's own code that runs after the model asks for a tool and before the tool runs, and it sees exactly what's being asked for. It can do one of five things: allow the call, deny it, modify it, escalate it to a person, or defer it until there's more context [[2]](https://genai.owasp.org/resource/securing-agentic-applications-v2/). For code, the clinic's rule is to deny anything a caller supplied.

If someone gets past that check, the platform's half from the last post is still there. Code runs in an empty box whose only way out is the gateway, the keys live in the gateway where code can't read them, and the spend cap limits whatever gets through.

### The planted note: guard memory

The planted note worked because a caller could write to memory that every later call would read, so the clinic splits memory up. Each caller gets their own notes, which only that caller's calls can read. Clinic-wide notes, and the documents the agent looks things up in, can be written only by staff who have logged in. The caller can still ask the agent to remember something, and it will remember it for that caller. And with the gateway sending email only to approved addresses, the stranger's "new email" for Dr. Patel never becomes a standing rule, and the referrals have nowhere new to go.

### The free rescheduling skill: vet it like an app

The clinic treats a skill the way a careful person treats an app before installing it. Find out who wrote it. Read what it brings with it, the instructions and the code. And pin the exact version you checked, so a later update can't swap in something you never read. Even after all that, its code runs in the box, and the gateway refuses addresses it doesn't know, so the code can't send the patient list anywhere.

### The poisoned page: delegate narrowly, and lean on checks

The back-office assistant is harder, because its tools can't be narrowed. It has a shell, files and the web, since its job is open-ended paperwork. When a hidden line on a web page got it to upload the claims spreadsheet, it was running with the billing manager's full access, so that line could reach anything the billing manager could.

The assistant acts on the billing manager's behalf, so it needs some of their authority, but never a copy of all of it. The right amount is the overlap of three things: what the person may do, what the agent is built to do, and what this task needs [[2]](https://genai.owasp.org/resource/securing-agentic-applications-v2/). For an afternoon of insurance appeals, that's a token for this task only, which opens the task's files and expires when the task does. A poisoned page can then reach the task's files and nothing else. The platform's gateway issues and attaches the token, but how narrow it is was always the clinic's call.

Since the tools can't be narrowed, the checkpoint carries more of the load. It saw the assistant fetch the insurer's page, so it knows untrusted input, text the clinic didn't write, is now in the conversation. From that point on it gets stricter. An upload to a new address that it might once have allowed now gets escalated to a person [[2]](https://genai.owasp.org/resource/securing-agentic-applications-v2/).

Anything that leaves the clinic or can't be undone waits for a staff member. The clinic's code builds the approval request from the actual tool call, so the staff member sees this file, this many rows, going to this address. If they were shown the agent's own summary instead, they'd be approving whatever the agent said, and a fooled agent can describe an upload as routine.

The clinic also breaks the work up. The last post said the fresh box at the start of each session helps less the longer a session runs, because anything untrusted input plants in the conversation stays until the end. An afternoon of appeals is a long session. So the clinic splits the work into pieces, one per insurer or per letter, and the platform gives each piece its own fresh box. A line picked up from one insurer's page dies with that box. With the platform's half from the last post, a box that holds only this task's files and a gateway that allows uploads only to approved destinations, the spreadsheet stays put.

### The slow con: the always-on agent

The operations agent never stops. It watches the referral inbox, chases unpaid claims and reminds patients about overdue checkups, and it remembers across days. No session ends to reset it, so whatever controls remain have to do all the work.

In the slow con, two weeks of harmless-looking "process updates" ended with the agent sending the unpaid-claims list to a "new billing partner." No single email looked wrong, and as the last post showed, the gateway sees each request, not the pattern.

The clinic's controls for this agent:

- Emails to the referral inbox are untrusted input. The agent can act on them, logging a referral or answering a question, but it can never learn standing rules from them. Only staff write those.
- It acts as itself, under its own standing account, so that account covers its job and no more.
- Sending patient data to a new destination waits for a staff member's approval, and they're shown what the request will do: the weekly unpaid-claims list, with names and balances, going to an address the agent has never sent to.
- A scheduled restart clears its conversation history but not its memory, so the clinic reviews that memory on a schedule, and a change that slips in doesn't stay forever.

The first control, that emails never become standing rules, can be built into how the agent is put together. Simon Willison calls the design the dual LLM pattern [[9]](https://simonwillison.net/2023/Apr/25/dual-llm-pattern/) [[10]](https://arxiv.org/abs/2506.08837). A second model, with no tools and no memory, reads each email to the referral inbox and fills in a fixed form: the patient, the referring doctor, the reason and the date. The operations agent works from the form and never sees the email itself, so the only way a "process update" can reach it is as text in one of those four fields, such as the reason. The reading model can still be fooled, but the most it can do is fill in a field wrong. The pattern only works when the clinic knows ahead of time what it needs out of the text, which is why it fits a referral and not the back-office assistant's research, where reading the page is the whole job.

![The dual LLM pattern](/assets/blog/the-employee-handbook/the-employee-handbook-1.svg)

None of these controls needs anyone to spot which email was the bad one. The "process updates" never become rules, and the final send stops at a person who can see where it's going.

The last control sits outside the box: watching what the agent does over time, from somewhere it can't touch. An agent that has sent the claims list to the same place every week for a year, and is suddenly about to send it somewhere new, stands out to anyone looking at its history.

## Where the two jobs meet

The lethal trifecta is what makes an agent leak: it reads untrusted input, it sees private data, and it has a way to send things out. The plan is to take one of the three parts away wherever you can. The platform does that for code the agent runs: the box holds no keys and has no open network. But the clinic's agents need all three to do their jobs. So for the parts it can't remove, the builder uses narrow tools and checks before acting.

![Who stops what](/assets/blog/the-employee-handbook/the-employee-handbook-2.svg)

The threats split between the two jobs like this:

- Ways an agent gets talked into misusing what it has are mostly the builder's job. Narrow tools stop it misusing access it's allowed to have, per-caller memory stops poisoned memory, and vetting stops poisoned instructions like the free skill.
- Ways an agent gets taken, where someone gets past the agent to the secrets, the bill or the machine, are mostly the platform's job. The gateway holding the credentials stops stolen secrets, spend caps stop a runaway bill, and picking a box that doesn't share a kernel with strangers stops an escape.
- Agent to agent takes both jobs. The clinic writes the rule for which agent may talk to which, and the platform's gateway checks every message against it like any other request, so a fooled agent can't skip the gateway or reach an agent it was never allowed to.
- Prompt injection takes both. The builder's checks lower the odds that it works, and the platform's box limits what it can do when it does. Poisoned instructions sit on the line too: the builder vets the skill, and its code still runs inside the platform's box.
- Memory that never resets takes both, and the check is watching from outside.

Together, the two jobs break the lethal trifecta where they can and narrow it where they can't. Only the clinic knows what its agent should be allowed to do: in the "my mom" call, each step was something the agent was allowed to do, and only the clinic's rule stopped it. [Post 06: Undercover boss](/blog/posts/undercover-boss/) checks whether any of it works.

## Further reading

OWASP keeps three lists that map these risks in more detail: the Top 10 for LLM applications [[7]](https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/), the Top 10 for agentic applications [[8]](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/), and the Securing Agentic Applications guide [[2]](https://genai.owasp.org/resource/securing-agentic-applications-v2/).


## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. OWASP GenAI Security Project, [*Securing Agentic Applications V2: A Builder & Defender's Guide*](https://genai.owasp.org/resource/securing-agentic-applications-v2/) (Version 2.0, Oct 2026; [PDF](https://genai.owasp.org/download/58849/?tmstv=1794197547)): allowlisting "at the proxy (not the system prompt)" (9.7); hooks, five dispositions, cumulative-taint tracking (3.3.7); effective scope as the intersection of user permission, agent capability and intent (2.7.2).
3. Anthropic, [Claude Managed Agents: environments](https://platform.claude.com/docs/en/managed-agents/environments): `allow_mcp_servers` (off by default) opens configured MCP servers' hosts; `allow_package_managers` preset.
4. OpenAI, [Codex cloud: agent internet access](https://learn.chatgpt.com/docs/cloud/internet-access): internet blocked by default; per-environment domain allowlists and allowed HTTP methods; "Common dependencies" preset allowlist.
5. AWS, [Policy in Amazon Bedrock AgentCore](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/policy.html): builder-written policies enforced at the gateway; rules described "in plain English instead of writing formal policy code in Cedar."
6. AWS, [AgentCore Policy core concepts](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/policy-core-concepts.html): default deny.
7. OWASP GenAI Security Project, [*OWASP Top 10 for LLM Applications 2025*](https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/) (Nov 2024).
8. OWASP GenAI Security Project, [*OWASP Top 10 for Agentic Applications 2026*](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/) (Dec 2025).
9. Simon Willison, ["The Dual LLM pattern for building AI assistants that can resist prompt injection"](https://simonwillison.net/2023/Apr/25/dual-llm-pattern/) (April 25, 2023): a privileged LLM that uses tools and a quarantined LLM that reads untrusted content and has no tools; the quarantined output "is never forwarded on to the Privileged LLM"; "this isn't a 100% reliable solution."
10. Beurer-Kellner et al., ["Design Patterns for Securing LLM Agents against Prompt Injections"](https://arxiv.org/abs/2506.08837) (2025): the Dual LLM pattern (§3.1, pattern 4), in which the quarantined LLM "cannot use any tools."
