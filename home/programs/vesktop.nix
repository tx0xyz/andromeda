# Vesktop (Discord + Vencord) with declarative settings, plugins, and native
# Material 3 theme driven by matugen (andromeda.theme.material).
{
  lib,
  osConfig,
  ...
}:
let
  hasTheme = osConfig.andromeda.theme.enable;
  polarity = osConfig.andromeda.theme.polarity;
  m3 = osConfig.andromeda.theme.material.${polarity};
  h = role: m3.${role}.hex;

  materialThemeCss = ''
    /**
     * @name Andromeda Material 3
     * @description Material Design 3 recolor generated from matugen. Stock layout, colors only.
     * @version 1.0.0
    */

    .theme-dark,
    .theme-light,
    .visual-refresh.theme-dark,
    .visual-refresh.theme-light,
    .visual-refresh .theme-dark,
    .visual-refresh .theme-light {
        /* base backgrounds — MD3 elevation: content darkest, chrome lighter */
        --background-base-low: ${h "surface"} !important;
        --chat-background: ${h "surface"} !important;
        --chat-background-default: ${h "surface"} !important;
        --background-primary: ${h "surface"} !important;
        --bg-base-primary: ${h "surface"} !important;
        --home-background: ${h "surface"} !important;

        --background-base-lower: ${h "surface_container_low"} !important;
        --background-secondary: ${h "surface_container_low"} !important;
        --bg-base-secondary: ${h "surface_container_low"} !important;
        --custom-channel-members-bg: ${h "surface_container_low"} !important;

        --background-base-lowest: ${h "surface_container"} !important;
        --app-frame-background: ${h "surface_container"} !important;
        --background-tertiary: ${h "surface_container"} !important;
        --background-secondary-alt: ${h "surface_container"} !important;
        --bg-base-tertiary: ${h "surface_container"} !important;
        --__header-bar-background: ${h "surface_container"} !important;
        --card-background-default: ${h "surface_container"} !important;

        --background-surface-high: ${h "surface_container_high"} !important;
        --bg-surface-raised: ${h "surface_container_high"} !important;
        --card-background-hover: ${h "surface_container_high"} !important;
        --card-primary-bg: ${h "surface_container_high"} !important;
        --activity-card-background: ${h "surface_container_high"} !important;

        --background-surface-higher: ${h "surface_container_high"} !important;
        --bg-surface-overlay: ${h "surface_container_high"} !important;
        --background-floating: ${h "surface_container_high"} !important;
        --background-nested-floating: ${h "surface_container_high"} !important;
        --autocomplete-bg: ${h "surface_container_high"} !important;

        --background-surface-highest: ${h "surface_container_highest"} !important;
        --modal-background: ${h "surface_container_highest"} !important;
        --modal-footer-background: ${h "surface_container_highest"} !important;
        --background-accent: ${h "surface_container_highest"} !important;
        --card-secondary-bg: ${h "surface_container_highest"} !important;
        --user-profile-overlay-background: ${h "surface_container_highest"} !important;

        --chat-border: color-mix(in srgb, ${h "outline_variant"} 50%, transparent) !important;

        /* text */
        --text-default: ${h "on_surface"} !important;
        --text-normal: ${h "on_surface"} !important;
        --text-primary: ${h "on_surface"} !important;
        --text-strong: ${h "on_surface"} !important;
        --header-primary: ${h "on_surface"} !important;
        --embed-title: ${h "on_surface"} !important;
        --interactive-active: ${h "on_surface"} !important;
        --input-text-default: ${h "on_surface"} !important;

        --text-secondary: ${h "on_surface_variant"} !important;
        --text-muted: ${h "on_surface_variant"} !important;
        --text-subtle: ${h "on_surface_variant"} !important;
        --text-tertiary: ${h "on_surface_variant"} !important;
        --chat-text-muted: ${h "on_surface_variant"} !important;
        --header-secondary: ${h "on_surface_variant"} !important;
        --header-muted: ${h "on_surface_variant"} !important;
        --text-muted-on-default: ${h "on_surface_variant"} !important;
        --text-low-contrast: ${h "on_surface_variant"} !important;

        --interactive-normal: ${h "on_surface_variant"} !important;
        --channels-default: ${h "outline"} !important;
        --channel-icon: ${h "outline"} !important;
        --icon-primary: ${h "on_surface_variant"} !important;
        --icon-secondary: ${h "on_surface_variant"} !important;
        --icon-tertiary: ${h "on_surface_variant"} !important;
        --interactive-icon-default: ${h "on_surface_variant"} !important;
        --interactive-hover: ${h "on_surface"} !important;
        --interactive-icon-hover: ${h "on_surface"} !important;
        --interactive-icon-active: ${h "on_surface"} !important;
        --interactive-text-hover: ${h "on_surface"} !important;
        --interactive-text-active: ${h "on_surface"} !important;

        --interactive-muted: ${h "outline_variant"} !important;
        --icon-muted: ${h "outline"} !important;
        --channel-text-area-placeholder: ${h "outline"} !important;
        --input-placeholder-text-default: ${h "outline"} !important;

        --text-link: ${h "primary"} !important;
        --text-brand: ${h "primary"} !important;
        --control-brand-foreground: ${h "primary"} !important;
        --control-brand-foreground-new: ${h "primary"} !important;
        --badge-text-brand: ${h "surface"} !important;

        --text-danger: ${h "error"} !important;
        --text-feedback-critical: ${h "error"} !important;
        --text-positive: #23a55a !important;
        --text-feedback-positive: #23a55a !important;
        --text-warning: #f0b232 !important;
        --text-feedback-warning: #f0b232 !important;
        --text-feedback-info: ${h "secondary"} !important;

        /* interactive state layers — translucent, MD3 opacities */
        --background-modifier-hover: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
        --background-mod-subtle: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
        --bg-mod-faint: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
        --interactive-background-hover: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;

        --background-modifier-active: color-mix(in srgb, ${h "on_surface"} 10%, transparent) !important;
        --background-mod-normal: color-mix(in srgb, ${h "on_surface"} 10%, transparent) !important;
        --interactive-background-active: color-mix(in srgb, ${h "on_surface"} 10%, transparent) !important;

        --background-modifier-selected: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;
        --background-mod-strong: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;
        --bg-mod-strong: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;
        --interactive-background-selected: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;

        --background-modifier-accent: color-mix(in srgb, ${h "on_surface"} 6%, transparent) !important;
        --background-message-hover: color-mix(in srgb, ${h "on_surface"} 4%, transparent) !important;
        --message-background-hover: color-mix(in srgb, ${h "on_surface"} 4%, transparent) !important;

        --background-message-highlight: color-mix(in srgb, ${h "tertiary"} 10%, transparent) !important;
        --background-message-highlight-hover: color-mix(in srgb, ${h "tertiary"} 14%, transparent) !important;
        --message-highlight-background-default: color-mix(in srgb, ${h "tertiary"} 10%, transparent) !important;
        --message-highlight-background-hover: color-mix(in srgb, ${h "tertiary"} 14%, transparent) !important;

        --background-mentioned: color-mix(in srgb, ${h "primary"} 10%, transparent) !important;
        --background-mentioned-hover: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;
        --message-mentioned-background-default: color-mix(in srgb, ${h "primary"} 10%, transparent) !important;
        --message-mentioned-background-hover: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;
        --mention-background: color-mix(in srgb, ${h "primary"} 15%, transparent) !important;
        --mention-foreground: ${h "primary"} !important;

        --message-reacted-background-default: color-mix(in srgb, ${h "primary"} 15%, transparent) !important;
        --message-reacted-text-default: ${h "on_surface"} !important;

        /* brand ramp */
        --brand-100: color-mix(in srgb, ${h "primary"} 12%, #ffffff) !important;
        --brand-200: color-mix(in srgb, ${h "primary"} 25%, #ffffff) !important;
        --brand-260: color-mix(in srgb, ${h "primary"} 33%, #ffffff) !important;
        --brand-300: color-mix(in srgb, ${h "primary"} 40%, #ffffff) !important;
        --brand-360: color-mix(in srgb, ${h "primary"} 55%, #ffffff) !important;
        --brand-400: color-mix(in srgb, ${h "primary"} 70%, #ffffff) !important;
        --brand-500: ${h "primary"} !important;
        --brand-560: color-mix(in srgb, ${h "primary"} 90%, #000000) !important;
        --brand-600: color-mix(in srgb, ${h "primary"} 85%, #000000) !important;
        --brand-700: color-mix(in srgb, ${h "primary"} 70%, #000000) !important;
        --brand-800: color-mix(in srgb, ${h "primary"} 55%, #000000) !important;
        --brand-900: color-mix(in srgb, ${h "primary"} 40%, #000000) !important;
        --brand-experiment: ${h "primary"} !important;
        --brand-experiment-360: ${h "primary"} !important;
        --brand-experiment-500: ${h "primary"} !important;
        --blurple-50: ${h "primary"} !important;
        --blue-500: ${h "primary"} !important;

        /* buttons and controls */
        --bg-brand: ${h "primary"} !important;
        --background-brand: ${h "primary"} !important;
        --control-primary-background-default: ${h "primary"} !important;
        --control-primary-background-hover: color-mix(in srgb, ${h "primary"} 92%, ${h "on_primary"}) !important;
        --control-primary-background-active: color-mix(in srgb, ${h "primary"} 85%, ${h "on_primary"}) !important;
        --control-primary-border-default: transparent !important;
        --control-primary-border-hover: transparent !important;
        --control-primary-text-default: ${h "on_primary"} !important;
        --control-primary-text-hover: ${h "on_primary"} !important;
        --control-primary-text-active: ${h "on_primary"} !important;
        --control-primary-icon-default: ${h "on_primary"} !important;
        --control-primary-icon-hover: ${h "on_primary"} !important;
        --control-primary-icon-active: ${h "on_primary"} !important;
        --button-filled-brand-background: ${h "primary"} !important;
        --button-filled-brand-background-hover: color-mix(in srgb, ${h "primary"} 92%, ${h "on_primary"}) !important;
        --button-filled-brand-background-active: color-mix(in srgb, ${h "primary"} 85%, ${h "on_primary"}) !important;
        --button-filled-brand-text: ${h "on_primary"} !important;

        --control-secondary-background-default: ${h "surface_container_high"} !important;
        --control-secondary-background-hover: ${h "surface_container_highest"} !important;
        --control-secondary-background-active: color-mix(in srgb, ${h "surface_container_highest"} 90%, ${h "on_surface"}) !important;
        --control-secondary-border-default: color-mix(in srgb, ${h "outline_variant"} 50%, transparent) !important;
        --control-secondary-border-hover: ${h "outline_variant"} !important;
        --control-secondary-text-default: ${h "on_surface"} !important;
        --control-secondary-text-hover: ${h "on_surface"} !important;
        --button-secondary-background: ${h "surface_container_high"} !important;
        --button-secondary-background-hover: ${h "surface_container_highest"} !important;
        --button-secondary-background-active: color-mix(in srgb, ${h "surface_container_highest"} 90%, ${h "on_surface"}) !important;
        --button-secondary-text: ${h "on_surface"} !important;
        --redesign-button-secondary-text: ${h "on_surface"} !important;

        --button-danger-background: ${h "error"} !important;
        --button-danger-background-hover: color-mix(in srgb, ${h "error"} 92%, ${h "on_error"}) !important;
        --button-danger-background-active: color-mix(in srgb, ${h "error"} 85%, ${h "on_error"}) !important;
        --button-danger-text: ${h "on_error"} !important;
        --control-critical-primary-background-default: ${h "error"} !important;
        --control-critical-primary-background-hover: color-mix(in srgb, ${h "error"} 92%, ${h "on_error"}) !important;
        --control-critical-primary-border-default: transparent !important;
        --control-critical-primary-border-hover: transparent !important;
        --control-critical-primary-text-default: ${h "on_error"} !important;
        --control-critical-primary-text-hover: ${h "on_error"} !important;
        --control-critical-secondary-background-default: color-mix(in srgb, ${h "error"} 14%, transparent) !important;
        --control-critical-secondary-background-hover: color-mix(in srgb, ${h "error"} 22%, transparent) !important;
        --control-critical-secondary-border-default: color-mix(in srgb, ${h "error"} 40%, transparent) !important;
        --control-critical-secondary-border-hover: ${h "error"} !important;
        --control-critical-secondary-text-default: ${h "error"} !important;
        --control-critical-secondary-text-hover: ${h "error"} !important;
        --control-icon-only-background-hover: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
        --control-icon-only-background-active: color-mix(in srgb, ${h "on_surface"} 12%, transparent) !important;
        --control-icon-only-border-hover: transparent !important;
        --control-icon-only-border-active: transparent !important;
        --control-icon-only-icon-default: ${h "on_surface_variant"} !important;
        --control-icon-only-icon-hover: ${h "on_surface"} !important;
        --button-outline-danger-text: ${h "error"} !important;
        --button-outline-danger-text-hover: ${h "error"} !important;
        --button-outline-danger-text-active: ${h "error"} !important;
        --button-outline-danger-border: ${h "error"} !important;
        --button-outline-danger-border-hover: ${h "error"} !important;
        --button-outline-danger-border-active: ${h "error"} !important;

        --button-positive-background: #23a55a !important;
        --button-positive-background-hover: color-mix(in srgb, #23a55a 90%, #ffffff) !important;

        --button-outline-primary-text: ${h "on_surface"} !important;
        --button-outline-primary-text-hover: ${h "on_surface"} !important;
        --button-outline-primary-text-active: ${h "on_surface"} !important;
        --button-outline-primary-background-hover: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
        --button-outline-primary-background-active: color-mix(in srgb, ${h "on_surface"} 10%, transparent) !important;
        --button-outline-brand-text: ${h "primary"} !important;
        --button-outline-brand-background-hover: color-mix(in srgb, ${h "primary"} 10%, transparent) !important;
        --button-transparent-text: ${h "on_surface"} !important;
        --button-transparent-background-hover: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
        --button-transparent-background-active: color-mix(in srgb, ${h "on_surface"} 10%, transparent) !important;

        --redesign-input-control-selected: ${h "primary"} !important;
        --focus-primary: ${h "primary"} !important;
        --__adaptive-focus-ring-color: ${h "primary"} !important;

        /* status — keep Discord semantics, theme only offline */
        --status-online: #23a55a !important;
        --status-positive: #23a55a !important;
        --status-speaking: #23a55a !important;
        --text-status-online: #23a55a !important;
        --icon-status-online: #23a55a !important;
        --status-idle: #f0b232 !important;
        --text-status-idle: #f0b232 !important;
        --icon-status-idle: #f0b232 !important;
        --status-dnd: #f13f43 !important;
        --text-status-dnd: #f13f43 !important;
        --icon-status-dnd: #f13f43 !important;
        --status-danger: #f13f43 !important;
        --status-offline: ${h "outline"} !important;
        --text-status-offline: ${h "outline"} !important;
        --icon-status-offline: ${h "outline"} !important;

        /* feedback, notices, badges */
        --background-feedback-critical: ${h "error_container"} !important;
        --background-feedback-mod-critical: color-mix(in srgb, ${h "error"} 14%, transparent) !important;
        --inlinenotice-border-critical: color-mix(in srgb, ${h "error"} 45%, transparent) !important;
        --notice-background-critical: ${h "error_container"} !important;
        --notice-text-critical: ${h "on_error_container"} !important;
        --icon-feedback-critical: ${h "error"} !important;
        --background-feedback-positive: ${h "primary_container"} !important;
        --background-feedback-mod-positive: color-mix(in srgb, ${h "primary"} 14%, transparent) !important;
        --inlinenotice-border-positive: color-mix(in srgb, ${h "primary"} 45%, transparent) !important;
        --notice-background-positive: ${h "primary_container"} !important;
        --notice-text-positive: ${h "on_primary_container"} !important;
        --background-feedback-info: ${h "secondary_container"} !important;
        --background-feedback-mod-info: color-mix(in srgb, ${h "secondary"} 14%, transparent) !important;
        --inlinenotice-border-info: color-mix(in srgb, ${h "secondary"} 45%, transparent) !important;
        --notice-background-info: ${h "secondary_container"} !important;
        --notice-text-info: ${h "on_secondary_container"} !important;
        --background-feedback-warning: ${h "tertiary_container"} !important;
        --background-feedback-mod-warning: color-mix(in srgb, ${h "tertiary"} 14%, transparent) !important;
        --inlinenotice-border-warning: color-mix(in srgb, ${h "tertiary"} 45%, transparent) !important;
        --notice-background-warning: ${h "tertiary_container"} !important;
        --notice-text-warning: ${h "on_tertiary_container"} !important;
        --badge-background-default: ${h "surface_container_highest"} !important;
        --badge-notification-background: ${h "primary"} !important;
        --background-feedback-notification: ${h "primary"} !important;
        --red-400: ${h "error"} !important;
        --red-430: ${h "error"} !important;
        --red-500: ${h "error"} !important;

        /* inputs, code, spoilers */
        --input-background-default: ${h "surface_container_highest"} !important;
        --input-background: ${h "surface_container_highest"} !important;
        --channeltextarea-background: ${h "surface_container_highest"} !important;
        --deprecated-text-input-bg: ${h "surface_container_highest"} !important;
        --input-border-default: ${h "outline_variant"} !important;
        --input-border: ${h "outline_variant"} !important;
        --deprecated-text-input-border: ${h "outline_variant"} !important;
        --background-code: ${h "surface_container"} !important;
        --spoiler-hidden-background: ${h "surface_container_highest"} !important;
        --spoiler-revealed-background: ${h "surface_container"} !important;

        /* scrollbars */
        --scrollbar-auto-thumb: ${h "outline_variant"} !important;
        --scrollbar-thin-thumb: ${h "outline_variant"} !important;
        --scrollbar-auto-scrollbar-color-thumb: ${h "outline_variant"} !important;
        --scrollbar-auto-track: transparent !important;
        --scrollbar-thin-track: transparent !important;
        --scrollbar-auto-scrollbar-color-track: transparent !important;

        /* borders */
        --border-faint: color-mix(in srgb, ${h "outline_variant"} 30%, transparent) !important;
        --border-subtle: color-mix(in srgb, ${h "outline_variant"} 50%, transparent) !important;
        --border-muted: ${h "outline_variant"} !important;
        --border-normal: ${h "outline_variant"} !important;
        --border-strong: ${h "outline"} !important;
        --border-focus: ${h "primary"} !important;
        --user-profile-border: color-mix(in srgb, ${h "outline_variant"} 50%, transparent) !important;
        --user-profile-background-hover: color-mix(in srgb, ${h "on_surface"} 8%, transparent) !important;
    }

    ::selection {
        background: color-mix(in srgb, ${h "primary"} 35%, transparent);
    }

    .theme-dark .highlight,
    .theme-light .highlight {
        background: color-mix(in srgb, ${h "primary"} 30%, transparent);
        color: inherit;
    }

    .theme-dark span[class*="unreadPill"],
    .theme-light span[class*="unreadPill"] {
        --interactive-text-active: ${h "primary"} !important;
    }

    .theme-dark div[class*="numberBadge"],
    .theme-light div[class*="numberBadge"],
    .theme-dark div[class*="newBadge"],
    .theme-light div[class*="newBadge"],
    .theme-dark div[class*="divider"] [class*="endCap"],
    .theme-light div[class*="divider"] [class*="endCap"],
    .theme-dark span[class*="botTag"],
    .theme-light span[class*="botTag"],
    .theme-dark div[class*="newMessagesBar"],
    .theme-light div[class*="newMessagesBar"],
    .theme-dark [class*="selectorButtonSelected"],
    .theme-light [class*="selectorButtonSelected"],
    .theme-dark div[class*="newTopicsBar"],
    .theme-light div[class*="newTopicsBar"],
    .theme-dark [class*="tooltipBrand"],
    .theme-light [class*="tooltipBrand"],
    .theme-dark [class*="roleCheckmark"],
    .theme-light [class*="roleCheckmark"],
    .theme-dark [class*="circleIconButton"],
    .theme-light [class*="circleIconButton"],
    .theme-dark [class*="modeButtonActive"],
    .theme-light [class*="modeButtonActive"],
    .theme-dark [class*="childWrapper"],
    .theme-light [class*="childWrapper"] {
        --white: ${h "on_primary"} !important;
        --white-500: ${h "on_primary"} !important;
    }

    .theme-dark [class*="pageControl"] [class*="activeButton"],
    .theme-light [class*="pageControl"] [class*="activeButton"] {
        color: ${h "on_primary"} !important;
        --white: ${h "on_primary"} !important;
        --white-500: ${h "on_primary"} !important;
    }
  '';
in
lib.mkIf osConfig.andromeda.profiles.desktop.enable {
  programs.vesktop = {
    enable = true;
    # Keep client UI preferences (window geometry, audio/keybind tweaks) writable across activations.
    mutableSettings = true;

    settings = {
      discordBranch = "ptb";
      hardwareAcceleration = true;
      hardwareVideoAcceleration = true;
      hardwareVideoEncoding = true;
      nativeTitleBar = true;
      staticTitle = false;
      enableMenu = false;
      enableShadow = true;
      enableRoundedCorners = true;
      enableSplashScreen = true;
      splashTheming = true;
      tray = true;
      minimizeToTray = true;
      clickTrayToShowHide = false;
      disableMinSize = false;
      disableSmoothScroll = false;
      enableTaskbarFlashing = false;
      arRPC = true;
      openLinksWithElectron = false;
      autoStartMinimized = true;
      splashPixelated = false;
      appBadge = true;
      transparencyOption = "none";
      webRTCIPHandlingPolicy = "default_public_and_private_interfaces";
    }
    // lib.optionalAttrs hasTheme {
      splashColor = "rgb(${m3.on_surface.rgb})";
      splashBackground = "rgb(${m3.surface_container.rgb})";
    };

    vencord = {
      useSystem = true;
      # Keep in-app Vencord plugin toggles and plugin UI state writable across activations.
      mutableSettings = true;

      themes = lib.optionalAttrs hasTheme {
        material = materialThemeCss;
      };

      settings = {
        autoUpdate = false;
        autoUpdateNotification = false;
        useQuickCss = true;
        enabledThemes = lib.optional hasTheme "material.css";
        notifications = {
          timeout = 5000;
          position = "bottom-right";
          useNative = "not-focused";
          logLimit = 50;
        };
        plugins = {
          AlwaysTrust = {
            enabled = true;
            domain = true;
            file = true;
          };
          BetterFolders = {
            enabled = true;
            sidebar = true;
            showFolderIcon = 1;
            keepIcons = false;
            closeAllHomeButton = false;
            closeAllFolders = false;
            forceOpen = false;
            sidebarAnim = true;
          };
          BetterGifPicker.enabled = true;
          BetterRoleDot = {
            enabled = true;
            bothStyles = false;
            copyRoleColorInProfilePopout = false;
          };
          BetterSessions = {
            enabled = true;
            backgroundCheck = false;
          };
          BetterSettings = {
            enabled = true;
            disableFade = true;
            eagerLoad = true;
            organizeMenu = true;
          };
          BetterUploadButton.enabled = true;
          BetterYouTubeEmbeds.enabled = true;
          BiggerStreamPreview.enabled = true;
          CallTimer.enabled = true;
          ClearURLs.enabled = true;
          ConsoleJanitor = {
            enabled = true;
            disableLoggers = false;
            disableSpotifyLogger = true;
            whitelistedLoggers = "GatewaySocket; Routing/Utils";
          };
          CrashHandler.enabled = true;
          FakeNitro = {
            enabled = true;
            enableEmojiBypass = true;
            emojiSize = 48;
            transformEmojis = true;
            enableStickerBypass = true;
            stickerSize = 160;
            transformStickers = true;
            transformCompoundSentence = false;
            enableStreamQualityBypass = true;
            useHyperLinks = true;
            hyperLinkText = "{{NAME}}";
            disableEmbedPermissionCheck = false;
          };
          FixSpotifyEmbeds.enabled = true;
          FixYoutubeEmbeds.enabled = true;
          FullSearchContext.enabled = true;
          KeepCurrentChannel.enabled = true;
          MemberCount = {
            enabled = true;
            memberList = true;
            toolTip = true;
            voiceActivity = true;
          };
          MutualGroupDMs.enabled = true;
          NoF1.enabled = true;
          NoMiddleClickPaste.enabled = true;
          NoTrack = {
            enabled = true;
            disableAnalytics = true;
          };
          WebKeybinds = {
            enabled = true;
            showNavigationButtons = true;
            overrideCommonKeybinds = true;
          };
          WebScreenShareFixes.enabled = true;
        };
      };
    };
  };
}
