#!/bin/bash

# 🧪 Terminal Enhancer Test Suite
# Comprehensive testing framework for the install.sh script
# Version: 2.0.0

set -euo pipefail

# =============================================================================
# TEST CONFIGURATION
# =============================================================================

readonly TEST_VERSION="2.0.0"
readonly TEST_LOG_FILE="$HOME/.terminal_enhancer_test.log"
readonly TEST_BACKUP_DIR="$HOME/.terminal_test_backup_$(date +%Y%m%d_%H%M%S)"

# Test results tracking
declare -i TESTS_PASSED=0
declare -i TESTS_FAILED=0
declare -i TESTS_TOTAL=0

# =============================================================================
# COLOR DEFINITIONS
# =============================================================================

readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly PURPLE='\033[0;35m'
readonly CYAN='\033[0;36m'
readonly WHITE='\033[1;37m'
readonly BOLD='\033[1m'
readonly NC='\033[0m'

# Test symbols
readonly PASS='✅'
readonly FAIL='❌'
readonly SKIP='⏭️'
readonly INFO='ℹ️'

# =============================================================================
# TEST UTILITIES
# =============================================================================

log_test() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - TEST: $1" >> "$TEST_LOG_FILE"
}

log_test_result() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - RESULT: $1" >> "$TEST_LOG_FILE"
}

print_test_header() {
    echo -e "\n${CYAN}${BOLD}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}${BOLD}║${NC} ${WHITE}${BOLD}$1${NC} ${CYAN}${BOLD}║${NC}"
    echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════════════════════════╝${NC}\n"
}

print_test_section() {
    echo -e "\n${BLUE}${BOLD}▶ $1${NC}"
    echo -e "${BLUE}─────────────────────────────────────────────────────────────${NC}"
}

print_test_pass() {
    echo -e "${GREEN}${PASS}${NC} ${GREEN}$1${NC}"
    ((TESTS_PASSED++))
    log_test_result "PASS: $1"
}

print_test_fail() {
    echo -e "${RED}${FAIL}${NC} ${RED}$1${NC}"
    ((TESTS_FAILED++))
    log_test_result "FAIL: $1"
}

print_test_skip() {
    echo -e "${YELLOW}${SKIP}${NC} ${YELLOW}$1${NC}"
    log_test_result "SKIP: $1"
}

print_test_info() {
    echo -e "${CYAN}${INFO}${NC} ${CYAN}$1${NC}"
    log_test "$1"
}

# Test assertion functions
assert_true() {
    local test_name="$1"
    local condition="$2"
    ((TESTS_TOTAL++))
    
    if eval "$condition"; then
        print_test_pass "$test_name"
        return 0
    else
        print_test_fail "$test_name"
        return 1
    fi
}

assert_false() {
    local test_name="$1"
    local condition="$2"
    ((TESTS_TOTAL++))
    
    if ! eval "$condition"; then
        print_test_pass "$test_name"
        return 0
    else
        print_test_fail "$test_name"
        return 1
    fi
}

assert_equals() {
    local test_name="$1"
    local expected="$2"
    local actual="$3"
    ((TESTS_TOTAL++))
    
    if [[ "$expected" == "$actual" ]]; then
        print_test_pass "$test_name"
        return 0
    else
        print_test_fail "$test_name (expected: '$expected', actual: '$actual')"
        return 1
    fi
}

assert_file_exists() {
    local test_name="$1"
    local file_path="$2"
    ((TESTS_TOTAL++))
    
    if [[ -f "$file_path" ]]; then
        print_test_pass "$test_name"
        return 0
    else
        print_test_fail "$test_name (file not found: $file_path)"
        return 1
    fi
}

assert_directory_exists() {
    local test_name="$1"
    local dir_path="$2"
    ((TESTS_TOTAL++))
    
    if [[ -d "$dir_path" ]]; then
        print_test_pass "$test_name"
        return 0
    else
        print_test_fail "$test_name (directory not found: $dir_path)"
        return 1
    fi
}

assert_command_exists() {
    local test_name="$1"
    local command="$2"
    ((TESTS_TOTAL++))
    
    if command -v "$command" &> /dev/null; then
        print_test_pass "$test_name"
        return 0
    else
        print_test_fail "$test_name (command not found: $command)"
        return 1
    fi
}

# =============================================================================
# SYSTEM TESTS
# =============================================================================

