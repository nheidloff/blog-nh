---
id: nh-200
title: "Watsonx Orchestrate Control Plane Demo"
date: 2026-12-02 00:01:00 +0100
author: 'Niklas Heidloff'
layout: post
guid: 'heidloff.net/nh-200'
permalink: /article/orchestrate-control-plane-demo/
custom_permalink:
    - article/orchestrate-control-plane-demo/
image: /assets/img/2026/12/wxo-control-plane-demo-0.jpg
---

*IBM watsonx Orchestrate is an enterprise agent management platform. Its Control Plane provides functionality to observe, govern, and control AI agents. This article demonstrates some of its key capabilities.*

The demo showcases:

* Agentic Platform Connectivity
* Observability and Tracing
* Controls and Policies
* Identity and Authorization
* Agentic Workflows and Human-in-the-Loop
* Open Interoperability: MCP, A2A, OpenAI, OpenTelemetry, and OAuth

## Scenario

The demo uses an intelligent customer escalation scenario, illustrated in the image at the top of this post.

An escalation manager first needs to prepare for a client meeting by gathering information from multiple systems and data sources. 

Next, the agent helps schedule a meeting with a colleague to prepare for a follow-up conversation with the client.

Finally, while under time pressure, the escalation manager pastes a client email containing confidential information into the assistant. The system detects the policy violation and prevents the sensitive information from being sent to the agent.

The demo consists of three parts:

1. Agents Anywhere
2. Human in Control
3. Guardrails Enforced

## Agents Anywhere

The agent collects information from multiple tools and external agents.

![image](/assets/img/2026/12/wxo-control-plane-demo-1.jpg)

For example, the CRM system runs on Microsoft Azure and is connected to watsonx Orchestrate through the A2A (Agent-to-Agent) protocol.

![image](/assets/img/2026/12/wxo-control-plane-demo-2.jpg)

The external agent also sends telemetry to watsonx Orchestrate, providing visibility into agent activity and execution.

![image](/assets/img/2026/12/wxo-control-plane-demo-3.jpg)

## Human in Control

For write operations, the agent requests approval from the escalation manager before taking action. The agent has its own identity and can perform tasks on behalf of users based on explicitly delegated permissions.

![image](/assets/img/2026/12/wxo-control-plane-demo-4.jpg)

Deterministic workflows can be used to define approval steps, ensuring that users remain in control of actions that require human oversight.

![image](/assets/img/2026/12/wxo-control-plane-demo-5.jpg)

## Guardrails Enforced

Policy violations are detected before sensitive information is sent to an agent.

![image](/assets/img/2026/12/wxo-control-plane-demo-6.jpg)

In this example, a custom code-based policy is evaluated before the agent is invoked. The policy detects confidential information and prevents it from being passed to the agent, helping enforce organizational guardrails at runtime.

![image](/assets/img/2026/12/wxo-control-plane-demo-7.jpg)

## Next Steps

To find out more, check out the following resources:

* [Watsonx Orchestrate Developer](https://developer.watson-orchestrate.ibm.com)
* [Watsonx Orchestration Documentation](https://www.ibm.com/docs/en/watsonx/watson-orchestrate/base)