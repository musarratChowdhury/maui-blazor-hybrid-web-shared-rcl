# MAUI Blazor Hybrid + Web Shared UI

A solution template demonstrating shared Razor UI across .NET MAUI Blazor Hybrid and Blazor Web App. Pages, layouts, and components live in a shared Razor Class Library (RCL), consumed by both the native MAUI app and the web app.

## Architecture

```
┌─────────────────┐     ┌─────────────────┐
│   MyApp.Maui    │     │   MyApp.Web     │
│  (MAUI Hybrid)  │     │ (Blazor Server) │
└────────┬────────┘     └────────┬────────┘
         │                       │
         │    ┌──────────┐       │
         └───►│ MyApp.   │◄──────┘
              │ Shared   │
              │ (RCL)    │
              └──────────┘
              Pages, Layouts, NavMenu
```

| Project | Role |
|---------|------|
| **MyApp.Maui** | MAUI Hybrid host — BlazorWebView, XAML shell, platform startup (Windows, Android, iOS, Mac Catalyst) |
| **MyApp.Web** | Blazor Web host — Blazor Server, Program.cs, App.razor, ReconnectModal |
| **MyApp.Shared** | Razor Class Library — shared pages (Home, Counter, Weather), MainLayout, NavMenu |

---

## Prerequisites

### 1. .NET SDK 10.0

Install the [.NET 10 SDK](https://dotnet.microsoft.com/download).

Verify:

```bash
dotnet --version
# Should show 10.x.x
```

### 2. MAUI Workload

Install the .NET MAUI workload:

```bash
dotnet workload install maui
```

Verify:

```bash
dotnet workload list
# maui should appear in the list
```

### 3. Platform-specific (optional)

- **Windows**: Windows 10 19041+ or Windows 11.
- **Android**: Android SDK (installed via workload or Visual Studio).
- **iOS / Mac Catalyst**: macOS with Xcode (for building; can still develop on Windows for Windows/Android).
- **Web**: No extra requirements.

---

## Setup (Step by Step)

### Step 1: Clone the Repository

```bash
git clone https://github.com/musarratChowdhury/maui-blazor-hybrid-web-shared-rcl.git
cd maui-blazor-hybrid-web-shared-rcl
```

### Step 2: Restore Dependencies

```bash
dotnet restore
```

### Step 3: Build the Solution

```bash
dotnet build
```

All three projects (MyApp.Maui, MyApp.Shared, MyApp.Web) should build successfully.

### Step 4: Verify Shared RCL

The shared project (`MyApp.Shared`) should contain:

- `Components/Pages/` — Home.razor, Counter.razor, Weather.razor, NotFound.razor
- `Components/Layout/` — MainLayout.razor, NavMenu.razor

Both MAUI and Web reference this project and use `AdditionalAssemblies` so the Router discovers routes from the shared assembly.

---

## Running in Development

### Run the Blazor Web App

```bash
dotnet run --project MyApp.Web
```

Opens at `http://localhost:5160` (or the port in `launchSettings.json`).

### Run the MAUI App (Windows)

```bash
dotnet run --project MyApp.Maui -f net10.0-windows10.0.19041.0
```

### Run the MAUI App (Android)

```bash
dotnet run --project MyApp.Maui -f net10.0-android
```

*(Requires Android emulator or device.)*

---

## Development Workflow

### Adding a New Shared Page

1. Create a new `.razor` file in `MyApp.Shared/Components/Pages/`.
2. Add `@page "/your-route"` and optional `<PageTitle>`.
3. Add a link in `MyApp.Shared/Components/Layout/NavMenu.razor`.
4. Build and run either host — the page is available in both MAUI and Web.

### Host-Specific Code

- **MyApp.Web only**: `ReconnectModal.razor`, `Error.razor`, `App.razor`, `Program.cs`, host HTML.
- **MyApp.Maui only**: XAML (`MainPage.xaml`, `App.xaml`), platform folders (`Platforms/Windows`, etc.), `wwwroot/index.html`.

### Shared vs Host-Specific Layouts

- Shared: `MainLayout.razor`, `NavMenu.razor` — used by both hosts.
- Web: Error UI (`#blazor-error-ui`) is in `App.razor`; MAUI has it in `index.html`.

---

## Publishing

### MAUI (Windows, self-contained, ~100 MB)

```bash
dotnet publish MyApp.Maui -f net10.0-windows10.0.19041.0 -c Release `
  -p:RuntimeIdentifierOverride=win10-x64 `
  -p:WindowsPackageType=None `
  -p:WindowsAppSDKSelfContained=true `
  -p:DebugType=None -p:DebugSymbols=false `
  -p:InvariantGlobalization=true
```

Output: `MyApp.Maui/bin/Release/net10.0-windows10.0.19041.0/win-x64/publish/`

### Blazor Web

```bash
dotnet publish MyApp.Web -c Release
```

Output: `MyApp.Web/bin/Release/net10.0/publish/`

---

## Known Limitations

- **Trimming**: `PublishTrimmed=true` is incompatible with BlazorWebView (causes infinite loading). The project sets `PublishTrimmed=false`.
- **ReadyToRun**: Disabled in the project to reduce publish size (~100 MB vs ~200 MB).
- **Framework-dependent**: For smaller MAUI output (~15–25 MB), use `-p:SelfContained=false` and `-p:WindowsAppSDKSelfContained=false`; the target machine must have .NET 10 installed.

---

## Project Structure

```
maui-blazor-hybrid-web-shared-rcl/
├── MyApp.Maui/           # MAUI Blazor Hybrid
│   ├── Components/       # Routes.razor, _Imports.razor (host shell)
│   ├── Platforms/        # Windows, Android, iOS, Mac Catalyst
│   └── wwwroot/          # index.html, app.css, bootstrap
├── MyApp.Web/            # Blazor Web App (Server)
│   ├── Components/       # App.razor, Routes.razor, ReconnectModal, Error
│   └── wwwroot/          # favicon, app.css, bootstrap
├── MyApp.Shared/         # Shared Razor Class Library
│   ├── Components/
│   │   ├── Layout/       # MainLayout, NavMenu
│   │   └── Pages/        # Home, Counter, Weather, NotFound
│   └── _Imports.razor
├── MyApp.slnx            # Solution file
└── README.md
```

---

## References

- [Build a .NET MAUI Blazor Hybrid app with a Blazor Web App](https://learn.microsoft.com/en-us/aspnet/core/blazor/hybrid/tutorials/maui-blazor-web-app)
- [Reuse Razor components in Blazor Hybrid](https://learn.microsoft.com/en-us/aspnet/core/blazor/hybrid/reuse-razor-components)
- [Trim a .NET MAUI app](https://learn.microsoft.com/en-us/dotnet/maui/deployment/trimming)
