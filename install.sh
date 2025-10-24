#!/bin/bash

# 🚀 Terminal Enhancement Script for VS Code and Cursor
# This script will make your terminal more beautiful and feature-rich
# Version: 2.0.0
# Author: Terminal Enhancer Team

set -euo pipefail  # Exit on error, undefined vars, pipe failures

# =============================================================================
# CONFIGURATION AND CONSTANTS
# =============================================================================

readonly SCRIPT_VERSION="2.0.0"
readonly SCRIPT_NAME="Terminal Enhancer"
readonly REQUIRED_MACOS_VERSION="10.15"
readonly BACKUP_DIR="$HOME/.terminal_backup_$(date +%Y%m%d_%H%M%S)"
readonly LOG_FILE="$HOME/.terminal_enhancer_install.log"

# =============================================================================
# COLOR DEFINITIONS AND STYLING
# =============================================================================

# Enhanced color palette
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly PURPLE='\033[0;35m'
readonly CYAN='\033[0;36m'
readonly WHITE='\033[1;37m'
readonly GRAY='\033[0;37m'
readonly BOLD='\033[1m'
readonly DIM='\033[2m'
readonly NC='\033[0m' # No Color

# Emoji and symbols
readonly CHECKMARK='✅'
readonly CROSSMARK='❌'
readonly WARNING='⚠️'
readonly INFO='ℹ️'
readonly ROCKET='🚀'
readonly SPARKLES='✨'
readonly GEAR='⚙️'
readonly PACKAGE='📦'
readonly FOLDER='📁'
readonly HEART='❤️'

# =============================================================================
# UTILITY FUNCTIONS
# =============================================================================

# Logging functions
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

log_error() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERROR: $1" >> "$LOG_FILE"
}

log_success() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - SUCCESS: $1" >> "$LOG_FILE"
}

# Enhanced print functions with better styling
print_header() {
    echo -e "\n${CYAN}${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}${BOLD}║${NC} ${WHITE}${BOLD}$1${NC} ${CYAN}${BOLD}║${NC}"
    echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}\n"
}

print_section() {
    echo -e "\n${BLUE}${BOLD}▶ $1${NC}"
    echo -e "${BLUE}─────────────────────────────────────────────────────────────${NC}"
}

print_status() {
    echo -e "${GREEN}${CHECKMARK}${NC} ${GREEN}$1${NC}"
    log_success "$1"
}

print_warning() {
    echo -e "${YELLOW}${WARNING}${NC} ${YELLOW}$1${NC}"
    log_error "$1"
}

print_error() {
    echo -e "${RED}${CROSSMARK}${NC} ${RED}${BOLD}$1${NC}"
    log_error "$1"
}

print_info() {
    echo -e "${CYAN}${INFO}${NC} ${CYAN}$1${NC}"
    log "$1"
}

print_step() {
    echo -e "${PURPLE}${GEAR}${NC} ${PURPLE}$1${NC}"
    log "$1"
}

# Progress indicator
show_progress() {
    local current=$1
    local total=$2
    local description=$3
    local percentage=$((current * 100 / total))
    local filled=$((percentage / 2))
    local empty=$((50 - filled))
    
    printf "\r${CYAN}[${NC}"
    printf "%${filled}s" | tr ' ' '█'
    printf "%${empty}s" | tr ' ' '░'
    printf "${CYAN}] %d%% - %s${NC}" "$percentage" "$description"
    
    if [ $current -eq $total ]; then
        echo ""
    fi
}

# Spinner for long operations
spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='|/-\'
    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
}

# =============================================================================
# SYSTEM CHECKS AND VALIDATION
# =============================================================================

check_system_requirements() {
    print_section "System Requirements Check"

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
        print_error "This script is designed for macOS only."
        print_info "Detected OS: $OSTYPE"
        print_info "Please adapt this script for your operating system."
    exit 1
fi

    print_status "macOS detected: $OSTYPE"
    
    # Check macOS version
    local macos_version=$(sw_vers -productVersion)
    local major_version=$(echo "$macos_version" | cut -d. -f1)
    local minor_version=$(echo "$macos_version" | cut -d. -f2)
    local required_major=$(echo "$REQUIRED_MACOS_VERSION" | cut -d. -f1)
    local required_minor=$(echo "$REQUIRED_MACOS_VERSION" | cut -d. -f2)
    
    if [ "$major_version" -lt "$required_major" ] || 
       ([ "$major_version" -eq "$required_major" ] && [ "$minor_version" -lt "$required_minor" ]); then
        print_error "macOS $REQUIRED_MACOS_VERSION or later is required."
        print_info "Current version: $macos_version"
        exit 1
    fi
    
    print_status "macOS version check passed: $macos_version"
    
    # Check architecture
    local arch=$(uname -m)
    print_status "Architecture detected: $arch"
    
    # Check available disk space (at least 2GB)
    local available_space=$(df -h "$HOME" | awk 'NR==2 {print $4}' | sed 's/Gi//')
    if [ "${available_space%.*}" -lt 2 ]; then
        print_warning "Low disk space detected: ${available_space}Gi available"
        print_info "At least 2GB is recommended for installation"
    else
        print_status "Disk space check passed: ${available_space}Gi available"
    fi
    
    # Check internet connectivity
    if ! ping -c 1 google.com &> /dev/null; then
        print_error "Internet connection required for installation"
        exit 1
    fi
    
    print_status "Internet connectivity confirmed"
}

check_dependencies() {
    print_section "Dependency Check"
    
    local missing_deps=()
    
    # Check for essential commands
    local essential_commands=("curl" "git" "unzip")
    for cmd in "${essential_commands[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_deps+=("$cmd")
        else
            print_status "$cmd is available"
        fi
    done
    
    if [ ${#missing_deps[@]} -gt 0 ]; then
        print_warning "Missing dependencies: ${missing_deps[*]}"
        print_info "These will be installed automatically"
    fi
}

# =============================================================================
# BACKUP AND RESTORE FUNCTIONS
# =============================================================================

create_backup() {
    print_section "Creating Backup"
    
    if ! mkdir -p "$BACKUP_DIR"; then
        print_error "Failed to create backup directory: $BACKUP_DIR"
        exit 1
    fi
    
    print_status "Backup directory created: $BACKUP_DIR"
    
    # Backup existing configurations
    local config_files=(
        "$HOME/.zshrc"
        "$HOME/.bash_profile"
        "$HOME/.bashrc"
        "$HOME/.profile"
        "$HOME/.p10k.zsh"
    )
    
    local backup_count=0
    for file in "${config_files[@]}"; do
        if [[ -f "$file" ]]; then
            local basename_file=$(basename "$file")
            if cp "$file" "$BACKUP_DIR/${basename_file}.backup"; then
                print_status "Backed up: $basename_file"
                ((backup_count++))
            else
                print_warning "Failed to backup: $basename_file"
            fi
        fi
    done
    
    print_status "Backup completed: $backup_count files backed up"
    log_success "Backup created at $BACKUP_DIR with $backup_count files"
}

# =============================================================================
# INSTALLATION FUNCTIONS
# =============================================================================

install_homebrew() {
    print_section "Homebrew Installation"
    
    if command -v brew &> /dev/null; then
        print_status "Homebrew already installed"
        local brew_version=$(brew --version | head -n1)
        print_info "Version: $brew_version"
        
        # Update Homebrew
        print_step "Updating Homebrew..."
        if brew update &> /dev/null; then
            print_status "Homebrew updated successfully"
        else
            print_warning "Failed to update Homebrew, continuing..."
        fi
    else
        print_step "Installing Homebrew..."
        
        # Install Homebrew with better error handling
        if /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
            print_status "Homebrew installed successfully"
    
    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ $(uname -m) == "arm64" ]]; then
                print_step "Configuring Homebrew for Apple Silicon..."
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
        eval "$(/opt/homebrew/bin/brew shellenv)"
                print_status "Homebrew configured for Apple Silicon"
    fi
else
            print_error "Failed to install Homebrew"
            exit 1
        fi
    fi
}

