---
name: chez-manage-tool
description: >
  Integrate CLI, agentic, and DevOps tools with chez-ccamel's Nix configuration,
  documentation, and verification conventions. Use when a requested tool must
  be added, configured, moved, or removed from a host, user environment, or
  development shell. Do not use for version-only or hash-only resource updates.
---

# Manage a chez-ccamel tool

## Inputs

Establish the requested tool, its intended scope (`core`, `agentic`, `devops`, or one named host), whether it needs configuration, and the executable to use for a non-destructive smoke test.

Derive package availability, Home Manager options, and repository conventions from nixpkgs, Home Manager, and this repository. Ask only when scope is a genuine user preference.

## Workflow

1. Inspect existing changes and the nearest comparable integration before editing. Preserve unrelated work.
2. Route the request before choosing files:
   - A shared daily CLI with a Home Manager `programs.<tool>` option or plain package belongs in `nix-config/home/modules/cli.nix`.
   - Shared configuration requiring a separate source file or activation hook belongs in a dedicated `nix-config/home/modules/<tool>/` directory imported by `nix-config/home/common.nix`. Otherwise, keep it in `cli.nix`.
   - Shared agentic tools belong in a descriptor in `nix-config/agentic/packages.nix`, installed by Home Manager in the default user environment on both hosts. OMP extensions belong in `nix-config/agentic/omp-extensions.nix` and its npm metadata; preserve the OMP and HerdR integrations without starting agents or services automatically.
   - Mark HerdR plugin-only descriptors with `install = false`; link their package through the integration instead of merging plugin roots into `home.packages`.
   - DevOps tools belong in a descriptor in `nix-config/toolboxes/devops.nix` and remain available through the separate `toolbox devops` shell.
   - Host-only behavior belongs in its owning `nix-config/hosts/forge/` or `nix-config/hosts/tinymac/` file, not the shared module graph.
   - When nixpkgs has no suitable package, add a focused `nix-config/packages/<tool>.nix`, call it through `pkgs.callPackage` in `nix-config/flake.nix`, and pass it through `toolboxArgsFor system` to the descriptor that consumes it. Home Manager receives those arguments as `agenticArgs`. Prefer an existing nixpkgs package or Home Manager option first.
3. Make a clean cutover: update every affected caller and remove obsolete configuration, metadata, and package paths.

## Documentation

Core public tools require an exact `{ name, description, url, visibility }` entry in the corresponding `*.readme.nix` metadata source.

User-facing agentic and toolbox descriptors carry the same `documentation` attribute. Support-only packages may omit it, as `terraform-ls` and `tflint` do.

Do not hand-edit `README.md` unless explicitly requested. Generate tool tables with `just generate-readme`, then verify with `just check-readme`.

## Verification

Support both `x86_64-linux` and `aarch64-darwin` explicitly. Evaluate the relevant Home Manager configuration for agentic tools or the DevOps toolbox for both systems.

Run the requested executable from the relevant home environment, or from the DevOps development shell for a DevOps tool, with `--version`, `--help`, or an equivalent non-destructive smoke check. For agentic changes, verify that tools are available without entering a toolbox and do not start agents or services automatically. Run focused checks for the changed integration.

## Guardrails

Do not use this skill for version-only or hash-only managed-resource updates; use `chez-update-resource` instead.

Keep repository skills out of Home Manager, OMP configuration, generated README tables, and agentic or toolbox metadata. They are discovered from the checkout, not installed as executable tools.
