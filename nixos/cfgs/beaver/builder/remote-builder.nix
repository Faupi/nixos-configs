{ config, pkgs, ... }:
{
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 60d"; # Binary cache
  };

  users.groups.nixremote = { };
  users.users.nixremote = {
    isNormalUser = true;
    createHome = true;
    homeMode = "500";
    group = "nixremote";
    # TODO: Replace with keys from flake later
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDEgze8iuJX0CPav2D+42C3CA5T0ubUgfny4Guwb9KpoacUFtYRoPfK5BzD7jk1/ZlCyt/u3Ie/Rztf9oe2bsJnt0poIJ9ICJCRtmpAd+7OIXqdUnp4iByCz2utwZYMBzBRkC6HfQ1bfRyLTjkj52IOAtvrsHVHPN3AY3SH0eFuZkBbKn53P3fCNzNwJ4VcreTgcqVsY9Cksn27LpYozrjZwK+mfJ+oibjdpgQ3/GEQl/19AdjaYTeq8G/uf1oXcpfqIFI+0owu2OiRiqXN6vIMivcSOUWwE8PWoadTLXWmHUTTPwGpNrtpYf5f0CtoASXc3YaFCeR3anLeS7BN/QIsqucb3iVZ6uG8Jgmqlwa56Hyri542QBordvA6WAV31KR9c84U2jdRQH5vSl+zl2cRXr1FxXakZNwqndDYk+ZCKUrV9GXIuFbRN4TYCnL5Tr1eW+gPyXR1qcaK2YJuDsgktbZjQdCQcDZaRagwNjznPu6xkSM/Y3Q3vUniAYhKX6M= lynx"
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDHtyvR3S+pl/b6OYbbCTXYM5CNAQdxZbCM4hvSZawoPtGJt9GYuvTvv2At8C+xJSzRTRXRpfKTuF0JfdFkuGOkXHTJXK35JCqYbvY1rc4l8pEs5Mr8LOXr9vZB3iakJbmH7thu63kWJ9W7Uhd98ezik6B0Bbpi6XJeznDT56afs3eHYmJdp7tff4YAm9yMNujwv+tZP+uQcAtBtT77IxWtxuoXDcWIXU/PRo22VyWgs7epMR0zNq4+gjwHZ9DYgMuScWopZBuwQN6Et7sZBbh+1KbwFo3UhQqN+SdFJB1orM1wOAu3SYUr1qLT4b9JFB634OQwrFiZYVUFRmpmDaez+UuAkgvpi5+YHQ5HdXButXlfOr4Ytkd3HFypYczaMltTWKE+wG9j8+fxfg1yNF+Twj/GEQNC+ZLTc7IzwCNJ9ppfA6f8iH51YEjckoAPriqjfFF0Vxp50p5p/qCu3F5hdBKSkdtrEC+KjxyWMJ1C+X+23htKcDWobyGrnHExnJM= raven"
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDNYmfxluHZtmkptaoEmSJSEangOxxLpczdEbXsjXGlJGZ0cOzFxgZXiN8rC//Wt7vgPuqm8mpghdT31CchNHlmiT4ucMzzBnMdzNFBonjOUkvw2Nz3RFPMa6DlM7Zwxj0nkvZMy80KBhZAA0hc4wwIImfz3APR1Rb4DYs1CmOmVouXhVyGuEA6koMfJrqJEaA5hzTJNBJ6LHOfxvJ9g/bp75T6xq9I3mMhUp81FztS44KgcqS3MElKJvJtcFqeNeNfzUwWlPg6KB0Lq/w2ZgzcfQ0SGTrYyOw8MznnSbS+IjwFtSCe3+xxt3DbXQ5kHiPbYNyEdChBECS48466F2MHsdVBIHaSutvHYnSSDtg+prhneV7nqgfbeUsqumj3oJEI5U2K0FTXZOFklz6aS2KtfgQdfobbm3bIIXmYgvOt08uz47I3IpdFEmIdFBCCKF9EAdREHFyWGApy2v2rskTciM6b2zS5nEtxdPxnBLk567BUQHi9vxGle9pL4fTuOdU= fox"
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCT3hNhCEoyJf/PINzU/1SM6ODNDahJeeXp2maPGFjSCYTJtw5nHea+ITvFQnDwMUi/KWX96yThQXwBJFJpefcb3hPWZchTdLKcF0qv5S/0WrL+uRa4+NpI5s+lX/SFhvKxAzoBi5y2yYrOqmdEAeB4//fzUjnO8pN7pmBDU5ZPPnIuj0a9gDm4RRQSTKCzC3N41NQOQ4uYilFz25kRhHrml6KGCbWVr0e6epSugCJQeROuJ4aJY5UZT4n8DPmHuNIn5pBHXreHzMG1CNWUo0Dd53iUetb66wXE81Bj6M/KVzky1fH37QmyfaNKN7YWpmSdyvI70S8Z2vTAPULjLsbS/VNA4zk6b0AsjsCciNYqVG8w8hYhsQlYI3ssLpO7SQGKdijY/YCdl8J5Dzl1U+VG75h9BXZSz8nL/cJacP2Pcs0T6VplcBUo83GtabKrPYxNO8HBVz6M7WeWruZ/lrRqH4bKomMtX3VCGhvb7ePV4xh7Lfr2qHeQIkYkqJ1gQ6M= beaver"
    ];
  };

  nix = {
    settings = {
      trusted-users = [
        "nixremote"
      ];
    };

    extraOptions = ''
      secret-key-files = /etc/nixos/cache-priv-key.pem
    '';
  };

  # Binary cache part
  # https://nix.dev/tutorials/nixos/binary-cache-setup.html
  services.nix-serve = {
    enable = true;
    package = pkgs.nix-serve-ng; # TODO: Switch back to default when https://github.com/NixOS/nixpkgs/issues/596437 is resolved
    port = 5200;
    openFirewall = true;
    secretKeyFile = "/etc/nixos/cache-priv-key.pem";
  };

  services.nginx = {
    enable = true;
    recommendedProxySettings = true;
    virtualHosts."homeserver.local" = {
      locations."/".proxyPass = "http://${config.services.nix-serve.bindAddress}:${toString config.services.nix-serve.port}";
    };
  };

  networking.firewall.allowedTCPPorts = [
    config.services.nginx.defaultHTTPListenPort
  ];
}
