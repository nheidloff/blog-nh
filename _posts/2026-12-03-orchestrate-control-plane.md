---
id: nh-201
title: "From Agent Islands to Enterprise Control"
date: 2026-12-03 00:01:00 +0100
author: 'Niklas Heidloff'
layout: post
guid: 'heidloff.net/nh-201'
permalink: /article/orchestrate-control-plane/
custom_permalink:
    - article/orchestrate-control-plane/
image: /assets/img/2026/12/orchestrate-control-plane-0.jpg
---

*Enterprises are rapidly adopting AI agents across platforms, clouds, and environments. This post shares a 15-minute storyline for moving from agent sprawl to the need for an enterprise Agent Control Plane.*

And because I prefer to show rather than tell, I usually follow the 15-minute conversation with a quick live [demo]({{ "/article/orchestrate-control-plane-demo/" | relative_url }}).

## The Gap

Ninety-six percent of enterprises surveyed say they are already using AI agents in some capacity. Ninety-four percent report that AI sprawl is increasing complexity, technical debt, and security risk. But only twelve percent say they have implemented a centralized platform to manage that sprawl.

Adoption is already here. The operating model is not.

That gap is the next enterprise AI problem. Enterprises know how to build agents. The next challenge is how to operate hundreds of them without losing visibility, security, accountability, or cost control.

![image](/assets/img/2026/12/orchestrate-control-plane-1.jpg)


## Innovation

Your teams have done exactly what you asked them to do: innovate.

Different teams have created agents with Microsoft technologies, AWS, Google, and on-premises platforms. They selected the technology that best fits each use case, including existing systems, data residency, and security requirements.

Individually, these agents may work very well. This is not failed innovation. It is the result of successful experimentation.

![image](/assets/img/2026/12/orchestrate-control-plane-2.jpg)

## Complexity

The complexity does not come only from the number of agents. Each depends on a different combination of models, tools, identity providers, MCP servers, and enterprise systems.

Every connection can be valid on its own. Together, they create an enterprise operating challenge.

And this picture shows only four environments and a few agents. Imagine hundreds of agents and thousands of interactions.

![image](/assets/img/2026/12/orchestrate-control-plane-3.jpg)

## Questions

When agents move from experimentation into production and begin taking action, your questions change.

What is running? What can each agent do? Who can run it? Is it compliant? What does it cost? And where do the agents, data, models, and actions run?

Today, those answers are often distributed across cloud, platform, security, and application teams.

Each platform can explain its own part. But who can provide the complete enterprise picture?

![image](/assets/img/2026/12/orchestrate-control-plane-4.jpg)

## Control Plane

The answer is not to replace these platforms or rebuild every agent on one proprietary stack.

Think about a TV remote control. It does not replace the systems it controls. It gives you one place to control them.

That is the idea of an Agent Control Plane.

Microsoft stays Microsoft. AWS stays AWS. Google stays Google. Your on-premises agents stay where they are.

You add a common layer to discover, govern, observe, and operate the agent estate. The platforms remain. Your investments remain. Your teams retain freedom of choice.

What changes is that control is no longer fragmented.

![image](/assets/img/2026/12/orchestrate-control-plane-5.jpg)

## Enterprise Control Layer

If you remember only one sentence from this conversation, remember this:

You do not need to standardize your agents to standardize how you control them.

Your teams can keep innovating across platforms, models, and frameworks while you establish one enterprise control layer for how agents are governed, observed, and operated.

![image](/assets/img/2026/12/orchestrate-control-plane-6.jpg)

# Insights and Question

Let us return for a moment to 96, 94, and 12.

Adoption is widespread. Concern about sprawl is almost as widespread. Centralized management remains far behind.

That suggests the challenge is shifting from building agents to operating an agent estate. It also challenges the assumption that each individual platform can govern its own agents and somehow produce an enterprise-wide answer.

So let me ask you this: If I asked today for a complete inventory of every production agent, who can run it, what it can access, where it operates, what it costs, and what happens when it violates policy, how quickly could your organization produce that answer?

![image](/assets/img/2026/12/orchestrate-control-plane-7.jpg)

## watsonx Orchestrate

