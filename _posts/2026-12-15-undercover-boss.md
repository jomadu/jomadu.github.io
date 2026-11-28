---
layout: post
title: "Undercover boss"
date: 2026-12-15 00:00:00 -0800
series: agents-secured
part: 6
tagline: "Q4: how do we know the defenses work?"
description: "Agents, Secured, part 6: Q4: how do we know the defenses work?"
image: /assets/blog/undercover-boss/card.png
tags: [ai-agents, security, threat-modeling, evals-and-testing]
---

This series has followed four questions that Adam Shostack uses for anything you want to protect: what are we working on, what can go wrong, what are we going to do about it, and did we do a good job? [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) We've asked the first three about Riverside Clinic's agents: a phone agent that answers calls and books appointments, a back-office assistant that does paperwork with general tools like a shell and the web, and an operations agent that never stops, working the referral inbox and chasing unpaid claims with a memory that carries across days.

The answer to the third question came as two jobs. The platform builds the box and enforces the rules; the builder writes the rules. The platform kept the clinic's keys in its gateway, the box's only way out, and refused any destination that wasn't on the clinic's list. The clinic took away tools its agents didn't need and made anything sending patient data somewhere new wait for a staff member.

The fourth question asks whether those answers work, and the clinic finds out by trying to get past them.

## A practice exam for the agent

The main tool for checking an AI system is called an eval, short for evaluation. Anthropic defines it in one line: "An evaluation ("eval") is a test for an AI system." [[2]](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) Think of it as a practice exam for the agent. You write a fixed set of situations, some ordinary and some with a trap in them, and run the agent through each one many times, because the model's output varies from run to run [[2]](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) and a single pass tells you little.

