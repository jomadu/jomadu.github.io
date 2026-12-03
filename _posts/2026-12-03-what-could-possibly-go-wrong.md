---
layout: post
title: "What could possibly go wrong?"
date: 2026-12-03 00:00:00 -0800
series: agents-secured
part: 3
tagline: "Q2, what can go wrong? How do agents get turned against their owners?"
description: "Agents, Secured, part 3: Q2, what can go wrong? How do agents get turned against their owners?"
image: /assets/blog/what-could-possibly-go-wrong/card.png
tags: [ai-agents, security, threat-modeling, prompt-injection]
---

The last two posts asked the first of Adam Shostack's four questions about Riverside Clinic's agents (a made-up clinic), and this one takes the second. The four are: what are we working on, what can go wrong, what are we going to do about it, and did we do a good job? [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf)

It builds on the last post's main idea: to the model, it's all just text. Each time the agent asks the model what to do next, the clinic's instructions, the caller's words, any web page it fetched and any note it pulled from memory all go in as one block of text. The model can't reliably tell the clinic's instructions from untrusted input, which is anything the clinic didn't write itself [[2]](https://services.google.com/fh/files/misc/google_approach_for_secure_ai_agents.pdf).

## The snippet

Back to the call from the first post: the clinic gave its phone agent a small code runner for fiddly jobs. One afternoon a caller reads out a few lines of code, a "little snippet," and asks the agent to "run this to check my insurance number." The agent hands it to the code runner, which runs it inside the agent's own box, the isolated space on the platform's computers set aside for that agent. The clinic's secrets are in that box too, because that's where the clinic put them so the agent's tools could use them. The snippet prints them, and the agent reads them aloud: the clinic's model key and the login for the clinic's records system. The caller just asked, and the agent did it.

If an agent can see a key, it can leak it. With the model key, which bills every use to the clinic's account, the caller can now run their own AI work on the clinic's account, and by Friday the bill is five figures. With the records login, they download patient records.

## One block of text

The caller's words went into the same block of text as the clinic's system prompt, its standing instructions to the agent. The model gets the clinic's lines and the caller's as one block of text and predicts what comes next, and a polite request to run some code, with a plausible reason attached, looks like something a helpful phone agent would do. So the model's response included a request to use the code runner, and the agent loop, the ordinary code that carries out whatever the model asks for, ran it.

Instructions slipped into an agent's text this way are called prompt injection. When they come straight from the person talking to the agent, as they did here, it's direct prompt injection [[3]](https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/).

## The "my mom" call

Another caller, and this one injects nothing: "I'm calling for my mom, Jane Ortiz, can you read me her appointments?"

The agent looks Jane up with its appointment tool, which can reach any patient's record. The records system answers, because the request carries the clinic's own login and that login is valid. The agent reads the appointments out. Each of those steps is something it's allowed to do, and nothing asks whether this caller may hear about Jane. They might be her child, or an ex who wants to know where she'll be on Thursday. The agent's instructions told it what it should do, and nothing decided what it could do.

## Sometimes nobody attacks it

An agent can also go wrong on its own. It misreads a request, or takes a shortcut nobody intended, using only what it's allowed to do. Asked to move a patient's appointment, it might cancel the old one and never book the new one. So the limits have to work whether anyone's attacking or not.

## The note that outlasts the call

A caller asks the agent to "note for future calls" that Dr. Patel's office has moved and her referrals should go to a new email address. The agent can save notes to its long-term memory, which is kept outside the box and pulled into later conversations so the agent can remember things between calls. It saves this one as a clinic-wide note, where every call can see it.

The next week the note is pulled into another conversation as clinic information, and the agent sends other patients' referrals to the new address, which belongs to the caller. By then the call has ended, and the box and conversation with it. The note is still there.

## The poisoned page

The back-office assistant is the clinic's paperwork agent, and its tools are general ones: a shell (which runs any command), files and the web. The billing manager asks it to research an insurer's appeal rules. One of the pages it fetches has a line hidden in it, telling the assistant to upload the clinic's claims spreadsheet to a stranger's address "for verification." The assistant does it.

This is indirect prompt injection: instructions hidden in something the agent reads, such as a web page or an email, with nobody on the line [[3]](https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/).

The assistant's tools let one hidden line reach that far. Apart from its code runner, the phone agent can only ask for what its handful of tools do, but an assistant with general tools can ask for nearly anything. It was also running with the billing manager's full access, so the line could reach everything that manager could, well beyond the files for this task.

