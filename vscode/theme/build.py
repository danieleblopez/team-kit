#!/usr/bin/env python3
"""Packs this folder into a .vsix that VS Code can install.

Usage: build.py <output directory>   -> prints the path of the .vsix

A .vsix is a zip with the extension under `extension/` plus two manifest files.
Building it here avoids needing Node and `vsce` on the host for a theme.
"""
import json
import os
import sys
import zipfile

HERE = os.path.dirname(os.path.realpath(__file__))

MANIFEST = """<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Language="en-US" Id="{name}" Version="{version}" Publisher="{publisher}"/>
    <DisplayName>{displayName}</DisplayName>
    <Description xml:space="preserve">{description}</Description>
    <Categories>Themes</Categories>
    <Properties><Property Id="Microsoft.VisualStudio.Code.Engine" Value="{engine}"/></Properties>
  </Metadata>
  <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
  <Dependencies/>
  <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets>
</PackageManifest>
"""

CONTENT_TYPES = (
    '<?xml version="1.0" encoding="utf-8"?>'
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension=".json" ContentType="application/json"/>'
    '<Default Extension=".vsixmanifest" ContentType="text/xml"/>'
    "</Types>"
)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    out_dir = sys.argv[1]
    os.makedirs(out_dir, exist_ok=True)

    with open(os.path.join(HERE, "package.json"), encoding="utf-8") as f:
        pkg = json.load(f)
    # Fail here, not inside VS Code, if a theme file is not valid JSON.
    theme_paths = [t["path"] for t in pkg["contributes"]["themes"]]
    for path in theme_paths:
        with open(os.path.join(HERE, path), encoding="utf-8") as f:
            json.load(f)

    vsix = os.path.join(out_dir, f"{pkg['name']}-{pkg['version']}.vsix")
    with zipfile.ZipFile(vsix, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", CONTENT_TYPES)
        z.writestr("extension.vsixmanifest", MANIFEST.format(engine=pkg["engines"]["vscode"], **pkg))
        z.write(os.path.join(HERE, "package.json"), "extension/package.json")
        for path in theme_paths:
            z.write(os.path.join(HERE, path), os.path.join("extension", os.path.normpath(path)))
    print(vsix)


if __name__ == "__main__":
    main()
