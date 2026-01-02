{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  packages = [ pkgs.awscli2 pkgs.google-cloud-sdk pkgs.nmap pkgs.ansible];

  shellHook = ''
    export AWS_CONFIG_FILE=$PWD/aws/config
    export AWS_SHARED_CREDENTIALS_FILE=$PWD/aws/credentials
  '';
}