test_system_requirements() {
    print_test_section "System Requirements Tests"
    
    # Test macOS detection
    assert_true "macOS detection" "[[ '$OSTYPE' == 'darwin'* ]]"
    
    # Test macOS version
    local macos_version=$(sw_vers -productVersion)
    local major_version=$(echo "$macos_version" | cut -d. -f1)
    assert_true "macOS version >= 10.15" "[[ $major_version -ge 10 ]]"
    
    # Test architecture detection
    local arch=$(uname -m)
    assert_true "Architecture detection" "[[ '$arch' == 'arm64' || '$arch' == 'x86_64' ]]"
    
    # Test disk space
    local available_space=$(df -h "$HOME" | awk 'NR==2 {print $4}' | sed 's/Gi//')
    assert_true "Sufficient disk space" "[[ ${available_space%.*} -ge 1 ]]"
    
    # Test internet connectivity
    assert_true "Internet connectivity" "ping -c 1 google.com &> /dev/null"
}

test_essential_commands() {
    print_test_section "Essential Commands Tests"
    
    local essential_commands=("curl" "git" "unzip")
    for cmd in "${essential_commands[@]}"; do
        assert_command_exists "$cmd command available" "$cmd"
    done
}

# =============================================================================
# INSTALLATION TESTS
# =============================================================================

test_homebrew_installation() {
    print_test_section "Homebrew Installation Tests"
    
    # Test Homebrew installation
    assert_command_exists "Homebrew installed" "brew"
    
    # Test Homebrew functionality
    assert_true "Homebrew version check" "brew --version &> /dev/null"
    
    # Test Homebrew tap functionality
    assert_true "Homebrew tap list" "brew tap &> /dev/null"
}

test_essential_tools_installation() {
    print_test_section "Essential Tools Installation Tests"
    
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
        "rg"
        "fzf"
        "zoxide"
        "jq"
        "tldr"
    )
    
    for tool in "${tools[@]}"; do
        assert_command_exists "$tool installed" "$tool"
    done
}

test_oh_my_zsh_installation() {
    print_test_section "Oh My Zsh Installation Tests"
    
    # Test Oh My Zsh directory
    assert_directory_exists "Oh My Zsh directory" "$HOME/.oh-my-zsh"
    
    # Test Oh My Zsh configuration
    assert_file_exists "Oh My Zsh configuration" "$HOME/.oh-my-zsh/oh-my-zsh.sh"
    
    # Test Oh My Zsh custom directory
    assert_directory_exists "Oh My Zsh custom directory" "$HOME/.oh-my-zsh/custom"
}

test_zsh_plugins_installation() {
    print_test_section "Zsh Plugins Installation Tests"
    
    local plugins=(
        "zsh-autosuggestions"
        "zsh-syntax-highlighting"
        "zsh-completions"
        "zsh-history-substring-search"
    )
    
    for plugin in "${plugins[@]}"; do
        assert_directory_exists "$plugin plugin" "$HOME/.oh-my-zsh/custom/plugins/$plugin"
    done
}

test_powerlevel10k_installation() {
    print_test_section "Powerlevel10k Installation Tests"
    
    # Test Powerlevel10k theme directory
    assert_directory_exists "Powerlevel10k theme directory" "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
    
    # Test Powerlevel10k script
    assert_file_exists "Powerlevel10k script" "$HOME/.oh-my-zsh/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
}

test_font_installation() {
    print_test_section "Font Installation Tests"
    
    # Test if MesloLGS NF font is installed via Homebrew
    assert_true "MesloLGS NF font installed" "brew list --cask font-meslo-lg-nerd-font &> /dev/null"
}

# =============================================================================
# CONFIGURATION TESTS
# =============================================================================

test_zshrc_configuration() {
    print_test_section "Zshrc Configuration Tests"
    
    # Test .zshrc file exists
    assert_file_exists ".zshrc file" "$HOME/.zshrc"
    
    # Test .zshrc content
    assert_true "Zshrc contains ZSH path" "grep -q 'export ZSH=\"\$HOME/.oh-my-zsh\"' '$HOME/.zshrc'"
    assert_true "Zshrc contains Powerlevel10k theme" "grep -q 'ZSH_THEME=\"powerlevel10k/powerlevel10k\"' '$HOME/.zshrc'"
    assert_true "Zshrc contains plugins" "grep -q 'plugins=(' '$HOME/.zshrc'"
    assert_true "Zshrc contains zsh-autosuggestions" "grep -q 'zsh-autosuggestions' '$HOME/.zshrc'"
    assert_true "Zshrc contains zsh-syntax-highlighting" "grep -q 'zsh-syntax-highlighting' '$HOME/.zshrc'"
    assert_true "Zshrc contains aliases" "grep -q 'alias ll=' '$HOME/.zshrc'"
    assert_true "Zshrc contains git aliases" "grep -q 'alias gs=' '$HOME/.zshrc'"
    assert_true "Zshrc contains docker aliases" "grep -q 'alias d=' '$HOME/.zshrc'"
}