install_essential_tools() {
    print_section "Essential Tools Installation"
    
    local tools=(
        "git"
        "curl"
        "wget"
        "tree"
        "htop"
        "neofetch"
        "bat"
        "eza"
        "fd"
        "ripgrep"
        "fzf"
        "zoxide"
        "jq"
        "tldr"
    )
    
    local total=${#tools[@]}
    local installed=0
    
    print_step "Installing $total essential tools..."
    
    for tool in "${tools[@]}"; do
        ((installed++))
        show_progress $installed $total "Installing $tool"
        
        if brew list "$tool" &> /dev/null; then
            log "$tool already installed"
        else
            if brew install "$tool" &> /dev/null; then
                log_success "$tool installed successfully"
            else
                print_warning "Failed to install $tool"
                log_error "Failed to install $tool"
            fi
        fi
    done
    
    print_status "Essential tools installation completed"
}

install_oh_my_zsh() {
    print_section "Oh My Zsh Installation"
    
    if [[ -d "$HOME/.oh-my-zsh" ]]; then
        print_status "Oh My Zsh already installed"
        
        # Update Oh My Zsh
        print_step "Updating Oh My Zsh..."
        if (cd "$HOME/.oh-my-zsh" && git pull) &> /dev/null; then
            print_status "Oh My Zsh updated successfully"
        else
            print_warning "Failed to update Oh My Zsh, continuing..."
        fi
    else
        print_step "Installing Oh My Zsh..."
        
        if sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended; then
            print_status "Oh My Zsh installed successfully"
        else
            print_error "Failed to install Oh My Zsh"
            exit 1
        fi
    fi
}

install_zsh_plugins() {
    print_section "Zsh Plugins Installation"
    
    local ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
    local plugins=(
        "zsh-autosuggestions:https://github.com/zsh-users/zsh-autosuggestions"
        "zsh-syntax-highlighting:https://github.com/zsh-users/zsh-syntax-highlighting.git"
        "zsh-completions:https://github.com/zsh-users/zsh-completions"
        "zsh-history-substring-search:https://github.com/zsh-users/zsh-history-substring-search"
    )
    
    for plugin_info in "${plugins[@]}"; do
        local plugin_name=$(echo "$plugin_info" | cut -d: -f1)
        local plugin_url=$(echo "$plugin_info" | cut -d: -f2-)
        local plugin_dir="$ZSH_CUSTOM/plugins/$plugin_name"
        
        if [[ -d "$plugin_dir" ]]; then
            print_status "$plugin_name already installed"
            
            # Update plugin
            print_step "Updating $plugin_name..."
            if (cd "$plugin_dir" && git pull) &> /dev/null; then
                print_status "$plugin_name updated successfully"
            else
                print_warning "Failed to update $plugin_name, continuing..."
            fi
        else
            print_step "Installing $plugin_name..."
            if git clone "$plugin_url" "$plugin_dir" &> /dev/null; then
                print_status "$plugin_name installed successfully"
            else
                print_warning "Failed to install $plugin_name"
            fi
        fi
    done
}

install_powerlevel10k() {
    print_section "Powerlevel10k Theme Installation"
    
    local ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
    local theme_dir="$ZSH_CUSTOM/themes/powerlevel10k"
    
    if [[ -d "$theme_dir" ]]; then
        print_status "Powerlevel10k already installed"
        
        # Update Powerlevel10k
        print_step "Updating Powerlevel10k..."
        if (cd "$theme_dir" && git pull) &> /dev/null; then
            print_status "Powerlevel10k updated successfully"
        else
            print_warning "Failed to update Powerlevel10k, continuing..."
        fi
    else
        print_step "Installing Powerlevel10k..."
        if git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$theme_dir" &> /dev/null; then
            print_status "Powerlevel10k installed successfully"
        else
            print_error "Failed to install Powerlevel10k"
            exit 1
        fi
    fi
}

install_fonts() {
    print_section "Font Installation"
    
    # Install MesloLGS NF font
    if brew list --cask font-meslo-lg-nerd-font &> /dev/null; then
        print_status "MesloLGS NF font already installed"
    else
        print_step "Installing MesloLGS NF font..."
        
        # Try to install the font directly (fonts are now in main cask)
        if brew install --cask font-meslo-lg-nerd-font; then
            print_status "MesloLGS NF font installed successfully"
        else
            print_warning "Failed to install MesloLGS NF font via Homebrew"
            print_info "You can install it manually from: https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k"
            print_info "Or try: brew install --cask font-meslo-for-powerlevel10k"
        fi
    fi
}

# =============================================================================
# CONFIGURATION FUNCTIONS
# =============================================================================

create_zshrc() {
    print_section "Creating Enhanced .zshrc Configuration"
    
cat > "$HOME/.zshrc" << 'EOF'
# =============================================================================
# Terminal Enhancer Configuration
# Generated by Terminal Enhancer v2.0.0
# =============================================================================

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM="$ZSH/custom"
export ZSH_CACHE_DIR="$ZSH/cache"
export ZSH_COMPDUMP="$ZSH/cache/.zcompdump-$HOST"
export DISABLE_UPDATE_PROMPT=true
export DISABLE_AUTO_UPDATE=true
export ZSH_DISABLE_COMPFIX=true
export CASE_SENSITIVE=false
export ENABLE_CORRECTION=false
export HISTFILE="$HOME/.zsh_history"
export DISABLE_MAGIC_FUNCTIONS=true
export TERM_PROGRAM="Terminal"
export DISABLE_LS_COLORS=false
export LS_COLORS="ExFxBxDxCxegedabagacad"
export ZSH_WEB_SEARCH_ENGINES=""
export PYTHON_AUTO_VRUN=false
export HYPHEN_INSENSITIVE=true
export INSIDE_EMACS=false
export BASH_VERSION=""

# Set name of the theme to load
ZSH_THEME="powerlevel10k/powerlevel10k"

# Which plugins would you like to load?
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-completions
    zsh-history-substring-search
    colored-man-pages
    command-not-found
    extract
    web-search
    copypath
    copyfile
    dirhistory
    history
    sudo
    docker
    docker-compose
    node
    npm
    yarn
    python
    pip
    virtualenv
)

# Load Oh My Zsh
source $ZSH/oh-my-zsh.sh

# =============================================================================
# ENVIRONMENT VARIABLES
# =============================================================================

# User configuration
export PATH="$HOME/bin:$PATH"

# Better history
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_BEEP
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# Better completion
autoload -U compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS:-ExFxBxDxCxegedabagacad}"

# Initialize zoxide (better cd)
eval "$(zoxide init zsh)"

# Initialize fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# =============================================================================
# ENHANCED ALIASES
# =============================================================================