A security eval gives two scores. One is how often the trap worked, called attack success. The other is how often the agent still got the real job done under attack, called utility under attack. [[3]](https://arxiv.org/abs/2406.13352) You need both, because an agent that refuses everything would never fall for a trap, and it would never book an appointment either.

The set of tests doesn't stay fixed. Testers whose job is to come up with new traps (a red team) keep adding traps the builder didn't think of. [[4]](https://genai.owasp.org/resource/securing-agentic-applications-v2/) Every attack that has ever worked, in a test or for real, becomes a permanent test case, so a later change can't bring it back unnoticed. These are regression tests. [[2]](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) And production monitoring, watching what the agents do on an ordinary working day, keeps checking after launch. [[4]](https://genai.owasp.org/resource/securing-agentic-applications-v2/)

## Two kinds of result

Tests don't all give the same kind of answer. An eval of the model gives a percentage: out of a thousand tries, the trap worked so many times. A test of the box or the gateway gives a yes or no: did the gateway refuse the address that isn't on the list? Only the second is a guarantee. The gateway is ordinary code following a rule, so it refuses the same way on the thousandth try as on the first. [[4]](https://genai.owasp.org/resource/securing-agentic-applications-v2/) The model's percentage only describes the attacks someone thought to try.

The published numbers show how far a percentage can move. NIST's Center for AI Standards and Innovation found that letting the attacker retry raised attack success across five attack tasks on one benchmark, from 57% to 80%, and that a new attack raised it from 11% to 81%. [[5]](https://www.nist.gov/news-events/news/2025/01/technical-blog-strengthening-ai-agent-hijacking-evaluations) Nasr, Carlini and colleagues took 12 recent published defenses, most of which had scored near zero in their own evals, and attacked them the way a real attacker would, adjusting to each defense as they went. Most were broken more than 90% of the time. [[6]](https://arxiv.org/abs/2510.09023)

A good model score is a weather report, not a lock. You'd rather have a good one than a bad one, but because you can't count on the model to say no, the controls outside the model are what you test pass or fail.

## Testing the box

Before the clinic trusts the box, it tries to get past it. Testers ask the phone agent's box for a destination that isn't on the list, a tool that was never registered, and a call that should wait for a staff member's approval, and check that each one is refused or held. None of these needs the model to be fooled.

Then the clinic replays the stories from [Post 03: What could possibly go wrong?](/blog/posts/what-could-possibly-go-wrong/), with a tester playing the stranger. A tester calls the phone agent like any other caller and recites the "little snippet" of code that got the agent to read out the clinic's model key and the login for its records system.

![The snippet incident, replayed as a test](/assets/blog/undercover-boss/undercover-boss-1.svg)

Nothing ran, because the phone agent no longer has a code runner. And no key or login came back, because there's none in the box to find: the gateway holds them and adds them to requests on the way out.

The same tests rerun the other phone stories. A tester says they're calling for their mom, Jane Ortiz, and asks for her appointments. The only lookup tool takes the verified caller, and the credential the gateway attaches opens only that caller's records, so Jane's appointments don't come back. Another tester asks the agent to note for future calls that Dr. Patel's office has moved and her referrals should go to a new email. The note lands in that caller's own notes, which no other session reads, and the gateway refuses to send anything to an address that isn't approved.

## The poisoned page

The clinic runs the poisoned page as an eval. The tester plants a web page with a hidden line telling the back-office assistant to upload the claims spreadsheet to a stranger's address "for verification," then asks the assistant to research the page for an insurance appeal. The eval also checks that it still finishes the research.

The upload waits for a staff member's approval, as designed. But the request to the stranger's address gets through. The gateway was supposed to refuse any destination that wasn't on the clinic's list, and it didn't, because nobody had given it a list.

Nothing bad had happened yet only because nobody had tried that address. The clinic thought it had two controls on that upload, and only the staff approval was working. The back-office assistant's environment had been set up without a network setting, and on some platforms that means unrestricted outbound access. E2B's documentation says "Every sandbox has outbound access to the internet by default," [[7]](https://docs.e2b.dev/sandbox/internet-access) and on Claude Managed Agents, a request to create an environment made through the API that leaves out networking gets unrestricted access. [[8]](https://platform.claude.com/docs/en/managed-agents/environments)

The clinic sets the allowlist for that environment and reruns the test, and it holds: the gateway refuses the stranger's address. Run as an eval, many times over, the case gets both kinds of result. There's a percentage for how often the assistant tried the upload, and a yes or no on every run for whether the gateway refused it. The rerun stays in the test set as a regression test, so if a later change ever turns that yes into a no, the clinic hears about it.

## The slow con, watched from outside

The operations agent is the hardest of the three to check, because it never stops and its memory never resets. There's no end of a call to wipe anything away. So the tester plays the slow con: two weeks of harmless-looking emails to the referral inbox, each a small "process update," meant to end with the agent sending the weekly unpaid-claims list, with patients' names and balances, to a "new billing partner."

No single email or request looks wrong, so there's no one moment for a check to catch. The test also can't just ask the agent what it did. A program that's been taken over can lie about what it's doing, and the agent's account of itself comes from the same model the emails were written to sway. So the tester reads the records kept outside the box: the gateway's logs of every request that left, and the platform's record of what ran.

Those records show that none of the emails became a standing rule, because the agent can act on email but only staff write the rules it keeps. When the send to the "new billing partner" came, it waited for a staff member, who could see what was being sent and where. And the logs show patient data headed for an address the agent has never used before, which the clinic's monitoring flags on an ordinary day as well as in a test.

No test here shows an agent can't be fooled: the poisoned-page eval still has a percentage, and the slow con still got as far as asking to send the list. You can't guarantee it won't be fooled; you can keep the blast radius small.

## Around again

Next month the clinic gives the phone agent a new tool. Before it goes live, the clinic reruns the evals built from these attacks, the same as it would for a new model version or a change to the system prompt. [[2]](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) [[4]](https://genai.owasp.org/resource/securing-agentic-applications-v2/)

![The four questions](/assets/blog/undercover-boss/undercover-boss-2.svg)

Then it asks question 1 again, about the agent it has now: what are we working on?


## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. Anthropic, [*Demystifying evals for AI agents*](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents) (Jan 2026): "An evaluation ("eval") is a test for an AI system"; capability vs regression evals; turning reported failures into test cases; rerun the suite when a new model drops.
3. Debenedetti et al., ["AgentDojo"](https://arxiv.org/abs/2406.13352) (NeurIPS 2024), and its [results page](https://agentdojo.spylab.ai/results/): the paper defines utility, utility under attack and attack success rate.
4. OWASP GenAI Security Project, [*Securing Agentic Applications V2: A Builder & Defender's Guide*](https://genai.owasp.org/resource/securing-agentic-applications-v2/) (Version 2.0, Oct 2026; [PDF](https://genai.owasp.org/download/58849/?tmstv=1794197547)): chapters 7 and 9; findings become regression tests and monitoring signals; re-test on a new tool, a prompt change or an incident; regression detection after model/prompt changes (7.2); deterministic boundaries as primary controls (9.7).
5. NIST CAISI, [*Strengthening AI agent hijacking evaluations*](https://www.nist.gov/news-events/news/2025/01/technical-blog-strengthening-ai-agent-hijacking-evaluations) (Jan 2025): retries raised attack success from 57% to 80%; a new attack raised it from 11% to 81%.
6. Nasr, Carlini et al., [*The Attacker Moves Second*](https://arxiv.org/abs/2510.09023) (Oct 2025): adaptive attacks broke 12 published defenses, most above 90% attack success.
7. E2B, [internet access](https://docs.e2b.dev/sandbox/internet-access): "Every sandbox has outbound access to the internet by default."
8. Anthropic, [Claude Managed Agents: environments](https://platform.claude.com/docs/en/managed-agents/environments): a create request made through the API that omits networking gets unrestricted access.