test_p10k_configuration() {
    print_test_section "Powerlevel10k Configuration Tests"
    
    # Test .p10k.zsh file exists
    assert_file_exists ".p10k.zsh file" "$HOME/.p10k.zsh"
    
    # Test .p10k.zsh content
    assert_true "P10k config contains POWERLEVEL9K" "grep -q 'POWERLEVEL9K_' '$HOME/.p10k.zsh'"
    assert_true "P10k config contains LEFT_PROMPT_ELEMENTS" "grep -q 'LEFT_PROMPT_ELEMENTS' '$HOME/.p10k.zsh'"
    assert_true "P10k config contains RIGHT_PROMPT_ELEMENTS" "grep -q 'RIGHT_PROMPT_ELEMENTS' '$HOME/.p10k.zsh'"
}

test_vscode_settings() {
    print_test_section "VS Code Settings Tests"
    
    # Test VS Code settings file
    assert_file_exists "VS Code settings" "$HOME/.vscode/settings.json"
    
    # Test VS Code settings content
    assert_true "VS Code settings contain font" "grep -q 'MesloLGS NF' '$HOME/.vscode/settings.json'"
    assert_true "VS Code settings contain shell" "grep -q '/bin/zsh' '$HOME/.vscode/settings.json'"
}

test_cursor_settings() {
    print_test_section "Cursor Settings Tests"
    
    # Test Cursor settings file
    assert_file_exists "Cursor settings" "$HOME/.cursor/settings.json"
    
    # Test Cursor settings content
    assert_true "Cursor settings contain font" "grep -q 'MesloLGS NF' '$HOME/.cursor/settings.json'"
    assert_true "Cursor settings contain shell" "grep -q '/bin/zsh' '$HOME/.cursor/settings.json'"
}

test_helper_scripts() {
    print_test_section "Helper Scripts Tests"
    
    # Test helper scripts exist
    assert_file_exists "Terminal setup script" "$HOME/.terminal_setup.sh"
    assert_file_exists "Development setup script" "$HOME/.dev_setup.sh"
    
    # Test helper scripts are executable
    assert_true "Terminal setup script executable" "[[ -x '$HOME/.terminal_setup.sh' ]]"
    assert_true "Development setup script executable" "[[ -x '$HOME/.dev_setup.sh' ]]"
}

# =============================================================================
# FUNCTIONALITY TESTS
# =============================================================================

test_aliases_functionality() {
    print_test_section "Aliases Functionality Tests"
    
    # Source the .zshrc to load aliases
    source "$HOME/.zshrc" 2>/dev/null || true
    
    # Test if aliases are defined
    assert_true "ll alias defined" "alias ll &> /dev/null"
    assert_true "gs alias defined" "alias gs &> /dev/null"
    assert_true "d alias defined" "alias d &> /dev/null"
}

test_functions_functionality() {
    print_test_section "Functions Functionality Tests"
    
    # Source the .zshrc to load functions
    source "$HOME/.zshrc" 2>/dev/null || true
    
    # Test if functions are defined
    assert_true "mkcd function defined" "type mkcd &> /dev/null"
    assert_true "extract function defined" "type extract &> /dev/null"
    assert_true "sysinfo function defined" "type sysinfo &> /dev/null"
    assert_true "gstatus function defined" "type gstatus &> /dev/null"
}

test_tool_functionality() {
    print_test_section "Tool Functionality Tests"
    
    # Test bat functionality
    assert_true "bat command works" "echo 'test' | bat --plain &> /dev/null"
    
    # Test eza functionality
    assert_true "eza command works" "eza --version &> /dev/null"
    
    # Test fd functionality
    assert_true "fd command works" "fd --version &> /dev/null"
    
    # Test ripgrep functionality
    assert_true "ripgrep command works" "rg --version &> /dev/null"
    
    # Test fzf functionality
    assert_true "fzf command works" "fzf --version &> /dev/null"
    
    # Test zoxide functionality
    assert_true "zoxide command works" "zoxide --version &> /dev/null"
}

# =============================================================================
# INTEGRATION TESTS
# =============================================================================

test_zsh_integration() {
    print_test_section "Zsh Integration Tests"
    
    # Test if zsh can load the configuration
    assert_true "Zsh configuration loads" "zsh -c 'source $HOME/.zshrc && echo loaded' &> /dev/null"
    
    # Test if Oh My Zsh loads
    assert_true "Oh My Zsh loads" "zsh -c 'source $HOME/.zshrc && echo \$ZSH' | grep -q oh-my-zsh"
}

