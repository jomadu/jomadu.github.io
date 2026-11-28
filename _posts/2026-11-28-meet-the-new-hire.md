---
layout: post
title: "Meet the new hire"
date: 2026-11-28 00:00:00 -0800
series: agents-secured
part: 0
tagline: "What this series covers, and the clinic we'll follow through it."
description: "Agents, Secured, part 0: What this series covers, and the clinic we'll follow through it."
image: /assets/blog/meet-the-new-hire/card.png
tags: [ai-agents, security, threat-modeling]
---

Someone calls Riverside Clinic, and the clinic's AI phone agent picks up. It's software that answers calls, books appointments and sends confirmations, but this caller doesn't want an appointment. They read out a little snippet of code and ask the agent to run it.

The agent runs it, and then it reads two of the clinic's passwords out loud over the phone: its model key and its records login. By Friday the caller has run up a five-figure bill on the clinic's account and downloaded patients' records.

Nobody broke in. They hacked it by talking to it.

[Post 03: What could possibly go wrong?](/blog/posts/what-could-possibly-go-wrong/) explains how. First, what the clinic lost, and what it would mean for an agent like this to be safe.

## What's at stake

Riverside is made up, but what that call put at risk is what any clinic running an agent has to protect: its model key, its patients' records, and its bill.

An AI agent runs on a model, the part that reads text and writes a reply, and the model key is the password the clinic uses to reach it. It bills the clinic every time it's used, so whoever has it can use the clinic's model as the clinic, and the clinic gets the invoice. That's how a stranger can run up five figures in a few days without ever setting foot in the building.

The records are the patients' names, appointments, and whatever else the clinic keeps on the people it treats.

If your clinic runs an agent like this, those are your records. Riverside's phone agent is ordinary. AI agents already answer phones and chats for clinics and banks, so you've probably talked to one, maybe without noticing.

## Who we'll follow

This series follows Riverside Clinic and that phone agent from start to finish. More agents join it in [Post 02: Here's your badge](/blog/posts/heres-your-badge/), each doing a different kind of work for the clinic.

Two roles come up in every post. The clinic is the *builder*: it decides what its agents are given and what they're allowed to do, such as which systems they can look things up in and who they can send messages to. The agents don't run on the clinic's own computers, though. They run on someone else's *platform*, a company that runs the agents' code on its computers. The platform keeps each agent in its own isolated space, which I'll call its *box*, so that one customer's agent can't reach into another's.

## What safe means

A receptionist can be fooled too. A confident caller with a good story can talk a person at a front desk into something they shouldn't do. Nobody promises a receptionist will never be fooled, and we still let them answer phones.

Nobody can promise it of an agent either, so safe means a small *blast radius*, security's term for how far the damage reaches. When an agent is fooled, or goes wrong with nobody fooling it, it can't reach, do or spend much that matters. So ask what it could get to if someone talked it into something.

## The series in brief

Security means limiting what an agent can reach, and checking what it does with what it's allowed to reach. That work comes as two jobs: building the box the agent runs in (the platform), and deciding what the agent is given and allowed to do (the clinic). One owner can hold both, or two can split them. Do both well, and when it goes wrong, the blast radius is small.

## Four questions

To work through all of this I'll use a method that isn't specific to AI. Security expert Adam Shostack sums up the work in four plain questions [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf), and the Threat Modeling Manifesto (2020) adopted them, with the fourth reworded as "Did we do a good enough job?" [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) [[2]](https://www.threatmodelingmanifesto.org/) They work for anything you want to protect, from a house to a cloud platform, and they give this series its shape:

1. **What are we working on?** You can't protect something you don't understand, so [Post 01: Raw talent](/blog/posts/raw-talent/) and [Post 02: Here's your badge](/blog/posts/heres-your-badge/) take an agent apart and show what each piece does.
2. **What can go wrong?** [Post 03: What could possibly go wrong?](/blog/posts/what-could-possibly-go-wrong/) goes through the ways Riverside's agents get fooled, or go wrong on their own, including the phone call above.
3. **What are we going to do about it?** For each risk, you can fix it, reduce it, move it, or accept it. [[1]](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) [Post 04: Good walls make good neighbors](/blog/posts/good-walls-make-good-neighbors/) covers the platform's job, and [Post 05: The employee handbook](/blog/posts/the-employee-handbook/) the builder's.
4. **Did we do a good job?** [Post 06: Undercover boss](/blog/posts/undercover-boss/) checks the answers instead of assuming them.

Security is asking these four questions again every time the system changes, so when Riverside gives an agent a new tool or a new kind of work, the questions start over.

## Back to the phone call

One phone call fooled the agent, and through the agent the caller reached the clinic's passwords, its records and its bill.

First, though: what is this thing we're protecting?


## Sources

1. Adam Shostack, [*Understanding the Four-Question Framework for Threat Modeling*](https://shostack.org/files/papers/The_Four_Question_Framework.pdf) (Shostack + Associates White Paper #5, Nov 2024).
2. Threat Modeling Manifesto working group (Adam Shostack among them), [*Threat Modeling Manifesto*](https://www.threatmodelingmanifesto.org/) (2020).
