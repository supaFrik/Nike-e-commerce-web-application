from dataclasses import dataclass
from typing import Any

import httpx

from app.config import settings


@dataclass(frozen=True)
class McpToolResult:
    ok: bool
    status_code: int
    data: Any
    error: str | None = None


class McpClient:
    """Calls Spring Boot /internal/ai/tools/* forwarding both service token and caller JWT."""

    def __init__(self, base_url: str | None = None, service_token: str | None = None):
        self.base_url = (base_url or settings.spring_internal_url).rstrip("/")
        self.service_token = service_token or settings.ai_internal_service_token
        self._manifest: list[dict[str, Any]] | None = None

    async def fetch_manifest(self) -> list[dict[str, Any]]:
        if self._manifest is not None:
            return self._manifest
        async with httpx.AsyncClient(timeout=5.0) as client:
            resp = await client.get(
                f"{self.base_url}/internal/ai/tools/manifest",
                headers={"X-Internal-Service-Token": self.service_token},
            )
            resp.raise_for_status()
            self._manifest = resp.json()
            return self._manifest

    def filter_tools_for_roles(self, manifest: list[dict[str, Any]], roles: list[str]) -> list[dict[str, Any]]:
        role_set = set(roles)
        return [t for t in manifest if role_set.intersection(t.get("allowed_roles", []))]

    def validate_tool_call(
        self, tool_name: str, arguments: dict[str, Any], roles: list[str], manifest: list[dict[str, Any]]
    ) -> tuple[bool, str | None]:
        spec = next((t for t in manifest if t["name"] == tool_name), None)
        if spec is None:
            return False, f"Unknown tool: {tool_name}"
        if not set(roles).intersection(spec.get("allowed_roles", [])):
            return False, f"Role {roles} not permitted for tool {tool_name}"
        required = spec.get("input_schema", {}).get("required", [])
        for field in required:
            if field not in arguments or arguments[field] is None:
                return False, f"Missing required argument '{field}' for tool {tool_name}"
        return True, None

    async def invoke(
        self,
        tool_name: str,
        arguments: dict[str, Any],
        *,
        caller_jwt: str,
        roles: list[str],
        manifest: list[dict[str, Any]] | None = None,
    ) -> McpToolResult:
        active_manifest = manifest if manifest is not None else await self.fetch_manifest()
        valid, err = self.validate_tool_call(tool_name, arguments, roles, active_manifest)
        if not valid:
            return McpToolResult(ok=False, status_code=403, data=None, error=err)

        async with httpx.AsyncClient(timeout=6.0) as client:
            resp = await client.post(
                f"{self.base_url}/internal/ai/tools/{tool_name}",
                json=arguments,
                headers={
                    "X-Internal-Service-Token": self.service_token,
                    "Authorization": f"Bearer {caller_jwt}",
                },
            )
            if resp.status_code >= 400:
                return McpToolResult(
                    ok=False,
                    status_code=resp.status_code,
                    data=None,
                    error=resp.text[:300],
                )
            return McpToolResult(ok=True, status_code=resp.status_code, data=resp.json())

    async def create_hitl_ticket(self, payload: dict[str, Any], *, caller_jwt: str) -> McpToolResult:
        async with httpx.AsyncClient(timeout=6.0) as client:
            resp = await client.post(
                f"{self.base_url}/internal/ai/hitl-tickets",
                json=payload,
                headers={
                    "X-Internal-Service-Token": self.service_token,
                    "Authorization": f"Bearer {caller_jwt}",
                },
            )
            if resp.status_code >= 400:
                return McpToolResult(ok=False, status_code=resp.status_code, data=None, error=resp.text[:300])
            return McpToolResult(ok=True, status_code=resp.status_code, data=resp.json())
