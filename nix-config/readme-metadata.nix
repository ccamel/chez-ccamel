{
  kdbx,
  pkgs,
  toolboxArgs,
}:

let
  devopsToolbox = import ./toolboxes/devops.nix;

  documentationFor =
    descriptors:
    map (
      descriptor:
      descriptor.documentation // { version = (descriptor.package toolboxArgs).version or null; }
    ) (builtins.filter (descriptor: descriptor ? documentation) descriptors);

  documentationForGroup =
    group: descriptors:
    documentationFor (
      builtins.filter (descriptor: (descriptor.readmeGroup or null) == group) descriptors
    );

  agenticPackages = (import ./agentic/packages.nix) ++ (import ./agentic/omp-extensions.nix);
  agenticGroups = [
    {
      name = "Harnesses";
      description = "The control plane for agent sessions, tool access, configuration, and observable work.";
      items = documentationForGroup "Harnesses" agenticPackages;
    }
    {
      name = "Coding agents";
      description = "The interchangeable specialist CLIs run within the wider workflow.";
      items = documentationForGroup "Coding agents" agenticPackages;
    }
    {
      name = "Extensions and integrations";
      description = "The integrations that make my harnesses feel at home.";
      items = documentationForGroup "Extensions and integrations" agenticPackages;
    }
    {
      name = "Operating tools";
      description = "Tools for coordination, context, inspection, and efficient terminal output.";
      items = documentationForGroup "Operating tools" agenticPackages;
    }
  ];
in
{
  core = builtins.concatLists [
    (import ./home/modules/cli.readme.nix {
      inherit pkgs kdbx;
      inherit (toolboxArgs) lig witr;
    })
    (import ./home/modules/git.readme.nix { inherit pkgs; })
    (import ./home/modules/neovim/readme.nix { inherit pkgs; })
    (import ./home/modules/zsh/readme.nix { inherit pkgs; })
    (import ./home/modules/starship/readme.nix { inherit pkgs; })
    (import ./home/modules/ghostty/readme.nix { inherit pkgs; })
  ];
  agentic = {
    description = "The pieces that make it mine:";
    groups = agenticGroups;
  };
  devops = documentationFor devopsToolbox;
}
