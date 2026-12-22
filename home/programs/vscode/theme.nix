# Native Material 3 + dank16 VS Code color theme extension built at eval/build
# time from matugen (andromeda.theme.material) and DMS's `dank16` CLI, based on
# DankLinux.dms-theme with extended UI, diagnostic, bracket, and token coverage.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  dmsPkg = osConfig.programs.dank-material-shell.package;
  polarity = osConfig.andromeda.theme.polarity;
  monoFont = config.stylix.fonts.monospace.name;
  sansFont = config.stylix.fonts.sansSerif.name;

  andromedaVscodeTheme =
    pkgs.runCommand "andromeda-vscode-theme"
      {
        vscodeExtUniqueId = "andromeda.andromeda-theme";
        vscodeExtPublisher = "andromeda";
        version = "1.0.0";
        nativeBuildInputs = [
          dmsPkg
          pkgs.python3
        ];
        materialJson = builtins.toJSON osConfig.andromeda.theme.material;
        passAsFile = [ "materialJson" ];
      }
      ''
        ext_dir="$out/share/vscode/extensions/$vscodeExtUniqueId"
        mkdir -p "$ext_dir/themes"

        python3 - "$materialJsonPath" "$ext_dir" <<'PY'
        import json
        import os
        import subprocess
        import sys

        material_path, ext_dir = sys.argv[1], sys.argv[2]
        with open(material_path, "r", encoding="utf-8") as f:
            material = json.load(f)


        def run_dank16(bg, primary, light=False):
            cmd = ["dms", "dank16", "--json", "--background", bg]
            if light:
                cmd.append("--light")
            cmd.append(primary)
            env = os.environ.copy()
            env["HOME"] = "/nonexistent"
            env["XDG_CONFIG_HOME"] = "/nonexistent"
            env["XDG_CACHE_HOME"] = "/nonexistent"
            res = subprocess.run(cmd, check=True, capture_output=True, text=True, env=env)
            data = json.loads(res.stdout)
            return {k: v["hex"] for k, v in data.items()}


        def build_theme(name, theme_type, m3_raw, d16, is_dark):
            c = {k: v["hex"] for k, v in m3_raw.items()}
            btn_hover = c["primary_fixed"] if is_dark else f"{c['primary']}dd"
            link_active = c["primary_fixed"] if is_dark else c["primary"]

            return {
                "$schema": "vscode://schemas/color-theme",
                "name": name,
                "type": theme_type,
                "semanticHighlighting": True,
                "colors": {
                    # Core foreground + background hierarchy
                    "foreground": c["on_surface"],
                    "disabledForeground": c["outline"],
                    "descriptionForeground": c["on_surface_variant"],
                    "icon.foreground": c["on_surface_variant"],
                    "errorForeground": c["error"],
                    "focusBorder": c["primary"],
                    "selection.background": f"{c['primary_container']}99",
                    "widget.shadow": f"{c['background']}80",
                    "sash.hoverBorder": c["primary"],
                    # Borders + dividers
                    "panel.border": c["outline_variant"],
                    "panelTitle.activeBorder": c["primary"],
                    "sideBar.border": c["outline_variant"],
                    "editorGroup.border": c["outline_variant"],
                    "tab.border": c["outline_variant"],
                    "titleBar.border": c["outline_variant"],
                    "statusBar.border": c["outline_variant"],
                    "activityBar.border": c["outline_variant"],
                    # Title bar + command center
                    "titleBar.activeBackground": c["background"],
                    "titleBar.inactiveBackground": c["background"],
                    "titleBar.activeForeground": c["on_surface"],
                    "titleBar.inactiveForeground": c["outline"],
                    "commandCenter.background": c["surface_container_low"],
                    "commandCenter.activeBackground": c["surface_container"],
                    "commandCenter.foreground": c["on_surface_variant"],
                    "commandCenter.activeForeground": c["on_surface"],
                    "commandCenter.inactiveForeground": c["outline"],
                    "commandCenter.border": c["outline_variant"],
                    "commandCenter.inactiveBorder": c["outline_variant"],
                    "commandCenter.activeBorder": c["primary"],
                    # Menu + menubar
                    "menu.background": c["surface_container"],
                    "menu.foreground": c["on_surface"],
                    "menu.border": c["outline_variant"],
                    "menu.separatorBackground": c["outline_variant"],
                    "menu.selectionBackground": c["primary_container"],
                    "menu.selectionForeground": c["on_primary_container"],
                    "menubar.selectionBackground": c["primary_container"],
                    "menubar.selectionForeground": c["on_primary_container"],
                    # Activity bar + sidebar
                    "activityBar.background": c["background"],
                    "activityBar.activeBackground": c["background"],
                    "activityBar.foreground": c["on_surface"],
                    "activityBar.inactiveForeground": c["outline"],
                    "activityBar.activeBorder": c["primary"],
                    "activityBarBadge.background": c["primary"],
                    "activityBarBadge.foreground": c["on_primary"],
                    "sideBar.background": c["surface_container_low"],
                    "sideBar.foreground": c["on_surface"],
                    "sideBarTitle.foreground": c["on_surface"],
                    "sideBarSectionHeader.background": c["surface_container"],
                    "sideBarSectionHeader.foreground": c["on_surface"],
                    "sideBarSectionHeader.border": c["outline_variant"],
                    # Tabs + editor groups
                    "editorGroup.dropBackground": f"{c['primary_container']}33",
                    "editorGroupHeader.tabsBackground": c["background"],
                    "editorGroupHeader.noTabsBackground": c["background"],
                    "editorGroupHeader.border": c["outline_variant"],
                    "tab.activeBackground": c["surface_container_low"],
                    "tab.inactiveBackground": c["background"],
                    "tab.hoverBackground": f"{c['surface_container']}99",
                    "tab.activeForeground": c["on_surface"],
                    "tab.inactiveForeground": c["outline"],
                    "tab.activeBorderTop": c["primary"],
                    "tab.unfocusedActiveBorderTop": c["outline"],
                    "tab.activeModifiedBorder": c["tertiary"],
                    "tab.inactiveModifiedBorder": f"{c['tertiary']}80",
                    # Lists + trees
                    "list.activeSelectionBackground": c["primary"],
                    "list.activeSelectionForeground": c["on_primary"],
                    "list.activeSelectionIconForeground": c["on_primary"],
                    "list.inactiveSelectionBackground": c["surface_container"],
                    "list.inactiveSelectionForeground": c["on_surface"],
                    "list.hoverBackground": c["surface_container"],
                    "list.hoverForeground": c["on_surface"],
                    "list.focusBackground": c["surface_container_high"],
                    "list.focusForeground": c["on_surface"],
                    "list.focusOutline": c["primary"],
                    "list.highlightForeground": c["primary"],
                    "list.focusHighlightForeground": c["on_primary"],
                    "list.errorForeground": c["error"],
                    "list.warningForeground": c["tertiary"],
                    "tree.indentGuidesStroke": f"{c['outline']}55",
                    # Inputs, dropdowns, checkboxes, quick input
                    "input.background": c["surface_container_low"],
                    "input.foreground": c["on_surface"],
                    "input.border": c["outline_variant"],
                    "input.placeholderForeground": c["outline"],
                    "inputOption.activeBorder": c["primary"],
                    "inputOption.activeBackground": f"{c['primary_container']}88",
                    "inputOption.activeForeground": c["on_primary_container"],
                    "inputValidation.errorBackground": c["error_container"],
                    "inputValidation.errorForeground": c["on_error_container"],
                    "inputValidation.errorBorder": c["error"],
                    "inputValidation.warningBackground": c["tertiary_container"],
                    "inputValidation.warningForeground": c["on_tertiary_container"],
                    "inputValidation.warningBorder": c["tertiary"],
                    "inputValidation.infoBackground": c["primary_container"],
                    "inputValidation.infoForeground": c["on_primary_container"],
                    "inputValidation.infoBorder": c["primary"],
                    "dropdown.background": c["surface_container_low"],
                    "dropdown.listBackground": c["surface_container"],
                    "dropdown.foreground": c["on_surface"],
                    "dropdown.border": c["outline_variant"],
                    "checkbox.background": c["surface_container_low"],
                    "checkbox.foreground": c["on_surface"],
                    "checkbox.border": c["outline_variant"],
                    "quickInput.background": c["surface_container_low"],
                    "quickInputTitle.background": c["surface_container"],
                    "quickInput.foreground": c["on_surface"],
                    "quickInputList.focusBackground": c["primary"],
                    "quickInputList.focusForeground": c["on_primary"],
                    "quickInputList.focusIconForeground": c["on_primary"],
                    # Buttons, badges, progress
                    "button.background": c["primary"],
                    "button.foreground": c["on_primary"],
                    "button.hoverBackground": btn_hover,
                    "button.secondaryBackground": c["secondary_container"],
                    "button.secondaryForeground": c["on_secondary_container"],
                    "button.secondaryHoverBackground": f"{c['secondary_container']}cc",
                    "badge.background": c["secondary_container"],
                    "badge.foreground": c["on_secondary_container"],
                    "progressBar.background": c["primary"],
                    # Status bar
                    "statusBar.background": c["background"],
                    "statusBar.foreground": c["on_surface"],
                    "statusBar.noFolderBackground": c["background"],
                    "statusBar.noFolderForeground": c["on_surface"],
                    "statusBar.debuggingBackground": c["error"],
                    "statusBar.debuggingForeground": c["on_error"],
                    "statusBarItem.hoverBackground": c["surface_container_low"],
                    "statusBarItem.activeBackground": c["surface_container"],
                    "statusBarItem.remoteBackground": c["primary_container"],
                    "statusBarItem.remoteForeground": c["on_primary_container"],
                    "statusBarItem.errorBackground": c["error_container"],
                    "statusBarItem.errorForeground": c["on_error_container"],
                    "statusBarItem.warningBackground": c["tertiary_container"],
                    "statusBarItem.warningForeground": c["on_tertiary_container"],
                    # Panel, notifications, breadcrumbs
                    "panel.background": c["surface_container_low"],
                    "panelTitle.activeForeground": c["on_surface"],
                    "panelTitle.inactiveForeground": c["outline"],
                    "notificationCenterHeader.background": c["surface_container"],
                    "notificationCenterHeader.foreground": c["on_surface"],
                    "notificationCenter.border": c["outline_variant"],
                    "notifications.background": c["surface_container_low"],
                    "notifications.foreground": c["on_surface"],
                    "notifications.border": c["outline_variant"],
                    "notificationsErrorIcon.foreground": c["error"],
                    "notificationsWarningIcon.foreground": c["tertiary"],
                    "notificationsInfoIcon.foreground": c["primary"],
                    "breadcrumb.background": c["background"],
                    "breadcrumb.foreground": c["outline"],
                    "breadcrumb.focusForeground": c["on_surface"],
                    "breadcrumb.activeSelectionForeground": c["primary"],
                    "breadcrumbPicker.background": c["surface_container"],
                    # Editor highlights, find, guides, brackets, gutter, diagnostics, inlay hints, sticky scroll
                    "editor.background": c["background"],
                    "editor.foreground": c["on_surface"],
                    "editorLineNumber.foreground": c["outline"],
                    "editorLineNumber.activeForeground": c["primary"],
                    "editorCursor.foreground": c["primary"],
                    "editor.lineHighlightBackground": f"{c['surface_container']}66",
                    "editor.lineHighlightBorder": f"{c['outline_variant']}22",
                    "editor.selectionBackground": f"{c['primary_container']}99",
                    "editor.inactiveSelectionBackground": f"{c['primary_container']}44",
                    "editor.selectionHighlightBackground": f"{c['primary_container']}44",
                    "editor.wordHighlightBackground": f"{c['secondary']}26",
                    "editor.wordHighlightStrongBackground": f"{c['tertiary']}30",
                    "editor.findMatchBackground": f"{c['primary']}44",
                    "editor.findMatchBorder": c["primary"],
                    "editor.findMatchHighlightBackground": f"{c['secondary']}2e",
                    "editor.findRangeHighlightBackground": f"{c['surface_container']}55",
                    "editorWhitespace.foreground": f"{c['outline']}55",
                    "editorIndentGuide.background1": f"{c['outline_variant']}88",
                    "editorIndentGuide.activeBackground1": f"{c['primary']}99",
                    "editorRuler.foreground": f"{c['outline_variant']}88",
                    "editorBracketMatch.background": f"{c['primary_container']}55",
                    "editorBracketMatch.border": c["primary"],
                    "editorBracketHighlight.foreground1": d16["color4"],
                    "editorBracketHighlight.foreground2": d16["color11"],
                    "editorBracketHighlight.foreground3": d16["color2"],
                    "editorBracketHighlight.foreground4": d16["color13"],
                    "editorBracketHighlight.foreground5": d16["color9"],
                    "editorBracketHighlight.foreground6": d16["color14"],
                    "editorBracketHighlight.unexpectedBracket.foreground": c["error"],
                    "editorGutter.background": c["background"],
                    "editorGutter.addedBackground": f"{d16['color2']}cc",
                    "editorGutter.modifiedBackground": f"{c['primary']}cc",
                    "editorGutter.deletedBackground": f"{c['error']}cc",
                    "editorError.foreground": c["error"],
                    "editorWarning.foreground": d16["color3"],
                    "editorInfo.foreground": c["primary"],
                    "editorHint.foreground": c["secondary"],
                    "editorInlayHint.background": f"{c['surface_container']}cc",
                    "editorInlayHint.typeBackground": f"{c['surface_container']}cc",
                    "editorInlayHint.foreground": c["on_surface_variant"],
                    "editorInlayHint.typeForeground": c["on_surface_variant"],
                    "editorCodeLens.foreground": c["outline"],
                    "editorOverviewRuler.border": c["outline_variant"],
                    "editorOverviewRuler.errorForeground": f"{c['error']}aa",
                    "editorOverviewRuler.warningForeground": f"{d16['color3']}aa",
                    "editorOverviewRuler.infoForeground": f"{c['primary']}88",
                    "editorStickyScroll.background": c["background"],
                    "editorStickyScrollHover.background": c["surface_container_low"],
                    "editorStickyScroll.border": c["outline_variant"],
                    # Diff + git
                    "diffEditor.insertedTextBackground": f"{d16['color2']}1f",
                    "diffEditor.insertedLineBackground": f"{d16['color2']}14",
                    "diffEditor.removedTextBackground": f"{c['error']}24",
                    "diffEditor.removedLineBackground": f"{c['error']}16",
                    "diffEditor.diagonalFill": f"{c['outline_variant']}66",
                    "gitDecoration.modifiedResourceForeground": c["primary"],
                    "gitDecoration.stageModifiedResourceForeground": c["primary"],
                    "gitDecoration.addedResourceForeground": d16["color2"],
                    "gitDecoration.untrackedResourceForeground": d16["color2"],
                    "gitDecoration.deletedResourceForeground": c["error"],
                    "gitDecoration.stageDeletedResourceForeground": c["error"],
                    "gitDecoration.ignoredResourceForeground": c["outline"],
                    "gitDecoration.conflictingResourceForeground": d16["color3"],
                    "gitDecoration.submoduleResourceForeground": c["tertiary"],
                    # Widgets, hover, suggest, peek, debug
                    "editorWidget.background": c["surface_container"],
                    "editorWidget.border": c["outline_variant"],
                    "editorHoverWidget.background": c["surface_container_high"],
                    "editorHoverWidget.border": c["outline_variant"],
                    "editorSuggestWidget.background": c["surface_container"],
                    "editorSuggestWidget.foreground": c["on_surface"],
                    "editorSuggestWidget.border": c["outline_variant"],
                    "editorSuggestWidget.selectedBackground": c["primary"],
                    "editorSuggestWidget.selectedForeground": c["on_primary"],
                    "editorSuggestWidget.highlightForeground": c["primary"],
                    "editorSuggestWidget.focusHighlightForeground": c["on_primary"],
                    "peekView.border": c["primary"],
                    "peekViewEditor.background": c["surface_container_low"],
                    "peekViewEditor.matchHighlightBackground": f"{c['primary_container']}88",
                    "peekViewResult.background": c["surface_container"],
                    "peekViewResult.matchHighlightBackground": f"{c['primary_container']}88",
                    "peekViewResult.selectionBackground": c["primary"],
                    "peekViewResult.selectionForeground": c["on_primary"],
                    "peekViewTitle.background": c["surface_container_high"],
                    "debugToolBar.background": c["surface_container"],
                    "debugExceptionWidget.background": c["surface_container"],
                    "debugExceptionWidget.border": c["error"],
                    "debugIcon.breakpointForeground": c["error"],
                    "debugIcon.stopForeground": c["error"],
                    "debugIcon.startForeground": d16["color2"],
                    "debugIcon.restartForeground": d16["color2"],
                    "debugIcon.continueForeground": d16["color2"],
                    "debugIcon.pauseForeground": d16["color3"],
                    "debugIcon.stepOverForeground": c["primary"],
                    "debugIcon.stepIntoForeground": c["primary"],
                    "debugIcon.stepOutForeground": c["primary"],
                    # Scrollbar + links + prose blocks
                    "scrollbarSlider.background": f"{c['on_surface_variant']}40",
                    "scrollbarSlider.hoverBackground": f"{c['on_surface_variant']}70",
                    "scrollbarSlider.activeBackground": f"{c['on_surface_variant']}a0",
                    "textLink.foreground": c["primary"],
                    "textLink.activeForeground": link_active,
                    "textBlockQuote.background": c["surface_container_low"],
                    "textBlockQuote.border": c["primary"],
                    "textCodeBlock.background": c["surface_container_low"],
                    # Terminal (dank16)
                    "terminal.background": c["background"],
                    "terminal.foreground": c["on_surface"],
                    "terminal.selectionBackground": f"{c['primary_container']}99",
                    "terminalCursor.foreground": c["primary"],
                    "terminal.ansiBlack": d16["color0"],
                    "terminal.ansiRed": d16["color1"],
                    "terminal.ansiGreen": d16["color2"],
                    "terminal.ansiYellow": d16["color3"],
                    "terminal.ansiBlue": d16["color4"],
                    "terminal.ansiMagenta": d16["color5"],
                    "terminal.ansiCyan": d16["color6"],
                    "terminal.ansiWhite": d16["color7"],
                    "terminal.ansiBrightBlack": d16["color8"],
                    "terminal.ansiBrightRed": d16["color9"],
                    "terminal.ansiBrightGreen": d16["color10"],
                    "terminal.ansiBrightYellow": d16["color11"],
                    "terminal.ansiBrightBlue": d16["color12"],
                    "terminal.ansiBrightMagenta": d16["color13"],
                    "terminal.ansiBrightCyan": d16["color14"],
                    "terminal.ansiBrightWhite": d16["color15"],
                },
                "tokenColors": [
                    {
                        "name": "Comments",
                        "scope": ["comment", "punctuation.definition.comment", "string.comment"],
                        "settings": {"foreground": c["outline"], "fontStyle": "italic"},
                    },
                    {
                        "name": "Keywords and storage",
                        "scope": [
                            "keyword",
                            "keyword.control",
                            "punctuation.definition.keyword",
                            "storage",
                            "storage.type",
                            "storage.modifier",
                        ],
                        "settings": {"foreground": d16["color4"]},
                    },
                    {
                        "name": "Operators",
                        "scope": ["keyword.operator"],
                        "settings": {"foreground": c["on_surface_variant"]},
                    },
                    {
                        "name": "Strings",
                        "scope": ["string", "string punctuation.section.embedded source"],
                        "settings": {"foreground": d16["color2"]},
                    },
                    {
                        "name": "Escapes and regular expressions",
                        "scope": ["constant.character.escape", "string.regexp"],
                        "settings": {"foreground": d16["color9"]},
                    },
                    {
                        "name": "Constants and numbers",
                        "scope": [
                            "constant",
                            "constant.numeric",
                            "constant.language",
                            "constant.other",
                            "constant.character",
                        ],
                        "settings": {"foreground": d16["color12"]},
                    },
                    {
                        "name": "Variables and parameters",
                        "scope": [
                            "variable",
                            "variable.other",
                            "variable.parameter",
                            "variable.parameter.function",
                        ],
                        "settings": {"foreground": c["on_surface"]},
                    },
                    {
                        "name": "Language builtins",
                        "scope": ["variable.language", "support.variable", "support.constant"],
                        "settings": {"foreground": d16["color9"]},
                    },
                    {
                        "name": "Functions and methods",
                        "scope": ["entity.name.function", "support.function"],
                        "settings": {"foreground": d16["color13"]},
                    },
                    {
                        "name": "Types, classes, structs, interfaces",
                        "scope": [
                            "entity.name.type",
                            "entity.name.class",
                            "entity.name.struct",
                            "support.type",
                            "support.class",
                        ],
                        "settings": {"foreground": d16["color11"]},
                    },
                    {
                        "name": "Properties and members",
                        "scope": [
                            "variable.other.property",
                            "variable.other.member",
                            "meta.property.object",
                        ],
                        "settings": {"foreground": c["secondary"]},
                    },
                    {
                        "name": "Namespaces",
                        "scope": ["entity.name.namespace", "entity.name.type.namespace"],
                        "settings": {"foreground": c["on_surface"]},
                    },
                    {
                        "name": "Config keys (JSON, YAML, TOML, JS object keys)",
                        "scope": [
                            "meta.object-literal.key",
                            "support.type.property-name.json",
                            "entity.name.tag.yaml",
                            "punctuation.definition.block.sequence.item.yaml",
                            "punctuation.separator.key-value.mapping.yaml",
                            "entity.name.tag.toml",
                            "support.type.property-name.toml",
                        ],
                        "settings": {"foreground": c["on_surface"]},
                    },
                    {
                        "name": "YAML strings",
                        "scope": ["source.yaml string.unquoted", "source.yaml string.quoted"],
                        "settings": {"foreground": d16["color3"]},
                    },
                    {
                        "name": "TOML strings",
                        "scope": [
                            "string.quoted.single.basic.line.toml",
                            "string.quoted.double.basic.line.toml",
                        ],
                        "settings": {"foreground": d16["color2"]},
                    },
                    {
                        "name": "YAML and TOML booleans, null, numbers",
                        "scope": [
                            "constant.language.boolean.yaml",
                            "constant.language.null.yaml",
                            "constant.language.boolean.toml",
                            "constant.numeric.toml",
                        ],
                        "settings": {"foreground": d16["color12"]},
                    },
                    {
                        "name": "Markup tags",
                        "scope": ["entity.name.tag"],
                        "settings": {"foreground": d16["color1"]},
                    },
                    {
                        "name": "Markup attributes",
                        "scope": ["entity.other.attribute-name"],
                        "settings": {"foreground": d16["color11"]},
                    },
                    {
                        "name": "Punctuation",
                        "scope": ["punctuation"],
                        "settings": {"foreground": c["on_surface_variant"]},
                    },
                    {
                        "name": "Invalid",
                        "scope": ["invalid"],
                        "settings": {"foreground": c["error"]},
                    },
                    {
                        "name": "Invalid deprecated",
                        "scope": ["invalid.deprecated"],
                        "settings": {"foreground": c["outline"], "fontStyle": "strikethrough"},
                    },
                    {
                        "name": "Markdown headings",
                        "scope": ["markup.heading", "markup.heading entity.name"],
                        "settings": {"foreground": c["primary"], "fontStyle": "bold"},
                    },
                    {
                        "name": "Markdown bold",
                        "scope": ["markup.bold"],
                        "settings": {"foreground": c["tertiary"], "fontStyle": "bold"},
                    },
                    {
                        "name": "Markdown italic",
                        "scope": ["markup.italic"],
                        "settings": {"foreground": c["primary"], "fontStyle": "italic"},
                    },
                    {
                        "name": "Markdown underline",
                        "scope": ["markup.underline"],
                        "settings": {"fontStyle": "underline"},
                    },
                    {
                        "name": "Markdown quotes",
                        "scope": ["markup.quote"],
                        "settings": {"foreground": c["outline"], "fontStyle": "italic"},
                    },
                    {
                        "name": "Markdown lists",
                        "scope": ["markup.list"],
                        "settings": {"foreground": c["on_surface"]},
                    },
                    {
                        "name": "Markdown inline and raw code",
                        "scope": ["markup.raw", "markup.inline.raw"],
                        "settings": {"foreground": d16["color4"]},
                    },
                    {
                        "name": "Markdown links",
                        "scope": [
                            "string.other.link.title.markdown",
                            "markup.underline.link",
                        ],
                        "settings": {"foreground": c["primary"]},
                    },
                ],
                "semanticTokenColors": {
                    "variable": {"foreground": c["on_surface"]},
                    "variable.readonly": {"foreground": d16["color12"]},
                    "parameter": {"foreground": c["on_surface"]},
                    "property": {"foreground": c["secondary"]},
                    "function": {"foreground": d16["color13"]},
                    "method": {"foreground": d16["color13"]},
                    "type": {"foreground": d16["color11"]},
                    "class": {"foreground": d16["color11"]},
                    "struct": {"foreground": d16["color11"]},
                    "interface": {"foreground": d16["color11"]},
                    "enum": {"foreground": d16["color11"]},
                    "typeParameter": {"foreground": d16["color11"]},
                    "enumMember": {"foreground": d16["color12"]},
                    "namespace": {"foreground": c["on_surface"]},
                    "string": {"foreground": d16["color2"]},
                    "number": {"foreground": d16["color12"]},
                    "keyword": {"foreground": d16["color4"]},
                    "comment": {"foreground": c["outline"], "fontStyle": "italic"},
                    "operator": {"foreground": c["on_surface_variant"]},
                    "macro": {"foreground": d16["color9"]},
                    "decorator": {"foreground": d16["color9"]},
                },
            }


        dark_m3 = material["dark"]
        light_m3 = material["light"]
        dark_d16 = run_dank16(dark_m3["background"]["hex"], dark_m3["primary"]["hex"], light=False)
        light_d16 = run_dank16(light_m3["background"]["hex"], light_m3["primary"]["hex"], light=True)

        dark_theme = build_theme("Andromeda Dark", "dark", dark_m3, dark_d16, is_dark=True)
        light_theme = build_theme("Andromeda Light", "light", light_m3, light_d16, is_dark=False)

        with open(os.path.join(ext_dir, "themes", "andromeda-dark.json"), "w", encoding="utf-8") as f:
            json.dump(dark_theme, f, indent=2)

        with open(os.path.join(ext_dir, "themes", "andromeda-light.json"), "w", encoding="utf-8") as f:
            json.dump(light_theme, f, indent=2)

        pkg_json = {
            "name": "andromeda-theme",
            "displayName": "Andromeda Material 3 Theme",
            "description": "Dynamic Material 3 and dank16 VS Code theme generated by Andromeda (based on DMS)",
            "publisher": "andromeda",
            "version": "1.0.0",
            "engines": {"vscode": "^1.70.0"},
            "categories": ["Themes"],
            "contributes": {
                "themes": [
                    {
                        "label": "Andromeda Dark",
                        "uiTheme": "vs-dark",
                        "path": "./themes/andromeda-dark.json",
                    },
                    {
                        "label": "Andromeda Light",
                        "uiTheme": "vs",
                        "path": "./themes/andromeda-light.json",
                    },
                ]
            },
        }

        with open(os.path.join(ext_dir, "package.json"), "w", encoding="utf-8") as f:
            json.dump(pkg_json, f, indent=2)
        PY
      '';
in
lib.mkIf (osConfig.andromeda.profiles.desktop.enable && osConfig.andromeda.theme.enable) {
  programs.vscode.profiles.default = {
    extensions = [ andromedaVscodeTheme ];

    userSettings = {
      "workbench.colorTheme" = if polarity == "light" then "Andromeda Light" else "Andromeda Dark";
      "editor.fontFamily" = monoFont;
      "editor.inlayHints.fontFamily" = monoFont;
      "editor.inlineSuggest.fontFamily" = monoFont;
      "terminal.integrated.fontFamily" = monoFont;
      "scm.inputFontFamily" = monoFont;
      "debug.console.fontFamily" = monoFont;
      "chat.editor.fontFamily" = monoFont;
      "markdown.preview.fontFamily" = sansFont;
      "chat.fontFamily" = sansFont;
      "notebook.markup.fontFamily" = sansFont;
    };
  };
}
