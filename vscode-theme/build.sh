#!/bin/bash
# packs this folder into neo-brutal.vsix (just a zip in vs codes layout) then installs it
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
ver=$(jq -r .version "$src/package.json")
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
mkdir "$tmp/extension"
cp -r "$src/package.json" "$src/themes" "$tmp/extension/"
cat > "$tmp/extension.vsixmanifest" <<XML
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Language="en-US" Id="neo-brutal" Version="$ver" Publisher="tristynhunt"/>
    <DisplayName>Neo Brutal</DisplayName>
    <Description xml:space="preserve">Cream, ink and pastel neo-brutalist theme</Description>
    <Categories>Themes</Categories>
    <Properties><Property Id="Microsoft.VisualStudio.Code.Engine" Value="^1.70.0"/></Properties>
  </Metadata>
  <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
  <Dependencies/>
  <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets>
</PackageManifest>
XML
cat > "$tmp/[Content_Types].xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/><Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>
XML
(cd "$tmp" && bsdtar --format zip -cf "$tmp/neo-brutal.vsix" '[Content_Types].xml' extension.vsixmanifest extension)
code --install-extension "$tmp/neo-brutal.vsix" --force
