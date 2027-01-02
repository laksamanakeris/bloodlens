# Bloodlens

[![Release](https://img.shields.io/github/v/release/laksamanakeris/bloodlens?display_name=tag&sort=semver)](https://github.com/laksamanakeris/bloodlens/releases/latest)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Platform](https://img.shields.io/badge/macOS-15%2B%20Apple%20silicon-lightgrey?logo=apple)](#requirements)
[![Written in Blood](https://img.shields.io/badge/written%20in-Blood-c8102e)](https://github.com/anomalyco/blood)

<img src="icon.svg" alt="Bloodlens logo" width="110" align="left">

Bloodlens is a free and open-source user interface for Kubernetes clusters.
It is a native application for macOS, written in [Blood](https://github.com/anomalyco/blood). A beta for Windows is available.
It shows the resources of a cluster, and it can change them.
Each cluster starts read-only until you unlock it.

<br clear="left">

![Pods of a test cluster, with the details of one pod and the logs of a workload](docs/pods.png)

## Requirements

- A Mac with Apple silicon and macOS 15 or later.
- For the Windows beta: a 64-bit PC with Windows 11.
- `kubectl`. To install it, run `brew install kubectl` or `winget install Kubernetes.kubectl`.
- `helm` 3 or 4, for the Helm pages only. To install it, run `brew install helm` or `winget install Helm.Helm`.

Blood is pre-alpha, and its maker says not to use it in production. Use test clusters first.

## Downloads

### Install with Homebrew

```sh
brew install --cask laksamanakeris/tap/bloodlens
```

This also installs `kubectl` if it is not there. Then do the steps in [After you install](#after-you-install).

| To | Run |
|---|---|
| Update | `brew upgrade --cask bloodlens` |
| Remove the app | `brew uninstall --cask bloodlens` |
| Remove the app and its settings | `brew uninstall --zap --cask bloodlens` |

### Install from the zip file

1. Download `Bloodlens-macos-arm64.zip` from the [latest release](https://github.com/laksamanakeris/bloodlens/releases/latest).
2. To check the file, run `shasum -a 256 Bloodlens-macos-arm64.zip`. Compare the result with the SHA-256 on the release page.
3. Open the zip, and move `Bloodlens` to the `Applications` folder.
4. Do the steps in [After you install](#after-you-install).

### After you install

macOS blocks the first start, because the app has no Apple Developer signature.

1. Open **Bloodlens** from the `Applications` folder. macOS shows a warning. Click **Done**.
2. Open **System Settings**, then **Privacy & Security**. Scroll down to **Security**.
3. Click **Open Anyway** next to the message about Bloodlens.
4. Bloodlens opens and shows the clusters in your kubeconfig. Click a cluster to connect.
5. The cluster starts read-only. To make changes, click **Read-only** at the bottom right, and confirm.

For pictures and more help, read [Open Bloodlens for the first time](docs/first-start.md).
macOS may block the app again after an update. If it does, do steps 1 to 3 again.

### Install on Windows (beta)

1. Download `Bloodlens-windows-x64.zip` from the [latest release](https://github.com/laksamanakeris/bloodlens/releases/latest).
2. To check the file, run `Get-FileHash Bloodlens-windows-x64.zip` in PowerShell. Compare the result with the SHA-256 on the release page.
3. Right-click the zip, and click **Extract All**. Keep `bloodlens.exe` and `vcruntime140.dll` in the same folder.
4. Install `kubectl` if it is not there: `winget install Kubernetes.kubectl`.
5. Open `bloodlens.exe`.
6. If Windows shows **Windows protected your PC**, click **More info**, then **Run anyway**.

Windows shows this message because the app has no signature. Smart App Control can block the app fully.

- To update, close the app and replace the two files.
- To remove the app, delete its folder and `%APPDATA%\Bloodlens`.
- Keys with `⌘` in this document use `Ctrl` on Windows.
- **Find in cloud** does not work on Windows yet.

Report problems in [Issues](https://github.com/laksamanakeris/bloodlens/issues). Include the app version, your Windows version and your processor.

## Comparison

### Speed and memory

| | Bloodlens 0.1.1 | Freelens 2.2.0 |
|---|---|---|
| Start to first page | 0.19 s (0.18 to 0.61) | 1.26 s (1.15 to 1.60) |
| Start to a list of 1,000 pods | 0.23 s (0.21 to 0.65) | 1.78 s (1.64 to 2.13) |
| Memory with that list open | 240 MB (240 to 242) | 640 MB (640 to 807) |
| Size on disk | 5 MB | 587 MB |

Each value is the median. The lowest and highest values are in parentheses.

How we measured, on 1 January 2027:

- The Mac was an Apple M4 Pro with 48 GB of memory and macOS 26. The cluster was a local minikube.
- We started each app five times, in turns. We read the memory in three of these runs, 12 seconds after the list opened.
- The first start of each app was its slowest.
- Memory is the footprint of the app and all its child processes, from the macOS `footprint` tool.
- Bloodlens opened the cluster from its command line. A script clicked through the pages of Freelens.
- Freelens had a new profile, no extensions, and no access to the home folder.
- We did not measure Lens, because it needs an account to start.

### Technical

| | Bloodlens 0.1.1 | Freelens 2.2.0 | Lens 2026.12 |
|---|---|---|---|
| Language | Blood | TypeScript | Not checked |
| User interface | Native window, drawn on the GPU | Electron 44 | Electron 45 |
| Systems | macOS 15 or later | macOS 13 or later, Windows, Linux | macOS 13 or later, Windows, Linux |
| Processors | Apple silicon | Apple silicon, Intel, ARM | Not checked |
| Access to the cluster | `kubectl proxy` on a Unix socket | `freelens-k8s-proxy` | Not checked |
| `kubectl` and `helm` | You install them | In the app | Not checked |
| Extensions | No | Yes | Yes |
| Size on disk | 5 MB | 587 MB | 621 MB |

## Screenshots

All pictures show a test cluster.

| | |
|---|---|
| ![The overview of a cluster](docs/overview.png) Overview | ![Vulnerability reports, with the findings of one image](docs/security.png) Security reports |
| ![The logs of a deployment with two pods](docs/logs.png) Logs of all pods in a workload | ![A YAML editor and a terminal, side by side](docs/split.png) Editor and terminal, side by side |

## Clusters

The first page shows each cluster in your kubeconfig. Click a cluster to connect.
If the connection fails, the app stays on this page and shows the cause.

- **Add kubeconfig** adds more files. Two files can use the same context name.
- **Find in cloud** finds clusters in AWS, Azure and Google Cloud. It uses your `aws`, `az` and `gcloud` sign-ins.
  For AWS, it looks only in the region of each profile.
  If it cannot read an account, a message shows the command to run. Click the command to copy it.
- The strip on the left holds pinned clusters. The app pins a cluster when it connects for the first time.
- Pinned clusters also show as cards at the top of this page.
- **Clusters** in the strip goes back to this page. The connection stays open until you disconnect.

**Warning:** Add only kubeconfig files that you trust. A kubeconfig can name a program, and `kubectl` runs that program to sign in.

## Features

| Area | Features |
|---|---|
| Lists | Every kind the cluster has, custom resources too. Live updates, filter, sort, drag columns into the order you like, tick several rows and act on them at once |
| Overview | CPU, memory, network, node count and status, health of all workloads, recent warnings. Click Warnings to fold them away |
| Strip | Goes to the clusters, all kinds, security, Helm and GitOps. Pinned clusters are below |
| Sidebar | The name of the cluster is at the top. Click it to switch. Sections fold. One button folds or opens all of them |
| States | Buttons above a list show only what is failing, in progress, healthy or completed, with the count of each |
| Action bar | The red bar over a list holds the actions for the chosen row, or for the rows you ticked. **⋯** shows all of them |
| Details | Charts, containers, probes, conditions, events, certificates, and clickable links to every related object. Links stand out and open on click |
| Logs | All pods of a workload in one view, by time. Pick a container, find, show times, see the run before a crash, go to bottom, select text to copy it, save to a file |
| One log of several pods | Tick the pods, then click **Logs**. Each pod has its own shade. Click a pod above the log to hide its lines |
| Errors and warnings | A log counts both. Click a count to see only those lines |
| Compare | Tick up to six objects, then click **Compare**. A dot marks each line that differs |
| Terminals | Tabs for your own shell on this cluster, a pod, a debug container or a node. Drag a tab left or right to reorder, where swapping the split tabs swaps the panes too, and scroll the tab strip when many tabs are open |
| Panes | Up to four tabs show at the same time. Logs beside each other scroll to the same time. One button turns that off |
| Changes | Create from a template, edit YAML with colors and undo, see what you changed and revert it, delete, scale, restart, roll back |
| Jobs and nodes | Run a CronJob now, suspend, resume, cordon, drain |
| Port forwards | Open a port of a pod or service on this Mac. It reconnects by itself after a rollout |
| Helm | Releases, history, values and manifest. Install, upgrade, roll back, uninstall, add chart repositories |
| GitOps | Argo CD (sync, refresh), Argo Rollouts (promote, abort), Flux (sync, suspend, resume) |
| Add-ons | KEDA and Karpenter under Autoscaling. External Secrets with sync |
| Security | What the Trivy Operator found: vulnerabilities, risky settings and secrets in images, the worst first. Save every finding as CSV |
| Windows | Two tabs side by side, and more windows. Each window has its own lock on changes |
| Favorites | Right-click a kind in the sidebar for its menu: open it, add it to or remove it from favorites, or copy its name. Favorite kinds stay at the top |
| Details panel | It stays at the right of the list. In a window narrower than 1180 points, it opens over the page. There it closes when you open a log, a terminal or an editor |
| Details in a tab | The pin keeps the details or the YAML in a tab, while you go on to other objects. The tab hides the values of a Secret |
| Sizes | Drag the edge of the sidebar, the details panel, the tabs below or a column. Drag a column header to move it. Double-click an edge for its usual size. The app remembers them |
| Appearance | Light and dark themes. Switch from the sun or moon button at the bottom of the left strip, or with ⌘K. The app remembers the choice |
| About | The version of the app and of Blood, for a problem report. On a Mac, click **Bloodlens**, then **About Bloodlens** in the menu bar. On Windows, click ⓘ at the bottom of the left strip. In a cluster, ⌘K finds it too |
| App version | The running version sits at the bottom right of the status bar, on the clusters page and inside a cluster |
| Cluster names | Right-click a pinned cluster, the cluster in the sidebar or a cluster in the list to rename it here or pin/unpin it. The kubeconfig is not changed |

- CPU and memory in tables come from metrics-server.
- Charts of the past hour come from Prometheus. The app finds Prometheus by its usual service names.
- Without Prometheus, charts start when you connect.

## Keys

| Key | Does |
|---|---|
| ⌘K | Go to any kind, namespace or action |
| ⌘[ | Go to all clusters, and back |
| ⌘O | On the clusters page: add kubeconfig files |
| ⌘L | On the clusters page: find clusters in the cloud |
| ⌘N, ⌘O | In a cluster: switch namespace, switch cluster |
| Right-click a row | Everything you can do to it. On a Mac, Control-click does the same everywhere |
| Right-click a kind in the sidebar | Open it, change whether it is a favorite, or copy its name |
| /, ⌘F | Filter. Every word must match |
| Space, Shift with ↑ ↓, ⌘A | Mark rows, to act on several at once |
| ⌘T, ⌘J, ⌘W | New terminal, fold the tabs below, close a tab (or the window when no tab is open) |
| ⌘D | Show two tabs side by side |
| ⇧⌘D | Add a pane, up to four |
| ⌘P | Keep the details or the YAML in a tab. With ticked rows, compare them |
| ⇧⌘N | New window |
| ⌘S | Save what the editor holds |
| ↑ ↓ or j k, Enter, Esc | Move, open, close |
| o, y, l, s, e | Overview, YAML, logs, shell, edit |
| ⌘C | Copy the selection, the name, or the YAML or log on screen. In a log, ⌘A selects every line |
| Drag a tab | Move a tab left or right in the dock bar. In a split view, the panes follow the tab order |
| ⌘⌫ | Delete. Confirm with ⌘Enter |

## Security

- The app does not read the credentials in your kubeconfig. It makes no TLS connection. `kubectl` does both.
- All reads go through one `kubectl proxy`.
  - On macOS, it uses a private Unix socket. The folder mode is 0700, and there is no TCP port.
  - On Windows, it uses a TCP port on 127.0.0.1. It answers only on a path with a random 128-bit secret.
- That proxy refuses POST, PUT, PATCH, DELETE and CONNECT.
- Each cluster starts read-only. You must unlock it before a change, a terminal or a port forward.
- When you lock a cluster, its terminals and port forwards close. The lock returns when you switch cluster or quit.
- Each change is one `kubectl` or `helm` command. It uses your own cluster permissions.
- Port forwards listen on 127.0.0.1 only. They end when the app ends.
- A cluster terminal is your own shell. It can do all that you can do in Terminal.app or PowerShell.
- The app hides secret values until you ask for them. It drops them when you close the panel.
- The app keeps file paths, pinned names, cluster names you set, sizes and the theme in `~/Library/Application Support/Bloodlens/settings.tsv`.
  On Windows, the file is `%APPDATA%\Bloodlens\settings.tsv`.
  It does not change your kubeconfig.
- **Find in cloud** only reads from the cloud. It writes the results to `clouds` in the same folder. Only you can read them.
- **Caution:** Cloud files for Azure can hold a sign-in. Delete them when you do not need them.
- The proxy stops when the app stops, also after a crash.

## Limits

- These features are not in the app: extensions, AI chat, cost figures, team accounts.
- We tested Argo CD, Flux, KEDA and External Secrets with sample objects only. We did not use the real controllers.
- We did not test Argo Rollouts and Karpenter.
- We tested **Find in cloud** with the real `aws` tool and a fake server. We did not test the real `az` and `gcloud`.
- The **Values** tab shows Helm values as Helm keeps them. Do not put passwords in Helm values.
- On a Mac, the app needs macOS 15 or later and Apple silicon. We tested it on one Mac.
- We tested the Windows beta in a Windows 11 Arm virtual machine.
  Automatic tests run on Windows Server 2025 with an x64 processor.
  We did not test it on a physical Intel or AMD PC, or on Windows 10.
- The app has no Apple Developer signature. macOS blocks a downloaded copy until you allow it.
- The Windows beta has no signature. Windows warns before the first start.

## Development

You need Blood 0.0.30. macOS does not block an app that you build.

```sh
git clone https://github.com/laksamanakeris/bloodlens && cd bloodlens
./bundle.sh && open dist/Bloodlens.app
```

Run the tests:

```sh
blood test
```

How the code is divided:

- `src/engine.blood` runs on its own thread. It owns the proxy, the sockets and the JSON parser.
- `src/app.blood` holds the state. `src/view.blood` draws the state. Neither file does I/O.
- Lists use the Table format of the server. Thus, custom resources need no extra code.
- `BLOODLENS_TRACE=1` prints the start times.

## License

[MIT](LICENSE)