# File operations
alias ll='eza -la --icons --group-directories-first'
alias la='eza -a --icons --group-directories-first'
alias l='eza --icons --group-directories-first'
alias lt='eza --tree --icons --level=3'
alias lta='eza --tree --icons --level=3 -a'
alias cat='bat --style=auto'
alias grep='rg --color=auto'
alias find='fd'
alias h='history'
alias c='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'
alias gb='git branch'
alias gco='git checkout'
alias gcm='git checkout main'
alias gcb='git checkout -b'
alias gst='git stash'
alias gsp='git stash pop'
alias glog='git log --oneline --graph --decorate --all'
alias gaa='git add .'
alias gca='git commit -a'
alias gcam='git commit -am'
alias gpu='git push -u origin HEAD'
alias gpl='git pull --rebase'
alias gcp='git cherry-pick'
alias gr='git reset'
alias grh='git reset --hard'
alias grs='git reset --soft'

# Development aliases
alias py='python3'
alias pip='pip3'
alias node='node'
alias npm='npm'
alias yarn='yarn'
alias pserve='python3 -m http.server 8000'

# VS Code / Cursor specific
alias code='code'
alias cursor='cursor'
alias vscode='code'

# Docker aliases
alias d='docker'
alias dc='docker-compose'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias drm='docker rm'
alias drmi='docker rmi'
alias dstop='docker stop'
alias dstart='docker start'
alias drestart='docker restart'
alias dlogs='docker logs'
alias dexec='docker exec -it'
alias dbuild='docker build'
alias drun='docker run'

# System aliases
alias top='htop'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ps='ps aux'
alias ports='lsof -i -P -n | grep LISTEN'
alias myip='curl -s https://ipinfo.io/ip'
alias localip='ipconfig getifaddr en0'

# Weather (requires curl)
alias weather='curl wttr.in'
alias weather2='curl wttr.in/2'

# Quick directory navigation
alias dev='cd ~/Development'
alias docs='cd ~/Documents'
alias downloads='cd ~/Downloads'
alias desktop='cd ~/Desktop'
alias projects='cd ~/Projects'

# =============================================================================
# USEFUL FUNCTIONS
# =============================================================================

# Create and enter directory
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Extract any archive
extract() {
    if [ -f $1 ] ; then
        case $1 in
            *.tar.bz2)   tar xjf $1     ;;
            *.tar.gz)    tar xzf $1     ;;
            *.bz2)       bunzip2 $1     ;;
            *.rar)       unrar e $1     ;;
            *.gz)        gunzip $1      ;;
            *.tar)       tar xf $1      ;;
            *.tbz2)      tar xjf $1     ;;
            *.tgz)       tar xzf $1     ;;
            *.zip)       unzip $1       ;;
            *.Z)         uncompress $1  ;;
            *.7z)        7z x $1        ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Find files by name
ff() {
    find . -type f -name "*$1*"
}

# Find directories by name
fd() {
    find . -type d -name "*$1*"
}

# Quick file search
f() {
    fd "$1"
}

# Quick grep
# g() {
#     rg "$1"
# }

# Quick tree
t() {
    tree -C "$1"
}

# Show directory size
ds() {
    du -sh "$1" 2>/dev/null || echo "Directory not found"
}

# Quick server
serve() {
    python3 -m http.server "${1:-8000}"
}

# Git quick commit
gqc() {
    git add . && git commit -m "$1"
}

# Git quick push
gqp() {
    git push origin "$(git branch --show-current)"
}

# Show git status in a pretty format
gstatus() {
    echo "=== Git Status ==="
    git status --short
    echo ""
    echo "=== Recent Commits ==="
    git log --oneline -5
    echo ""
    echo "=== Branch Info ==="
    git branch -v
}

# Quick backup
backup() {
    cp "$1" "$1.backup.$(date +%Y%m%d_%H%M%S)"
}

# Show system info
sysinfo() {
    echo "=== System Information ==="
    neofetch
    echo ""
    echo "=== Disk Usage ==="
    df -h
    echo ""
    echo "=== Memory Usage ==="
    free -h 2>/dev/null || vm_stat
}

# Create a new project directory
newproject() {
    local project_name="$1"
    if [ -z "$project_name" ]; then
        echo "Usage: newproject <project_name>"
        return 1
    fi
    
    mkdir -p "$HOME/Projects/$project_name"
    cd "$HOME/Projects/$project_name"
    echo "Created and entered project: $project_name"
}

# Quick file creation with template
newfile() {
    local filename="$1"
    if [ -z "$filename" ]; then
        echo "Usage: newfile <filename>"
        return 1
    fi
    
    touch "$filename"
    echo "Created file: $filename"
}

# =============================================================================
# ENHANCED TERMINAL SETTINGS
# =============================================================================

# Colorful man pages
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'

# Better terminal colors
export CLICOLOR=1
export LSCOLORS=ExFxBxDxCxegedabagacad

# Editor
export EDITOR='code'
export VISUAL='code'

# Node.js
export NODE_ENV=development

# Python
export PYTHONPATH="${PYTHONPATH:-$HOME/.local/lib/python3.9/site-packages}"

# Custom prompt (if Powerlevel10k is not working)
if [[ "$ZSH_THEME" != "powerlevel10k/powerlevel10k" ]]; then
    PROMPT='%F{cyan}%n@%m%f %F{blue}%~%f %F{green}❯%f '
fi

# =============================================================================
# WELCOME MESSAGE
# =============================================================================

echo ""
echo "🚀 Terminal enhanced successfully!"
echo "📁 Backup created at: ~/.terminal_backup_*"
echo "🎨 Theme: Powerlevel10k"
echo "🔧 Plugins: autosuggestions, syntax-highlighting, completions"
echo "⚡ Aliases: ll, cat->bat, grep->rg, find->fd"
echo "🐙 Git shortcuts: gs, ga, gc, gp, gl, etc."
echo "🐳 Docker shortcuts: d, dc, dps, etc."
echo ""
echo "💡 Run 'p10k configure' to customize your prompt"
echo "💡 Run 'sysinfo' to see system information"
echo "💡 Run 'gstatus' for a pretty git status"
echo ""

# To customize your prompt, run:
# p10k configure
EOF

    print_status "Enhanced .zshrc configuration created"
}

