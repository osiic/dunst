# Dunst Configuration (Catppuccin Mocha)

Minimal [Dunst](https://dunst-project.org/) (`1.13+`) notification configuration styled with **Catppuccin Mocha** and **JetBrainsMono Nerd Font**.

## One-Line Install

```bash
curl -fsSL https://raw.githubusercontent.com/osiic/dunst/main/install.sh | bash
```

Config-only deploy (skip package installation):

```bash
curl -fsSL https://raw.githubusercontent.com/osiic/dunst/main/install.sh | bash -s -- --config-only
```

## Structure

```text
.
├── dunstrc     # Catppuccin Mocha notification config (dunst 1.13+)
├── install.sh  # Cross-distro installer
└── README.md
```

## Manual / GNU Stow

```bash
git clone https://github.com/osiic/dunst.git ~/.config/dunst
```

Or reload a running instance after editing:

```bash
dunstctl reload
notify-send "Test" "Hello from Dunst"
```
