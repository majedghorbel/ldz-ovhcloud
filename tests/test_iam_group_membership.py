import hashlib
import importlib.util
import json
import os
import unittest
from pathlib import Path
from unittest.mock import patch


SCRIPT = (
    Path(__file__).parent.parent
    / "modules"
    / "iam"
    / "scripts"
    / "manage_iam_group_membership.py"
)
SPEC = importlib.util.spec_from_file_location("iam_group_membership", SCRIPT)
iam_group_membership = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(iam_group_membership)


class FakeOvhApiClient:
    def __init__(self, members):
        self.members = members
        self.calls = []

    def request(self, method, path, payload=None):
        self.calls.append((method, path, payload))
        if method == "GET":
            return list(self.members)
        if method == "POST":
            self.members.append(payload["user"])
        elif method == "DELETE":
            self.members.remove(path.rsplit("/", 1)[1])


class FakeResponse:
    def __init__(self, body):
        self.body = body

    def __enter__(self):
        return self

    def __exit__(self, *_):
        return None

    def read(self):
        return self.body


class ReconcileMembershipTests(unittest.TestCase):
    def test_adds_missing_user_to_group(self):
        client = FakeOvhApiClient([])

        iam_group_membership.reconcile_membership(client, "add", "engineering", "alice")

        self.assertIn("alice", client.members)
        self.assertEqual(
            client.calls[-1],
            ("POST", "/me/identity/group/engineering/user", {"user": "alice"}),
        )

    def test_does_not_add_existing_user_twice(self):
        client = FakeOvhApiClient(["alice"])

        iam_group_membership.reconcile_membership(client, "add", "engineering", "alice")

        self.assertEqual(len(client.calls), 1)

    def test_removes_existing_membership(self):
        client = FakeOvhApiClient(["alice"])

        iam_group_membership.reconcile_membership(
            client, "remove", "engineering", "alice"
        )

        self.assertEqual(client.members, [])
        self.assertEqual(
            client.calls[-1],
            ("DELETE", "/me/identity/group/engineering/user/alice", None),
        )

    def test_leaves_non_member_unchanged(self):
        client = FakeOvhApiClient([])

        iam_group_membership.reconcile_membership(
            client, "remove", "engineering", "alice"
        )

        self.assertEqual(len(client.calls), 1)


class OvhApiClientTests(unittest.TestCase):
    def test_signs_api_request_with_ovh_credentials(self):
        environment = {
            "OVH_API_ENDPOINT_ALIAS": "ovh-eu",
            "OVH_APPLICATION_KEY": "application-key",
            "OVH_APPLICATION_SECRET": "application-secret",
            "OVH_CONSUMER_KEY": "consumer-key",
        }
        with patch.dict(os.environ, environment), patch.object(
            iam_group_membership,
            "urlopen",
            side_effect=[FakeResponse(b"1700000000"), FakeResponse(b"")],
        ) as mocked_urlopen:
            client = iam_group_membership.OvhApiClient()
            client.request("POST", "/me/identity/group/team/user", {"user": "alice"})

        request = mocked_urlopen.call_args_list[1].args[0]
        body = json.dumps({"user": "alice"}, separators=(",", ":"))
        signed = "+".join(
            [
                "application-secret",
                "consumer-key",
                "POST",
                "https://eu.api.ovh.com/1.0/me/identity/group/team/user",
                body,
                "1700000000",
            ]
        )
        expected_signature = "$1$" + hashlib.sha1(signed.encode("utf-8")).hexdigest()

        self.assertEqual(request.get_header("X-ovh-signature"), expected_signature)


if __name__ == "__main__":
    unittest.main()
