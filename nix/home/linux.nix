{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Linux専用のパッケージやサービスをここに追加できます
  home.packages = with pkgs; [
    # nixpkgsの3.0.4にあるWSL起動停止の回避。修正版が入ったら、この式をkeychainに戻す。
    (keychain.overrideAttrs {
      version = "3.0.10";
      src = pkgs.fetchurl {
        name = "keychain-3.0.10.tar.gz";
        url = "https://codeload.github.com/danielrobbins/keychain/tar.gz/cf96351dc6457651b8eb4c9e258819a774a366ed";
        hash = "sha256-qZvXbh4sHP/cVSUZJC3L7ivBBFyVb+X/oEknrqZBBME=";
      };
    })
    mise
    ecspresso
    herdr
    wl-clipboard
  ];

  # Linux固有の設定をここに追加
}
