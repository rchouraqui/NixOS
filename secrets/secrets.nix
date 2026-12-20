let
  framework = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGgR92yn3ANd1n1s+jbGRM/+Y1iV7GEYh2fDLLp+8PdL root@nixos-framework";
  server = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEx39A/Xig4JtGkkFi/RoId3xwHhk5wPx4YVGwjmwOMr root@server";
  fix = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAuZOQgDSEWD1/MsnWid66jtqjrTaBmUzG5Po84tQDBV root@fix";

  systems = [
    framework
    server
    fix
  ];

in
{
  "cloudflare-token.age".publicKeys = systems;
  "mullvad-wireguard-secret.age".publicKeys = systems;
  "nextcloud-admin-pass.age".publicKeys = systems;
  "nextcloud-database.age".publicKeys = systems;
  "wireguard-privateKeyFile.age".publicKeys = systems;
  "wireguard-presharedKeyFile.age".publicKeys = systems;
  "kandim-admin.age".publicKeys = systems;
  "kandim-idmAdmin.age".publicKeys = systems;
  "nextcloud-oidc-secret.age".publicKeys = systems;
  "grafana-oidc-secret.age".publicKeys = systems;
  "grafana-secret-key.age".publicKeys = systems;
  "vault-secret-env.age".publicKeys = systems;
  "vault-oidc-secret.age".publicKeys = systems;
  "restic-password.age".publicKeys = systems;
  "restic-s3-env.age".publicKeys = systems;
}