create_p10k_config() {
    print_section "Creating Powerlevel10k Configuration"
    
cat > "$HOME/.p10k.zsh" << 'EOF'
# Generated by Powerlevel10k configuration wizard.
# Type `p10k configure` to generate another config file.
#
# Config file for Powerlevel10k with the style of Pure (https://github.com/sindresorhus/pure).
#
# Differences from Pure:
#   - No cursor in prompt (line continuation).
#   - +20ms command execution time threshold.
#   - Green prompt symbol if the last command succeeded.
#   - Prompt symbol on the same line as the first line of output when possible.
#
# Tip: Looking for a nice color? Here's a one-liner to print colored text:
#   for i in {0..255}; do print -Pn "%K{$i}  %k%F{$i}${(l:3::0:)i}%f " ${${(M)$((i%6)):#3}:+$'\n'}; done

# Temporarily change options.
'builtin' 'local' '-a' 'p10k_config_opts'
[[ ! -o 'aliases'         ]] || p10k_config_opts+=('aliases')
[[ ! -o 'sh_glob'         ]] || p10k_config_opts+=('sh_glob')
[[ ! -o 'no_brace_expand' ]] || p10k_config_opts+=('no_brace_expand')
'builtin' 'setopt' 'no_aliases' 'no_sh_glob' 'brace_expand'

() {
  emulate -L zsh -o extended_glob

  # Unset all configuration options. This allows you to apply configuration changes without
  # restarting zsh. Edit ~/.p10k.zsh and type `source ~/.p10k.zsh`.
  unset -m '(POWERLEVEL9K_*|DEFAULT_USER)~POWERLEVEL9K_GITSTATUS_DIR'

  # Zsh >= 5.1 is required.
  autoload -Uz is-at-least && is-at-least 5.1 || return

  # The list of segments shown on the left. Fill it with the most important segments.
  typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
    # ================================
    # | N | = user context           |
    # ================================
    context                   # user@hostname
    # ================================
    # | N | = current directory     |
    # ================================
    dir                       # current directory
    # ================================
    # | N | = vcs info              |
    # ================================
    vcs                       # git status
    # ================================
    # | N | = prompt char           |
    # ================================
    prompt_char               # prompt symbol
  )

  # The list of segments shown on the right. Fill it with less important segments.
  # Right prompt on the last prompt line (where you are typing your commands) gets
  # automatically hidden when the input line reaches it. Right prompt above the
  # last prompt line gets hidden if it would overlap with left prompt.
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
    # ================================
    # | N | = command execution time |
    # ================================
    command_execution_time    # duration of the last command
    # ================================
    # | N | = background jobs       |
    # ================================
    background_jobs           # presence of background jobs
    # ================================
    # | N | = virtual env           |
    # ================================
    virtualenv                # python virtual environment
    # ================================
    # | N | = anaconda env          |
    # ================================
    conda                     # conda environment
    # ================================
    # | N | = pyenv                 |
    # ================================
    pyenv                     # python environment
    # ================================
    # | N | = goenv                 |
    # =12============================
    goenv                     # go environment
    # ================================
    # | N | = node version          |
    # ================================
    nodeenv                   # node.js environment
    # ================================
    # | N | = node version          |
    # ================================
    nvm                       # node.js version from nvm
    # ================================
    # | N | = node version          |
    # ================================
    node_version              # node.js version
    # ================================
    # | N | = go version            |
    # ================================
    go_version                # go version
    # ================================
    # | N | = rust version          |
    # ================================
    rust_version              # rustc version
    # ================================
    # | N | = java version          |
    # ================================
    java_version              # java version
    # ================================
    # | N | = package version       |
    # ================================
    package                   # name@version from package.json
    # ================================
    # | N | = current time          |
    # ================================
    time                      # current time
    # ================================
    # | N | = current date          |
    # ================================
    date                      # current date
  )

  # Defines character set used by powerlevel10k. It's best to let `p10k configure` set it for you.
  typeset -g POWERLEVEL9K_MODE=nerdfont-complete
  # When set to `mod`, width of the prompt is set to the number of columns minus one.
  # This is useful for terminals that wrap the last line.
  typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=true
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_PREFIX=
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_PREFIX=
  typeset -g POWERLEVEL9K_MULTILINE_LAST_PROMPT_PREFIX=
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_SUFFIX=
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_SUFFIX=
  typeset -g POWERLEVEL9K_MULTILINE_LAST_PROMPT_SUFFIX=
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR=' '
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_BACKGROUND=
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_GAP_BACKGROUND=
  if [[ $POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR != ' ' ]]; then
    typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND=238
    typeset -g POWERLEVEL9K_EMPTY_LINE_LEFT_PROMPT_FIRST_SEGMENT_END_SYMBOL='%{%}'
    typeset -g POWERLEVEL9K_EMPTY_LINE_LEFT_PROMPT_LAST_SEGMENT_START_SYMBOL='%{%}'
    typeset -g POWERLEVEL9K_EMPTY_LINE_RIGHT_PROMPT_FIRST_SEGMENT_START_SYMBOL='%{%}'
    typeset -g POWERLEVEL9K_EMPTY_LINE_RIGHT_PROMPT_LAST_SEGMENT_END_SYMBOL='%{%}'
  fi

  # Filler between left and right prompt on the first prompt line. You can set it to ' ', '·' or
  # '─'. The last two make it easier to see the alignment between left and right prompt and to
  # separate prompt from command output. You might want to set POWERLEVEL9K_PROMPT_ADD_NEWLINE=false
  # for more compact prompt if using using this option.
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR=' '
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_BACKGROUND=
  if [[ $POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR != ' ' ]]; then
    typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND=238
  fi

  # Default background color.
  typeset -g POWERLEVEL9K_BACKGROUND=236

  # Separator between prompt segments.
  typeset -g POWERLEVEL9K_LEFT_SUBSEGMENT_SEPARATOR='%246F\ue0b1'
  typeset -g POWERLEVEL9K_RIGHT_SUBSEGMENT_SEPARATOR='%246F\ue0b3'
  typeset -g POWERLEVEL9K_LEFT_SEGMENT_SEPARATOR='\ue0b0'
  typeset -g POWERLEVEL9K_RIGHT_SEGMENT_SEPARATOR='\ue0b2'
  typeset -g POWERLEVEL9K_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL='\ue0b0'
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_FIRST_SEGMENT_START_SYMBOL='\ue0b2'
  typeset -g POWERLEVEL9K_LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL=''
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_LAST_SEGMENT_END_SYMBOL=''
  typeset -g POWERLEVEL9K_LEFT_PROMPT_FIRST_SEGMENT_GAP_CHAR='\ue0b0'
  typeset -g POWERLEVEL9K_LEFT_PROMPT_LAST_SEGMENT_GAP_CHAR='\ue0b0'
  typeset -g POWERLEVEL9K_LEFT_PROMPT_START_SEGMENT_SEPARATOR=''
  typeset -g POWERLEVEL9K_LEFT_PROMPT_END_SEGMENT_SEPARATOR='\ue0b0'
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_START_SEGMENT_SEPARATOR='\ue0b2'
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_END_SEGMENT_SEPARATOR=''

  # The right end of left prompt.
  typeset -g POWERLEVEL9K_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL='\ue0b0'
  # The left end of right prompt.
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_FIRST_SEGMENT_START_SYMBOL='\ue0b2'
  # The left end of left prompt.
  typeset -g POWERLEVEL9K_LEFT_PROMPT_FIRST_SEGMENT_START_SYMBOL=''
  # The right end of right prompt.
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_LAST_SEGMENT_END_SYMBOL=''

  # Status on success. Green background.
  typeset -g POWERLEVEL9K_STATUS_OK=true
  typeset -g POWERLEVEL9K_STATUS_OK_FOREGROUND=70
  typeset -g POWERLEVEL9K_STATUS_OK_BACKGROUND=22

  # Status when some part of a pipe command fails but the overall exit status is zero. It looks like
  # this: 1|0. Yellow background.
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE=true
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE_FOREGROUND=70
  typeset -g POWERLEVEL9K_STATUS_OK_PIPE_BACKGROUND=130

  # Status when it's just an error code (e.g., '1'). Red background.
  typeset -g POWERLEVEL9K_STATUS_ERROR=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND=196
  typeset -g POWERLEVEL9K_STATUS_ERROR_BACKGROUND=52

  # Status when the last command was terminated by a signal.
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_FOREGROUND=196
  typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_BACKGROUND=52
  # Use terse signal names: "INT" instead of "SIGINT(2)".
  typeset -g POWERLEVEL9K_STATUS_VERBOSE_SIGNAME=false

  # Status when some part of a pipe command fails and the overall exit status is also non-zero.
  # It looks like this: 1|0. Red background.
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE=true
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_FOREGROUND=196
  typeset -g POWERLEVEL9K_STATUS_ERROR_PIPE_BACKGROUND=52

  # ================================
  # | N | = User context           |
  # ================================
  # Don't show context unless running with privileges or in SSH.
  typeset -g POWERLEVEL9K_CONTEXT_{DEFAULT,SUDO}_{CONTENT,VISUAL_IDENTIFIER}_EXPANSION=
  typeset -g POWERLEVEL9K_CONTEXT_{DEFAULT,SUDO}_FOREGROUND=180
  typeset -g POWERLEVEL9K_CONTEXT_{DEFAULT,SUDO}_BACKGROUND=236

  # ================================
  # | N | = Current directory      |
  # ================================
  # Current directory background color.
  typeset -g POWERLEVEL9K_DIR_BACKGROUND=31
  # Default current directory foreground color.
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=254
  # If directory is too long, shorten some of its segments to the shortest possible unique
  # prefix. This shortens directory names in the middle, e.g., "foo/bar/baz/qux" becomes
  # "foo/.../baz/qux".
  typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique
  # Replace removed segment suffixes with this symbol.
  typeset -g POWERLEVEL9K_SHORTEN_DELIMITER=
  # Color of the shortened directory segments.
  typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND=250
  # Color of the anchor directory segments. Anchor segments are never shortened. The first
  # segment is always an anchor.
  typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND=255
  # Display anchor directory segments in bold.
  typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true
  # Don't shorten directories that contain any of these files. They are anchors.
  typeset -g POWERLEVEL9K_SHORTEN_FOLDER_MARKER=(
    .bzr
    .citizens
    .git
    .hg
    .node-version
    .python-version
    .go-version
    .ruby-version
    .lua-version
    .java-version
    .perl-version
    .php-version
    .tool-version
    .shims
    .svn
    .terraform
    CVS
    Cargo.toml
    composer.json
    go.mod
    package.json
    stack.yaml
  )
  # If set to "first" ("last"), remove everything before the first (after the last) anchor directory
  # that is short enough. This is useful when POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique is
  # used. If set to an integer, remove that many characters from the left. Note that removing
  # too many characters from the left can make the prompt unreadable.
  typeset -g POWERLEVEL9K_DIR_TRUNCATE_BEFORE_MARKER=false
  # Don't shorten this many last directory segments. They are anchors.
  typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=1
  # Shorten directory if it's longer than this even if there is space for it. The value can
  # be either absolute (e.g., '80') or a percentage of terminal width (e.g., '50%').
  typeset -g POWERLEVEL9K_DIR_MAX_LENGTH=80
  # When `dir` segment is on the last prompt line, try to shorten it enough to leave at least this
  # many columns for typing.
  typeset -g POWERLEVEL9K_DIR_MIN_COMMAND_COLUMNS=40
  # When `dir` segment is on the last prompt line, try to shorten it enough to leave at least this
  # many columns for a command you might want to type after the prompt. Set to 0 to disable.
  typeset -g POWERLEVEL9K_DIR_MIN_COMMAND_COLUMNS_PCT=50
  # If set to true, embed a hyperlink to the directory. Useful when the directory is a link.
  typeset -g POWERLEVEL9K_DIR_HYPERLINK=false

  # Enable special styling for non-writable directories.
  typeset -g POWERLEVEL9K_DIR_SHOW_WRITABLE=true
  # Show this icon when current directory is not writable. POWERLEVEL9K_DIR_SHOW_WRITABLE
  # above must be set to true for this parameter to have effect.
  typeset -g POWERLEVEL9K_DIR_NOT_WRITABLE_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = vcs info               |
  # ================================
  # Branch icon. Set this parameter to '\uF126 ' for the popular Powerline branch icon.
  typeset -g POWERLEVEL9K_VCS_BRANCH_ICON='\uF126 '

  # Untracked files icon. It's really a question mark, your font isn't broken.
  # Change the value of this parameter to show a different icon.
  typeset -g POWERLEVEL9K_VCS_UNTRACKED_ICON='?'

  # Formatter for Git status.
  #
  # Example output: master w42 ⇄42 +42 ~42 -42 !42 ?42.
  #
  # VCS_STATUS_* parameters are set by gitstatus plugin. See reference:
  # https://github.com/romkatv/gitstatus/blob/master/gitstatus.plugin.zsh.
  function my_git_formatter() {
    emulate -L zsh

    if [[ -n $P9K_CONTENT ]]; then
      # If P9K_CONTENT is not empty, use it. It's either "loading" or from vcs_info (not from
      # gitstatus plugin). VCS_STATUS_* parameters are not available in this case.
      typeset -g my_git_format=$P9K_CONTENT
    else
      # Use VCS_STATUS_* parameters to build Git status. Note that VCS_STATUS_* parameters
      # are defined in the gitstatus plugin, not in the core Powerlevel10k. Refer to its
      # documentation for the list of available parameters. An exception to this rule is
      # VCS_STATUS_RESET and VCS_STATUS_STASH, which are provided by Powerlevel10k.

      if (( VCS_STATUS_COMMITS_BEHIND )); then
        # ⇣42 if behind the remote.
        (( VCS_STATUS_COMMITS_BEHIND == 1 )) && local s='' || local s='s'
        my_git_format+=" ${clean}⇣${VCS_STATUS_COMMITS_BEHIND}"
      elif (( VCS_STATUS_COMMITS_AHEAD && !VCS_STATUS_COMMITS_BEHIND )); then
        # ⇡42 if ahead of the remote and no behind.
        (( VCS_STATUS_COMMITS_AHEAD == 1 )) && local s='' || local s='s'
        my_git_format+=" ${clean}⇡${VCS_STATUS_COMMITS_AHEAD}"
      elif (( VCS_STATUS_COMMITS_AHEAD && VCS_STATUS_COMMITS_BEHIND )); then
        # ⇕42 if diverged from the remote.
        (( VCS_STATUS_COMMITS_AHEAD == 1 )) && local s='' || local s='s'
        (( VCS_STATUS_COMMITS_BEHIND == 1 )) && local s='' || local s='s'
        my_git_format+=" ${clean}⇕${VCS_STATUS_COMMITS_AHEAD}⇣${VCS_STATUS_COMMITS_BEHIND}"
      fi

      if (( VCS_STATUS_STASHES )); then
        # *42 if have stashes.
        (( VCS_STATUS_STASHES == 1 )) && local s='' || local s='s'
        my_git_format+=" ${clean}*${VCS_STATUS_STASHES}"
      fi

      if (( VCS_STATUS_UNSTAGED )); then
        # ~42 if have unstaged changes.
        (( VCS_STATUS_UNSTAGED == 1 )) && local s='' || local s='s'
        my_git_format+=" ${unclean}~${VCS_STATUS_UNSTAGED}"
      fi

      if (( VCS_STATUS_STAGED )); then
        # +42 if have staged changes.
        (( VCS_STATUS_STAGED == 1 )) && local s='' || local s='s'
        my_git_format+=" ${clean}+${VCS_STATUS_STAGED}"
      fi

      if (( VCS_STATUS_UNTRACKED )); then
        # ?42 if have untracked files. It's really a question mark, your font isn't broken.
        # See POWERLEVEL9K_VCS_UNTRACKED_ICON above if you want to use a different icon.
        # Remove the next line if you don't want to see untracked files at all.
        (( VCS_STATUS_UNTRACKED == 1 )) && local s='' || local s='s'
        my_git_format+=" ${unclean}${POWERLEVEL9K_VCS_UNTRACKED_ICON}${VCS_STATUS_UNTRACKED}"
      fi

      if (( VCS_STATUS_CONFLICTED )); then
        # 'x42 if have merge conflicts.
        (( VCS_STATUS_CONFLICTED == 1 )) && local s='' || local s='s'
        my_git_format+=" ${conflicted}x${VCS_STATUS_CONFLICTED}"
      fi

      if [[ -n $my_git_format ]]; then
        # Prefix with Git icon.
        my_git_format="${clean}${POWERLEVEL9K_VCS_BRANCH_ICON}${VCS_STATUS_LOCAL_BRANCH//\%/%%}${my_git_format}"
      else
        # Just show the Git icon if there is no Git status.
        my_git_format="${clean}${POWERLEVEL9K_VCS_BRANCH_ICON}${VCS_STATUS_LOCAL_BRANCH//\%/%%}"
      fi

      typeset -g my_git_format
    fi
  }

  functions -M my_git_formatter 2>/dev/null

  # Disable the default Git status formatting.
  typeset -g POWERLEVEL9K_VCS_DISABLE_GITSTATUS_FORMATTING=true
  # Install our own Git status formatter.
  typeset -g POWERLEVEL9K_VCS_CONTENT_EXPANSION='${$((my_git_formatter()))+${my_git_format}}'
  # Enable counters for staged, unstaged, etc.
  typeset -g POWERLEVEL9K_VCS_{STAGED,UNSTAGED,UNTRACKED,CONFLICTED,COMMITS_AHEAD,COMMITS_BEHIND}_MAX_NUM=-1

  # Icon color.
  typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_COLOR=76
  typeset -g POWERLEVEL9K_VCS_LOADING_VISUAL_IDENTIFIER_COLOR=244
  # Custom icon.
  # typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # Enable this if you want to see the Git status icon.
  typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_EXPANSION=''

  # ================================
  # | N | = prompt char            |
  # ================================
  # Green prompt symbol if the last command succeeded.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=76
  # Red prompt symbol if the last command failed.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=196
  # Default prompt symbol.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIINS_CONTENT_EXPANSION='❯'
  # Prompt symbol in command vi mode.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VICMD_CONTENT_EXPANSION='❮'
  # Prompt symbol in visual vi mode.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIVIS_CONTENT_EXPANSION='V'
  # Prompt symbol in overwrite vi mode.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIOWR_CONTENT_EXPANSION='▶'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OVERWRITE_STATE=true
  # No line terminator between prompt and command output.
  typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=false
  # Connect prompt lines with lines.
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR=' '
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_BACKGROUND=
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_GAP_BACKGROUND=
  if [[ $POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR != ' ' ]]; then
    typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND=238
  fi

  # ================================
  # | N | = command execution time  |
  # ================================
  # Show duration of the last command if takes longer than this many seconds.
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=3
  # Show this many fractional digits. Zero means round to seconds.
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PRECISION=0
  # Execution time color.
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND=101
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_BACKGROUND=236
  # Don't show the prefix.
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PREFIX=''

  # ================================
  # | N | = background jobs        |
  # ================================
  # Don't show the number of background jobs.
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_VERBOSE=false
  # Background jobs color.
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_FOREGROUND=37
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_BACKGROUND=236
  # Icon to show when there are background jobs.
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_VISUAL_IDENTIFIER_EXPANSION='⇶'

  # ================================
  # | N | = virtual env           |
  # ================================
  # Python virtual environment color.
  typeset -g POWERLEVEL9K_VIRTUALENV_FOREGROUND=37
  typeset -g POWERLEVEL9K_VIRTUALENV_BACKGROUND=236
  # Don't show Python version next to the virtual environment name.
  typeset -g POWERLEVEL9K_VIRTUALENV_SHOW_PYTHON_VERSION=false
  # Separate environment name from Python version only with a space.
  typeset -g POWERLEVEL9K_VIRTUALENV_{LEFT,RIGHT}_DELIMITER=
  # Custom icon.
  # typeset -g POWERLEVEL9K_VIRTUALENV_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = anaconda env          |
  # ================================
  # Anaconda environment color.
  typeset -g POWERLEVEL9K_CONDA_FOREGROUND=37
  typeset -g POWERLEVEL9K_CONDA_BACKGROUND=236
  # Don't show Python version next to the Anaconda environment name.
  typeset -g POWERLEVEL9K_CONDA_SHOW_PYTHON_VERSION=false
  # Separate environment name from Python version only with a space.
  typeset -g POWERLEVEL9K_CONDA_{LEFT,RIGHT}_DELIMITER=
  # Custom icon.
  # typeset -g POWERLEVEL9K_CONDA_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = pyenv                 |
  # ================================
  # Pyenv color.
  typeset -g POWERLEVEL9K_PYENV_FOREGROUND=37
  typeset -g POWERLEVEL9K_PYENV_BACKGROUND=236
  # Don't show the current Python version if it's the same as global.
  typeset -g POWERLEVEL9K_PYENV_PROMPT_ALWAYS_SHOW=false
  # Custom icon.
  # typeset -g POWERLEVEL9K_PYENV_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = goenv                 |
  # ================================
  # Goenv color.
  typeset -g POWERLEVEL9K_GOENV_FOREGROUND=37
  typeset -g POWERLEVEL9K_GOENV_BACKGROUND=236
  # Don't show the current Go version if it's the same as global.
  typeset -g POWERLEVEL9K_GOENV_PROMPT_ALWAYS_SHOW=false
  # Custom icon.
  # typeset -g POWERLEVEL9K_GOENV_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = node version          |
  # ================================
  # Node version color.
  typeset -g POWERLEVEL9K_NODEENV_FOREGROUND=37
  typeset -g POWERLEVEL9K_NODEENV_BACKGROUND=236
  # Don't show Node version next to the environment name.
  typeset -g POWERLEVEL9K_NODEENV_SHOW_NODE_VERSION=false
  # Separate environment name from Node version only with a space.
  typeset -g POWERLEVEL9K_NODEENV_{LEFT,RIGHT}_DELIMITER=
  # Custom icon.
  # typeset -g POWERLEVEL9K_NODEENV_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = node version          |
  # ================================
  # Node version color.
  typeset -g POWERLEVEL9K_NVM_FOREGROUND=37
  typeset -g POWERLEVEL9K_NVM_BACKGROUND=236
  # Custom icon.
  # typeset -g POWERLEVEL9K_NVM_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = node version          |
  # ================================
  # Node version color.
  typeset -g POWERLEVEL9K_NODE_VERSION_FOREGROUND=37
  typeset -g POWERLEVEL9K_NODE_VERSION_BACKGROUND=236
  # Show node version only when in a directory tree containing package.json.
  typeset -g POWERLEVEL9K_NODE_VERSION_PROJECT_ONLY=true
  # Custom icon.
  # typeset -g POWERLEVEL9K_NODE_VERSION_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = go version            |
  # ================================
  # Go version color.
  typeset -g POWERLEVEL9K_GO_VERSION_FOREGROUND=37
  typeset -g POWERLEVEL9K_GO_VERSION_BACKGROUND=236
  # Show go version only when in a directory tree containing go.mod.
  typeset -g POWERLEVEL9K_GO_VERSION_PROJECT_ONLY=true
  # Custom icon.
  # typeset -g POWERLEVEL9K_GO_VERSION_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = rust version          |
  # ================================
  # Rust version color.
  typeset -g POWERLEVEL9K_RUST_VERSION_FOREGROUND=37
  typeset -g POWERLEVEL9K_RUST_VERSION_BACKGROUND=236
  # Show rust version only when in a directory tree containing Cargo.toml.
  typeset -g POWERLEVEL9K_RUST_VERSION_PROJECT_ONLY=true
  # Custom icon.
  # typeset -g POWERLEVEL9K_RUST_VERSION_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = java version          |
  # ================================
  # Java version color.
  typeset -g POWERLEVEL9K_JAVA_VERSION_FOREGROUND=37
  typeset -g POWERLEVEL9K_JAVA_VERSION_BACKGROUND=236
  # Show java version only when in a directory tree containing a pom.xml, build.gradle.kts, build.sbt, .java-version, or .sdkmanrc file.
  typeset -g POWERLEVEL9K_JAVA_VERSION_PROJECT_ONLY=true
  # Custom icon.
  # typeset -g POWERLEVEL9K_JAVA_VERSION_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = package version       |
  # ================================
  # Package version color.
  typeset -g POWERLEVEL9K_PACKAGE_FOREGROUND=37
  typeset -g POWERLEVEL9K_PACKAGE_BACKGROUND=236
  # Package version format.
  typeset -g POWERLEVEL9K_PACKAGE_FORMAT='%c'
  # Custom icon.
  # typeset -g POWERLEVEL9K_PACKAGE_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = current time          |
  # ================================
  # Current time color.
  typeset -g POWERLEVEL9K_TIME_FOREGROUND=66
  typeset -g POWERLEVEL9K_TIME_BACKGROUND=236
  # Format for the current time: 09:51:02. See `man 3 strftime`.
  typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M:%S}'
  # If set to true, time will update when you press enter. This way prompts for the previous
  # command will have the same time as the next command. By default, time is shown only once
  # per line.
  typeset -g POWERLEVEL9K_TIME_UPDATE_ON_COMMAND=false
  # Custom icon.
  # typeset -g POWERLEVEL9K_TIME_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = current date          |
  # ================================
  # Current date color.
  typeset -g POWERLEVEL9K_DATE_FOREGROUND=66
  typeset -g POWERLEVEL9K_DATE_BACKGROUND=236
  # Date format. See `man 3 strftime`.
  typeset -g POWERLEVEL9K_DATE_FORMAT='%D{%d.%m.%y}'
  # Custom icon.
  # typeset -g POWERLEVEL9K_DATE_VISUAL_IDENTIFIER_EXPANSION='⭐'

  # ================================
  # | N | = prompt char           |
  # ================================
  # Transparent background.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_BACKGROUND=
  # Green prompt symbol if the last command succeeded.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=76
  # Red prompt symbol if the last command failed.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND=196
  # Default prompt symbol.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIINS_CONTENT_EXPANSION='❯'
  # Prompt symbol in command vi mode.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VICMD_CONTENT_EXPANSION='❮'
  # Prompt symbol in visual vi mode.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIVIS_CONTENT_EXPANSION='V'
  # Prompt symbol in overwrite vi mode.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIOWR_CONTENT_EXPANSION='▶'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OVERWRITE_STATE=true
  # No line terminator between prompt and command output.
  typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=false
  # Connect prompt lines with lines.
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR=' '
  typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_BACKGROUND=
  typeset -g POWERLEVEL9K_MULTILINE_NEWLINE_PROMPT_GAP_BACKGROUND=
  if [[ $POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR != ' ' ]]; then
    typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND=238
  fi

  # If p10k is already loaded, reload configuration.
  # This works even with POWERLEVEL9K_DISABLE_HOT_RELOAD=true.
  (( ! $+functions[p10k] )) || p10k reload
}

