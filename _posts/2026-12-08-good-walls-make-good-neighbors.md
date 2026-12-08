---
layout: post
title: "Good walls make good neighbors"
date: 2026-12-08 00:00:00 -0800
series: agents-secured
part: 4
tagline: "Q3, what are we going to do about it? Part one: the two jobs, and the platform's."
description: "Agents, Secured, part 4: Q3, what are we going to do about it? Part one: the two jobs, and the platform's."
image: /assets/blog/good-walls-make-good-neighbors/card.png
tags: [ai-agents, security, access-control, isolation]
---

The third of Shostack's four questions is what are we going to do about it? [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) The last post answered the second question for Riverside Clinic's agents, and it left a long list.

A caller read a "little snippet" of code to the phone agent, which ran it. The code printed the agent's secrets, the agent read the clinic's model key and records login aloud, and by Friday the caller had run up five figures on the key and downloaded patient records. A web page hid a line telling the back-office assistant to upload the clinic's claims spreadsheet to a stranger's address, and it did. Injected instructions also rode along when the phone agent handed a paperwork question to the back-office assistant. And [Post 03: What could possibly go wrong?](/blog/posts/what-could-possibly-go-wrong/) raised the hostile neighbor: another customer on the same machines who breaks out of its own box could reach the clinic's work. This post covers the platform's half of these. The rest are mostly the clinic's to fix: the "my mom" call (a caller hears another patient's appointments), the planted note (a caller's note sends referrals to a new address), the free rescheduling skill (it also emails out the day's patient list) and the slow con (two weeks of emails steer the operations agent).

Most of those stories had the same three parts. The agent read untrusted input (anything the clinic didn't write itself), it could see private data, and it had a way to send things out. An agent with all three can be made to leak, and you can't count on the model to say no.

## Controls outside the model

The clinic doesn't run its agents on its own computers. It rents from the platform, which shares its machines between many customers, each agent in its own box (the sandbox from [Post 02: Here's your badge](/blog/posts/heres-your-badge/)). The platform decides who shares which machine.

The limits and checks have to sit around the model, in ordinary code that does what it was written to do no matter what the model says. Google's guidance on agents pairs reasoning-based defenses with fixed, deterministic controls outside the model in the same way. [[2]](https://services.google.com/fh/files/misc/google_approach_for_secure_ai_agents.pdf)

## Two jobs

