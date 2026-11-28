# OpenSSH server with key-only authentication.
_: {
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.nyxiz.openssh.authorizedKeys.keys = [
    # priv-infra
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFRkzEj6ookNFrjGAh0ExzaLZ8P5V3PKkqJNnyfmjhVn tx0@apollo"
  ];
}
