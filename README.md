# 🚀 Terminal Enhancer

A comprehensive bash script that transforms your terminal experience in VS Code and Cursor with beautiful themes, enhanced commands, and developer-friendly features.

## ✨ Features

### 🎨 **Visual Enhancements**
- **Powerlevel10k Theme** - Modern, clean prompt with Pure-style configuration
- **MesloLGS NF Font** - Beautiful icons and symbols for better visual appeal
- **Syntax Highlighting** - Colorful command highlighting and autosuggestions
- **Custom Terminal Settings** - Optimized configurations for VS Code and Cursor

### ⚡ **Enhanced Commands**
- **Better File Operations**:
  - `ll` - List files with icons (exa)
  - `cat` - Syntax-highlighted file viewing (bat)
  - `grep` - Faster searching (ripgrep)
  - `find` - Better file finding (fd)
  - `tree` - Enhanced directory trees

### 🐙 **Git Shortcuts**
- `gs` - git status
- `ga` - git add
- `gc` - git commit
- `gp` - git push
- `gl` - git pull
- `glog` - Pretty git log with graph
- `gqc` - Quick commit (add + commit)
- `gqp` - Quick push
- `gstatus` - Comprehensive git status display

### 🐳 **Docker Shortcuts**
- `d` - docker
- `dc` - docker-compose
- `dps` - docker ps
- `di` - docker images
- `drm` - docker rm
- `dstop` - docker stop
- `dstart` - docker start

### 🛠️ **Useful Functions**
- `mkcd` - Create and enter directory
- `extract` - Extract any archive format
- `sysinfo` - Show system information
- `backup` - Create timestamped backup
- `serve` - Start HTTP server
- `weather` - Show weather information
- `ff` - Find files by name
- `fd` - Find directories by name

### 🔧 **Development Tools**
- **Oh My Zsh** with essential plugins
- **Zsh Autosuggestions** - Smart command suggestions
- **Zsh Syntax Highlighting** - Real-time command validation
- **Zoxide** - Smart directory navigation
- **FZF** - Fuzzy finder for files and commands
- **htop** - Better process monitoring
- **neofetch** - System information display

## 🚀 Installation

### Prerequisites
- macOS (tested on macOS 10.15+)
- Internet connection for downloading packages

### Quick Install
```bash
# Clone or download the project
cd ~/Projects/terminal-enhancer

# Make the script executable
chmod +x install.sh

# Run the installation
./install.sh
```

### Manual Installation Steps
1. **Run the installer**:
   ```bash
   ./install.sh
   ```

2. **Restart your terminal** or reload configuration:
   ```bash
   source ~/.zshrc
   ```

3. **Customize your prompt** (optional):
   ```bash
   p10k configure
   ```

4. **Install development tools** (optional):
   ```bash
   ~/.dev_setup.sh
   ```

## 📁 Project Structure

```
terminal-enhancer/
├── install.sh              # Main installation script
├── README.md               # This file
└── Generated Files (after installation):
    ├── ~/.zshrc            # Main Zsh configuration
    ├── ~/.p10k.zsh         # Powerlevel10k theme config
    ├── ~/.vscode/settings.json    # VS Code terminal settings
    ├── ~/.cursor/settings.json    # Cursor terminal settings
    ├── ~/.terminal_setup.sh       # Quick setup script
    └── ~/.dev_setup.sh            # Development environment setup
```

## 🎯 What Gets Installed

### Core Tools
- **Homebrew** - Package manager (if not already installed)
- **Oh My Zsh** - Zsh framework
- **Powerlevel10k** - Theme engine
- **MesloLGS NF Font** - Terminal font

### Essential Utilities
- `git` - Version control
- `curl` - HTTP client
- `wget` - File downloader
- `tree` - Directory visualization
- `htop` - Process monitor
- `neofetch` - System info
- `bat` - Better cat
- `exa` - Better ls
- `fd` - Better find
- `ripgrep` - Better grep
- `fzf` - Fuzzy finder
- `zoxide` - Smart cd

