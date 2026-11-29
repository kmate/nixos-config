{inputs, ...}: {
  home.file.".config/opencode/plugins/gemini-retry.ts".source = ./opencode-plugins/gemini-retry.ts;

  programs.opencode = {
    enable = true;
    package = inputs.opencode.packages.x86_64-linux.default.override {
      node_modules = inputs.opencode.packages.x86_64-linux.default.node_modules.override {
        # Override requred because of a packaging bug:
        # the original hash was calculated on macos.
        hash = "sha256-RXrwbOwbYAHuofiv5pgvXCmXlbNhOCrvLmDOT8FjiNs=";
      };
    };
    tui = {
      theme = "tokyonight";
    };
    settings = {
      update = "auto";
    };
  };
}