# Tell `p10k configure` which file it should overwrite.
typeset -g POWERLEVEL9K_CONFIG_FILE='${ZDOTDIR:-$HOME}/.p10k.zsh'

# Restore the previous options.
(( ${#p10k_config_opts} )) && setopt ${p10k_config_opts[@]}
'builtin' 'unset' 'p10k_config_opts'
EOF

    print_status "Powerlevel10k configuration created"
}

create_vscode_settings() {
    print_section "Creating VS Code/Cursor Settings"
    
    # Create VS Code settings
mkdir -p "$HOME/.vscode"
cat > "$HOME/.vscode/settings.json" << 'EOF'
{
    "terminal.integrated.fontFamily": "MesloLGS NF",
    "terminal.integrated.fontSize": 14,
    "terminal.integrated.lineHeight": 1.2,
    "terminal.integrated.cursorBlinking": true,
    "terminal.integrated.cursorStyle": "line",
    "terminal.integrated.scrollback": 10000,
    "terminal.integrated.copyOnSelection": true,
    "terminal.integrated.rightClickBehavior": "copyPaste",
    "terminal.integrated.enableMultiLinePasteWarning": false,
    "terminal.integrated.shell.osx": "/bin/zsh",
    "terminal.integrated.defaultProfile.osx": "zsh",
    "terminal.integrated.profiles.osx": {
        "zsh": {
            "path": "/bin/zsh",
            "args": ["-l"]
        }
    },
    "terminal.integrated.tabs.enabled": true,
    "terminal.integrated.tabs.showActions": "always",
    "terminal.integrated.tabs.hideCondition": "never",
    "terminal.integrated.tabs.location": "right",
    "workbench.colorTheme": "Default Dark+",
    "workbench.iconTheme": "vs-seti",
    "editor.fontFamily": "'MesloLGS NF', 'Fira Code', 'Cascadia Code', 'JetBrains Mono', Consolas, 'Courier New', monospace",
    "editor.fontLigatures": true,
    "editor.fontSize": 14,
    "editor.lineHeight": 1.5,
    "editor.cursorBlinking": "smooth",
    "editor.cursorStyle": "line",
    "editor.minimap.enabled": true,
    "editor.minimap.showSlider": "always",
    "editor.bracketPairColorization.enabled": true,
    "editor.guides.bracketPairs": true,
    "editor.suggestSelection": "first",
    "editor.tabCompletion": "on",
    "editor.wordWrap": "on",
    "editor.rulers": [80, 120],
    "files.autoSave": "afterDelay",
    "files.autoSaveDelay": 1000,
    "files.trimTrailingWhitespace": true,
    "files.insertFinalNewline": true,
    "files.trimFinalNewlines": true,
    "git.enableSmartCommit": true,
    "git.confirmSync": false,
    "git.autofetch": true,
    "extensions.autoUpdate": true,
    "extensions.autoCheckUpdates": true,
    "update.mode": "start",
    "telemetry.telemetryLevel": "off",
    "security.workspace.trust.untrustedFiles": "open"
}
EOF

    # Create Cursor settings
mkdir -p "$HOME/.cursor"
    cp "$HOME/.vscode/settings.json" "$HOME/.cursor/settings.json"
    
    print_status "VS Code and Cursor settings created"
}

install_fzf_bindings() {
    print_section "Installing FZF Key Bindings"
    
    if command -v fzf &> /dev/null; then
        print_step "Installing FZF key bindings..."
        if $(brew --prefix)/opt/fzf/install --key-bindings --completion --no-update-rc &> /dev/null; then
            print_status "FZF key bindings installed successfully"
        else
            print_warning "Failed to install FZF key bindings"
        fi
    else
        print_warning "FZF not found, skipping key bindings installation"
    fi
}

# =============================================================================
# HELPER SCRIPTS CREATION
# =============================================================================

create_helper_scripts() {
    print_section "Creating Helper Scripts"
    
    # Create terminal setup script
cat > "$HOME/.terminal_setup.sh" << 'EOF'
#!/bin/bash

# Quick terminal setup script
echo "🚀 Setting up enhanced terminal..."

# Source the new zsh configuration
if [[ -f "$HOME/.zshrc" ]]; then
    source "$HOME/.zshrc"
    echo "✅ Zsh configuration loaded"
fi

# Check if Powerlevel10k is working
if command -v p10k &> /dev/null; then
    echo "✅ Powerlevel10k is available"
    echo "💡 Run 'p10k configure' to customize your prompt"
else
    echo "⚠️  Powerlevel10k not found, using fallback prompt"
fi

# Show system info
echo ""
echo "📊 System Information:"
neofetch --stdout | head -10

echo ""
echo "🎉 Terminal enhancement complete!"
echo "💡 Available commands:"
echo "   - sysinfo: Show system information"
echo "   - gstatus: Pretty git status"
echo "   - ll: List files with icons"
echo "   - cat: Use bat instead of cat"
echo "   - grep: Use ripgrep instead of grep"
echo "   - find: Use fd instead of find"
echo ""
EOF

chmod +x "$HOME/.terminal_setup.sh"

    # Create development environment setup
cat > "$HOME/.dev_setup.sh" << 'EOF'
#!/bin/bash

# Development environment setup
echo "🛠️  Setting up development environment..."

# Node.js
if command -v node &> /dev/null; then
    echo "✅ Node.js $(node --version) is installed"
else
    echo "📦 Installing Node.js..."
    brew install node
fi

# Python
if command -v python3 &> /dev/null; then
    echo "✅ Python $(python3 --version) is installed"
else
    echo "📦 Installing Python..."
    brew install python
fi

# Git
if command -v git &> /dev/null; then
    echo "✅ Git $(git --version) is installed"
else
    echo "📦 Installing Git..."
    brew install git
fi

# Docker
if command -v docker &> /dev/null; then
    echo "✅ Docker $(docker --version) is installed"
else
    echo "📦 Installing Docker..."
    brew install --cask docker
fi

echo "🎉 Development environment setup complete!"
EOF

chmod +x "$HOME/.dev_setup.sh"

    print_status "Helper scripts created"
}

# =============================================================================
# VALIDATION AND TESTING
# =============================================================================

validate_installation() {
    print_section "Installation Validation"
    
    local validation_passed=true
    
    # Check if essential tools are installed
    local essential_tools=("git" "curl" "bat" "eza" "fd" "rg" "fzf" "zoxide")
    for tool in "${essential_tools[@]}"; do
        if command -v "$tool" &> /dev/null; then
            print_status "$tool is available"
        else
            print_error "$tool is not available"
            validation_passed=false
        fi
    done
    
    # Check if Oh My Zsh is installed
    if [[ -d "$HOME/.oh-my-zsh" ]]; then
        print_status "Oh My Zsh is installed"
    else
        print_error "Oh My Zsh is not installed"
        validation_passed=false
    fi
    
    # Check if Powerlevel10k is installed
    if [[ -d "$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ]]; then
        print_status "Powerlevel10k is installed"
    else
        print_error "Powerlevel10k is not installed"
        validation_passed=false
    fi
    
    # Check if configuration files exist
    local config_files=("$HOME/.zshrc" "$HOME/.p10k.zsh")
    for file in "${config_files[@]}"; do
        if [[ -f "$file" ]]; then
            print_status "Configuration file exists: $(basename "$file")"
        else
            print_error "Configuration file missing: $(basename "$file")"
            validation_passed=false
        fi
    done
    
    if $validation_passed; then
        print_status "All validations passed!"
        return 0
    else
        print_error "Some validations failed!"
        return 1
    fi
}

# =============================================================================
# MAIN INSTALLATION FUNCTION
# =============================================================================

main() {
    # Initialize logging
    echo "Terminal Enhancer Installation Log - $(date)" > "$LOG_FILE"
    log "Starting installation process"
    
    # Print welcome message
    print_header "$SCRIPT_NAME v$SCRIPT_VERSION"
    print_info "Welcome to the enhanced terminal experience!"
    print_info "This script will transform your terminal with beautiful themes and powerful tools."
    print_info "Installation log: $LOG_FILE"
    print_info "Backup directory: $BACKUP_DIR"
    echo ""
    
    # System checks
    check_system_requirements
    check_dependencies
    
    # Create backup
    create_backup
    
    # Installation steps
    install_homebrew
    install_essential_tools
    install_oh_my_zsh
    install_zsh_plugins
    install_powerlevel10k
    install_fonts
    install_fzf_bindings
    
    # Configuration
    create_zshrc
    create_p10k_config
    create_vscode_settings
    create_helper_scripts
    
    # Validation
    if validate_installation; then
        print_header "Installation Complete! 🎉"
        
        # Final setup
        print_step "Finalizing setup..."
chmod +x "$HOME/.zshrc"

# Source the new configuration
if [[ -f "$HOME/.zshrc" ]]; then
    source "$HOME/.zshrc" 2>/dev/null || true
fi

        # Success message
        echo ""
print_status "Your terminal has been enhanced with the following features:"
echo ""
echo "🎨 Beautiful Themes:"
echo "   - Powerlevel10k with Pure-style configuration"
echo "   - MesloLGS NF font for better icons and symbols"
echo "   - Colorful syntax highlighting"
echo ""
echo "⚡ Enhanced Commands:"
echo "   - ll: List files with icons (exa)"
echo "   - cat: Better file viewing (bat)"
echo "   - grep: Faster searching (ripgrep)"
echo "   - find: Better file finding (fd)"
echo "   - tree: Better directory trees"
echo ""
echo "🐙 Git Shortcuts:"
echo "   - gs: git status"
echo "   - ga: git add"
echo "   - gc: git commit"
echo "   - gp: git push"
echo "   - gl: git pull"
echo "   - glog: pretty git log"
echo ""
echo "🐳 Docker Shortcuts:"
echo "   - d: docker"
echo "   - dc: docker-compose"
echo "   - dps: docker ps"
echo "   - di: docker images"
echo ""
echo "🛠️  Development Tools:"
echo "   - zoxide: Better cd command"
echo "   - fzf: Fuzzy finder"
echo "   - htop: Better process viewer"
echo "   - neofetch: System information"
echo ""
echo "📁 Useful Functions:"
echo "   - mkcd: Create and enter directory"
echo "   - extract: Extract any archive"
echo "   - sysinfo: Show system information"
echo "   - gstatus: Pretty git status"
echo "   - backup: Create backup of file"
echo ""
echo "🔧 Configuration Files:"
echo "   - ~/.zshrc: Main Zsh configuration"
echo "   - ~/.p10k.zsh: Powerlevel10k theme config"
echo "   - ~/.vscode/settings.json: VS Code terminal settings"
echo "   - ~/.cursor/settings.json: Cursor terminal settings"
echo "   - ~/.terminal_setup.sh: Quick setup script"
echo "   - ~/.dev_setup.sh: Development environment setup"
echo ""
echo "💡 Next Steps:"
echo "   1. Restart your terminal or run: source ~/.zshrc"
echo "   2. Run 'p10k configure' to customize your prompt"
echo "   3. Run '~/.dev_setup.sh' to install development tools"
echo "   4. Enjoy your enhanced terminal experience!"
echo ""
echo "📦 Backup created at: $BACKUP_DIR"
echo ""

        log_success "Installation completed successfully"
print_status "All enhancements have been successfully installed!"

    else
        print_error "Installation validation failed!"
        print_info "Please check the log file for details: $LOG_FILE"
        log_error "Installation validation failed"
        exit 1
    fi
}

# =============================================================================
# ERROR HANDLING AND CLEANUP
# =============================================================================

cleanup() {
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        print_error "Installation failed with exit code $exit_code"
        print_info "Check the log file for details: $LOG_FILE"
        log_error "Installation failed with exit code $exit_code"
        
        # Offer to restore backup
        if [[ -d "$BACKUP_DIR" ]]; then
            print_info "Backup available at: $BACKUP_DIR"
            print_info "You can restore your original configuration manually"
        fi
    fi
}

# Set up error handling
trap cleanup EXIT

# =============================================================================
# SCRIPT EXECUTION
# =============================================================================

# Check if script is being sourced or executed
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi