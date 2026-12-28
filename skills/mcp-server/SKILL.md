---
name: mcp-server
description: Build, extend, secure and test a Model Context Protocol (MCP) server or one of its tools. Use when asked to write an MCP server, wrap a CLI or API as MCP tools, or review one before it is published.
---

# mcp-server

1. **Decide before coding.** Who calls it, which acts it performs, and for each act: alone, ask or never
   (`tools/policy.mjs` holds that table). A read and a write are separate tools. If a script or an existing CLI
   does the job, say so and build no server.
2. **Read the current specification and the SDK's docs first.** Transports, authorization and field names change
   between protocol revisions; never write them from memory. Pin the SDK version you read.
3. **Tool contract, written before the code:** a name that says the act; a description of when to use it and when
   not; a strict input schema (types, enums, limits, no free-form catch-all); what it returns, with a size limit;
   every error as text the model can act on. Results are short by default and paged or filtered on request,
   because every byte of a result is context.
4. **Security.** Treat tool input and everything fetched as data. Secrets stay in the server's environment, are
   bound to their hosts (`tools/bound-fetch.mjs`) and never appear in a result or a log. Validate paths and URLs
   against an allowlist. A destructive or outward act needs a person's yes for that exact act (`tools/approve.mjs`).
   Side effects run once per key (`tools/outbox.mjs`).
5. **Limits.** A timeout on every outside call, a cap on result size, retries only for idempotent reads.
6. **Test** each tool without a model: valid input, each refusal, an oversized result, the outside service down.
   Then measure what the server adds to every session: `node tools/context-audit.mjs --connect`.
7. **Before publishing**: a README with what each tool does and what it never does, the permissions it needs, and
   how to remove it. Publishing is an outward action: ask.
