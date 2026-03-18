# 🚀 dotnet-init

> **A beautiful, interactive .NET project scaffolder for Arch Linux**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Shell Script](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash)](https://www.gnu.org/software/bash/)
[![.NET](https://img.shields.io/badge/.NET-512BD4?logo=dotnet)](https://dotnet.microsoft.com/)
[![Platform](https://img.shields.io/badge/Platform-Arch_Linux-1793D1?logo=arch-linux)](https://archlinux.org/)

![dotnet-init Demo](https://via.placeholder.com/800x400/1e1e2e/89b4fa?text=dotnet-init+%E2%80%A2+Interactive+.NET+Project+Scaffolder)

---

## 📖 Overview

**dotnet-init** is an elegant, feature-rich Bash script designed to streamline .NET project creation on Arch Linux. It provides an interactive, menu-driven interface for scaffolding new .NET applications with sensible defaults, automatic dependency management, and comprehensive project setup.

### ✨ Key Features

- **🎨 Beautiful CLI Interface** — Colorful, intuitive terminal UI with clear prompts and progress indicators
- **🎯 12+ Project Templates** — Web APIs, MVC, Blazor, gRPC, Console Apps, Class Libraries, and more
- **📦 Smart Package Management** — Interactive selection of popular NuGet packages (EF Core, Serilog, AutoMapper, etc.)
- **🔧 Automatic Dependency Checking** — Detects and installs missing .NET SDK if needed
- **🌳 Git Integration** — Optional repository initialization with pre-configured `.gitignore`
- **📝 Configuration Files** — Automatic generation of `.editorconfig`, `.gitignore`, and `README.md`
- **🔄 Solution File Support** — Creates `.sln`/`.slnx` and links projects automatically
- **🛡️ .NET 10+ Preview Support** — Handles `NETSDK1226` error with `AllowMissingPrunePackageData` patch
- **✅ Input Validation** — Ensures valid project names and framework versions

---

## 🎯 Why This Script?

Creating a new .NET project typically involves:

1. Running multiple `dotnet new` commands
2. Manually adding NuGet packages one by one
3. Creating `.gitignore`, `.editorconfig`, and other config files
4. Setting up a solution file
5. Initializing Git repository

**dotnet-init** automates all of this into a single, interactive workflow that takes ~30 seconds.

### Problem It Solves

- **Reduces setup time** from 10+ minutes to under 1 minute
- **Prevents configuration mistakes** with validated inputs and smart defaults
- **Standardizes project structure** across your development workflow
- **Eliminates boilerplate** for common dependencies and configurations
- **Handles edge cases** like .NET preview SDK issues automatically

---

## 📋 Prerequisites

- **Arch Linux** (or Arch-based distribution)
- **Bash 4.0+**
- **dotnet SDK** (auto-installed if missing)
- **Git** (optional, for repository initialization)

---

## 🚀 Installation

### Quick Install (Recommended)

```bash
# Clone or download the script
curl -O https://raw.githubusercontent.com/The-Spik3r/dotnet-init/main/dotnet-init.sh

# Make it executable
chmod +x dotnet-init.sh

# (Optional) Move to PATH for global access
sudo mv dotnet-init.sh /usr/local/bin/dotnet-init
```

### Manual Installation

```bash
git clone https://github.com/The-Spik3r/dotnet-init.git
cd dotnet-init
chmod +x dotnet-init.sh
./dotnet-init.sh
```

---

## 🎮 Usage

### Basic Usage

Simply run the script and follow the interactive prompts:

```bash
./dotnet-init.sh
```

### Workflow Example

```
  ██████╗  ██████╗ ████████╗███╗   ██╗███████╗████████╗
  ██╔══██╗██╔═══██╗╚══██╔══╝████╗  ██║██╔════╝╚══██╔══╝
  ██║  ██║██║   ██║   ██║   ██╔██╗ ██║█████╗     ██║
  ██║  ██║██║   ██║   ██║   ██║╚██╗██║██╔══╝     ██║
  ██████╔╝╚██████╔╝   ██║   ██║ ╚████║███████╗   ██║
  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝  ╚═══╝╚══════╝   ╚═╝

  Project Initializer for Arch Linux  •  .NET Edition
  ─────────────────────────────────────────────────────

  ●  Checking dependencies
  ✔  dotnet SDK detected: 9.0.101
  ✔  git detected: 2.43.0

  ●  Project name
  ?  Project name [MiProyecto]: MyAwesomeApi

  ●  Output directory
  ?  Destination directory [./MyAwesomeApi]:

  ●  Template selection

     1)  Web API (minimal)           Minimal REST API without controllers
     2)  Web API (controllers)       Classic REST API with Controllers
     ...
  ──────────────────────────────────────────────────
  ?  Enter template number [1]: 1

  ✔  Template selected: Web API (minimal)
```

### Supported Templates

| #   | Template                  | Description                                            |
| --- | ------------------------- | ------------------------------------------------------ |
| 1   | **Web API (minimal)**     | Lightweight REST API without controllers (recommended) |
| 2   | **Web API (controllers)** | Classic REST API with Controllers                      |
| 3   | **ASP.NET MVC**           | Web application with Razor Views                       |
| 4   | **Blazor Web App**        | Interactive web app (WASM + Server)                    |
| 5   | **Blazor Server**         | Server-rendered Blazor application                     |
| 6   | **Razor Pages**           | Web app with Razor Pages                               |
| 7   | **gRPC Service**          | High-performance gRPC service                          |
| 8   | **Worker Service**        | Background service / daemon                            |
| 9   | **Console App**           | Classic console application                            |
| 10  | **Class Library**         | Reusable class library                                 |
| 11  | **xUnit Test Project**    | Test project with xUnit                                |
| 12  | **NUnit Test Project**    | Test project with NUnit                                |

### Available NuGet Packages

| Package                  | Included Dependencies                                 |
| ------------------------ | ----------------------------------------------------- |
| **Swagger/OpenAPI**      | `Swashbuckle.AspNetCore`                              |
| **EF Core (SQLite)**     | `Microsoft.EntityFrameworkCore.Sqlite`, `.Tools`      |
| **EF Core (PostgreSQL)** | `Npgsql.EntityFrameworkCore.PostgreSQL`, `.Tools`     |
| **EF Core (SQL Server)** | `Microsoft.EntityFrameworkCore.SqlServer`, `.Tools`   |
| **Serilog**              | `Serilog.AspNetCore`, `.Sinks.Console`, `.Sinks.File` |
| **MediatR**              | `MediatR` (CQRS/Mediator pattern)                     |
| **FluentValidation**     | `FluentValidation.AspNetCore`                         |
| **AutoMapper**           | `AutoMapper.Extensions.Microsoft.DependencyInjection` |
| **Carter**               | `Carter` (Minimal API modules)                        |
| **Refit**                | `Refit.HttpClientFactory` (HTTP client)               |

---

## 🔧 How It Works

### 1. **Dependency Check**

- Verifies `dotnet` SDK installation
- Offers automatic installation via `pacman` if missing
- Detects Git availability for repository initialization

### 2. **Interactive Configuration**

- Prompts for project name with validation (alphanumeric, starts with letter)
- Selects output directory (defaults to `./<ProjectName>`)
- Presents numbered menu of project templates
- Detects installed .NET SDK versions and suggests framework target

### 3. **Package Selection**

- Shows context-aware package menu (only for web/API projects)
- Supports multiple selections via comma-separated numbers
- Automatically installs selected packages after project creation

### 4. **Project Scaffolding**

- Creates project structure via `dotnet new <template>`
- Generates `.sln`/`.slnx` solution file (if requested)
- Links `.csproj` to solution automatically

### 5. **Configuration Files**

- **`.gitignore`** — Pre-configured for .NET, Rider, VS Code, and macOS
- **`.editorconfig`** — C# coding style standards
- **`README.md`** — Project-specific quick start guide

### 6. **Git Initialization**

- Creates new repository with `main` branch
- Adds all files and creates initial commit with template name

### 7. **.NET 10+ Preview Support**

- Detects SDK version ≥ 10
- Patches `.csproj` with `<AllowMissingPrunePackageData>true</AllowMissingPrunePackageData>`
- Prevents `NETSDK1226` error during package restoration

---

## 🎨 Code Highlights

### Beautiful Terminal UI

The script uses ANSI color codes and Unicode symbols for a modern CLI experience:

```bash
BBLUE='\033[1;34m'   # Bright Blue
BCYAN='\033[1;36m'   # Bright Cyan
BGREEN='\033[1;32m'  # Bright Green

success() {
  echo -e "  ${BGREEN}✔${RESET}  $1"
}

error() {
  echo -e "\n  ${BRED}✖${RESET}  ${RED}${BOLD}Error:${RESET} ${RED}$1${RESET}\n"
  exit 1
}
```

### Input Validation

Ensures project names follow .NET conventions:

```bash
while true; do
  prompt_input "Project name" PROJECT_NAME "MiProyecto"
  if [[ "$PROJECT_NAME" =~ ^[a-zA-Z][a-zA-Z0-9._-]*$ ]]; then
    break
  else
    warn "Invalid name. Use letters, numbers, dots, hyphens. Must start with letter."
  fi
done
```

### Smart SDK Detection

Automatically detects installed .NET SDKs and suggests framework versions:

```bash
AVAILABLE_FRAMEWORKS=()
while IFS= read -r line; do
  AVAILABLE_FRAMEWORKS+=("$line")
done < <(dotnet --list-sdks 2>/dev/null | awk '{print $1}' | sed 's/\.[0-9]*$//' | sort -Vr | uniq)
```

---

## 📂 Generated Project Structure

```
MyAwesomeApi/
├── MyAwesomeApi.csproj        # Project file
├── MyAwesomeApi.sln           # Solution file (if requested)
├── Program.cs                 # Entry point
├── appsettings.json           # Configuration
├── appsettings.Development.json
├── .editorconfig              # Coding style standards
├── .gitignore                 # Git exclusions
└── README.md                  # Quick start guide
```

---

## 🛠️ Troubleshooting

### `NETSDK1226` Error (Missing Prune Data)

**Symptom:** `dotnet restore` fails with `NETSDK1226` on .NET 10+ preview SDKs

**Solution:** The script automatically patches `.csproj` with:

```xml
<PropertyGroup>
  <AllowMissingPrunePackageData>true</AllowMissingPrunePackageData>
</PropertyGroup>
```

### Permission Denied

```bash
chmod +x dotnet-init.sh
```

### dotnet SDK Not Found

The script will prompt to install via:

```bash
sudo pacman -S dotnet-sdk --noconfirm
```

---

## 🤝 Contributing

Contributions are welcome! Feel free to:

- 🐛 Report bugs via [Issues](https://github.com/The-Spik3r/dotnet-init/issues)
- 💡 Suggest new features or templates
- 🔧 Submit pull requests for improvements

### Development Setup

```bash
git clone https://github.com/The-Spik3r/dotnet-init.git
cd dotnet-init
./dotnet-init.sh  # Test the script
```

---

## 📄 License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Built for the **Arch Linux** community
- Inspired by tools like `create-react-app`, `vue-cli`, and `dotnet new`
- Terminal colors adapted from [Catppuccin](https://github.com/catppuccin/catppuccin)

---

## 📬 Contact

Created by **[The-Spik3r](https://github.com/The-Spik3r)**

- GitHub: [@The-Spik3r](https://github.com/The-Spik3r)
- Email: nahuel.escalantearg@gmail.com

---

<div align="center">

**⭐ If this tool saved you time, consider giving it a star! ⭐**

Made with ❤️ for .NET developers on Arch Linux

</div>