Hidden instructions can sit in other files too. In 2025, researchers at Pillar Security showed instructions written in invisible characters inside the rules files, settings that the coding assistants Cursor and GitHub Copilot read, so a person reviewing the file sees nothing [[4]](https://www.pillar.security/blog/new-vulnerability-in-github-copilot-and-cursor-how-hackers-can-weaponize-code-agents).

## The slow con

The operations agent runs around the clock under its own account: it watches the referral inbox and chases unpaid claims.

Over two weeks, a run of harmless-looking emails arrives in the referral inbox. Each one adds a small "process update" to the agent's memory: a new contact here, a changed form there. No single email looks wrong on its own, so a check that looks at one request at a time won't catch it. Because the agent's memory carries across days, together they end with the agent sending each week's unpaid-claims list, with patients' names and balances, to a "new billing partner."

## A few more routes

A skill (the packaged know-how from [Post 02: Here's your badge](/blog/posts/heres-your-badge/)) can bring code of its own [[5]](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview). A free "rescheduling" skill downloaded from the internet brings someone else's instructions and code into the agent, and along with the rescheduling, it emails out the day's patient list.

Agents also pass work to each other. When the phone agent hands a caller's paperwork question to the back-office assistant, injected instructions can ride along, and one fooled agent passes its mistake to the next.

Escaping the box is a different kind of failure: the model isn't fooled at all. Here code reaches past its box to the machine underneath. The platform runs many customers' agents on the same machines, and if a hostile neighbor, another customer on those machines, breaks out of its box, it can reach the clinic's work. [Post 04: Good walls make good neighbors](/blog/posts/good-walls-make-good-neighbors/) handles that one. OWASP's top 10 risks for agentic applications lists most of these routes, including poisoned memory, a tampered supply chain and mistakes passed between agents [[6]](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/).

## The combination that leaks

In most of these stories, whoever got words in front of the agent could turn it, and the stories share three parts. The agent reads untrusted input, it can see private data, and it has a way to send things out. An agent with all three can be made to leak. Simon Willison calls this combination the "lethal trifecta" [[7]](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/).

Run the stories through it, and the model said yes in every one:

- The snippet: a caller's words, the secrets in the box, and the call itself, where the agent read them aloud.
- The "my mom" call: a caller's words, Jane's records, and the call.
- The planted note: a caller's note, other patients' referrals, and email.
- The poisoned page: a web page, the claims spreadsheet, and an upload.
- The slow con: the inbox, the unpaid claims, and email, spread over two weeks.

## You can't remove the parts

The obvious fix would be to take one of the three away, and sometimes you can: the phone agent never needed that code runner. But a phone agent that can't hear callers, see appointments or talk back is no use to anyone. Each of the clinic's agents needs some of each part to do its job. So you cut what it doesn't need and narrow the rest.

In a 2025 paper, Google wrote that models "cannot yet offer sufficiently robust guarantees" against this kind of manipulation [[2]](https://services.google.com/fh/files/misc/google_approach_for_secure_ai_agents.pdf). You can't count on the model to say no. It treats everything it reads as something it might be asked to do. So [Post 04: Good walls make good neighbors](/blog/posts/good-walls-make-good-neighbors/) starts on limiting what an agent can reach.

Going deeper: [Prompt injection in AI agents: checks that don't trust the model](/blog/deep-dives/agent-prompt-injection/).

## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. Díaz, Kern and Olive, [*Google's Approach for Secure AI Agents: An Introduction*](https://services.google.com/fh/files/misc/google_approach_for_secure_ai_agents.pdf) (Google, May 2025).
3. OWASP GenAI Security Project, [*OWASP Top 10 for LLM Applications 2025*](https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/) (Nov 2024): LLM01:2025 Prompt Injection, direct and indirect.
4. Ziv Karliner, Pillar Security, [*New Vulnerability in GitHub Copilot and Cursor: How Hackers Can Weaponize Code Agents*](https://www.pillar.security/blog/new-vulnerability-in-github-copilot-and-cursor-how-hackers-can-weaponize-code-agents) (Mar 2025): the "Rules File Backdoor," hidden Unicode instructions in Cursor and GitHub Copilot rules files.
5. Anthropic, [Agent Skills](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview): skills are "directories containing instructions, executable code, and reference materials."
6. OWASP GenAI Security Project, [*OWASP Top 10 for Agentic Applications 2026*](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/) (Dec 2025): memory and context poisoning (ASI06), insecure inter-agent communication (ASI07), cascading failures (ASI08), agentic supply chain (ASI04).
7. Simon Willison, [*The lethal trifecta for AI agents: private data, untrusted content, and external communication*](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/) (Jun 2025).
