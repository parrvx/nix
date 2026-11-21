{
  pkgs,
  config,
  ...
}: {
  sops.secrets.wireguard_private_key = {};

  programs.mosh.enable = false;
  environment.systemPackages = with pkgs; [
    waypipe
    wireguard-tools
  ];

  networking.wireguard.interfaces.wg0 = {
    ips = ["10.0.0.1/24"];
    listenPort = 51820;
    privateKeyFile = config.sops.secrets.wireguard_private_key.path;
    peers = [
      {
        publicKey = "E4XCiDMowhddg6Q0iwqtLGac2mpPMfUqh8rtIOvuLFs=";
        allowedIPs = ["10.0.0.2/32"];
      }
    ];
  };

  networking.firewall.allowedUDPPorts = [51820];
}
