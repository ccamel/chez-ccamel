from __future__ import annotations

import importlib.util
import json
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

SCRIPT_PATH = Path(__file__).resolve().parents[1] / "update-resource.py"
SPEC = importlib.util.spec_from_file_location("update_resource", SCRIPT_PATH)
assert SPEC and SPEC.loader
UPDATER = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = UPDATER
SPEC.loader.exec_module(UPDATER)


HASH = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
REVISION = "a" * 40


def marked(*assignments: tuple[str, str]) -> str:
    return "".join(f'{UPDATER.MARKER}\n{name} = "{value}";\n' for name, value in assignments)


def skills_justfile() -> str:
    return f'''skills_ref := "{'b' * 40}"
skill_check := "1.0.0"
'''


class UpdateResourceTest(unittest.TestCase):
    def test_github_token_is_only_sent_to_github_api(self) -> None:
        with patch.dict(UPDATER.os.environ, {"GITHUB_TOKEN": "secret"}):
            github_request = UPDATER.request_url("https://api.github.com/repos/owner/repo", "GitHub API")
            npm_request = UPDATER.request_url("https://registry.npmjs.org/package/latest", "npm metadata")

        self.assertEqual(github_request.get_header("Authorization"), "Bearer secret")
        self.assertIsNone(npm_request.get_header("Authorization"))

    def test_release_collection_requires_expected_assets(self) -> None:
        resource = UPDATER.GitHubReleaseResource("owner/repo", Path("package.nix"), (("x86_64-linux", "linux-{version}"), ("aarch64-darwin", "darwin-{version}")))
        with patch.object(UPDATER, "latest_release", return_value=("v1.2.3", {"linux-1.2.3", "darwin-1.2.3"})), patch.object(UPDATER, "prefetch_hash", side_effect=(HASH, HASH)):
            update = UPDATER.release_update(resource)
        self.assertEqual(update.values, (("version", "1.2.3"), ("hash", HASH), ("hash", HASH)))

        with patch.object(UPDATER, "latest_release", return_value=("v1.2.3", {"linux-1.2.3"})), self.assertRaisesRegex(UPDATER.UpdateError, "missing assets"):
            UPDATER.release_update(resource)

    def test_release_updates_arm_linux_hashes_in_package_order(self) -> None:
        for name, arm_asset in (("omp", "omp-linux-arm64"), ("herdr", "herdr-linux-aarch64")):
            with self.subTest(resource=name):
                resource = UPDATER.RESOURCES[name]
                assets = [asset for _, asset in resource.assets]
                with patch.object(UPDATER, "latest_release", return_value=("v1.2.3", set(assets))), patch.object(UPDATER, "prefetch_hash", side_effect=assets):
                    update = UPDATER.release_update(resource)
                rendered = UPDATER.apply_update(resource, update)
                arm_block = rendered.split("aarch64-linux = {", 1)[1].split("};", 1)[0]
                self.assertIn(f'hash = "{arm_asset}";', arm_block)

    def test_release_updates_hostkeep_and_kdbx_packages(self) -> None:
        cases = (
            ("hostkeep", "v1.2.3", "1.2.3", "hostkeep-x86_64-unknown-linux-musl.tar.xz", "hostkeep-aarch64-apple-darwin.tar.xz"),
            ("kdbx", "1.2.3", "1.2.3", "kdbx-1.2.3-x86_64-unknown-linux-musl.tar.gz", "kdbx-1.2.3-aarch64-apple-darwin.tar.gz"),
        )
        for name, tag, version, linux_asset, darwin_asset in cases:
            with self.subTest(resource=name), tempfile.TemporaryDirectory() as temporary_directory:
                resource = UPDATER.RESOURCES[name]
                root = Path(temporary_directory)
                package = root / resource.file
                package.parent.mkdir(parents=True)
                package.write_text((UPDATER.ROOT / resource.file).read_text())
                manifest = root / UPDATER.OMP_NPM_EXTENSIONS_FILE
                manifest.parent.mkdir(parents=True)
                manifest.write_text((UPDATER.ROOT / UPDATER.OMP_NPM_EXTENSIONS_FILE).read_text())
                with patch.object(UPDATER, "ROOT", root), patch.object(UPDATER, "latest_release", return_value=(tag, {linux_asset, darwin_asset})), patch.object(UPDATER, "prefetch_hash", side_effect=("sha256-linux", "sha256-darwin")) as prefetch, patch.object(UPDATER, "run_post_update_checks", return_value=0):
                    self.assertEqual(UPDATER.update_resource(name), 0)
                self.assertEqual(
                    [call.args[0] for call in prefetch.call_args_list],
                    [f"https://github.com/{resource.repository}/releases/download/{tag}/{asset}" for asset in (linux_asset, darwin_asset)],
                )
                contents = package.read_text()
                self.assertIn(f'version = "{version}";', contents)
                self.assertIn('hash = "sha256-linux";', contents)
                self.assertIn('hash = "sha256-darwin";', contents)

    def test_release_rejects_empty_or_unexpected_tag_prefix(self) -> None:
        for name, tag in (("rtk", "1.2.3"), ("rtk", "v"), ("kdbx", "")):
            with self.subTest(resource=name, tag=tag), patch.object(UPDATER, "latest_release", return_value=(tag, set())), self.assertRaisesRegex(UPDATER.UpdateError, "invalid tag"):
                UPDATER.release_update(UPDATER.RESOURCES[name])

    def test_fetchurl_collection_rejects_missing_prefetch_hash(self) -> None:
        resource = UPDATER.FetchUrlResource("https://example.invalid/source", Path("package.nix"))
        with patch.object(UPDATER, "prefetch_hash", return_value=HASH):
            self.assertEqual(UPDATER.fetchurl_update(resource).values, (("hash", HASH),))
        with patch.object(UPDATER.subprocess, "run", return_value=SimpleNamespace(stdout="{}")), self.assertRaisesRegex(UPDATER.UpdateError, "did not return a hash"):
            UPDATER.prefetch_hash(resource.url)

    def test_source_collection_derives_unstable_version_and_fake_hash(self) -> None:
        resource = UPDATER.GitHubSourceResource("owner/repo", Path("package.nix"), "package.json")
        with tempfile.TemporaryDirectory() as temporary_directory:
            root = Path(temporary_directory)
            (root / resource.file).write_text(marked(("version", "0"), ("rev", REVISION), ("hash", HASH)))
            with patch.object(UPDATER, "ROOT", root), patch.object(UPDATER, "github_commit", return_value=(REVISION, "2026-01-02")), patch.object(UPDATER, "manifest_version", return_value="3.4.5"), patch.object(UPDATER, "fake_build_hash", return_value=HASH) as fake_build:
                update = UPDATER.source_update(resource)
        self.assertEqual(update.values, (("version", "3.4.5-unstable-2026-01-02"), ("rev", REVISION), ("hash", HASH)))
        self.assertIn("lib.fakeHash", fake_build.call_args.args[1])

    def test_source_release_uses_tag_and_tag_commit(self) -> None:
        resource = UPDATER.GitHubSourceResource("owner/repo", Path("package.nix"))
        with tempfile.TemporaryDirectory() as temporary_directory:
            root = Path(temporary_directory)
            (root / resource.file).write_text(marked(("version", "0"), ("rev", REVISION), ("hash", HASH)))
            with patch.object(UPDATER, "ROOT", root), patch.object(UPDATER, "latest_release", return_value=("v2.3.4", set())), patch.object(UPDATER, "github_commit", return_value=(REVISION, "2026-01-02")), patch.object(UPDATER, "fake_build_hash", return_value=HASH):
                update = UPDATER.source_update(resource)
        self.assertEqual(update.values, (("version", "2.3.4"), ("rev", REVISION), ("hash", HASH)))

    def test_source_manifest_requires_exactly_one_version(self) -> None:
        with patch.object(UPDATER, "fetch_text", return_value='{"version": "1.0.0", "nested": {"version": "2.0.0"}}'), self.assertRaisesRegex(UPDATER.UpdateError, "exactly one version"):
            UPDATER.manifest_version("owner/repo", REVISION, "package.json")
        with patch.object(UPDATER, "fetch_text", return_value='[package]\nversion = "1.0.0"\n'):
            self.assertEqual(UPDATER.manifest_version("owner/repo", REVISION, "Cargo.toml"), "1.0.0")
        with patch.object(UPDATER, "fetch_text", return_value='version = "0.4.0"\nmin_herdr_version = "0.8.0"\n'):
            self.assertEqual(UPDATER.manifest_version("owner/repo", REVISION, "herdr-plugin.toml"), "0.4.0")

    def test_fake_source_build_extracts_only_nix_reported_hash(self) -> None:
        for error in (f"error: hash mismatch\n  got: {HASH}\n", f"error: NAR hash mismatch, expected '{HASH}' but got '{HASH}'\n"):
            with self.subTest(error=error), patch.object(UPDATER.subprocess, "run", return_value=SimpleNamespace(returncode=1, stdout="", stderr=error)):
                self.assertEqual(UPDATER.fake_build_hash(Path("package.nix"), marked(("hash", "lib.fakeHash"))), HASH)
        with patch.object(UPDATER.subprocess, "run", return_value=SimpleNamespace(returncode=1, stdout="", stderr="network unreachable")), self.assertRaisesRegex(UPDATER.UpdateError, "network unreachable"):
            UPDATER.fake_build_hash(Path("package.nix"), "")

    def test_fake_source_build_converts_builtin_fetch_hash_to_sri(self) -> None:
        base32 = "0nd91bcmqa0blirydrmpl63jxjzad1qbm32ndyx0j6h12mylc86k"
        sri = "sha256-0yBGfRUBGgm6b1aMunBo6ssuh6G35uZzpAsoXNkKqVk="
        mismatch = SimpleNamespace(returncode=1, stdout="", stderr=f"hash mismatch\n  got: sha256:{base32}\n")
        with patch.object(UPDATER.subprocess, "run", side_effect=(mismatch, SimpleNamespace(stdout=sri + "\n"))):
            self.assertEqual(UPDATER.fake_build_hash(Path("package.nix"), marked(("hash", "lib.fakeHash"))), sri)

    def test_targeted_build_resolves_omp_locally(self) -> None:
        expression = UPDATER.build_expression(Path("package.nix"))
        self.assertIn("omp = pkgs.callPackage ./nix-config/packages/omp.nix { };", expression)
        self.assertNotIn("flake.inputs.omp", expression)

    def test_npm_collection_uses_registry_integrity(self) -> None:
        resource = UPDATER.NpmExtensionResource("@scope/package", Path("extensions.json"), "package")
        with patch.object(UPDATER, "fetch_json", return_value={"version": "2.0.0", "dist": {"integrity": "sha512-registry"}}):
            self.assertEqual(UPDATER.npm_update(resource).values, (("version", "2.0.0"), ("hash", "sha512-registry")))
        with patch.object(UPDATER, "fetch_json", return_value={"version": "2.0.0", "dist": {}}), self.assertRaisesRegex(UPDATER.UpdateError, "dist.integrity"):
            UPDATER.npm_update(resource)

    def test_npm_extension_update_changes_only_the_selected_extension(self) -> None:
        contents = '[{"pname": "one", "version": "1.0.0", "hash": "sha512-one"}, {"pname": "two", "version": "2.0.0", "hash": "sha512-two"}]'
        resource = UPDATER.NpmExtensionResource("one", Path("extensions.json"), "one")

        updated = UPDATER.update_npm_extension(contents, resource, (("version", "1.1.0"), ("hash", "sha512-next")))

        self.assertEqual(
            json.loads(updated),
            [
                {"pname": "one", "version": "1.1.0", "hash": "sha512-next"},
                {"pname": "two", "version": "2.0.0", "hash": "sha512-two"},
            ],
        )

    def test_fast_resources_include_manifest_extensions(self) -> None:
        extension = UPDATER.NpmExtensionResource("package", Path("extensions.json"), "extension")
        resources = {
            "slow": UPDATER.QmdResource(Path("qmd.nix")),
            "omp": UPDATER.QmdResource(Path("omp.nix")),
            "extension": extension,
        }

        self.assertEqual(UPDATER.fast_resources(resources), ["omp", "extension"])

    def test_qmd_updates_only_the_native_hash(self) -> None:
        resource = UPDATER.QmdResource(Path("qmd.nix"))
        contents = marked(("x86_64-linux", HASH), ("aarch64-darwin", "sha256-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB="))
        with tempfile.TemporaryDirectory() as temporary_directory:
            root = Path(temporary_directory)
            (root / resource.file).write_text(contents)
            with patch.object(UPDATER, "ROOT", root), patch.object(UPDATER, "current_system", return_value="x86_64-linux"), patch.object(UPDATER, "fake_build_hash", return_value="sha256-CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC="):
                update = UPDATER.qmd_update(resource)
                updated = UPDATER.apply_update(resource, update)
        self.assertIn('x86_64-linux = "sha256-CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC=";', updated)
        self.assertIn('aarch64-darwin = "sha256-BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=";', updated)
        with self.assertRaisesRegex(UPDATER.UpdateError, "ordered"):
            UPDATER.update_qmd_hash(marked(("aarch64-darwin", HASH), ("x86_64-linux", HASH)), "x86_64-linux", HASH)

    def test_skills_lint_tools_collects_and_replaces_all_pins(self) -> None:
        resource = UPDATER.SkillsLintToolsResource(Path("justfile"))
        with patch.object(UPDATER, "github_commit", return_value=(REVISION, "2026-01-01")), patch.object(UPDATER, "fetch_json", return_value={"version": "2.3.4"}):
            update = UPDATER.skills_lint_tools_update(resource)
        updated = UPDATER.update_skills_lint_tools(skills_justfile(), update.values)
        self.assertIn(f'skills_ref := "{REVISION}"', updated)
        self.assertIn('skill_check := "2.3.4"', updated)

    def test_skills_lint_tools_rejects_malformed_sources_and_pin_counts(self) -> None:
        resource = UPDATER.SkillsLintToolsResource(Path("justfile"))
        with patch.object(UPDATER, "github_commit", return_value=(REVISION, "2026-01-01")), patch.object(UPDATER, "fetch_json", return_value={}), self.assertRaisesRegex(UPDATER.UpdateError, "must include a string version"):
            UPDATER.skills_lint_tools_update(resource)
        values = (("skills-ref", REVISION), ("skill-check", "2.3.4"))
        pins = {
            "skills-ref": f'skills_ref := "{"b" * 40}"\n',
            "skill-check": 'skill_check := "1.0.0"\n',
        }
        for name, pin in pins.items():
            with self.subTest(name=name, count=0), self.assertRaisesRegex(UPDATER.UpdateError, f"{name} pin, found 0"):
                UPDATER.update_skills_lint_tools(skills_justfile().replace(pin, ""), values)
            with self.subTest(name=name, count=2), self.assertRaisesRegex(UPDATER.UpdateError, f"{name} pin, found 2"):
                UPDATER.update_skills_lint_tools(skills_justfile() + pin, values)

    def test_markers_require_exact_count_and_order(self) -> None:
        with self.assertRaisesRegex(UPDATER.UpdateError, "exactly 2"):
            UPDATER.update_marked_values(marked(("version", "1")), (("version", "2"), ("hash", HASH)))
        with self.assertRaisesRegex(UPDATER.UpdateError, "version marker"):
            UPDATER.update_marked_values(marked(("hash", HASH), ("version", "1")), (("version", "2"), ("hash", HASH)))

    def test_resource_parser_accepts_empty_selected_and_grouped_resources(self) -> None:
        with patch.object(sys, "argv", ["update-resource.py"]):
            self.assertEqual(UPDATER.parse_args().resources, [])
        with patch.object(sys, "argv", ["update-resource.py", "rtk", "qmd"]):
            self.assertEqual(UPDATER.parse_args().resources, ["rtk", "qmd"])
        with patch.object(sys, "argv", ["update-resource.py", "--group", "fast"]):
            self.assertEqual(UPDATER.parse_args().group, "fast")
        with patch.object(sys, "argv", ["update-resource.py", "rtk", "--group", "fast"]), self.assertRaises(SystemExit):
            UPDATER.parse_args()
        with patch.object(sys, "argv", ["update-resource.py", "unknown"]), self.assertRaises(SystemExit):
            UPDATER.parse_args()

    def test_argumentless_command_enumerates_every_resource_in_order(self) -> None:
        with patch.object(sys, "argv", ["update-resource.py"]), patch.object(UPDATER, "update_resource", return_value=0) as update_resource:
            self.assertEqual(UPDATER.main(), 0)
        self.assertEqual([call.args[0] for call in update_resource.call_args_list], list(UPDATER.managed_resources()))
        self.assertEqual(update_resource.call_args_list[0].args[0], "rtk")

    def test_fast_group_enumerates_fast_resources(self) -> None:
        with patch.object(sys, "argv", ["update-resource.py", "--group", "fast"]), patch.object(
            UPDATER, "update_resource", return_value=0
        ) as update_resource:
            self.assertEqual(UPDATER.main(), 0)
        self.assertEqual(
            [call.args[0] for call in update_resource.call_args_list],
            UPDATER.fast_resources(UPDATER.managed_resources()),
        )

if __name__ == "__main__":
    unittest.main()
