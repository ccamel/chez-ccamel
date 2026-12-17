{
  autoPatchelfHook,
  chromium,
  fetchurl,
  importNpmLock,
  lib,
  nodejs,
  runCommand,
  stdenv,
  unzip,
}:
let
  rev = "adc649b045e745ac7c6a36f3442a9b182850029e";
  src = builtins.fetchTarball {
    url = "https://github.com/giacolees/herdr-reader/archive/${rev}.tar.gz";
    sha256 = "sha256-FsSZuo38GM3KsG5o8CoDNHdWLVtxP8O2P4uNihVyWoQ=";
  };
  nodeModules = importNpmLock.buildNodeModules {
    npmRoot = "${src}/renderer";
    inherit nodejs;
    derivationArgs = {
      env = {
        PUPPETEER_SKIP_DOWNLOAD = "true";
        SHARP_IGNORE_GLOBAL_LIBVIPS = "1";
      };
      nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
      buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];
      preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
        rm -rf "$out"/node_modules/@img/sharp*-linuxmusl-*
        addAutoPatchelfSearchPath "$out/node_modules/@img/sharp-libvips-linux-x64/lib"
      '';
    };
  };
  # Nixpkgs Chromium is Linux-only; use Chrome for Testing on macOS.
  macChromium =
    runCommand "herdr-reader-chromium-159.0.8154.107" { nativeBuildInputs = [ unzip ]; }
      ''
        mkdir -p "$out"
        unzip -q ${
          fetchurl {
            url = "https://storage.googleapis.com/chrome-for-testing-public/159.0.8154.107/mac-arm64/chrome-headless-shell-mac-arm64.zip";
            hash = "sha256-mpws/1bJ/8BUYTlLYW+Hg+T6ePr8iyWnGfcyMFidzIk=";
          }
        } -d "$out"
            chmod +x "$out/chrome-headless-shell-mac-arm64/chrome-headless-shell"
      '';
  browser =
    if stdenv.hostPlatform.system == "x86_64-linux" then
      lib.getExe chromium
    else if stdenv.hostPlatform.system == "aarch64-darwin" then
      "${macChromium}/chrome-headless-shell-mac-arm64/chrome-headless-shell"
    else
      throw "herdr-reader supports only x86_64-linux and aarch64-darwin";
in
runCommand "herdr-reader-${builtins.substring 0 7 rev}" { } ''
  mkdir -p "$out/renderer"
  cp ${src}/mods/reader/{main.js,mod.json} "$out/"
  cp ${src}/renderer/render.mjs "$out/renderer/"
  chmod u+w "$out/main.js" "$out/renderer/render.mjs"

  substituteInPlace "$out/main.js" \
    --replace-fail 'exec("node", [' 'exec("${nodejs}/bin/node", [' \
    --replace-fail 'await mkdir(appHome() + "/data/md-viewer", { recursive: true });' '
        await mkdir(appHome() + "/data/md-viewer", { recursive: true });
        if (/^[A-Za-z]:[\\/]/.test(request.root)) {
          const converted = await exec("wslpath", ["-u", request.root]);
          if (converted.code !== 0) throw new Error(converted.stderr || "Cannot resolve Herdr home in WSL");
          request.root = converted.stdout.trim();
        }
        const nodeRequestFile = request.root + "/data/md-viewer/request-" + this.requestId + "-" + generation + ".json";' \
    --replace-fail '[appHome() + "/mods/reader/renderer/render.mjs", requestFile]' '[request.root + "/mods/reader/renderer/render.mjs", nodeRequestFile]'
  substituteInPlace "$out/renderer/render.mjs" \
    --replace-fail "'marked'" "'${nodeModules}/node_modules/marked/lib/marked.esm.js'" \
    --replace-fail "'sharp'" "'${nodeModules}/node_modules/sharp/lib/index.js'" \
    --replace-fail "fileURLToPath(new URL('node_modules/@mermaid-js/mermaid-cli/src/cli.js', import.meta.url))" "'${nodeModules}/node_modules/@mermaid-js/mermaid-cli/src/cli.js'" \
    --replace-fail 'const run = promisify(execFile);' 'process.env.PUPPETEER_EXECUTABLE_PATH = "${browser}"; const run = promisify(execFile);'
''
