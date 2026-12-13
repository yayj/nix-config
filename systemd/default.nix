{
  agent-multiplexer,
  pkgs,
  username,
  ...
}: let
  am = agent-multiplexer.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  systemd.services.agent-multiplexer = {
    description = "SSH agent multiplexer";
    wantedBy = ["multi-user.target"];
    after = ["network-online.target"];
    wants = ["network-online.target"];
    serviceConfig = {
      ExecStart = "${am}/bin/am -p ~/.ssh/am.pid";
      User = username;
      Restart = "on-failure";
    };
  };
}
