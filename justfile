export MISE_MINIMUM_RELEASE_AGE := "7d"
export MISE_MINIMUM_RELEASE_AGE_EXCLUDES := "npm:@openai/codex,npm:@anthropic-ai/claude-code"

# List all available brew-related recipes
default:
    @just --list --unsorted

# Dump current Homebrew packages to Brewfile with descriptions
dump:
    brew bundle dump --force --no-cargo
    sed -i '' 's/, args: { appdir: "\/Applications" }//' Brewfile

# Install all dependencies from Brewfile
install:
    brew bundle install

# Clean up outdated downloads and remove old versions
cleanup:
    brew cleanup

# Update Homebrew and upgrade all packages
upgrade:
    brew update --quiet
    brew outdated
    -brew upgrade --quiet --yes
    @# Gatekeeper blocks the unnotarized binary the gcloud-cli cask ships
    xattr -dr com.apple.quarantine "$(brew --prefix)/share/google-cloud-sdk/bin/gcloud-crc32c"
    brew cleanup --quiet
    uv tool upgrade --all
    mise list --global | awk '$NF ~ /^[0-9]/ {print $1}' | xargs -I{} mise upgrade --bump {}

# Show outdated packages
outdated:
    brew outdated

# pre-commit run just-fmt --all-files
format:
    pre-commit run just-fmt --all-files
