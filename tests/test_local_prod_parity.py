"""Structural parity tests between local k3d tooling and production Terraform."""

import unittest
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]


class LocalProdParityTest(unittest.TestCase):
    def test_localstack_enables_secretsmanager_and_s3(self):
        docs = list(yaml.safe_load_all((ROOT / "local/manifests/localstack.yaml").read_text()))
        deployment = next(d for d in docs if d["kind"] == "Deployment")
        envs = {
            e["name"]: e["value"]
            for e in deployment["spec"]["template"]["spec"]["containers"][0]["env"]
        }
        services = {item.strip() for item in envs["SERVICES"].split(",")}
        self.assertEqual(services, {"secretsmanager", "s3"})

    def test_phase2_seeds_auth_s3_and_smoke_checks_ready_and_portal(self):
        phase2 = (ROOT / "legal_infra/phase2.py").read_text()
        for expected in (
            "legal-auth-secret",
            "legal-s3-local-secret",
            "legal-checker-local-documents",
            "legal-checker/local/",
        ):
            self.assertIn(expected, phase2)

        smoke = (ROOT / "checks/phase2_smoke.py").read_text()
        for expected in ("/ready", "X-Export-Cache", "/api/v1/review-requests", "/api/v1/notifications"):
            self.assertIn(expected, smoke)

    def test_production_and_bootstrap_terraform_files_exist(self):
        for rel in (
            "terraform/bootstrap/main.tf",
            "terraform/bootstrap/versions.tf",
            "terraform/production/backend.tf",
            "terraform/production/database.tf",
            "terraform/production/redis.tf",
            "terraform/production/storage.tf",
            "terraform/production/network.tf",
            "terraform/production/iam.tf",
            "terraform/production/addons.tf",
        ):
            self.assertTrue((ROOT / rel).is_file(), f"Missing {rel}")


if __name__ == "__main__":
    unittest.main()
