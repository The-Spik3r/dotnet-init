#!/usr/bin/env bash

# ╔══════════════════════════════════════════════════════════════╗
# ║           dotnet-init — Project Scaffolder for Arch          ║
# ╚══════════════════════════════════════════════════════════════╝

set -euo pipefail

# ─── Colors & Styles ────────────────────────────────────────────
RESET='\033[0m'
BOLD='\033[1m'
DIM='\033[2m'
ITALIC='\033[3m'

BLACK='\033[0;30m'
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[0;37m'

BGREEN='\033[1;32m'
BBLUE='\033[1;34m'
BMAGENTA='\033[1;35m'
BCYAN='\033[1;36m'
BYELLOW='\033[1;33m'
BRED='\033[1;31m'
BWHITE='\033[1;37m'

BG_BLUE='\033[44m'
BG_MAGENTA='\033[45m'
BG_CYAN='\033[46m'

# ─── Helpers ────────────────────────────────────────────────────

print_banner() {
  echo ""
  echo -e "${BBLUE}  ██████╗  ██████╗ ████████╗███╗   ██╗███████╗████████╗${RESET}"
  echo -e "${BBLUE}  ██╔══██╗██╔═══██╗╚══██╔══╝████╗  ██║██╔════╝╚══██╔══╝${RESET}"
  echo -e "${BCYAN}  ██║  ██║██║   ██║   ██║   ██╔██╗ ██║█████╗     ██║   ${RESET}"
  echo -e "${BCYAN}  ██║  ██║██║   ██║   ██║   ██║╚██╗██║██╔══╝     ██║   ${RESET}"
  echo -e "${BMAGENTA}  ██████╔╝╚██████╔╝   ██║   ██║ ╚████║███████╗   ██║   ${RESET}"
  echo -e "${BMAGENTA}  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝  ╚═══╝╚══════╝   ╚═╝   ${RESET}"
  echo ""
  echo -e "  ${DIM}${WHITE}Project Initializer for Arch Linux  •  .NET Edition${RESET}"
  echo -e "  ${DIM}─────────────────────────────────────────────────────${RESET}"
  echo ""
}

step() {
  echo -e "\n${BBLUE}  ●${RESET} ${BOLD}$1${RESET}"
}

success() {
  echo -e "  ${BGREEN}✔${RESET}  $1"
}

warn() {
  echo -e "  ${BYELLOW}⚠${RESET}  ${YELLOW}$1${RESET}"
}

error() {
  echo -e "\n  ${BRED}✖${RESET}  ${RED}${BOLD}Error:${RESET} ${RED}$1${RESET}\n"
  exit 1
}

info() {
  echo -e "  ${BCYAN}ℹ${RESET}  ${DIM}$1${RESET}"
}

divider() {
  echo -e "  ${DIM}──────────────────────────────────────────────────${RESET}"
}

prompt_input() {
  local label="$1"
  local var_name="$2"
  local default="${3:-}"
  local hint=""
  [[ -n "$default" ]] && hint=" ${DIM}[${default}]${RESET}"
  echo -ne "  ${BCYAN}?${RESET}  ${BOLD}${label}${RESET}${hint}: "
  read -r "$var_name"
  # Use default if empty
  if [[ -z "${!var_name}" && -n "$default" ]]; then
    eval "$var_name=\"$default\""
  fi
}

prompt_yn() {
  local label="$1"
  local var_name="$2"
  local default="${3:-n}"
  local hint="[y/n]"
  [[ "$default" == "y" ]] && hint="[${BOLD}Y${RESET}/n]" || hint="[y/${BOLD}N${RESET}]"
  echo -ne "  ${BYELLOW}?${RESET}  ${BOLD}${label}${RESET} ${DIM}${hint}${RESET}: "
  read -r "$var_name"
  if [[ -z "${!var_name}" ]]; then
    eval "$var_name=\"$default\""
  fi
  eval "$var_name=\$(echo \"\${${var_name}}\" | tr '[:upper:]' '[:lower:]')"
}

is_yes() {
  [[ "$1" == "y" || "$1" == "yes" ]]
}

# ─── Menu helper (numbered list) ────────────────────────────────

show_menu() {
  local title="$1"
  shift
  local options=("$@")
  echo ""
  echo -e "  ${BWHITE}${title}${RESET}"
  divider
  local i=1
  for opt in "${options[@]}"; do
    local name="${opt%%|*}"
    local desc="${opt##*|}"
    printf "  ${BCYAN}  %2d)${RESET}  ${BOLD}%-30s${RESET}${DIM}%s${RESET}\n" "$i" "$name" "$desc"
    ((i++))
  done
  divider
}

# ─── Check dependencies ─────────────────────────────────────────

check_dotnet() {
  if ! command -v dotnet &>/dev/null; then
    warn "dotnet SDK not found in PATH."
    prompt_yn "Install dotnet-sdk with pacman?" install_sdk "y"
    if is_yes "$install_sdk"; then
      echo ""
      info "Running: sudo pacman -S dotnet-sdk --noconfirm"
      sudo pacman -S dotnet-sdk --noconfirm || error "Could not install dotnet-sdk."
      success "dotnet-sdk installed successfully."
    else
      error "dotnet SDK is required. Install it with: sudo pacman -S dotnet-sdk"
    fi
  else
    local ver
    ver=$(dotnet --version 2>/dev/null)
    success "dotnet SDK detected: ${BCYAN}${ver}${RESET}"
  fi
}

check_git() {
  if command -v git &>/dev/null; then
    success "git detected: ${DIM}$(git --version | awk '{print $3}')${RESET}"
    GIT_AVAILABLE=true
  else
    warn "git not found. Repository initialization will be skipped."
    GIT_AVAILABLE=false
  fi
}

# ─── Template definitions ────────────────────────────────────────
# Format: "display_name|dotnet_template|description"

TEMPLATES=(
  "Web API (minimal)|webapi|Minimal REST API without controllers (recommended)"
  "Web API (controllers)|webapi --use-controllers|Classic REST API with Controllers"
  "ASP.NET MVC|mvc|MVC web application with Razor Views"
  "Blazor Web App|blazor|Interactive web app with Blazor (WASM + Server)"
  "Blazor Server|blazorserver|Server-rendered Blazor web app"
  "Razor Pages|webapp|Web app with Razor Pages (without full MVC)"
  "gRPC Service|grpc|High-performance gRPC service"
  "Worker Service|worker|Background service / daemon"
  "Console App|console|Classic console application"
  "Class Library|classlib|Reusable class library"
  "xUnit Test Project|xunit|Test project with xUnit"
  "NUnit Test Project|nunit|Test project with NUnit"
)

EXTRA_PACKAGES=(
  "Swagger/OpenAPI (Swashbuckle)|Swashbuckle.AspNetCore|Interactive API documentation"
  "Entity Framework Core (SQLite)|Microsoft.EntityFrameworkCore.Sqlite Microsoft.EntityFrameworkCore.Tools|ORM + SQLite"
  "Entity Framework Core (PostgreSQL)|Npgsql.EntityFrameworkCore.PostgreSQL Microsoft.EntityFrameworkCore.Tools|ORM + PostgreSQL"
  "Entity Framework Core (SQL Server)|Microsoft.EntityFrameworkCore.SqlServer Microsoft.EntityFrameworkCore.Tools|ORM + SQL Server"
  "Serilog (logging)|Serilog.AspNetCore Serilog.Sinks.Console Serilog.Sinks.File|Structured logging"
  "MediatR (CQRS/Mediator)|MediatR|Mediator pattern for CQRS"
  "FluentValidation|FluentValidation.AspNetCore|Fluent model validation"
  "AutoMapper|AutoMapper.Extensions.Microsoft.DependencyInjection|Automatic object mapping"
  "Carter (minimal API modules)|Carter|Modules for Minimal API"
  "Refit (HTTP client)|Refit.HttpClientFactory|Declarative REST HTTP client"
)

# ─── Main flow ───────────────────────────────────────────────────

main() {
  clear
  print_banner

  # ── 1. Check dependencies
  step "Checking dependencies"
  check_dotnet
  check_git
  echo ""

  # ── 2. Project name
  step "Project name"
  while true; do
    prompt_input "Project name" PROJECT_NAME "MyProject"
    if [[ "$PROJECT_NAME" =~ ^[a-zA-Z][a-zA-Z0-9._-]*$ ]]; then
      break
    else
      warn "Invalid name. Use letters, numbers, dots, hyphens. Must start with letter."
    fi
  done

  # ── 3. Output directory
  step "Output directory"
  prompt_input "Destination directory" OUTPUT_DIR "./${PROJECT_NAME}"
  OUTPUT_DIR="${OUTPUT_DIR/#\~/$HOME}"

  DIR_EXISTED=false
  if [[ -d "$OUTPUT_DIR" ]]; then
    warn "Directory '${OUTPUT_DIR}' already exists."
    prompt_yn "Continue anyway? (will use --force in dotnet new)" cont "n"
    is_yes "$cont" || { echo -e "\n  ${DIM}Operation cancelled.${RESET}\n"; exit 0; }
    DIR_EXISTED=true
  fi

  # ── 4. Template selection
  step "Template selection"
  show_menu "What type of project do you want to create?" "${TEMPLATES[@]}"
  echo -ne "  ${BCYAN}?${RESET}  ${BOLD}Enter template number${RESET} ${DIM}[1]${RESET}: "
  read -r TEMPLATE_CHOICE
  TEMPLATE_CHOICE="${TEMPLATE_CHOICE:-1}"

  if ! [[ "$TEMPLATE_CHOICE" =~ ^[0-9]+$ ]] || \
     (( TEMPLATE_CHOICE < 1 || TEMPLATE_CHOICE > ${#TEMPLATES[@]} )); then
    error "Invalid option: ${TEMPLATE_CHOICE}"
  fi

  TEMPLATE_ENTRY="${TEMPLATES[$((TEMPLATE_CHOICE - 1))]}"
  TEMPLATE_DISPLAY="${TEMPLATE_ENTRY%%|*}"
  TEMPLATE_REST="${TEMPLATE_ENTRY#*|}"
  TEMPLATE_CMD="${TEMPLATE_REST%%|*}"

  success "Template selected: ${BCYAN}${TEMPLATE_DISPLAY}${RESET}"

  # ── 5. Framework version
  step ".NET version"
  AVAILABLE_FRAMEWORKS=()
  while IFS= read -r line; do
    AVAILABLE_FRAMEWORKS+=("$line")
  done < <(dotnet --list-sdks 2>/dev/null | awk '{print $1}' | sed 's/\.[0-9]*$//' | sort -Vr | uniq)

  if [[ ${#AVAILABLE_FRAMEWORKS[@]} -gt 0 ]]; then
    info "Installed SDKs detected:"
    local fi=1
    for fw in "${AVAILABLE_FRAMEWORKS[@]}"; do
      printf "  ${BCYAN}  %2d)${RESET}  ${BOLD}net%s${RESET}\n" "$fi" "$fw"
      ((fi++))
    done
    divider
    echo -ne "  ${BCYAN}?${RESET}  ${BOLD}Select version${RESET} ${DIM}[1]${RESET}: "
    read -r FW_CHOICE
    FW_CHOICE="${FW_CHOICE:-1}"
    FRAMEWORK="net${AVAILABLE_FRAMEWORKS[$((FW_CHOICE - 1))]}"
  else
    warn "Could not detect SDKs automatically."
    prompt_input "Framework target" FRAMEWORK "net9.0"
  fi
  success "Framework: ${BCYAN}${FRAMEWORK}${RESET}"

  # ── 6. Extra packages (only for web/api templates)
  SELECTED_PKGS=()
  if [[ "$TEMPLATE_CMD" == *"webapi"* || "$TEMPLATE_CMD" == *"mvc"* || \
        "$TEMPLATE_CMD" == *"blazor"* || "$TEMPLATE_CMD" == *"webapp"* || \
        "$TEMPLATE_CMD" == *"grpc"* ]]; then
    step "Additional packages"
    show_menu "Which packages do you want to add? (you can choose multiple, comma-separated)" "${EXTRA_PACKAGES[@]}"
    echo -ne "  ${BCYAN}?${RESET}  ${BOLD}Comma-separated numbers${RESET} ${DIM}[none]${RESET}: "
    read -r PKG_INPUT

    if [[ -n "$PKG_INPUT" ]]; then
      IFS=',' read -ra PKG_CHOICES <<< "$PKG_INPUT"
      for choice in "${PKG_CHOICES[@]}"; do
        choice=$(echo "$choice" | tr -d ' ')
        if [[ "$choice" =~ ^[0-9]+$ ]] && \
           (( choice >= 1 && choice <= ${#EXTRA_PACKAGES[@]} )); then
          PKG_ENTRY="${EXTRA_PACKAGES[$((choice - 1))]}"
          PKG_DISPLAY="${PKG_ENTRY%%|*}"
          PKG_REST="${PKG_ENTRY#*|}"
          PKG_IDS="${PKG_REST%%|*}"
          SELECTED_PKGS+=("$PKG_IDS")
          success "Added: ${BCYAN}${PKG_DISPLAY}${RESET}"
        fi
      done
    else
      info "No additional packages."
    fi
  fi

  # ── 7. Git
  GIT_INIT=false
  if [[ "$GIT_AVAILABLE" == true ]]; then
    step "Version control"
    prompt_yn "Initialize git repository?" git_ans "y"
    is_yes "$git_ans" && GIT_INIT=true
  fi

  # ── 8. .editorconfig / .gitignore
  step "Configuration files"
  prompt_yn "Add .editorconfig (code style)?" add_editorconfig "y"
  prompt_yn "Add .gitignore for .NET?" add_gitignore "y"
  prompt_yn "Add initial README.md?" add_readme "y"

  # ── 9. Solution file
  step "Solution file"
  prompt_yn "Create a .sln file and add the project?" add_sln "y"

  # ── Summary ─────────────────────────────────────────────────────
  echo ""
  echo -e "  ${BG_BLUE}${BWHITE}  CREATION SUMMARY  ${RESET}"
  divider
  printf "  ${DIM}%-22s${RESET} ${BOLD}%s${RESET}\n"      "Project:"       "$PROJECT_NAME"
  printf "  ${DIM}%-22s${RESET} ${CYAN}%s${RESET}\n"       "Template:"      "$TEMPLATE_DISPLAY"
  printf "  ${DIM}%-22s${RESET} ${CYAN}%s${RESET}\n"       "Framework:"     "$FRAMEWORK"
  printf "  ${DIM}%-22s${RESET} ${CYAN}%s${RESET}\n"       "Directory:"     "$OUTPUT_DIR"
  printf "  ${DIM}%-22s${RESET} ${CYAN}%s${RESET}\n"       "Git init:"      "$( $GIT_INIT && echo 'yes' || echo 'no' )"
  printf "  ${DIM}%-22s${RESET} ${CYAN}%s${RESET}\n"       "Solution .sln:" "$(is_yes "$add_sln" && echo 'yes' || echo 'no')"
  if [[ ${#SELECTED_PKGS[@]} -gt 0 ]]; then
    printf "  ${DIM}%-22s${RESET}\n" "Extra packages:"
    for pkg in "${SELECTED_PKGS[@]}"; do
      echo -e "    ${BCYAN}•${RESET} ${DIM}$pkg${RESET}"
    done
  fi
  divider
  echo ""

  prompt_yn "Confirm and create project?" confirm "y"
  is_yes "$confirm" || { echo -e "\n  ${DIM}Cancelled.${RESET}\n"; exit 0; }

  # ── 10. Execute ──────────────────────────────────────────────────
  echo ""
  step "Creating project"

  mkdir -p "$OUTPUT_DIR"
  # Resolve to absolute path so sln/csproj lookups never break with relative dirs
  OUTPUT_DIR="$(realpath "$OUTPUT_DIR")"

  # Detect if this is a .NET preview SDK (>= 10) that needs AllowMissingPrunePackageData
  SDK_VERSION=$(dotnet --version 2>/dev/null || echo "0")
  SDK_MAJOR=$(echo "$SDK_VERSION" | cut -d'.' -f1)
  IS_PREVIEW_SDK=false
  if (( SDK_MAJOR >= 10 )); then
    IS_PREVIEW_SDK=true
    warn ".NET SDK ${SDK_MAJOR} detected (preview). AllowMissingPrunePackageData=true will be applied to avoid NETSDK1226."
  fi

  # Pass --force if the directory already existed (user confirmed overwrite)
  FORCE_FLAG=""
  [[ "$DIR_EXISTED" == true ]] && FORCE_FLAG="--force"

  # Create project.
  # For preview SDKs the internal restore triggered by `dotnet new` fails with NETSDK1226
  # unless we inject the property via an MSBuild env var BEFORE the command runs.
  info "dotnet new $TEMPLATE_CMD -n $PROJECT_NAME -o $OUTPUT_DIR --framework $FRAMEWORK${FORCE_FLAG:+ --force}"
  if [[ "$IS_PREVIEW_SDK" == true ]]; then
    # shellcheck disable=SC2086
    AllowMissingPrunePackageData=true       dotnet new $TEMPLATE_CMD -n "$PROJECT_NAME" -o "$OUTPUT_DIR" --framework "$FRAMEWORK" $FORCE_FLAG       2>&1 | sed 's/^/    /'
  else
    # shellcheck disable=SC2086
    dotnet new $TEMPLATE_CMD -n "$PROJECT_NAME" -o "$OUTPUT_DIR" --framework "$FRAMEWORK" $FORCE_FLAG       2>&1 | sed 's/^/    /'
  fi

  # Patch .csproj to permanently carry the property so every subsequent
  # dotnet command (restore, build, add package) works without extra flags.
  CSPROJ_FILE=$(find "$OUTPUT_DIR" -name "*.csproj" | head -1)
  if [[ "$IS_PREVIEW_SDK" == true && -f "$CSPROJ_FILE" ]]; then
    sed -i 's|</PropertyGroup>|  <AllowMissingPrunePackageData>true</AllowMissingPrunePackageData>\n  </PropertyGroup>|1' "$CSPROJ_FILE"
    info "AllowMissingPrunePackageData=true injected into .csproj."
    info "Running dotnet restore..."
    dotnet restore "$CSPROJ_FILE" 2>&1 | sed 's/^/    /' || true
  fi

  success "Project created."

  # Solution file — .NET 10 generates .slnx (new XML format); older versions generate .sln
  if is_yes "$add_sln"; then
    info "Creating solution file..."
    dotnet new sln -n "$PROJECT_NAME" -o "$OUTPUT_DIR" 2>&1 | sed 's/^/    /'
    # Prefer .slnx (NET 10+) then fall back to .sln
    SLN_FILE=$(find "$OUTPUT_DIR" -maxdepth 1 \( -name "*.slnx" -o -name "*.sln" \) | head -1)
    CSPROJ_FILE=$(find "$OUTPUT_DIR" -name "*.csproj" | head -1)
    if [[ -f "$SLN_FILE" && -f "$CSPROJ_FILE" ]]; then
      dotnet sln "$SLN_FILE" add "$CSPROJ_FILE" 2>&1 | sed 's/^/    /' || true
      success "Solution file created: ${DIM}${SLN_FILE}${RESET}"
    else
      warn ".sln/.slnx or .csproj not found. Check manually."
    fi
  fi

  # Add packages — AllowMissingPrunePackageData is now in the .csproj so
  # dotnet add package will pick it up during its internal restore automatically.
  if [[ ${#SELECTED_PKGS[@]} -gt 0 ]]; then
    step "Installing NuGet packages"
    CSPROJ_FILE=$(find "$OUTPUT_DIR" -name "*.csproj" | head -1)
    for pkg_list in "${SELECTED_PKGS[@]}"; do
      for pkg in $pkg_list; do
        info "Adding: $pkg"
        dotnet add "$CSPROJ_FILE" package "$pkg" 2>&1 | sed 's/^/    /' || \
          warn "Could not add $pkg. You can do it manually with: dotnet add package $pkg"
      done
    done
    success "Packages installed."
  fi

  # .gitignore
  if is_yes "$add_gitignore"; then
    cat > "$OUTPUT_DIR/.gitignore" << 'EOF'
## .NET / VS / Rider gitignore

# Build results
[Dd]ebug/
[Rr]elease/
x64/
[Bb]in/
[Oo]bj/
[Ll]og/
[Ll]ogs/

# User-specific files
*.rsuser
*.user
*.userosscache
*.sln.docstates
*.suo
*.userprefs
.idea/
.vs/
*.swp

# NuGet
*.nupkg
*.snupkg
.nuget/
packages/
!**/packages/build/
project.lock.json
project.fragment.lock.json
artifacts/

# Publish
publish/
PublishProfiles/

# dotnet tool manifests
.config/dotnet-tools.json

# Rider
*.DotSettings.user

# macOS
.DS_Store

# Environment
.env
.env.local
*.env
appsettings.Development.json
EOF
    success ".gitignore generated."
  fi

  # .editorconfig
  if is_yes "$add_editorconfig"; then
    cat > "$OUTPUT_DIR/.editorconfig" << 'EOF'
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true

[*.{cs,csx}]
indent_style = space
indent_size = 4
dotnet_sort_system_directives_first = true
dotnet_separate_import_directive_groups = false
csharp_new_line_before_open_brace = all
csharp_new_line_before_else = true
csharp_new_line_before_catch = true
csharp_new_line_before_finally = true
csharp_indent_labels = flush_left
csharp_prefer_braces = true:warning
csharp_style_var_for_built_in_types = true:suggestion
csharp_style_var_when_type_is_apparent = true:suggestion
csharp_style_var_elsewhere = true:suggestion

[*.{json,yaml,yml,xml,csproj,props,targets}]
indent_style = space
indent_size = 2

[Makefile]
indent_style = tab
EOF
    success ".editorconfig generated."
  fi

  # README
  if is_yes "$add_readme"; then
    cat > "$OUTPUT_DIR/README.md" << EOF
# ${PROJECT_NAME}

> Generated with **dotnet-init** · Template: *${TEMPLATE_DISPLAY}* · Framework: \`${FRAMEWORK}\`

## Requirements

- [.NET SDK](https://dotnet.microsoft.com/) \`${FRAMEWORK}\`

## Quick start

\`\`\`bash
cd ${PROJECT_NAME}
dotnet restore
dotnet run
\`\`\`

## Structure

\`\`\`
${PROJECT_NAME}/
├── ${PROJECT_NAME}.csproj
$(is_yes "$add_sln" && echo "├── ${PROJECT_NAME}.sln" || true)
├── .editorconfig
├── .gitignore
└── README.md
\`\`\`

## Useful scripts

| Command | Description |
|---------|-------------|
| \`dotnet run\` | Run the project |
| \`dotnet build\` | Compile |
| \`dotnet test\` | Run tests |
| \`dotnet watch run\` | Hot reload |
| \`dotnet publish -c Release\` | Publish for production |
EOF
    success "README.md generated."
  fi

  # Git init
  if [[ "$GIT_INIT" == true ]]; then
    step "Initializing git repository"
    git -C "$OUTPUT_DIR" init -b main 2>&1 | sed 's/^/    /'
    git -C "$OUTPUT_DIR" add . 2>&1 | sed 's/^/    /'
    git -C "$OUTPUT_DIR" commit -m "chore: initial scaffold — ${TEMPLATE_DISPLAY} (${FRAMEWORK})" \
      2>&1 | sed 's/^/    /' || true
    success "Git repository initialized with initial commit."
  fi

  # ── Done! ────────────────────────────────────────────────────────
  echo ""
  echo -e "  ${BG_CYAN}${BLACK}${BOLD}  ✔ PROJECT CREATED SUCCESSFULLY  ${RESET}"
  divider
  echo -e "  ${BGREEN}Project:${RESET}  ${BOLD}${PROJECT_NAME}${RESET}"
  echo -e "  ${BGREEN}Location:${RESET} ${CYAN}$(realpath "$OUTPUT_DIR")${RESET}"
  echo ""
  echo -e "  ${BOLD}Next steps:${RESET}"
  echo -e "  ${BCYAN}  cd $(realpath "$OUTPUT_DIR")${RESET}"
  echo -e "  ${BCYAN}  dotnet restore${RESET}"
  echo -e "  ${BCYAN}  dotnet run${RESET}"
  echo ""
}

# ─── Entry point ────────────────────────────────────────────────
main "$@"
