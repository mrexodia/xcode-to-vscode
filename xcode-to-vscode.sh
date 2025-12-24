#!/bin/zsh

#===============================================================================
# xcode-to-vscode.sh
# Reassign file type handlers from Xcode to VS Code, preserving Xcode-specific types
#===============================================================================

# Don't exit on error - we handle errors gracefully
setopt NO_ERR_EXIT 2>/dev/null || true

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

#-------------------------------------------------------------------------------
# Whitelist: UTIs that should STAY with Xcode
# These are Xcode-specific project files, IDE features, and Apple-specific formats
#-------------------------------------------------------------------------------
XCODE_WHITELIST=(
    # Xcode projects and workspaces
    "com.apple.xcode.project"
    "com.apple.xcode.projectdata"
    "com.apple.dt.document.workspace"
    "com.apple.xcode.configsettings"
    "com.apple.xcode.xcfilelist"
    
    # Interface Builder / Storyboards
    "com.apple.interfacebuilder.document"
    "com.apple.interfacebuilder.document.cocoa"
    "com.apple.dt.interfacebuilder.document.storyboard"
    "com.apple.dt.interfacebuilder.document.storyboard.package"
    
    # Playgrounds
    "com.apple.dt.playground"
    "com.apple.dt.playgroundpage"
    "com.apple.swiftpm-playgrounds-project"
    
    # Swift Package Manager
    "com.apple.swiftpm"
    
    # Core Data models
    "com.apple.xcode.model"
    "com.apple.xcode.model.data"
    "com.apple.xcode.model.data-mapping"
    "com.apple.xcode.model.data-version"
    "com.apple.xcode.mom"
    
    # Asset catalogs and resources
    "com.apple.actool.catalog"
    "com.apple.actool.document"
    
    # Instruments and profiling
    "com.apple.instruments.instrdst"
    "com.apple.instruments.package-definition"
    "com.apple.instruments.trace"
    "com.apple.instruments.tracetemplate"
    "com.apple.dt.sample.txt"
    "com.apple.ariadne.artrace"
    "com.apple.gputools.gputrace"
    "com.apple.ktrace"
    "com.apple.tailspin"
    "com.apple.trace"
    
    # Archives and build products
    "com.apple.xcode.archive"
    "com.apple.xcode.dsym"
    "com.apple.xcode.plugin"
    "com.apple.xcode.plugindata"
    "com.apple.xcode.plugindata.compiled"
    "com.apple.xcode.resultbundle"
    "com.apple.xcode.buildmetrics"
    
    # Testing
    "com.apple.dt.xctestplancontenttype"
    "com.apple.dt.xctestproductscontenttype"
    "com.apple.dt.xctestruncontenttype"
    
    # Debugging
    "com.apple.dt.ide.debughierarchycontenttype"
    "com.apple.dt.ide.memorygraphdebuggercontenttype"
    "com.apple.dt.document.xccrashpoint"
    "com.apple.dt.document.xcdiskwritelog"
    "com.apple.dt.document.xcdiskwritepoint"
    "com.apple.dt.document.xcfeedbackpoint"
    "com.apple.dt.document.xchanglog"
    "com.apple.dt.document.xchangpoint"
    "com.apple.dt.document.xclaunchlog"
    "com.apple.dt.document.xclaunchpoint"
    "com.apple.dt.document.xcmetricsdata"
    "com.apple.dt.document.xcprocessorusagelog"
    "com.apple.dt.document.xcprocessorusagepoint"
    
    # StoreKit
    "com.apple.dt.storekit"
    "com.apple.dt.storekitbundle"
    
    # Provisioning and signing
    "com.apple.mobileprovision"
    "com.apple.xcode.entitlements-property-list"
    "com.apple.xcode.code-requirement-property-list"
    "com.apple.xcode.app-privacy-property-list"
    
    # Localization
    "com.apple.xcode.xcloc"
    "com.apple.xcode.xcstrings"
    "com.apple.xcode.strings-text"
    "com.apple.xcode.strings-dictionary"
    "org.oasis-open.xliff"
    
    # CoreML and CreateML
    "com.apple.coreml.mlarchive"
    "com.apple.coreml.mlmodelc"
    "com.apple.coreml.mlmodelkey"
    "com.apple.coreml.mlpackage"
    "com.apple.coreml.mlperfreport"
    "com.apple.coreml.model"
    "com.apple.createml.project"
    
    # Reality Composer / AR
    "com.apple.realitycomposerpro"
    "com.apple.arkit.referenceobject"
    "com.apple.arobject"
    "com.apple.objcap"
    
    # SceneKit / SpriteKit
    "com.apple.scenekit.particlesystem"
    "com.apple.scenekit.scene"
    "com.apple.scenekit.scene.zip"
    "com.apple.spritekit.serialized"
    
    # Documentation
    "com.apple.documentation.doccarchive"
    "com.apple.documentation.guide"
    "com.apple.documentation.tutorial"
    "com.apple.xcode.docset"
    
    # Intent definitions (Siri/Shortcuts)
    "com.apple.sirikit.intentdefinition"
    
    # Voice control
    "com.apple.voicecontrolcommands"
    "com.apple.voicecontrolvocabulary"
    
    # Firmware and device images
    "com.apple.iphone.ipsw"
    
    # App data
    "com.apple.xcode.appdata"
    
    # User settings
    "com.apple.xcode.usersettings"
    
    # Push notifications
    "com.apple.dt.document.apns"
    
    # GPU/Metal packages
    "com.apple.mps.graph.package"
    "com.apple.mtl.package"
    
    # Clips
    "com.apple.clips-source"
    
    # Icon Composer
    "com.apple.iconcomposer.icon"
    
    # LSR images (App Store)
    "com.apple.lsr-image"
    
    # GPX (keep with Xcode for location simulation)
    "com.topografix.gpx"
    
    # USD/USDZ (3D assets - usually want Xcode/Reality tools)
    "com.pixar.universal-scene-description"
    "com.pixar.universal-scene-description-mobile"
    
    # Geometry formats often used with Xcode
    "public.geometry-definition-format"
    "public.polygon-file-format"
    "public.standard-tesselated-geometry-format"
    
    # Apple internal/toolchain types (VS Code won't handle these anyway)
    "com.apple.symbol-export"
    "com.apple.text-based-dylib"
    "com.apple.xcode.apinotes"
    "com.apple.fmadapter"
    "com.apple.iig-source"
    "com.apple.tightbeam-source"
)

