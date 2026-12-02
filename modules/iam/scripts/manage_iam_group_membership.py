#!/usr/bin/env python3

import hashlib
import json
import os
import sys
from urllib.error import HTTPError, URLError
from urllib.parse import quote
from urllib.request import Request, urlopen


API_ENDPOINTS = {
    "ovh-eu": "https://eu.api.ovh.com/1.0",
    "ovh-ca": "https://ca.api.ovh.com/1.0",
    "ovh-us": "https://api.us.ovhcloud.com/1.0",
}


class OvhApiError(Exception):
    pass


def required_environment(name):
    value = os.environ.get(name)
    if not value:
        raise OvhApiError(f"Required environment variable {name} is missing")
    return value


def get_api_base():
    alias = required_environment("OVH_API_ENDPOINT_ALIAS")
    try:
        return API_ENDPOINTS[alias]
    except KeyError as error:
        raise OvhApiError(f"Unsupported OVH API endpoint alias: {alias}") from error


def get_server_time(api_base):
    try:
        with urlopen(f"{api_base}/auth/time", timeout=30) as response:
            return str(int(response.read().decode("utf-8").strip()))
    except (HTTPError, URLError, TimeoutError, ValueError) as error:
        raise OvhApiError(f"Unable to retrieve OVH API server time: {error}") from error


class OvhApiClient:
    def __init__(self):
        self.api_base = get_api_base()
        self.application_key = required_environment("OVH_APPLICATION_KEY")
        self.application_secret = required_environment("OVH_APPLICATION_SECRET")
        self.consumer_key = required_environment("OVH_CONSUMER_KEY")

    def request(self, method, path, payload=None):
        body = "" if payload is None else json.dumps(
            payload, separators=(",", ":"), ensure_ascii=False
        )
        url = f"{self.api_base}{path}"
        timestamp = get_server_time(self.api_base)
        signature_payload = "+".join(
            [
                self.application_secret,
                self.consumer_key,
                method,
                url,
                body,
                timestamp,
            ]
        )
        signature = "$1$" + hashlib.sha1(signature_payload.encode("utf-8")).hexdigest()
        headers = {
            "Accept": "application/json",
            "X-Ovh-Application": self.application_key,
            "X-Ovh-Consumer": self.consumer_key,
            "X-Ovh-Timestamp": timestamp,
            "X-Ovh-Signature": signature,
        }
        data = body.encode("utf-8") if payload is not None else None
        if data is not None:
            headers["Content-Type"] = "application/json"

        request = Request(url, data=data, headers=headers, method=method)
        try:
            with urlopen(request, timeout=30) as response:
                response_body = response.read()
        except HTTPError as error:
            detail = error.read().decode("utf-8", errors="replace").strip()
            message = detail or str(error.reason)
            raise OvhApiError(
                f"OVH API {method} request failed with HTTP {error.code}: {message}"
            ) from error
        except (URLError, TimeoutError) as error:
            raise OvhApiError(f"OVH API {method} request failed: {error}") from error

        if not response_body:
            return None
        try:
            return json.loads(response_body.decode("utf-8"))
        except json.JSONDecodeError as error:
            raise OvhApiError("OVH API returned an invalid JSON response") from error


def reconcile_membership(client, action, group, username):
    group_path = f"/me/identity/group/{quote(group, safe='')}/user"
    members = client.request("GET", group_path)
    if not isinstance(members, list) or not all(
        isinstance(member, str) for member in members
    ):
        raise OvhApiError(f"OVH returned an invalid member list for group {group!r}")

    if action == "add":
        if username not in members:
            client.request("POST", group_path, {"user": username})
            print(f"Added {username} to IAM group {group}")
        return

    if username in members:
        user_path = f"{group_path}/{quote(username, safe='')}"
        client.request("DELETE", user_path)
        print(f"Removed {username} from IAM group {group}")


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in {"add", "remove"}:
        raise OvhApiError("Usage: manage_iam_group_membership.py add|remove")

    group = required_environment("OVH_IAM_GROUP")
    username = required_environment("OVH_IAM_USER")
    reconcile_membership(OvhApiClient(), sys.argv[1], group, username)


if __name__ == "__main__":
    try:
        main()
    except OvhApiError as error:
        print(f"IAM group membership update failed: {error}", file=sys.stderr)
        sys.exit(1)