What you are facing is not a shortage of innovation. Your experimentation is succeeding, but it is creating a fragmented environment across platforms, models, MCP servers, tools, identities, and business systems.

What if you could let every team keep its agents and preferred platforms, while giving the enterprise one place to discover them, observe them, and apply consistent control?

That would mean freedom to innovate with enterprise-wide visibility, enforceable policies, traceable identities, human oversight, and a basis for controlling adoption and cost.

IBM watsonx Orchestrate is designed to provide that Agent Control Plane across a heterogeneous agent environment, through open interoperability and with deployment choices across SaaS and self-managed environments.

![image](/assets/img/2026/12/orchestrate-control-plane-8.jpg)

## Enterprise Requirements

For a control plane to be useful, it must answer six practical enterprise questions.

First, see every agent: one inventory of agents, owners, and risk tiers, including agents created outside the central platform.

Second, gate before go-live: evaluate and risk-tier agents before production, with human approval where the risk demands it.

Third, enforce at runtime: apply policy while work is happening, including calls to models, tools, MCP servers, APIs, or other agents.

Fourth, govern any runtime: use consistent controls across frameworks, clouds, on-premises environments, and controlled sites.

Fifth, control cost and access: attribute usage and cost to agents and lines of business, while agents operate with least-privilege identities.

Sixth, prove it to auditors: retain evidence of actions, decisions, and blocks.

![image](/assets/img/2026/12/orchestrate-control-plane-9.jpg)

## Observability

Another way to remember this is that the control plane must know five things about every agent.

What it can do. Who can run it. How it behaves. What it costs. And where it works.

This is more than a static policy document or a dashboard. The value comes from combining policy and guardrails, identity and delegated access, end-to-end observability, cost attribution, and portability.

That is how you move from ad hoc agents to a governed agentic platform.

![image](/assets/img/2026/12/orchestrate-control-plane-10.jpg)

## Orchestrate Differentiation

The important architectural choice is not whether you standardize on certain agent platforms. It is whether your control plane requires you to.

IBM watsonx Orchestrate's strength is its ability to combine heterogeneous innovation with consistent enterprise control.

Orchestrate builds on open standards and interfaces: A2A and OpenAI-compatible interfaces for external agents, MCP for tools, open interfaces and an AI gateway for models, and OpenTelemetry for observability.

External agents do not need to be rebuilt or moved onto a single platform. They need to become enterprise-managed agents.

The second differentiator is deployment flexibility. The control layer can be consumed as SaaS or deployed as software in controlled on-premises environments and, where supported by the selected deployment, air-gapped environments.

Your agent strategy should not force you into a single infrastructure strategy.

Control across heterogeneous agents. Deployment across heterogeneous environments.

![image](/assets/img/2026/12/orchestrate-control-plane-11.jpg)

## Call to Action

Coming to the end, we started with three numbers: 96, 94, and 12.

The most interesting number is not 96. Enterprises already know how to build agents.

The interesting number is 12, because the next competitive challenge is not who can create another agent. It is who can operate hundreds of agents without losing control.

You should be able to know what agents exist, know who can run them, control what they can do, understand what they cost, identify where they operate, and prove what happened, regardless of where those agents were built.

IBM watsonx Orchestrate gives you two strategically important capabilities: an Agent Control Plane across a heterogeneous estate, and the deployment choice to run in the environments your enterprise requires.

And the one sentence I want you to remember is still this: You do not need to standardize your agents to standardize how you control them.

My proposal is not that you replace an agent. Let us select three agents you already have, ideally built on different platforms.

In a co-creation engagement, we map those three agents against the six control-plane questions and identify where you have visibility and control today, and where material gaps remain.

IBM watsonx Orchestrate gives you a path to govern, observe, and operate a heterogeneous agent estate without replacing the agents, platforms, and infrastructure choices that enabled innovation in the first place.

![image](/assets/img/2026/12/orchestrate-control-plane-12.jpg)

## Next Steps

To find out more, check out the following resources:

* [Watsonx Orchestrate Developer](https://developer.watson-orchestrate.ibm.com)
* [Watsonx Orchestration Documentation](https://www.ibm.com/docs/en/watsonx/watson-orchestrate/base)