#-------------------------------------------------------------------------------
# Functions
#-------------------------------------------------------------------------------

print_header() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════════════════════╗"
    echo "║           Xcode to VS Code File Handler Reassignment              ║"
    echo "╚═══════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_step() {
    echo -e "${GREEN}▶${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✖${NC} $1"
}

print_success() {
    echo -e "${GREEN}✔${NC} $1"
}

is_whitelisted() {
    local uti="$1"
    for whitelisted in "${XCODE_WHITELIST[@]}"; do
        if [[ "$uti" == "$whitelisted" ]]; then
            return 0
        fi
    done
    return 1
}

check_dependencies() {
    print_step "Checking dependencies..."
    
    local missing=()
    
    # Check for Homebrew
    if ! command -v brew &> /dev/null; then
        missing+=("homebrew")
    fi
    
    # Check for swda
    if ! command -v swda &> /dev/null; then
        missing+=("swda")
    fi
    
    # Check for VS Code
    if [[ ! -d "/Applications/Visual Studio Code.app" ]]; then
        missing+=("vscode")
    fi
    
    # Check for Xcode
    if [[ ! -d "/Applications/Xcode.app" ]]; then
        print_warning "Xcode not found at /Applications/Xcode.app"
    fi
    
    if [[ ${#missing[@]} -gt 0 ]]; then
        echo ""
        print_error "Missing dependencies: ${missing[*]}"
        echo ""
        echo "Installation instructions:"
        echo ""
        
        if [[ " ${missing[*]} " =~ " homebrew " ]]; then
            echo "  Homebrew:"
            echo "    /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
            echo ""
        fi
        
        if [[ " ${missing[*]} " =~ " swda " ]]; then
            echo "  SwiftDefaultApps (swda):"
            echo "    brew install --cask swiftdefaultappsprefpane"
            echo ""
            echo "  If you get a quarantine error, run:"
            echo "    xattr -d com.apple.quarantine /usr/local/bin/swda"
            echo "  or for Apple Silicon:"
            echo "    xattr -d com.apple.quarantine /opt/homebrew/bin/swda"
            echo ""
        fi
        
        if [[ " ${missing[*]} " =~ " vscode " ]]; then
            echo "  Visual Studio Code:"
            echo "    brew install --cask visual-studio-code"
            echo ""
        fi
        
        exit 1
    fi
    
    print_success "All dependencies found"
}

register_vscode() {
    print_step "Registering VS Code with Launch Services..."
    local LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
    
    if [[ -x "$LSREGISTER" ]]; then
        "$LSREGISTER" -f "/Applications/Visual Studio Code.app" 2>/dev/null
        print_success "VS Code registered"
    else
        print_warning "Could not find lsregister, skipping registration"
    fi
}

get_xcode_utis() {
    print_step "Fetching UTIs currently handled by Xcode..." >&2
    swda getUTIs 2>/dev/null | grep -E "/Applications/Xcode\.app" | awk '{print $1}'
}

#-------------------------------------------------------------------------------
# Main
#-------------------------------------------------------------------------------

main() {
    print_header
    
    # Parse arguments
    DRY_RUN=false
    VERBOSE=false
    FORCE=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -n|--dry-run)
                DRY_RUN=true
                shift
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            -f|--force)
                FORCE=true
                shift
                ;;
            -h|--help)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  -n, --dry-run    Show what would be changed without making changes"
                echo "  -v, --verbose    Show all UTIs including whitelisted ones"
                echo "  -f, --force      Skip confirmation prompt"
                echo "  -h, --help       Show this help message"
                echo ""
                echo "This script reassigns file type handlers from Xcode to VS Code,"
                echo "while preserving Xcode as the handler for project-specific files"
                echo "like .xcodeproj, .playground, .storyboard, etc."
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done
    
    if $DRY_RUN; then
        print_warning "DRY RUN MODE - No changes will be made"
        echo ""
    fi
    
    check_dependencies
    echo ""
    
    register_vscode
    echo ""
    
    # Get all UTIs handled by Xcode
    ALL_XCODE_UTIS=("${(@f)$(get_xcode_utis)}")
    
    echo "Found ${#ALL_XCODE_UTIS[@]} UTIs handled by Xcode"
    echo ""
    
    # Separate into whitelisted and to-reassign
    REASSIGN_UTIS=()
    KEPT_UTIS=()
    
    for uti in "${ALL_XCODE_UTIS[@]}"; do
        if is_whitelisted "$uti"; then
            KEPT_UTIS+=("$uti")
        else
            REASSIGN_UTIS+=("$uti")
        fi
    done
    
    # Show summary
    print_step "Summary:"
    echo "  UTIs to reassign to VS Code: ${#REASSIGN_UTIS[@]}"
    echo "  UTIs to keep with Xcode:     ${#KEPT_UTIS[@]}"
    echo ""
    
    if $VERBOSE; then
        echo "UTIs to KEEP with Xcode:"
        for uti in "${KEPT_UTIS[@]}"; do
            echo "  [KEEP] $uti"
        done
        echo ""
    fi
    
    echo "UTIs to REASSIGN to VS Code:"
    for uti in "${REASSIGN_UTIS[@]}"; do
        echo "  [REASSIGN] $uti"
    done
    echo ""
    
    if [[ ${#REASSIGN_UTIS[@]} -eq 0 ]]; then
        print_success "No UTIs to reassign. All Xcode handlers are whitelisted."
        exit 0
    fi
    
    # Confirm unless forced or dry run
    if ! $FORCE && ! $DRY_RUN; then
        echo -n "Proceed with reassignment? (y/n) "
        read -r REPLY
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Aborted."
            exit 0
        fi
        echo ""
    fi
    
    # Perform reassignment
    print_step "Reassigning handlers..."
    
    SUCCESS_COUNT=0
    FAIL_COUNT=0
    FAILED_UTIS=()
    
    for uti in "${REASSIGN_UTIS[@]}"; do
        if $DRY_RUN; then
            echo "  [DRY RUN] Would reassign: $uti"
            ((SUCCESS_COUNT++))
        else
            # Capture both stdout and stderr
            local output
            output=$(swda setHandler --UTI "$uti" --app "/Applications/Visual Studio Code.app" 2>&1)
            
            if [[ "$output" =~ "SUCCESS" ]]; then
                echo "  ${GREEN}✔${NC} $uti"
                ((SUCCESS_COUNT++))
            else
                echo "  ${RED}✖${NC} $uti (VS Code may not support this type)"
                ((FAIL_COUNT++))
                FAILED_UTIS+=("$uti")
            fi
        fi
    done
    
    echo ""
    if $DRY_RUN; then
        print_success "Dry run complete. $SUCCESS_COUNT UTIs would be reassigned."
    else
        print_success "Done! Reassigned $SUCCESS_COUNT UTIs to VS Code."
        if [[ $FAIL_COUNT -gt 0 ]]; then
            print_warning "$FAIL_COUNT UTIs failed (VS Code doesn't declare support for these types)."
            echo ""
            echo "Failed UTIs (consider adding to whitelist if they should stay with Xcode):"
            for uti in "${FAILED_UTIS[@]}"; do
                echo "  - $uti"
            done
            echo ""
            echo "These failures are usually harmless - the UTIs will remain with their current handler."
        fi
    fi
}

main "$@"