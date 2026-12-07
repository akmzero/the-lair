# keys/

**Public** SSH keys only. Never put a private key in here.

| Path | What it is | Used by |
|---|---|---|
| `admin/*.pub` | Your login keys (`~/.ssh/id_ed25519.pub` from each laptop) | the-builder: lets you SSH in as `nomad` and deploy |
| `nixremote/*.pub` | Each laptop's root build key (`/root/.ssh/nixremote.pub`) | the-builder: lets each laptop's nix-daemon send builds |
| `builder-host.pub` | the-builder's SSH host key | laptops: verify the builder; also switches remote building on |

Name each file after the laptop it came from, e.g. `nixremote/lurker.pub`.
After adding or removing a key, redeploy the builder.
