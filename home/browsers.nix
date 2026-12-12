# ─────────────────────────────────────────────────────────────
#  browsers.nix: Firefox and Chromium, with their extensions.
#
#  Extensions listed here are installed automatically and can't be
#  removed from inside the browser.
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  programs = {
    firefox = let
      # (addons.mozilla.org slug, extension ID, allowed in private windows)
      ext = slug: id: private: {
        name = id;
        value = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = private;
        };
      };
    in {
      enable = true;
      configPath = ".mozilla/firefox";
      policies = {
        DisableAppUpdate = true;
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        OfferToSaveLogins = false;
        HardwareAcceleration = true;
        ExtensionSettings = builtins.listToAttrs [
          (ext "noscript"                   "{73a6fe31-595d-460b-a920-fcc0f8843232}" true)
          (ext "bitwarden-password-manager" "{446900e4-71c2-419f-a6a7-df9c091e268b}" true)
          (ext "simplelogin"                "addon@simplelogin"                      true)
          (ext "karakeep"                   "addon@karakeep.app"                     true)
          (ext "privacy-badger17"           "jid1-MnnxcxisBPnSXQ@jetpack"            true)
          (ext "ublock-origin"              "uBlock0@raymondhill.net"                true)
          (ext "darkreader"                 "addon@darkreader.org"                   true)
          (ext "metubedownloader"           "{6c6751df-7510-4e27-9637-9ae354c86f8c}" true)
        ];
      };
    };
    chromium = {
      enable = true;
      package = pkgs.chromium;
      commandLineArgs = [
        "--disable-features=AutofillSavePaymentMethods"
        "--ignore-gpu-blocklist"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
        "--enable-features=VaapiVideoDecoder,VaapiVideoEncoder"
      ];
      extensions = [
        { id = "kefcfmgmlhmankjmnbijimhofdjekbop"; } # ChangeDetection.io
        { id = "nngceckbapebfimnlniiiahkandclblb"; } # Bitwarden
        { id = "dphilobhebphkdjbpfohgikllaljmgbn"; } # SimpleLogin
        { id = "hmgpakheknboplhmlicfkkgjipfabmhp"; } # Privacy Payments
        { id = "kgcjekpmcjjogibpjebkhaanilehneje"; } # Hoarder/Karakeep
        { id = "aapbdbdomjkkjkaonfhkkikfgjllcleb"; } # Google Translate
        { id = "cclelndahbckbenkjhflpdbgdldlbecc"; } # Extract Cookies
        { id = "fbmkmdnlhacefjljljlbhkodfmfkijdh"; } # MeTube Sender
        { id = "pkehgijcmpdhfbdbbnkijodmdjhbjlgp"; } # Privacy Badger EFF
        { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # Ublock Origin Light
      ];
    };
  };
}
