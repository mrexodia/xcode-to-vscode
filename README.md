# Xcode to VS Code File Handler Reassignment

A script to bulk-reassign file type handlers from Xcode to Visual Studio Code on macOS, while preserving Xcode as the handler for project-specific files.

## The Problem

When you install Xcode, it aggressively registers itself as the default handler for nearly every programming-related file type: `.c`, `.cpp`, `.json`, `.yaml`, `.sh`, `.rb`, `.py`, and dozens more. This means double-clicking these files opens the full Xcode IDE instead of a lightweight editor like VS Code.

## The Solution

This script:
1. Queries all UTIs (Uniform Type Identifiers) currently handled by Xcode
2. Filters out Xcode-specific files that *should* stay with Xcode (projects, playgrounds, storyboards, etc.)
3. Reassigns everything else to VS Code

## Installation

### 1. Install Homebrew (if not already installed)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2. Install VS Code (if not already installed)

```bash
brew install --cask visual-studio-code
```

### 3. Install SwiftDefaultApps

This provides the `swda` command-line tool for managing file type associations:

```bash
brew install --cask swiftdefaultappsprefpane
```

### 4. Remove quarantine attribute (if needed)

If you get a "developer cannot be verified" error when running `swda`, remove the quarantine attribute:

```bash
# Intel Mac
xattr -d com.apple.quarantine /usr/local/bin/swda

# Apple Silicon Mac
xattr -d com.apple.quarantine /opt/homebrew/bin/swda
```

### 5. Download and run the script

```bash
# Download
curl -O https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/xcode-to-vscode.sh

# Make executable
chmod +x xcode-to-vscode.sh

# Run (dry run first to see what will change)
./xcode-to-vscode.sh --dry-run

# Run for real
./xcode-to-vscode.sh
```

## Usage

```
./xcode-to-vscode.sh [OPTIONS]

Options:
  -n, --dry-run    Show what would be changed without making changes
  -v, --verbose    Show all UTIs including whitelisted ones
  -f, --force      Skip confirmation prompt
  -h, --help       Show this help message
```

## What Gets Reassigned

The script reassigns generic source code and text files to VS Code, including:

- Source code: `.c`, `.cpp`, `.h`, `.m`, `.mm`, `.swift`, `.java`, `.ts`, `.py`, `.rb`, etc.
- Scripts: `.sh`, `.bash`, `.zsh`, `.csh`, `.ksh`, `.tcsh`, `.php`, `.pl`, etc.
- Data formats: `.json`, `.yaml`, `.yml`, `.xml`, `.plist`
- Build files: `Makefile`, `.cmake`, etc.
- And many more...

## What Stays with Xcode

The script preserves Xcode as the handler for IDE-specific files:

- **Projects**: `.xcodeproj`, `.xcworkspace`, `.xcconfig`
- **Interface Builder**: `.storyboard`, `.xib`, `.nib`
- **Playgrounds**: `.playground`, `.playgroundpage`
- **Swift Packages**: `Package.swift` (via `com.apple.swiftpm`)
- **Core Data**: `.xcdatamodel`, `.xcdatamodeld`
- **Asset Catalogs**: `.xcassets`
- **Instruments**: `.trace`, `.tracetemplate`
- **Archives**: `.xcarchive`, `.dSYM`
- **Testing**: `.xctestplan`, `.xcresult`
- **CoreML/CreateML**: `.mlmodel`, `.mlpackage`, `.mlproj`
- **Reality Composer**: `.rcproject`, `.reality`
- **Localization**: `.xcloc`, `.xcstrings`, `.xliff`
- **And more...**

## Customizing the Whitelist

Edit the `XCODE_WHITELIST` array in the script to add or remove UTIs. To find the UTI for a specific file type:

```bash
# Using mdls
mdls -name kMDItemContentType yourfile.ext

# Using swda
swda getUTIs | grep -i "keyword"
```

## Reverting Changes

To revert a specific file type back to Xcode:

```bash
swda setHandler --UTI "public.c-source" --app "/Applications/Xcode.app"
```

To see what's currently handling a UTI:

```bash
swda getHandler --UTI "public.c-source"
```

## Troubleshooting

### "swda: command not found"

Make sure the SwiftDefaultApps cask is installed and the binary is in your PATH:

```bash
brew install --cask swiftdefaultappsprefpane
```

### "developer cannot be verified" error

Remove the quarantine attribute:

```bash
xattr -d com.apple.quarantine $(which swda)
```

### Error -10810 for some UTIs

This is normal! Error -10810 means VS Code doesn't declare support for that UTI in its Info.plist. The script handles this gracefully and continues. Common causes:

- Apple-internal types (toolchain files, adapters)
- Very specialized formats VS Code doesn't know about

The script will list failed UTIs at the end. You can either:
1. Ignore them (they'll stay with Xcode)
2. Add them to the whitelist to suppress the warning

### Changes don't take effect immediately

The Finder may cache file associations. Try:

```bash
killall Finder
```

Or log out and back in.

### Some files still open in Xcode

macOS uses UTI inheritance. A file might match a more specific UTI that's still assigned to Xcode. Run with `--verbose` to see all assignments, or check:

```bash
mdls -name kMDItemContentType -name kMDItemContentTypeTree yourfile.ext
```

## How It Works

macOS uses Uniform Type Identifiers (UTIs) to classify files. Each UTI can have a default handler application. The `swda` tool (from SwiftDefaultApps) provides a CLI to query and modify these associations.

The script (written for zsh, the default macOS shell since Catalina):
1. Runs `swda getUTIs` to list all UTIs and their handlers
2. Filters for UTIs handled by `/Applications/Xcode.app`
3. Compares against a whitelist of Xcode-specific UTIs
4. Reassigns non-whitelisted UTIs to VS Code using `swda setHandler`

## License

MIT
