{
  description = "My redteam environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: 
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true; # for burpsuite, etc
      };

    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          ffuf
          gobuster
          nmap
          burpsuite
          bloodhound-ce
          bloodhound-py
          rusthound-ce
          evil-winrm
          netexec
          sqlmap
          john
          hashcat
          metasploit
          mysql84
        ];

        shellHook = ''
          export PS1="\[\e[1;31m\][redteam]\[\e[0m\] \w $ "
          echo "Red team environment loaded"
        '';
        };

      };
}
