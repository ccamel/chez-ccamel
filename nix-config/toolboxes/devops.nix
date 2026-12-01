[
  {
    package = { pkgs, ... }: pkgs.kubectl;
    documentation = {
      name = "kubectl";
      description = "Kubernetes command-line tool.";
      url = "https://kubernetes.io/docs/reference/kubectl/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.kubernetes-helm;
    documentation = {
      name = "Helm";
      description = "Kubernetes package manager.";
      url = "https://helm.sh/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.helmfile;
    documentation = {
      name = "Helmfile";
      description = "Declarative Helm chart deployment tool.";
      url = "https://helmfile.readthedocs.io/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.k9s;
    documentation = {
      name = "k9s";
      description = "Terminal UI for Kubernetes.";
      url = "https://k9scli.io/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.kustomize;
    documentation = {
      name = "Kustomize";
      description = "Kubernetes configuration customization tool.";
      url = "https://kustomize.io/";
      visibility = "public";
    };
  }
  {
    package =
      { pkgs, ... }:
      let
        inherit (pkgs.google-cloud-sdk) version;
      in
      (pkgs.google-cloud-sdk.withExtraComponents (
        with pkgs.google-cloud-sdk.components; [ gke-gcloud-auth-plugin ]
      )).overrideAttrs
        {
          inherit version;
        };
    documentation = {
      name = "gcloud";
      description = "Google Cloud command-line interface.";
      url = "https://cloud.google.com/sdk/gcloud";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.terraform;
    documentation = {
      name = "Terraform";
      description = "Infrastructure as code tool.";
      url = "https://www.terraform.io/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.terraform-ls;
  }
  {
    package = { pkgs, ... }: pkgs.tflint;
  }
  {
    package = { pkgs, ... }: pkgs.terragrunt;
    documentation = {
      name = "Terragrunt";
      description = "Terraform orchestration and DRY configuration tool.";
      url = "https://terragrunt.gruntwork.io/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.dnsutils;
    documentation = {
      name = "dnsutils";
      description = "DNS tools like dig and nslookup.";
      url = "https://www.isc.org/bind/";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.whois;
    documentation = {
      name = "whois";
      description = "Client for the WHOIS directory service.";
      url = "https://github.com/rfc1036/whois";
      visibility = "public";
    };
  }
  {
    package = { hostkeep, ... }: hostkeep;
    documentation = {
      name = "Hostkeep";
      description = "Terminal UI and command-line editor for hosts files.";
      url = "https://github.com/volodymyr-malishevskyi/hostkeep";
      visibility = "public";
    };
  }
  {
    package = { pkgs, ... }: pkgs.trivy;
    documentation = {
      name = "Trivy";
      description = "Cloud-native vulnerability and misconfiguration scanner.";
      url = "https://trivy.dev/";
      visibility = "public";
    };
  }
]