### Zsh Plugins
- `zsh-autosuggestions` - Command suggestions
- `zsh-syntax-highlighting` - Syntax highlighting
- `zsh-completions` - Enhanced completions
- `colored-man-pages` - Colored manual pages
- `command-not-found` - Command suggestions
- `extract` - Archive extraction
- `web-search` - Web search integration
- `copypath` - Copy file paths
- `copyfile` - Copy file contents
- `dirhistory` - Directory history
- `history` - Command history
- `sudo` - Sudo integration

## 🔧 Configuration

### Customizing the Prompt
After installation, run `p10k configure` to customize:
- Prompt style and colors
- Information display
- Icons and symbols
- Layout preferences

### VS Code/Cursor Integration
The script automatically configures:
- Terminal font and size
- Color scheme
- Cursor behavior
- Scrollback settings
- Tab configuration

### Environment Variables
Key environment variables set:
- `EDITOR='code'` - Default editor
- `VISUAL='code'` - Visual editor
- `NODE_ENV=development` - Node environment
- `CLICOLOR=1` - Enable colors
- `LSCOLORS` - Custom ls colors

## 🎨 Themes and Colors

### Powerlevel10k Configuration
- **Pure-style** prompt design
- **Git status** indicators
- **Directory** highlighting
- **Command execution time**
- **Background jobs** indicator
- **Environment** information

### Color Scheme
- **Green** - Success states
- **Red** - Error states
- **Blue** - Directories
- **Yellow** - Warnings
- **Cyan** - Information
- **Purple** - Special items

## 🛡️ Safety Features

### Backup System
- Automatically creates timestamped backups
- Preserves existing configurations
- Easy rollback if needed

### Error Handling
- Checks for existing installations
- Graceful failure handling
- Clear error messages
- Non-destructive operations

## 🔄 Uninstallation

To remove the enhancements:

1. **Restore original configurations**:
   ```bash
   # Find your backup directory
   ls ~/.terminal_backup_*
   
   # Restore original files
   cp ~/.terminal_backup_*/.* ~/
   ```

2. **Remove Oh My Zsh** (optional):
   ```bash
   uninstall_oh_my_zsh
   ```

3. **Remove Homebrew packages** (optional):
   ```bash
   brew uninstall git curl wget tree htop neofetch bat exa fd ripgrep fzf zoxide
   ```

## 🐛 Troubleshooting

### Common Issues

**Font not displaying correctly**:
```bash
# Install MesloLGS NF font manually
brew install --cask font-meslo-lg-nerd-font
```

**Powerlevel10k not working**:
```bash
# Reinstall Powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k
```

**Zsh plugins not loading**:
```bash
# Check plugin installation
ls ~/.oh-my-zsh/custom/plugins/
```

**Terminal not using Zsh**:
```bash
# Set Zsh as default shell
chsh -s /bin/zsh
```

### Getting Help

1. **Check the logs** - Installation output shows what was installed
2. **Verify file permissions** - Ensure scripts are executable
3. **Check dependencies** - Ensure Homebrew is working
4. **Restart terminal** - Some changes require a restart

## 📝 License

This project is open source and available under the [MIT License](LICENSE).

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Setup
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📞 Support

If you encounter any issues or have questions:

1. Check the troubleshooting section
2. Review the installation logs
3. Create an issue with detailed information
4. Include your system information (`sysinfo` command output)

## 🎉 Enjoy Your Enhanced Terminal!

Your terminal is now equipped with:
- ✨ Beautiful themes and colors
- ⚡ Faster and more efficient commands
- 🐙 Comprehensive Git integration
- 🐳 Docker shortcuts
- 🛠️ Developer-friendly tools
- 📊 System monitoring capabilities

Happy coding! 🚀

---

**Made with ❤️ for developers who love beautiful terminals**