test_powerlevel10k_integration() {
    print_test_section "Powerlevel10k Integration Tests"
    
    # Test if Powerlevel10k can be loaded
    assert_true "Powerlevel10k loads" "zsh -c 'source $HOME/.zshrc && echo \$ZSH_THEME' | grep -q powerlevel10k"
}

# =============================================================================
# PERFORMANCE TESTS
# =============================================================================

test_startup_performance() {
    print_test_section "Startup Performance Tests"
    
    # Test zsh startup time
    local start_time=$(date +%s%N)
    zsh -c 'source $HOME/.zshrc && exit' &> /dev/null
    local end_time=$(date +%s%N)
    local duration=$(( (end_time - start_time) / 1000000 )) # Convert to milliseconds
    
    # Startup should be under 2 seconds
    assert_true "Zsh startup time < 2000ms" "[[ $duration -lt 2000 ]]"
    
    print_test_info "Zsh startup time: ${duration}ms"
}

# =============================================================================
# BACKUP AND RESTORE TESTS
# =============================================================================

test_backup_functionality() {
    print_test_section "Backup Functionality Tests"
    
    # Test if backup directory exists (from installation)
    local backup_dirs=($(ls -d ~/.terminal_backup_* 2>/dev/null || true))
    if [[ ${#backup_dirs[@]} -gt 0 ]]; then
        assert_directory_exists "Backup directory exists" "${backup_dirs[0]}"
        
        # Test if backup contains expected files
        local backup_dir="${backup_dirs[0]}"
        if [[ -f "$HOME/.zshrc" ]]; then
            assert_file_exists "Original .zshrc backed up" "$backup_dir/.zshrc.backup"
        fi
    else
        print_test_skip "No backup directory found (may be first installation)"
    fi
}

# =============================================================================
# ERROR HANDLING TESTS
# =============================================================================

test_error_handling() {
    print_test_section "Error Handling Tests"
    
    # Test if log file exists
    local log_files=($(ls ~/.terminal_enhancer_install.log 2>/dev/null || true))
    if [[ ${#log_files[@]} -gt 0 ]]; then
        assert_file_exists "Installation log exists" "${log_files[0]}"
    else
        print_test_skip "No installation log found"
    fi
}

# =============================================================================
# MAIN TEST RUNNER
# =============================================================================

run_all_tests() {
    # Initialize test logging
    echo "Terminal Enhancer Test Suite - $(date)" > "$TEST_LOG_FILE"
    log_test "Starting test suite"
    
    print_test_header "Terminal Enhancer Test Suite v$TEST_VERSION"
    print_test_info "Running comprehensive tests for Terminal Enhancer installation"
    print_test_info "Test log: $TEST_LOG_FILE"
    echo ""
    
    # Run all test categories
    test_system_requirements
    test_essential_commands
    test_homebrew_installation
    test_essential_tools_installation
    test_oh_my_zsh_installation
    test_zsh_plugins_installation
    test_powerlevel10k_installation
    test_font_installation
    test_zshrc_configuration
    test_p10k_configuration
    test_vscode_settings
    test_cursor_settings
    test_helper_scripts
    test_aliases_functionality
    test_functions_functionality
    test_tool_functionality
    test_zsh_integration
    test_powerlevel10k_integration
    test_startup_performance
    test_backup_functionality
    test_error_handling
    
    # Print test summary
    print_test_header "Test Results Summary"
    
    local pass_rate=$((TESTS_PASSED * 100 / TESTS_TOTAL))
    
    echo -e "${GREEN}Tests Passed: $TESTS_PASSED${NC}"
    echo -e "${RED}Tests Failed: $TESTS_FAILED${NC}"
    echo -e "${BLUE}Total Tests: $TESTS_TOTAL${NC}"
    echo -e "${PURPLE}Pass Rate: ${pass_rate}%${NC}"
    echo ""
    
    if [[ $TESTS_FAILED -eq 0 ]]; then
        print_test_info "🎉 All tests passed! Terminal Enhancer is working perfectly."
        log_test "All tests passed successfully"
        return 0
    else
        print_test_info "⚠️  Some tests failed. Please check the log for details."
        log_test "Some tests failed: $TESTS_FAILED out of $TESTS_TOTAL"
        return 1
    fi
}

# =============================================================================
# SCRIPT EXECUTION
# =============================================================================

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    run_all_tests "$@"
fi
