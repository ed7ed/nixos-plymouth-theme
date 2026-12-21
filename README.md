# NixOS plymouth theme

NixOS plymouth theme. Supports both: the password and no password flows.

![nixos-plymouth-theme3.png](./screenshots/nixos-plymouth-theme0.png)



# Mininal setup using flake

```nix
# flake.nix

{
  description = "A basic NixOS configuration flake.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-plymouth-theme.url = "github:ed7ed/nixos-plymouth-theme/main";
    nixos-plymouth-theme.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    {
      nixosConfigurations = {
        yourhostname = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
          };

          system = "x86_64-linux";
          modules = [
            ./configuration.nix
          ];
        };
      };
    };
}
```

```nix
# configuration.nix

{
  inputs,
  pkgs,
  ...
}:

{
  boot = {
    plymouth = {
      enable = true;
      theme = "nixos";
      themePackages = [ inputs.nixos-plymouth-theme.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    };
  };
}
```



# Customization

```nix
# configuration.nix

{
  inputs,
  pkgs,
  ...
}:

{
  boot = {
    plymouth = {
      enable = true;
      theme = "nixos";
      themePackages = [
        (inputs.nixos-plymouth-theme.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
          backgroundColor = "cbaa4b"; # Indian Gold
          textColor = "000000"; # Black
          logo = ./path_to_logo.png;
          scale = 1.6;
        })
      ];
    };
  };
}
```



# Screenshots

![nixos-plymouth-theme1.png](./screenshots/nixos-plymouth-theme1.png)

![nixos-plymouth-theme2.png](./screenshots/nixos-plymouth-theme2.png)

![nixos-plymouth-theme3.png](./screenshots/nixos-plymouth-theme3.png)



# Misc

## How to take screenshots

In order to run plymouth when the system is already loaded (e.g. from WM), you need to start `plymouthd` first, then load plymouth itself:


```bash
# Grant root access to the current xwayland display (optionally).
xhost +si:localuser:root

sudo plymouthd --no-daemon --debug
sudo plymouth show-splash

# For password prompt.
sudo plymouth ask-for-password --prompt "Enter Password:"
```



# License

[MIT](https://opensource.org/license/MIT).



# References

- <https://wiki.nixos.org/wiki/Plymouth>.

- <https://wiki.nixos.org/wiki/Flakes>.
