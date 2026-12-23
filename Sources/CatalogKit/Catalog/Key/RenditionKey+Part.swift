extension RenditionKey {

    /// Which piece of an element a rendition draws: a scroller's thumb, a window's titlebar.
    ///
    /// Parts share one global numbering across every element, so a value only reads sensibly beside the element that owns it.
    /// Ordinals are CoreUI's own `kCoreTheme*ID` part numbering.
    public enum Part: UInt16, AttributeEnum {
        case basicPart = 0
        case titlebarControls = 1
        case showHideButton = 2
        case boxPrimary = 3
        case boxSecondary = 4
        case boxMetal = 5
        case boxWell = 6
        case menuGlyphs = 7
        case corner = 8
        case thumb = 10
        case slot = 9
        case noArrow = 11
        case singleArrow = 12
        case doubleArrowMinEnd = 13
        case doubleArrowMaxEnd = 14
        case divider = 15
        case splitViewGrabber = 160
        case tabViewPrimaryTab = 16
        case tabViewSecondaryTab = 17
        case tabViewRod = 18
        case tabViewLargeRod = 19
        case tabViewSmallRod = 20
        case tabViewMiniRod = 21
        case tabViewPane = 22
        case primaryListHeader = 23
        case secondaryListHeader = 24
        case listHeaderGlyphs = 25
        case titlebar = 26
        case windowButtons = 27
        case resizeControl = 28
        case doubleArrow = 29
        case toolbarIcons = 30
        case toolbarSpacerIcons = 31
        case progressBackground = 32
        case progressBarDeterminate = 33
        case progressBarIndeterminate = 34
        case sliderTrack = 35
        case sliderKnob = 36
        case sliderTick = 37
        case thumbnailBezel = 38
        case colorSwatchBezel = 39
        case roundBezel = 40
        case squareBezel = 41
        case vectorArtworkImage = 42
        case standardCursors = 43
        case timelineStream = 44
        case timelineClip = 45
        case timelineSelectedClip = 46
        case timelineLockOverlay = 47
        case timelineLockedGlyph = 49
        case playHead = 50
        case timelineTrackSizeButton = 51
        case timeCodeIcon = 52
        case glassRoundButton = 53
        case glassVisibilityButton = 54
        case tabButtonSingleton = 55
        case tabButtonMatrix = 56
        case sampleGlyphsTabButtons = 57
        case sampleGlyphsSingleTabButton = 58
        case vectorGlyph = 59
        case modelPart = 60
        case largeTextBezel = 61
        case displayTextBezel = 62
        case dimple = 66
        case slideOutBezel = 63
        case drawerAffordance = 65
        case disclosureTriangle = 67
        case disclosureKnob = 68
        case disclosureGlyph = 69
        case typeAlignGlyph = 70
        case typeLeadingGlyph = 71
        case fontPanelGlyphs = 72
        case preferences = 73
        case noteGlyph = 74
        case previewBezel = 75
        case glassHelpButton = 76
        case columnResizer = 77
        case searchButton = 78
        case cancelButton = 79
        case snapBackButton = 80
        case arrows = 81
        case scopeButton = 82
        case previewButton = 83
        case windowTexture = 84
        case windowTextureGradient = 85
        case windowRoundCorner = 86
        case unifiedWindowFill = 87
        case menuBar = 88
        case appleMenu = 89
        case boxMatteWell = 90
        case transientColorPickerImage = 91
        case transientColorPickerImageGrayscale = 92
        case transientColorWellButtonLeftPart = 93
        case transientColorWellButtonSeparator = 94
        case transientColorWellButtonRightPart = 95
        case transientColorWellButtonLeftPartLg = 96
        case transientColorWellButtonSeparatorLg = 97
        case transientColorWellButtonRightPartLg = 98
        case caret = 99
        case scrubbingArrows = 100
        case commandIcons = 101
        case commandKeyCap = 102
        case commandInfo = 103
        case pathControlDivider = 104
        case pathControlNavBar = 105
        case boxRaised = 106
        case boxInset = 107
        case commandsSearchFocus = 108
        case commandsSearchOverlay = 109
        case tableViewChevron = 112
        case zoomSmallGlyph = 113
        case zoomLargeGlyph = 114
        case commandKeyCapPatch = 115
        case navigateBackward = 116
        case navigateForward = 117
        case groupWell = 119
        case tableViewScrubbingArrows = 120
        case progressSpinning = 121
        case labelBulletRound = 122
        case labelSelectorRound = 123
        case labelBulletSquare = 124
        case labelSelectorSquare = 125
        case disclosureTriangleSidebar = 126
        case packedContentsNames = 127
        case transientColorPickerSwatchBackground = 128
        case segmentedControlSeparator = 129
        case colorLabelPatterns = 130
        case megaTrackballPuck = 131
        case megaTrackballGlyphs = 132
        case megaTrackballBaseGradient = 133
        case megaTrackballHueRing = 134
        case megaTrackballBaseShadowMask = 135
        case megaTrackballCenter = 136
        case zoomUnifiedGlyph = 137
        case segmentedControlBezel = 138
        case browserBranch = 139
        case paneCapLoweredMenuIndicatorPart = 140
        case paneCapCenteredMenuIndicatorPart = 141
        case paneCapPopUpMenuIndicatorPart = 142
        case closeButtonGlyph = 143
        case contentTabViewTab = 144
        case contentTabViewMenuChevron = 145
        case contentViewMenuGrabber = 146
        case contentViewMenuButtonGlyph = 147
        case contentViewMenuThumbnailHighlight = 148
        case navPushButtonPart = 149
        case toolbarSelectionIndicator = 153
        case paneCapFooter = 172
        case paneCapHeader = 171
        case windowOverlayPattern = 175
        case windowBackgroundImage = 176
        case windowBottomGradient = 177
        case imageEffect = 178
        case textEffect = 179
        case menuSeparator = 180
        case artworkImage = 181
        case windowTitlebarSeparator = 182
        case menuPart = 183
        case menuItemPart = 184
        case namedEffect = 185
        case expandedThumb = 186
        case tokenFieldTokenBackground = 187
        case progressBarDeterminateComplete = 188
        case progressBarDeterminateShadow = 189
        case progressSpinningDeterminate = 190
        case popoverBackground = 191
        case popoverAreaOfInterest = 192
        case sourceListBackground = 193
        case sourceListSelection = 194
        case sourceListMenuHighlight = 195
        case windowBottomBarSeparator = 196
        case popUpArrowButton = 197
        case popUpArrowsOnly = 198
        case listHeaderGlyphsPlusBackground = 199
        case animationPart = 200
        case popUpArrowsSubpart = 201
        case popUpEndcapSubpart = 202
        case dockBadgeBackground = 203
        case groupHeader = 204
        case sliderBackground = 205
        case recognitionGroup = 206
        case recognitionObject = 207
        case flattenedImage = 208
        case radiosityImage = 209
        case fill = 210
        case outerStroke = 211
        case innerStroke = 212
        case rangeSelectorNoHandle = 213
        case rangeSelectorSingleHandle = 214
        case rangeSelectorDualHandle = 215
        case rangeSelectorMonoHandle = 216
        case colorPart = 217
        case multisizeImageSetPart = 218
        case modelAssetPart = 219
        case multisizeImagePart = 220
        case levelIndicatorFill = 221
        case levelIndicatorMask = 222
        case levelIndicatorOutline = 223
        case levelIndicatorRelevancyBackground = 224
        case levelIndicatorTickMarkMajor = 225
        case levelIndicatorTickMarkMinor = 226
        case mask = 227
        case borderPart = 228
        case rightPart = 229
        case leftPart = 230
        case textStylePart = 231
        case modelMesh = 232
        case modelSubMesh = 233
        case knobPart = 234
        case labelPart = 235
        case progressSpinningDeterminateTrack = 236
        case shadowPart = 237
        case sidebarPart = 238
        case tintablePart = 239
        case tintableDefaultPart = 240
        case alternatePart = 241
        case tabViewPaneForm = 242
        case sharingSessionHostRecordingButtonPart = 243
        case sharingSessionRecipientRecordingIndicatorPart = 244
        case iconLayerStack = 245
        case iconLayerStackGroup = 246
        case namedGradientPart = 247

        /// Obsolete, kept so historical keys round-trip.
        case obsolete_timelineMarker = 48
        case obsolete_controlDrawer = 64
        case obsolete_ruleEditorAddSearchButton = 110
        case obsolete_ruleEditorCancelSearchButton = 111
        case obsolete_ruleEditorAddCompoundButton = 118

        public var description: String {
            switch self {
                case .basicPart: return "Basic"
                case .titlebarControls: return "Title Bar: Controls"
                case .showHideButton: return "Button: Show/Hide"
                case .boxPrimary: return "Box: Primary"
                case .boxSecondary: return "Box: Secondary"
                case .boxMetal: return "Box: Metal"
                case .boxWell: return "Box: Well"
                case .menuGlyphs: return "Menu: Glyphs"
                case .corner: return "Scroller: Corner"
                case .thumb: return "Scroller / Zoom / Split View: Thumb"
                case .slot: return "Scroller: Slot"
                case .noArrow: return "Arrow: None (Scroller)"
                case .singleArrow: return "Arrow: Single (Scroller / Toolbar)"
                case .doubleArrowMinEnd: return "Arrow: Double Min End (Scroller)"
                case .doubleArrowMaxEnd: return "Arrow: Double Max End (Scroller)"
                case .divider: return "Split View: Divider"
                case .splitViewGrabber: return "Split View: Grabber"
                case .tabViewPrimaryTab: return "Tab View: Tab Primary"
                case .tabViewSecondaryTab: return "Tab View: Tab Secondary"
                case .tabViewRod: return "Tab View: Rod"
                case .tabViewLargeRod: return "Tab View: Rod Large"
                case .tabViewSmallRod: return "Tab View: Rod Small"
                case .tabViewMiniRod: return "Tab View: Rod Mini"
                case .tabViewPane: return "Tab View: Pane"
                case .primaryListHeader: return "List Header: Primary (Table View)"
                case .secondaryListHeader: return "List Header: Secondary (Table View)"
                case .listHeaderGlyphs: return "List Header: Glyphs (Table View)"
                case .titlebar: return "Window: Title Bar"
                case .windowButtons: return "Window: Buttons"
                case .resizeControl: return "Window: Resize Control"
                case .doubleArrow: return "Arrow: Double (Toolbar)"
                case .toolbarIcons: return "Toolbar: Icons"
                case .toolbarSpacerIcons: return "Toolbar: Spacer Icons"
                case .progressBackground: return "Progress Bar: Background"
                case .progressBarDeterminate: return "Progress Bar: Determinate"
                case .progressBarIndeterminate: return "Progress Bar: Indeterminate"
                case .sliderTrack: return "Slider: Track"
                case .sliderKnob: return "Slider: Knob"
                case .sliderTick: return "Slider: Tick"
                case .thumbnailBezel: return "Bezel: Thumbnail"
                case .colorSwatchBezel: return "Bezel: Color Swatch"
                case .roundBezel: return "Bezel: Round (Text Field)"
                case .squareBezel: return "Bezel: Square (Text Field)"
                case .vectorArtworkImage: return "Image: Vector Artwork"
                case .standardCursors: return "Standard Cursors"
                case .timelineStream: return "Timeline: Stream"
                case .timelineClip: return "Timeline: Clip"
                case .timelineSelectedClip: return "Timeline: Selected Clip"
                case .timelineLockOverlay: return "Timeline: Lock Overlay"
                case .obsolete_timelineMarker: return "Timeline: Marker (Obsolete)"
                case .timelineLockedGlyph: return "Timeline: Locked Glyph"
                case .playHead: return "Timeline / Zoom Bar: Play Head"
                case .timelineTrackSizeButton: return "Timeline: Track Size Button"
                case .timeCodeIcon: return "Timeline: Time Code Icon"
                case .glassRoundButton: return "Button: Glass Round (Glass Button / Button Glyphs)"
                case .glassVisibilityButton: return "Button: Glass Visibility (Glass Button / Button Glyphs)"
                case .tabButtonSingleton: return "Tab Button: Singleton"
                case .tabButtonMatrix: return "Tab Button: Matrix"
                case .sampleGlyphsTabButtons: return "Tab Button: Matrix Sample Glyphs"
                case .sampleGlyphsSingleTabButton: return "Tab Button: Singleton Sample Glyphs"
                case .vectorGlyph: return "Glyph: Vector Data"
                case .modelPart: return "Model"
                case .largeTextBezel: return "Bezel: Large Text"
                case .displayTextBezel: return "Bezel: Display Text (Text Field)"
                case .dimple: return "Dial: Dimple"
                case .slideOutBezel: return "Bezel: Slide Out (Drawer)"
                case .obsolete_controlDrawer: return "Control Drawer (Obsolete)"
                case .drawerAffordance: return "Drawer Affordance"
                case .disclosureTriangle: return "Disclosure: Triangle"
                case .disclosureKnob: return "Disclosure: Knob"
                case .disclosureGlyph: return "Disclosure: Glyph"
                case .typeAlignGlyph: return "Glyph: Type Align (Button Glyphs)"
                case .typeLeadingGlyph: return "Glyph: Type Leading (Button Glyphs)"
                case .fontPanelGlyphs: return "Glyph: Font Panel (Button Glyphs)"
                case .preferences: return "Icons: Preferences"
                case .noteGlyph: return "Glyph: Note (Icons)"
                case .previewBezel: return "Bezel: Preview"
                case .glassHelpButton: return "Button: Glass Help (Glass Button / Button Glyphs)"
                case .columnResizer: return "Browser: Column Resizer"
                case .searchButton: return "Button: Search (Search Field)"
                case .cancelButton: return "Button: Cancel (Search Field)"
                case .snapBackButton: return "Button: Snap Back (Search Field)"
                case .arrows: return "Scrubber / Segmented Scrubber: Arrow"
                case .scopeButton: return "Button: Scope (Nav Panel)"
                case .previewButton: return "Button: Preview (Nav Panel)"
                case .windowTexture: return "Window: Texture (Textured Window)"
                case .windowTextureGradient: return "Window: Texture Gradient (Textured Window)"
                case .windowRoundCorner: return "Window: Round Corner"
                case .unifiedWindowFill: return "Window: Unified Fill (Unified Toolbar)"
                case .menuBar: return "Menu: Bar"
                case .appleMenu: return "Menu: Apple"
                case .boxMatteWell: return "Box: Matte Well"
                case .transientColorPickerImage: return "Transient Color Picker: Image"
                case .transientColorPickerImageGrayscale: return "Transient Color Picker: Grayscale Image"
                case .transientColorWellButtonLeftPart: return "Transient Color Picker: Color Well Left Part"
                case .transientColorWellButtonSeparator: return "Transient Color Picker: Color Well Separator"
                case .transientColorWellButtonRightPart: return "Transient Color Picker: Color Well Right Part"
                case .transientColorWellButtonLeftPartLg: return "Transient Color Picker: Color Well Left Part (Large)"
                case .transientColorWellButtonSeparatorLg: return "Transient Color Picker: Color Well Separator (Large)"
                case .transientColorWellButtonRightPartLg: return "Transient Color Picker: Color Well Right Part (Large)"
                case .caret: return "Segmented Scrubber: Caret"
                case .scrubbingArrows: return "Arrow: Scrubbing (Segmented Scrubber)"
                case .commandIcons: return "Commands: Icons"
                case .commandKeyCap: return "Commands: Key Cap"
                case .commandInfo: return "Commands: Info"
                case .pathControlDivider: return "Path Control: Divider"
                case .pathControlNavBar: return "Path Control: Navagation Bar"
                case .boxRaised: return "Box: Raised"
                case .boxInset: return "Box: Inset"
                case .commandsSearchFocus: return "Commands: Search Focus"
                case .commandsSearchOverlay: return "Commands: Search Overlay"
                case .obsolete_ruleEditorAddSearchButton: return "Rule Editor: Add Search Button (Obsolete)"
                case .obsolete_ruleEditorCancelSearchButton: return "Rule Editor: Cancel Search Button (Obsolete)"
                case .tableViewChevron: return "Table View: Chevron"
                case .zoomSmallGlyph: return "Glyph: Zoom Small (Zero Code)"
                case .zoomLargeGlyph: return "Glyph: Zoom Large (Zero Code)"
                case .commandKeyCapPatch: return "Commands: Key Cap Patch"
                case .navigateBackward: return "Navigate: Backward (Button Glyphs)"
                case .navigateForward: return "Navigate: Forward (Button Glyphs)"
                case .obsolete_ruleEditorAddCompoundButton: return "Rule Editor: Add Compound Button (Obsolete)"
                case .groupWell: return "Group: Well (Box)"
                case .tableViewScrubbingArrows: return "Table View: Scrubbing Arrows (Segmented Scrubber)"
                case .progressSpinning: return "Progress Indicator: Spinner"
                case .labelBulletRound: return "Label: Bullet Round (Rule Editor) (Tiger)"
                case .labelSelectorRound: return "Label: Selector Round (Rule Editor) (Tiger)"
                case .labelBulletSquare: return "Label: Bullet Square (Rule Editor) (Leopard)"
                case .labelSelectorSquare: return "Label: Selector Square (Rule Editor) (Leopard)"
                case .disclosureTriangleSidebar: return "Sidebar: Disclosure Triangle"
                case .packedContentsNames: return "Packed Contents Names"
                case .transientColorPickerSwatchBackground: return "Transient Color Picker: Swatch Background"
                case .segmentedControlSeparator: return "Segmented Control: Separator"
                case .colorLabelPatterns: return "Color: Label Patterns"
                case .megaTrackballPuck: return "Mega Trackball: Puck"
                case .megaTrackballGlyphs: return "Mega Trackball: Glyphs"
                case .megaTrackballBaseGradient: return "Mega Trackball: Base Gradient"
                case .megaTrackballHueRing: return "Mega Trackball: Hue Ring"
                case .megaTrackballBaseShadowMask: return "Mega Trackball: Base Shadow Mask"
                case .megaTrackballCenter: return "Mega Trackball: Center"
                case .zoomUnifiedGlyph: return "Glyph: Unified Zoom (Icons)"
                case .segmentedControlBezel: return "Segmented Control: Bezel"
                case .browserBranch: return "Browser Branch"
                case .paneCapLoweredMenuIndicatorPart: return "Pane Cap: Lowered Menu Indicator"
                case .paneCapCenteredMenuIndicatorPart: return "Pane Cap: Centered Menu Indicator"
                case .paneCapPopUpMenuIndicatorPart: return "Pane Cap: Pop-Up Menu Indicator"
                case .closeButtonGlyph: return "Glyph: Close Button"
                case .contentTabViewTab: return "Content Tab View: Tab"
                case .contentTabViewMenuChevron: return "Content Tab View: Menu Chevron"
                case .contentViewMenuGrabber: return "Content View Menu: Grabber (Content Tab View)"
                case .contentViewMenuButtonGlyph: return "Content View Menu: Button Glyph (Content Tab View)"
                case .contentViewMenuThumbnailHighlight: return "Content View Menu: Thumbnail Highlight"
                case .navPushButtonPart: return "Navigate: Push Button (Nav Panel) (Save)"
                case .toolbarSelectionIndicator: return "Toolbar: Selection Indicator"
                case .paneCapFooter: return "Pane Cap: Footer"
                case .paneCapHeader: return "Pane Cap: Header"
                case .windowOverlayPattern: return "Window: Overlay Pattern"
                case .windowBackgroundImage: return "Window: Background Image"
                case .windowBottomGradient: return "Window: Bottom Gradient"
                case .imageEffect: return "Effect: Image"
                case .textEffect: return "Effect: Text"
                case .menuSeparator: return "Menu: Seperator"
                case .artworkImage: return "Image: Artwork"
                case .windowTitlebarSeparator: return "Title Bar: Separator"
                case .menuPart: return "Menu"
                case .menuItemPart: return "Menu: Item"
                case .namedEffect: return "Effect: Named"
                case .expandedThumb: return "Thumb: Expanded (Scroller)"
                case .tokenFieldTokenBackground: return "Token Field: Token Background"
                case .progressBarDeterminateComplete: return "Progress Bar: Determinate Complete"
                case .progressBarDeterminateShadow: return "Progress Bar: Determinate Shadow"
                case .progressSpinningDeterminate: return "Progress Spinner: Determinate"
                case .popoverBackground: return "Popover: Background"
                case .popoverAreaOfInterest: return "Popover: Area of Interest"
                case .sourceListBackground: return "Source List: Background"
                case .sourceListSelection: return "Source List: Selection"
                case .sourceListMenuHighlight: return "Source List: Menu Highlight"
                case .windowBottomBarSeparator: return "Window: Bottom Bar Separator"
                case .popUpArrowButton: return "Button: Pop-Up Arrow"
                case .popUpArrowsOnly: return "Arrow: Pop-Up Only"
                case .listHeaderGlyphsPlusBackground: return "List Header: Glyphs + Background"
                case .animationPart: return "Animation"
                case .popUpArrowsSubpart: return "Subpart: Pop-Up Arrow"
                case .popUpEndcapSubpart: return "Subpart: Pop-Up Endcap"
                case .dockBadgeBackground: return "Dock Badge Background"
                case .groupHeader: return "Group: Header"
                case .sliderBackground: return "Slider: Background"
                case .recognitionGroup: return "Recognition: Group"
                case .recognitionObject: return "Recognition: Object"
                case .flattenedImage: return "Image: Flattened"
                case .radiosityImage: return "Image: Radiosity"
                case .fill: return "Fill"
                case .outerStroke: return "Stroke: Outer"
                case .innerStroke: return "Stroke: Inner"
                case .rangeSelectorNoHandle: return "Range Selector: No Handle"
                case .rangeSelectorSingleHandle: return "Range Selector: Single Handle"
                case .rangeSelectorDualHandle: return "Range Selector: Dual Handle"
                case .rangeSelectorMonoHandle: return "Range Selector: Mono Handle"
                case .colorPart: return "Color"
                case .multisizeImageSetPart: return "Multisize Image Set"
                case .modelAssetPart: return "Model: Asset"
                case .multisizeImagePart: return "Multisize Image"
                case .levelIndicatorFill: return "Level Indicator: Fill"
                case .levelIndicatorMask: return "Level Indicator: Mask"
                case .levelIndicatorOutline: return "Level Indicator: Border"
                case .levelIndicatorRelevancyBackground: return "Level Indicator: Relevancy Background"
                case .levelIndicatorTickMarkMajor: return "Level Indicator: Tick Mark Major"
                case .levelIndicatorTickMarkMinor: return "Level Indicator: Tick Mark Minor"
                case .mask: return "Mask"
                case .borderPart: return "Border"
                case .rightPart: return "Right"
                case .leftPart: return "Left"
                case .textStylePart: return "Text Style"
                case .modelMesh: return "Model: Mesh"
                case .modelSubMesh: return "Model: SubMesh"
                case .knobPart: return "Knob"
                case .labelPart: return "Label"
                case .progressSpinningDeterminateTrack: return "Progress Spinner: Determinate Track"
                case .shadowPart: return "Shadow"
                case .sidebarPart: return "Split View: Sidebar"
                case .tintablePart: return "Tintable"
                case .tintableDefaultPart: return "Tintable: Default"
                case .alternatePart: return "Alternate"
                case .tabViewPaneForm: return "Tab View: Pane Form"
                case .sharingSessionHostRecordingButtonPart: return "Sharing Session: Host Recording Button"
                case .sharingSessionRecipientRecordingIndicatorPart: return "Sharing Session: Recipient Recording Indicator"
                case .iconLayerStack: return "Icon Layer: Stack"
                case .iconLayerStackGroup: return "Icon Layer: Group"
                case .namedGradientPart: return "Named Gradient"
            }
        }
    }

}