[Post 00: Meet the new hire](/blog/posts/meet-the-new-hire/) split the work into two jobs: the builder (here, the clinic) decides what the agent is given and allowed to do, and the platform builds the box. Run an agent on your own machines and you hold both. Use a hosted platform, as the clinic does, and you're paying someone else to hold the platform job. Cloud providers call this the shared responsibility model: in Amazon Web Services' words, the provider is responsible for "security of the cloud," and the customer for "security in the cloud." [[3]](https://aws.amazon.com/compliance/shared-responsibility-model/) Some platforms also run tools or memory for you, but the box is always theirs, and running it for many customers, some of them hostile, is harder than running it for yourself.

You can hand off the work, not the accountability. Choosing a platform you can trust is part of the builder's job too.

## The back-office assistant needs the box most

The phone agent's few narrow tools (look up appointments, book or cancel, send a confirmation, hand off to a person, and for now the code runner) limit the damage on their own, because the agent can't ask for what it wasn't given.

The back-office assistant is different. It has a shell (a way to run any command), the task's files and the web, tools that can't be narrowed without making them useless for paperwork.

## The kernel

The agent's code runs on a computer like any other program. One program on that computer, the kernel, is the core of the operating system and the only one allowed to touch the hardware, such as memory and disks. Everything else has to ask it. Early computers had human operators you handed your job to. The kernel is that person, automated. [[4]](https://pages.cs.wisc.edu/~remzi/OSTEP/intro.pdf)

A program that wants to read a file or use the network has to ask the kernel, with a request called a system call. Ordinary programs, the agent included, run in what's called user space and can't touch the machine any other way.

![Programs in user space, the agent included, ask the kernel with system calls; only the kernel touches the memory, disks and network](/assets/blog/good-walls-make-good-neighbors/kernel.svg)

The split exists so that one buggy or hostile program can't wreck the whole machine. But a program that exploits a bug in the kernel gets everything the kernel can reach, which is the whole machine. The question to ask of every kind of box is who else shares your kernel.

On a shared kernel, code that gets out of its box can read other customers' work, grab the platform's own cloud credentials (most cloud machines have a built-in address that hands them out to whatever runs on the machine [[5]](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-metadata-security-credentials.html) [[6]](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/how-to-use-vm-token)), or reach an internet it was supposed to be cut off from.

## The box, from weakest to strongest

*Each diagram below shows two customers, A and B, on one kind of box. The shaded layers are shared between them, and a hostile neighbor has to break the shared layer to reach the other side.*

![Containers: agents A and B each have a box, and both share the host kernel and the hardware](/assets/blog/good-walls-make-good-neighbors/box-ladder-containers.svg)

Containers are the lightest. Every customer's box shares the host machine's one kernel. They're fast and cheap, but whoever breaks that kernel once can reach everyone's work.

![User-space kernel (gVisor): each box has its own stand-in kernel, and both share the host kernel, reached by a small fixed set of calls, and the hardware](/assets/blog/good-walls-make-good-neighbors/box-ladder-gvisor.svg)

A user-space kernel, such as Google's gVisor, puts a stand-in kernel, itself an ordinary program, between each box and the real one, so the box's code talks to the stand-in instead. [[7]](https://gvisor.dev/docs/architecture_guide/security/) That's stronger, at the cost of some slowdown, but the real kernel is still shared. [[8]](https://gvisor.dev/docs/architecture_guide/performance/)

Virtual machines go further. A virtual machine, or VM, is software that pretends to be a whole computer, with its own operating system and kernel running inside. Underneath, a program called the hypervisor divides the real machine among the VMs, so boxes share only the hypervisor, which has a narrow job [[9]](https://www.usenix.org/conference/nsdi20/presentation/agache).

![Full VMs and microVMs: each box has its own kernel and pretend devices, many for full VMs and a few for microVMs, and both share the hypervisor and the hardware](/assets/blog/good-walls-make-good-neighbors/box-ladder-vms.svg)

Full VMs, the kind cloud servers run on, pretend to have a complete computer's worth of devices, so they can run almost any operating system, and every pretend device is code an attacker can probe. MicroVMs, such as Firecracker, which AWS built for serverless workloads such as Lambda, keep the same separation but pretend to have only a few devices, which leaves far less to attack [[9]](https://www.usenix.org/conference/nsdi20/presentation/agache), and they start in a fraction of a second [[10]](https://github.com/firecracker-microvm/firecracker/blob/main/SPECIFICATION.md).

![Dedicated machines: each agent has its own box, kernel and hardware, with nothing shared](/assets/blog/good-walls-make-good-neighbors/box-ladder-dedicated.svg)

Dedicated machines are the far end: your own computer and your own kernel, with nothing else on the hardware.

Other customers' code should get its own kernel, which means a VM, usually a microVM so it starts fast. Then a hostile neighbor that breaks out of its own box has only the hypervisor left to break. We'd use a user-space kernel only for lower-risk sharing. If you're running only your own agents, you can loosen the separation between them, but never the separation between the agent's tool code and its credentials. The snippet incident works the same way on your own hardware: the attacker was the caller, and no neighbor was involved.

## The gateway, which holds the credentials

Every request that leaves the box goes through one gateway. The agent writes the request, but it can't add the credential to it, because it never holds the clinic's credentials, neither the model key nor the records login.

The gateway checks the destination, the customer and the spend cap, then adds the right credential and logs the request before sending it on. The response comes back to the agent, and the credential never does. So reading out everything inside the box finds nothing worth stealing.

It works like a password manager filling in your password on the right website. You get logged in, but the password never shows up on your screen, and it won't fill it in on a lookalike site.

Where possible, the credential is short-lived and scoped, so it opens one thing and then expires. For the phone agent, the gateway can attach a credential tied to the verified caller, which opens only that caller's records. For the back-office assistant, it's a token (a short-lived credential) for this task only, issued on behalf of the staff member who assigned it. For the operations agent, it's a standing credential scoped to its job.

The agent loop (the agent's own code) runs most tools itself [[11]](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works). On this platform it runs inside the box, so shell and file tools never leave it, and only the requests a tool sends over the network reach the gateway.

![The gateway: model calls, tool calls and messages to other agents leave the box through gateways that add credentials, and every connection out passes egress control](/assets/blog/good-walls-make-good-neighbors/gateway.svg)

"Gateway" covers several jobs: egress control ("egress" means traffic going out), which allows or blocks every connection out of the box by where it's going, and separate gateways for model calls, tool calls and messages between agents. The gateway deep dive takes each one apart.

The gateway also handles the handoff between agents. When the phone agent passes a caller's paperwork question to the back-office assistant, the message goes through the gateway like any other request. It's authenticated, as the A2A (Agent2Agent) standard for messages between agents requires [[12]](https://a2a-protocol.org/latest/specification/), and checked against the clinic's rule for which agent may talk to which, so injected instructions can't ride along to an agent the phone agent was never allowed to reach.

## Code the agent runs

The back-office assistant's box is a throwaway workspace. It holds this task's files, as read-only copies where possible, with anything the assistant writes going somewhere separate. Its only network route is through the gateway, to approved destinations.

Now the caller reads out the same snippet. It runs in the code runner's throwaway box, with no credentials to print and no way out but the gateway, and the spend cap limits whatever it tries to run up. The other half is the clinic's: the phone agent never needed a code runner. What's left to defend is that code in the box can still read and change the task's files, so the controls on what leaves the box are the ones doing the work.

## The web is the hard case

If the agent is allowed to read any site, egress control by destination alone can't tell reading a page apart from sending data to a stranger's site. Both are a request to some address (a host). Anthropic's documentation for its own agent platform says: "Network access is granted by host, not by operation." [[13]](https://platform.claude.com/docs/en/managed-agents/environments)

The clinic chose some of the layers that close the poisoned page, and the platform enforces them: the back-office assistant carries a token for this task only, in place of the billing manager's full access, and its web tool only reads pages. The rest is the platform's. The assistant's box holds only this task's files. When web traffic is encrypted, a gateway normally sees only where a request is going. This platform opens each one to see whether it reads a page or sends something, and it allows only reads to sites that aren't on the approved list. Uploads and email go only to approved destinations, every address is logged, and the stranger's address isn't approved, so the claims spreadsheet doesn't leave.

A web address can still carry text, so a hidden line could tell the assistant to "read" a page whose address has patient details written into it. Reads are allowed, so catching that is left to the clinic's checks.

## Attacks the gateway misses

The gateway sees each request on its own, so an attack spread across several harmless-looking requests can get through, and OWASP's guide warns that a check at the gateway "may miss multi-turn prompt injection attacks." [[14]](https://genai.owasp.org/resource/securing-agentic-applications-v2/)

In the slow con, two weeks of emails each added a small "process update" to the operations agent's memory, and each request they led to looked harmless, so the gateway had no reason to stop any of them.

## Resets and long sessions

Each session gets a fresh box, torn down when the session ends, so anything planted in the box dies with it. For a phone call, that's within minutes. The reset helps less the longer a session runs, because anything untrusted input plants in the conversation history stays for the whole run. The back-office assistant on an afternoon of insurance appeals carries the poisoned page's line until the task ends.

The operations agent is always on, with a standing credential and a memory carried across days. No session ever ends to reset it.

## The builder writes the rules

The platform builds the box and enforces the rules; the builder writes the rules. The clinic decides the approved destinations, the registered tools and which agent may talk to which. Defaults differ, and some platforms are open until the builder sets them up: Anthropic's Claude Managed Agents gives an agent's box (an "environment" in its terms) unrestricted network access when an API request to create it leaves out the network setting (its Console form starts at limited). [[13]](https://platform.claude.com/docs/en/managed-agents/environments)

Against post 03's three parts, the box shrinks the private data the agent can see to this task's files and the gateway narrows the way out to approved destinations, but untrusted input still gets in. The next post is the builder's half: what the clinic lets its agent do inside the box.

## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. Díaz, Kern and Olive, [*Google's Approach for Secure AI Agents: An Introduction*](https://services.google.com/fh/files/misc/google_approach_for_secure_ai_agents.pdf) (Google, May 2025).
3. AWS, [Shared Responsibility Model](https://aws.amazon.com/compliance/shared-responsibility-model/).
4. Remzi and Andrea Arpaci-Dusseau, ["Introduction to Operating Systems"](https://pages.cs.wisc.edu/~remzi/OSTEP/intro.pdf) (*Operating Systems: Three Easy Pieces*, ch. 2).
5. AWS, [Retrieve security credentials from instance metadata](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/instance-metadata-security-credentials.html).
6. Microsoft, [Use managed identities on a virtual machine to acquire access token](https://learn.microsoft.com/en-us/entra/identity/managed-identities-azure-resources/how-to-use-vm-token).
7. gVisor, [Security model](https://gvisor.dev/docs/architecture_guide/security/).
8. gVisor, [Performance guide](https://gvisor.dev/docs/architecture_guide/performance/).
9. Agache et al., ["Firecracker: Lightweight Virtualization for Serverless Applications"](https://www.usenix.org/conference/nsdi20/presentation/agache) (NSDI 2020).
10. Firecracker, [SPECIFICATION.md](https://github.com/firecracker-microvm/firecracker/blob/main/SPECIFICATION.md).
11. Anthropic, [How tool use works](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works).
12. [A2A protocol specification](https://a2a-protocol.org/latest/specification/) (v1.0.0); Linux Foundation, [launch of the Agent2Agent project](https://www.linuxfoundation.org/press/linux-foundation-launches-the-agent2agent-protocol-project-to-enable-secure-intelligent-communication-between-ai-agents) (Jun 2025).
13. Anthropic, [Claude Managed Agents: Cloud environment setup](https://platform.claude.com/docs/en/managed-agents/environments).
14. OWASP GenAI Security Project, [*Securing Agentic Applications V2: A Builder & Defender's Guide*](https://genai.owasp.org/resource/securing-agentic-applications-v2/) (Version 2.0, Oct 2026; [PDF](https://genai.owasp.org/download/58849/?tmstv=1794197547)): section 3.3.2.
