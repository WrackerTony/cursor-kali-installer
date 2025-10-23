# Cursor AI Editor Installer for Kali Linux 🎯

<div align="center">

![Kali Linux](https://img.shields.io/badge/Kali-268BEE?style=for-the-badge&logo=kalilinux&logoColor=white)
![AI](https://img.shields.io/badge/AI-00C7B7?style=for-the-badge&logo=ai&logoColor=white)
![Shell Script](https://img.shields.io/badge/Shell_Script-121011?style=for-the-badge&logo=gnu-bash&logoColor=white)

<img src="https://www.kali.org/images/kali-dragon-icon.svg" height="150px">

</div>

## 🚀 Overview

A robust installer for Cursor AI Editor on Kali Linux. Cursor is an AI-powered code editor that helps you write better code faster with built-in AI assistance.

## ✨ Features

- 🔄 Multiple installation methods:
  - AppImage (primary)
  - DEB package
  - Flatpak (fallback)
- 🎨 Icon integration
- 🖥️ Desktop entry creation
- 🔗 System-wide command access
- 🛠️ Dependency management

## 🏃‍♂️ Quick Start

```bash
# Make the script executable
chmod +x install_cursor.sh

# Run the installer
./install_cursor.sh
```

## 🔧 What the Script Does

1. 📦 Installs required dependencies
2. ⬇️ Downloads Cursor AI Editor
3. 🎨 Sets up application icons
4. 🖥️ Creates desktop integration
5. 🔗 Adds system-wide 'cursor' command

## 🎯 Installation Methods

The script attempts installation in the following order:

1. 📦 DEB Package
   - Best system integration
   - Official package format

2. 📱 AppImage
   - Portable format
   - No system-wide installation
   - Latest updates

3. 📦 Flatpak
   - Sandboxed environment
   - Automated updates

## 💻 Usage After Installation

```bash
# Launch Cursor from terminal
cursor

# Or find it in your applications menu as "Cursor AI Editor"
```

## 🎨 Custom Icons

The installer includes high-quality icons in multiple sizes:
- 16x16
- 22x22
- 24x24
- 32x32
- 48x48
- 64x64
- 128x128
- 256x256

## 🐉 Why Cursor on Kali Linux?

Cursor AI Editor is particularly useful for Kali Linux users:
- 🔐 Security tool development
- 🐍 Python script enhancement
- 🛠️ Exploit development assistance
- 📊 Code analysis and improvement
- 🤖 AI-powered coding assistance

## ⚡ Features of Cursor AI Editor

- 🤖 AI-powered code completion
- 📝 Natural language to code conversion
- 🔍 Intelligent code analysis
- 🐛 Advanced debugging assistance
- 📚 Built-in documentation

## 🔍 Troubleshooting

If you encounter any issues:

1. Check dependencies:
```bash
sudo apt install -y wget curl libfuse2 desktop-file-utils
```

2. Verify installation:
```bash
which cursor
cursor --version
```

3. Update icon cache:
```bash
gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor
```

## 🤝 Contributing

Found a bug or want to improve the installer? Contributions are welcome!

<div align="center">

---

Made with 💜 for the Kali Linux Community

</div>