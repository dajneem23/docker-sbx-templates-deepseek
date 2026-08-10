# DeepSeek-powered Claude Code sandbox template
#
# Extends the official claude-code base image with DeepSeek's
# Anthropic-compatible API endpoint pre-configured.
#
# Build:
#   docker build -t docker.io/<your-org>/sbx-deepseek:v1 --push .
#
# Or load locally:
#   docker image save docker.io/<your-org>/sbx-deepseek:v1 -o sbx-deepseek.tar
#   sbx template load sbx-deepseek.tar
#
# Run:
#   sbx run --template docker.io/<your-org>/sbx-deepseek:v1 claude

FROM docker/sandbox-templates:claude-code

# -------------------------------------------------------------------
# DeepSeek Anthropic-compatible API configuration
# -------------------------------------------------------------------
# These point Claude Code at DeepSeek's API endpoint and map model
# names so Claude Code works transparently with DeepSeek models.
#
# ANTHROPIC_AUTH_TOKEN is intentionally NOT set here — provide it at
# runtime via sbx secrets or as a sandbox environment variable.
# -------------------------------------------------------------------

ENV ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic

# Model mappings: all primary models use deepseek-v4-pro with 1M context
ENV ANTHROPIC_MODEL=deepseek-v4-pro[1m]
ENV ANTHROPIC_DEFAULT_OPUS_MODEL=deepseek-v4-pro[1m]
ENV ANTHROPIC_DEFAULT_SONNET_MODEL=deepseek-v4-pro[1m]
ENV ANTHROPIC_DEFAULT_HAIKU_MODEL=deepseek-v4-flash

# Sub-agents use the flash model for cost efficiency
ENV CLAUDE_CODE_SUBAGENT_MODEL=deepseek-v4-flash

# -------------------------------------------------------------------
# Claude Code behaviour
# -------------------------------------------------------------------
ENV CLAUDE_CODE_EFFORT_LEVEL=max
ENV CLAUDE_CODE_AUTO_COMPACT_WINDOW=786432
ENV CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# -------------------------------------------------------------------
# Entrypoint wrapper (optional) — warns if ANTHROPIC_AUTH_TOKEN is
# not set so the failure is obvious instead of a cryptic API error.
# -------------------------------------------------------------------
USER root
COPY <<'ENTRYPOINT' /usr/local/bin/deepseek-claude-entrypoint.sh
#!/bin/bash
if [ -z "$ANTHROPIC_AUTH_TOKEN" ]; then
  echo "⚠️  ANTHROPIC_AUTH_TOKEN is not set." >&2
  echo "   Set it via sbx secrets or pass it as an env var:" >&2
  echo "   sbx run --env ANTHROPIC_AUTH_TOKEN=sk-... --template ... claude" >&2
  echo "" >&2
fi
exec "$@"
ENTRYPOINT
RUN chmod +x /usr/local/bin/deepseek-claude-entrypoint.sh

USER agent
ENTRYPOINT ["/usr/local/bin/deepseek-claude-entrypoint.sh"]
CMD ["claude"]
