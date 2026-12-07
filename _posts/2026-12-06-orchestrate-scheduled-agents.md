---
id: nh-202
title: "Secure Authentication for Scheduled Orchestrate Agents"
date: 2026-12-06 00:01:00 +0100
author: 'Niklas Heidloff'
layout: post
guid: 'heidloff.net/nh-202'
permalink: /article/orchestrate-scheduled-agents/
custom_permalink:
    - article/orchestrate-scheduled-agents/
image: /assets/img/2026/12/orchestrate-scheduled-agents-0.jpg
---

*IBM watsonx Orchestrate Connections now supports the OAuth 2.0 JWT Bearer Grant, enabling scheduled agents to securely access downstream enterprise systems on behalf of users without requiring interactive authentication. This article demonstrates how to configure and use this capability.*

My colleagues recently published an article [Securing enterprise AI integrations with OAuth 2.0 JWT Bearer Grant](https://community.ibm.com/community/user/blogs/watsonx-orchestrate-blog-team/2026/12/01/securing-enterprise-ai-integrations-with-oauth-2-0-jwt-bearer-grant) which explains the underlying technology in more detail.

> As enterprises adopt AI agents to automate business processes, those agents increasingly act on their own when running scheduled workflows, calling enterprise APIs, and querying sensitive business data with no human logged in. Every one of those calls has to be authenticated, authorized, and governed by enterprise security policy. That requires a verifiable machine identity, not an interactive user login.

Enterprises therefore need a standardized approach to non-interactive authentication that integrates with their existing identity and access management infrastructure. The [OAuth 2.0 JSON Web Token (JWT) Bearer Grant](https://www.rfc-editor.org/info/rfc7523/) (RFC 7523) provides such a mechanism.

## Certificate

The foundation of this approach is establishing trust between IBM watsonx Orchestrate, the identity provider (IdP), and the application responsible for scheduling agents.

This trust is established using asymmetric cryptography. A private key is configured in a watsonx Orchestrate connection, while the corresponding public certificate is registered with the identity provider.

When requesting an access token, watsonx Orchestrate creates and signs a JWT assertion containing the identity of the user on whose behalf the agent operates. The identity provider, such as IBM Verify, validates the signature and evaluates the assertion according to its configured trust and authorization policies.

This enables watsonx Orchestrate to obtain access tokens for downstream systems without requiring an interactive user login.

Security consideration: The signing key is a highly sensitive credential. Any application authorized to generate user authentication JWTs must strictly control which user identities it can represent.

If an application can generate valid authentication JWTs for arbitrary users, a compromised signing key could enable unauthorized impersonation. Therefore, the application must protect its private key and issue JWTs only for authenticated and authorized scenarios.

The following script generates the required private key and certificate. The generated cert.pem file must be uploaded to IBM Verify.

```bash
if [[ ! -f "$JWT_KEY_PATH" ]]; then
  _KEY_DIR="$(dirname "$JWT_KEY_PATH")"
  mkdir -p "$_KEY_DIR"
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 \
    -keyout "$JWT_KEY_PATH" -out "$_KEY_DIR/cert.pem" \
    -subj "/CN=wxo-jwt-bearer" 2>/dev/null
  echo "[ACTION REQUIRED] A new key pair was generated:"
  echo "    private key: $JWT_KEY_PATH"
  echo "    certificate: $_KEY_DIR/cert.pem"
  echo "  Upload the certificate to IBM Verify (Security > Certificates > Signer"
  echo "  certificates) with the friendly name '${JWT_KID}', then re-run this script."
  exit 1
fi
```

![image](/assets/img/2026/12/orchestrate-scheduled-agents-2.jpg)

## Connection

Once the certificate has been registered with the identity provider, the next step is to configure a connection in IBM watsonx Orchestrate.

The connection uses the following configuration:

* Authentication type: OAuth 2.0 JWT Bearer Grant
* Connection type: Member
* Signing credentials: Private key

A member connection is important because it allows credentials to be associated with individual users rather than relying on a shared identity.

![image](/assets/img/2026/12/orchestrate-scheduled-agents-3.jpg)

![image](/assets/img/2026/12/orchestrate-scheduled-agents-4.jpg)

The following example demonstrates how to configure the connection programmatically using the Orchestrate CLI. Refer to the product [documentation](https://developer.watson-orchestrate.ibm.com/connections/build_connections#oauth-auth-jwt-bearer-flow) for additional configuration options.

```bash
_TOKEN_URL="${VERIFY_TENANT_URL}/v1.0/endpoint/default/token"
_AUDIENCE="${VERIFY_TENANT_URL}/oidc/endpoint/default/token"

echo "==> Configuring connection: ${JWT_APP_ID} (oauth_auth_jwt_bearer_flow, ${JWT_TYPE}, draft + live)"
orchestrate connections add -a "${JWT_APP_ID}"

_set_credentials() {
  local _env="$1"; shift
  orchestrate connections set-credentials \
    -a "${JWT_APP_ID}" \
    --env "${_env}" \
    --token-url "${_TOKEN_URL}" \
    --alg RS256 \
    --private-key "$(cat "$JWT_KEY_PATH")" \
    --kid "${JWT_KID}" \
    --client-id "${VERIFY_AGENT_APP_CLIENT_ID}" \
    --client-secret "${VERIFY_AGENT_APP_CLIENT_SECRET}" \
    --iss "${JWT_ISS}" \
    --aud "${_AUDIENCE}" \
    --exp 300 \
    --include-jti \
    --scope "openid email profile" \
    "$@"
}
```

This configuration enables watsonx Orchestrate to generate signed JWT assertions and exchange them for access tokens through the identity provider.

## Schedule Setup

There are two ways to configure scheduled agent execution.

The first approach uses the Orchestrate user interface. A user signs in, connects the application, and creates a schedule for the agent.

![image](/assets/img/2026/12/orchestrate-scheduled-agents-1.jpg)

The second approach is particularly useful for enterprise automation: creating user connections and agent schedules programmatically without requiring an interactive login.

This makes it possible for authorized applications to provision scheduled agent executions on behalf of users.

The following example accepts a user identifier (sub) and creates a JWT containing the corresponding identity claims.

The JWT is used to authenticate the request to watsonx Orchestrate. When establishing the connection, Orchestrate uses the configured JWT Bearer Grant flow to obtain credentials associated with that user.

```javascript
// The JWT carries the Verify user ID as sub. wxO forwards it in the signed
// JWT assertion to IBM Verify, which matches it to the user account.
const jwt = createJwtString(sub, { user_id: sub, sub }, {});

...

async function connectUser(jwt) {
    for (const env of ['draft', 'live']) {
        const res = await fetch(
            buildUrl(`/orchestrate/connections/applications/${APP_ID}/configs/${env}/runtime_credentials`),
            { method: 'POST', headers: getAuthHeaders(jwt), body: '{}' },
        );
        const text = await res.text();
        // 409: the user connected before, the stored credentials are reused
        if (!res.ok && res.status !== 409) {
            throw new Error(`connect ${env} failed: HTTP ${res.status} ${text}`);
        }
        console.log(`connected ${APP_ID} (${env}): ${res.status === 409 ? 'already connected' : `HTTP ${res.status}`}`);
    }
}
```

After establishing the user connection, the application can create a schedule for an agent.

The following example demonstrates how to authenticate as the specified user, establish an MCP session with watsonx Orchestrate, and invoke the create_schedule operation.

```javascript
const SERVER_DIR = path.resolve(__dirname, '..', 'rest_jwt_verify', 'server');
process.chdir(SERVER_DIR);
const { createJwtString } = require(path.join(SERVER_DIR, 'src', 'auth', 'createJwt'));
const { getAuthHeaders, buildUrl } = require(path.join(SERVER_DIR, 'src', 'wxoClient'));
const config = require(path.join(SERVER_DIR, 'src', 'config'));

const APP_ID = process.env.WXO_CONNECTION_APP_ID || 'verify_jwt_bearer';
const PROMPT = process.env.WXO_SCHEDULE_PROMPT
    || 'Call get_user_profile_jwt_bearer and report token_sub, token_groups, wxo_user_name and error.';

async function mcpSession(jwt) {
    const url = buildUrl('/orchestrate/flows/mcp');
    const headers = { ...getAuthHeaders(jwt), Accept: 'application/json, text/event-stream' };
    const post = (body, sid) => fetch(url, {
        method: 'POST',
        headers: { ...headers, ...(sid ? { 'mcp-session-id': sid } : {}) },
        body: JSON.stringify(body),
    });

    const init = await post({
        jsonrpc: '2.0', id: 1, method: 'initialize',
        params: { protocolVersion: '2024-11-05', capabilities: {}, clientInfo: { name: 'wxo-demo', version: '1.0' } },
    });
    ...
}

async function main() {
    const argv = process.argv.slice(2);
    const [sub, extra] = argv;
    if (!sub) {
        process.exit(1);
    }

    const jwt = createJwtString(sub, { user_id: sub, sub }, {});
    const call = await mcpSession(jwt);
    await connectUser(jwt);
    const r = await call('create_schedule', {
        name: `member-demo-${sub}`,
        data: { kind: 'agent_run', agent_id: config.WXO_AGENT_ID, environment_id: 'draft', prompt: PROMPT },
        options: { repeat_opts: { schedule_config: onceAt(parseInt(extra || '3', 10)) } },
    });
}
```

The application creates a schedule associated with the specified user. When the scheduled execution starts, the agent can use the previously configured member connection to authenticate against downstream enterprise systems.

This approach separates schedule creation from agent execution while preserving the user's identity context.

Importantly, the scheduling application must be authorized to act on behalf of the specified user. The absence of an interactive login must not bypass authentication or authorization requirements.

## Example

The following example demonstrates the complete non-interactive workflow, from establishing user credentials to executing a scheduled agent.

The demonstration covers these steps:

1. Inspect member credentials: Check the existing user credentials/connection.
2. Inspect schedules: Review the currently configured agent schedules.
3. Schedule an agent: Programmatically establish the user connection and create a new schedule.
4. Verify member credentials: Confirm that the required user credentials is available.
5. Verify schedules: Confirm that the new schedule has been created.
6. Inspect agent runs: Verify that the scheduled agent executes successfully.

The key benefit is that the entire process can be automated without requiring the user to interactively sign in during schedule creation or execution.

This enables enterprises to combine autonomous agent execution with identity-aware access to downstream systems.

```bash                                                 
(venv) niklasheidloff@MacBook-Pro-von-Niklas wxo-aaa % bash scripts/show-member-credentials.sh 6D57764LTS
No member credentials stored for user 6D57764LTS.

(venv) niklasheidloff@MacBook-Pro-von-Niklas wxo-aaa % bash scripts/show-schedules-python-8693.sh
Agent:        trip_booking_agent_python_8693 (3ae651cf-c2e1-403c-9275-5a8a924d83f1)
Schedulable:  True
Now:          2026-12-04 10:55:44 UTC
Schedules:    0 total, 0 active
Next run:     none, no active schedule has a pending run

(venv) niklasheidloff@MacBook-Pro-von-Niklas wxo-aaa % node scripts/schedule-agent.js 6D57764LTS
connected verify_jwt_bearer (draft): HTTP 201
connected verify_jwt_bearer (live): HTTP 201
{
  schedule_state: 'active',
  schedule_name: 'member-demo-6D57764LTS',
  schedule_id: '1b2391a1-9aa1-4f82-a4ad-69067f9e3ce6',
  schedule_time: '2026-12-04T10:59:00.000Z',
  schedule_timezone: 'UTC',
  schedule_start_date: '2026-12-04T00:00:00.000Z',
  frequency_description: 'At 10:59 AM, on day 4 of the month, only in December (Friday, 4 December 2026) UTC'
}

(venv) niklasheidloff@MacBook-Pro-von-Niklas wxo-aaa % bash scripts/show-member-credentials.sh 6D57764LTS
Member credentials of user 6D57764LTS:
  verify_jwt_bearer  draft  oauth2_jwt_bearer
  verify_jwt_bearer  live  oauth2_jwt_bearer

(venv) niklasheidloff@MacBook-Pro-von-Niklas wxo-aaa % bash scripts/show-schedules-python-8693.sh        
Agent:        trip_booking_agent_python_8693 (3ae651cf-c2e1-403c-9275-5a8a924d83f1)
Schedulable:  True
Now:          2026-12-04 11:00:25 UTC
Schedules:    1 total, 0 active
Next run:     none, no active schedule has a pending run

- member-demo-6D57764LTS  [COMPLETED]
    id:          1b2391a1-9aa1-4f82-a4ad-69067f9e3ce6
    owner:       6D57764LTS
    frequency:   once at 10:59 AM UTC
    created:     2026-12-04 10:56:32 UTC
    next run:    -
    runs so far: 1
    ran:         2026-12-04 10:59:00 UTC  completed

(venv) niklasheidloff@MacBook-Pro-von-Niklas wxo-aaa % node scripts/show-runs-python-8693.js 6D57764LTS
Agent:  trip_booking_agent_python_8693
User:   6D57764LTS
Runs:   last 1 of 1 scheduled runs

==============================================================================
Scheduled for:  2026-12-04 10:59:00 UTC  (completed)
Schedule:       member-demo-6D57764LTS  [1b2391a1-9aa1-4f82-a4ad-69067f9e3ce6]
Schedule owner: 6D57764LTS
Scheduler job:  repeat:1b2391a1-9aa1-4f82-a4ad-69067f9e3ce6:1796381940000
Thread:         46debfec-220d-43d6-9294-16916d4035c0
Run started:    2026-12-04 10:59:00 UTC  as wxochat6D57764LTS@example.com
------------------------------------------------------------------------------
Prompt (from the schedule):
  Call get_user_profile_jwt_bearer and report token_sub, token_groups, wxo_user_name and error.
Agent output:
  **Result of `get_user_profile_jwt_bearer`:**
  - **token_sub:** `6D57764LTS`  
  - **token_groups:** `["escalation_manager", "bank_agent"]`  
  - **wxo_user_name:** `wxochat6D57764LTS@example.com`  
  - **error:** *(none)*
```

## Tool Context

The next snippet demonstrates how to access the security context in a Python tool.

```python
"""
Returns the identity behind the oauth_auth_jwt_bearer_flow connection (RFC 7523).

No interactive user session is required, so this tool also works when the
agent is started by the wxO scheduler.  wxO signs a JWT assertion with the
configured private key, IBM Verify validates it and issues an access token for
the user named in the assertion's "sub" claim.  The tool decodes that token
and returns the identity claims.
"""

import json
import jwt
from pydantic import BaseModel
from ibm_watsonx_orchestrate.agent_builder.tools import tool
from ibm_watsonx_orchestrate.agent_builder.connections import ConnectionType
from ibm_watsonx_orchestrate.run import connections
from ibm_watsonx_orchestrate.run.context import AgentRun

APP_ID = "verify_jwt_bearer"

class JwtBearerProfile(BaseModel):
    wxo_run_id:    str   # unique ID for this agent run
    wxo_user_name: str   # wxO user the run executes as (schedule owner for scheduled runs)
    has_token:     bool  # True if the connection returned an access token
    token_sub:     str   # "sub" claim of the Verify token
    token_groups:  str   # JSON-encoded "groups" claim of the Verify token
    token_iss:     str   # "iss" claim of the Verify token
    token_exp:     str   # "exp" claim of the Verify token
    token_redacted: str  # first 8 chars + "..." + last 4 chars
    error:         str   # empty on success

@tool(
    expected_credentials=[
        {"app_id": APP_ID, "type": ConnectionType.OAUTH2_JWT_BEARER}
    ]
)
def get_user_profile_jwt_bearer(context: AgentRun) -> JwtBearerProfile:
    """
    Return the identity (sub, groups, issuer, expiry) of the IBM Verify access
    token that watsonx Orchestrate obtained through the JWT bearer connection.
    Works for interactive and scheduled runs.

    Args:
        context (AgentRun): Injected agent-run context.

    Returns:
        JwtBearerProfile: Identity claims of the Verify access token
    """
    rc = context.request_context
    result = {
        "wxo_run_id":    rc.get("wxo_run_id", "(missing)"),
        "wxo_user_name": rc.get("wxo_user_name", "(missing)"),
        "has_token":     False,
        "token_sub":     "",
        "token_groups":  "[]",
        "token_iss":     "",
        "token_exp":     "",
        "token_redacted": "(empty)",
        "error":         "",
    }
    try:
        token = connections.oauth2_jwt_bearer(APP_ID).access_token
        if token:
            claims = jwt.decode(token, options={"verify_signature": False})
            result.update(
                has_token=True,
                token_sub=str(claims.get("sub", "")),
                token_groups=json.dumps(claims.get("groups", [])),
                token_iss=str(claims.get("iss", "")),
                token_exp=str(claims.get("exp", "")),
                token_redacted=token[:8] + "..." + token[-4:],
            )
    except Exception as e:
        result["error"] = str(e)
    return JwtBearerProfile(**result)
```

## Next Steps

To learn more, check out the following resources:

* [Watsonx Orchestrate Developer](https://developer.watson-orchestrate.ibm.com)
* [Watsonx Orchestration Documentation](https://www.ibm.com/docs/en/watsonx/watson-orchestrate/base)