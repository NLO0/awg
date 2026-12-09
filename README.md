# AmneziaWG experiment on GitHub Actions

This repository runs a **short-lived AmneziaWG userspace smoke test** on a GitHub-hosted runner. It does not create a persistent VPN server.

## What the workflow does

The workflow `.github/workflows/awg-runner-test.yml`:

1. Starts a temporary Ubuntu GitHub Actions runner.
2. Builds the official AmneziaWG userspace tools from [amnezia-vpn/amneziawg-tools](https://github.com/amnezia-vpn/amneziawg-tools).
3. Checks that `awg` and `awg-quick` are installed.
4. Generates temporary test keys and checks that a sample configuration can be parsed.
5. Collects non-secret runner diagnostics and uploads them as an Actions artifact.

The workflow deliberately **does not** start a VPN interface, expose a UDP port, or upload private keys/configuration files.

## Run it

1. Open the repository's **Actions** tab.
2. Select **AWG runner test**.
3. Click **Run workflow**.
4. Open the completed run and download the `awg-runner-diagnostics` artifact.

It also runs on pushes to `main` and pull requests.

## Important limitations

GitHub-hosted runners are temporary virtual machines. A workflow run ending destroys the runner and its local state. GitHub Actions does not provide this workflow with a guaranteed public IP address and externally reachable UDP listener.

Therefore:

- An AmneziaWG client on a phone, PC, or Netcraze router **cannot use this runner as a normal VPN server**.
- Restarting the workflow does not make a continuous VPN; it starts a new temporary machine.
- The workflow's successful result proves only that the userspace tools build and basic configuration parsing works. It does not prove that an inbound VPN tunnel can be reached.
- No VPS, cloud account, third-party tunnel provider, or GitHub secret is required for this smoke test.

For a real 24/7 VPN endpoint, a machine with a stable, publicly reachable UDP address/port is required. GitHub Actions alone does not supply that network endpoint.

## Upstream projects

- [AmneziaWG tools](https://github.com/amnezia-vpn/amneziawg-tools)
- [AmneziaWG Linux kernel module](https://github.com/amnezia-vpn/amneziawg-linux-kernel-module)
