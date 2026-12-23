extension RenditionKey {

    /// Which CoreUI widget a rendition belongs to, the outermost dimension of a themed key.
    ///
    /// Only stock system artwork sets this: an asset catalog you ship names its images instead and leaves the element at zero.
    /// Ordinals are CoreUI's own `kCoreTheme*ID` element numbering.
    public enum Element: UInt16, AttributeEnum {
        case checkBox = 1
        case radioButton = 2
        case pushButton = 3
        case bevelButtonGradient = 4
        case bevelButtonRound = 5
        case disclosureButton = 6
        case comboBoxButton = 7
        case tabButton = 8
        case groupedImages = 9
        case glassButton = 10
        case basicButton = 11
        case popUpButtonTextured = 12
        case squarePopUpButton = 13
        case pullDownButtonTextured = 14
        case squarePullDownButton = 15
        case box = 16
        case menu = 17
        case scroller = 18
        case splitView = 19
        case stepperElement = 20
        case tabViewElement = 21
        case tableViewElement = 22
        case textFieldElement = 23
        case window = 24
        case patternsElement = 25
        case buttonGlyphs = 26
        case bezelElement = 27
        case progressBar = 28
        case imageWell = 29
        case slider = 30
        case dial = 31
        case drawer = 32
        case toolbar = 33
        case cursors = 34
        case timeline = 35
        case zoomBar = 36
        case zoomSlider = 37
        case icons = 38
        case listColorPickerScroller = 39
        case colorPanel = 40
        case texture = 41
        case browser = 42
        case nav = 43
        case searchField = 44
        case fontPanel = 45
        case scrubber = 46
        case texturedWindow = 47
        case utilityWindow = 48
        case transientColorPicker = 49
        case segmentedScrubber = 50
        case commands = 51
        case pathControl = 52
        case customButton = 53
        case zeroCodePlaceHolder = 54
        case ruleEditor = 55
        case tokenField = 56
        case popUpTableViewArrows = 57
        case pullDownTableViewArrows = 58
        case comboBoxTableArrow = 59
        case ruleEditorPopUp = 60
        case ruleEditorStepper = 61
        case ruleEditorComboBox = 62
        case ruleEditorActionButtons = 63
        case colorSlider = 64
        case gradientControlGradient = 65
        case gradientControlBezel = 66
        case megaTrackball = 67
        case levelIndicatorRelevancy = 74
        case toolbarRaisedEffect = 79
        case sidebarRaisedEffect = 80
        case loweredEmbossedEffect = 81
        case titlebarRaisedEffect = 82
        case segmentedControlRounded = 83
        case segmentedControlTextured = 84
        case namedElement = 85
        case letterpressEffect = 86
        case roundRectButton = 87
        case buttonRound = 88
        case buttonRoundTextured = 89
        case buttonRoundHelp = 90
        case scrollerOverlay = 91
        case scrollViewFrame = 92
        case popover = 93
        case lightContentEffect = 94
        case disclosureTriangleElement = 95
        case sourceListElement = 96
        case popUpButton = 97
        case pullDownButton = 98
        case textFieldTexturedElement = 99
        case comboBoxButtonTextured = 100
        case structuredImageElement = 101
        case popUpButtonInset = 102
        case pullDownButtonInset = 103
        case sheet = 104
        case bevelButtonSquare = 105
        case bevelButtonPopUpArrow = 106
        case recessedButton = 107
        case segmentedControlSeparatedToolbar = 108
        case lightEffect = 109
        case darkEffect = 110
        case buttonRoundInset = 111
        case segmentedControlSeparated = 112
        case borderlessEffect = 113
        case menuBarEffect = 114
        case secondaryBox = 115
        case dockBadge = 116
        case banner = 117
        case pushButtonTextured = 118
        case segmentedControlInset = 119
        case hudWindow = 120
        case fullScreenWindow = 121
        case tableViewOpaqueElement = 122
        case tableViewTranslucentElement = 123
        case imageWellOpaque = 124
        case stateTransformEffect = 125
        case lightMaterial = 127
        case macLightMaterial = 128
        case ultralightMaterial = 129
        case macUltralightMaterial = 130
        case macDarkMaterial = 131
        case macMediumDarkMaterial = 132
        case macUltradarkMaterial = 133
        case titlebarMaterial = 134
        case selectionMaterial = 135
        case emphasizedSelectionMaterial = 136
        case headerMaterial = 137
        case comboBoxButtonToolbar = 138
        case popUpButtonToolbar = 139
        case pullDownButtonToolbar = 140
        case buttonRoundToolbar = 141
        case segmentedControlSeparatedTextured = 142
        case segmentedControlToolbar = 143
        case segmentedControlSmallSquare = 166
        case pushButtonToolbar = 144
        case lightOpaqueMaterial = 145
        case macLightOpaqueMaterial = 146
        case ultralightOpaqueMaterial = 147
        case macUltralightOpaqueMaterial = 148
        case macDarkOpaqueMaterial = 149
        case macMediumDarkOpaqueMaterial = 150
        case macUltradarkOpaqueMaterial = 151
        case titlebarOpaqueMaterial = 152
        case selectionOpaqueMaterial = 153
        case emphasizedSelectionOpaqueMaterial = 154
        case headerOpaqueMaterial = 155
        case recessedPullDownButton = 156
        case bezelTintEffect = 157
        case defaultBezelTintEffect = 158
        case onOffBezelTintEffect = 159
        case macMediumLightMaterial = 160
        case macMediumLightOpaqueMaterial = 161
        case selectionOverlay = 162
        case rangeSelector = 163
        case modelAsset = 164
        case levelIndicator = 167
        case menuMaterial = 168
        case menuBarMaterial = 169
        case menuBarSelectionMaterial = 228
        case menuBarSelectionOpaqueMaterial = 229
        case popoverMaterial = 170
        case popoverLabelMaterial = 171
        case toolTipMaterial = 172
        case sidebarMaterial = 173
        case windowBackgroundMaterial = 174
        case underWindowBackgroundMaterial = 175
        case contentBackgroundMaterial = 176
        case spotlightBackgroundMaterial = 177
        case notificationCenterBackgroundMaterial = 178
        case sheetMaterial = 179
        case sheetUnderlayMaterial = 224
        case sheetUnderlayOpaqueMaterial = 225
        case alertMaterial = 226
        case alertOpaqueMaterial = 227
        case alertSheetMaterial = 234
        case alertSheetOpaqueMaterial = 235
        case hudWindowMaterial = 180
        case fullScreenUIMaterial = 181
        case menuOpaqueMaterial = 182
        case menuBarOpaqueMaterial = 183
        case popoverOpaqueMaterial = 184
        case popoverLabelOpaqueMaterial = 185
        case toolTipOpaqueMaterial = 186
        case sidebarOpaqueMaterial = 187
        case windowBackgroundOpaqueMaterial = 188
        case underWindowBackgroundOpaqueMaterial = 189
        case contentBackgroundOpaqueMaterial = 190
        case spotlightBackgroundOpaqueMaterial = 191
        case notificationCenterBackgroundOpaqueMaterial = 192
        case sheetOpaqueMaterial = 193
        case hudWindowOpaqueMaterial = 194
        case fullScreenUIOpaqueMaterial = 195
        case focusRingEffect = 198
        case rowSelectionEffect = 197
        case textHighlightEffect = 196
        case boxSquare = 199
        case selectionEffect = 200
        case underPageBackgroundMaterial = 201
        case underPageBackgroundOpaqueMaterial = 202
        case inlineSidebarMaterial = 203
        case inlineSidebarOpaqueMaterial = 204
        case menuBarMenuMaterial = 205
        case menuBarMenuOpaqueMaterial = 206
        case hudControlsBackgroundMaterial = 207
        case hudControlsBackgroundOpaqueMaterial = 208
        case systemBezelMaterial = 209
        case systemBezelOpaqueMaterial = 210
        case loginWindowControlMaterial = 211
        case loginWindowControlOpaqueMaterial = 212
        case desktopStackMaterial = 213
        case desktopStackOpaqueMaterial = 214
        case detailAccentEffect = 215
        case toolbarStateTransformEffect = 216
        case statefulColorsSystemEffect = 217
        case switchElement = 218
        case inlineTitlebarMaterial = 219
        case inlineTitlebarOpaqueMaterial = 220
        case seamlessTitlebarMaterial = 242
        case seamlessTitlebarOpaqueMaterial = 243
        case seamlessWindowTitlebarMaterial = 252
        case seamlessWindowTitlebarOpaqueMaterial = 253
        case sliderModern = 221
        case segmentedControlSlider = 222
        case segmentedControlSliderToolbar = 223
        case overlayBackingMaterial = 230
        case overlayBackingOpaqueMaterial = 231
        case sliderModernToolbar = 232
        case discreteSelectionEffect = 233
        case menuSelectionMaterial = 236
        case menuSelectionOpaqueMaterial = 237
        case contextMenuSelectionMaterial = 238
        case contextMenuSelectionOpaqueMaterial = 239
        case absoluteLightBezelEffect = 240
        case windowSharingSessionElement = 241
        case colorWellComboButton = 244
        case colorWellPulldownButton = 245
        case boxForm = 246
        case popUpButtonForm = 247
        case pullDownButtonForm = 248
        case textFieldFormElement = 249
        case comboBoxButtonForm = 250
        case stepperFormElement = 251

        public var description: String {
            switch self {
                case .checkBox: return "Button: Check Box"
                case .radioButton: return "Button: Radio"
                case .pushButton: return "Button: Push"
                case .bevelButtonGradient: return "Button: Bevel Gradient"
                case .bevelButtonRound: return "Button: Bevel Round"
                case .disclosureButton: return "Button: Disclosure"
                case .comboBoxButton: return "Button: Combo Box"
                case .tabButton: return "Button: Tab"
                case .groupedImages: return "Grouped/Packed Images"
                case .glassButton: return "Button: Push Glass"
                case .basicButton: return "Button: Basic"
                case .popUpButtonTextured: return "Button: Textured Pop-Up"
                case .squarePopUpButton: return "Button: Square Pop-Up"
                case .pullDownButtonTextured: return "Button: Rounded Pull-Down"
                case .squarePullDownButton: return "Button: Square Pull-Down"
                case .box: return "Box"
                case .menu: return "Menu"
                case .scroller: return "Scroller"
                case .splitView: return "Split View"
                case .stepperElement: return "Stepper"
                case .tabViewElement: return "Tab View"
                case .tableViewElement: return "Table View"
                case .textFieldElement: return "Field: Text"
                case .window: return "Window"
                case .patternsElement: return "Patterns"
                case .buttonGlyphs: return "Button: Glyphs"
                case .bezelElement: return "Bezel"
                case .progressBar: return "Bar: Progress"
                case .imageWell: return "Image Well"
                case .slider: return "Slider"
                case .dial: return "Slider: Dial"
                case .drawer: return "Drawer"
                case .toolbar: return "Toolbar"
                case .cursors: return "Cursors"
                case .timeline: return "Timeline"
                case .zoomBar: return "Bar: Zoom"
                case .zoomSlider: return "Slider: Zoom"
                case .icons: return "Icons"
                case .listColorPickerScroller: return "Color Picker: List Scroller"
                case .colorPanel: return "Panel: Color"
                case .texture: return "Texture Group"
                case .browser: return "Browser"
                case .nav: return "Panel: Navigation"
                case .searchField: return "Field: Search"
                case .fontPanel: return "Panel: Font"
                case .scrubber: return "Scrubber"
                case .texturedWindow: return "Window: Textured"
                case .utilityWindow: return "Window: Utility"
                case .transientColorPicker: return "Color Picker: Transient"
                case .segmentedScrubber: return "Segmented Scrubber"
                case .commands: return "Commands"
                case .pathControl: return "Control: Path"
                case .customButton: return "Button: Custom (Zero Code)"
                case .zeroCodePlaceHolder: return "Zero Code Placeholder"
                case .ruleEditor: return "Rule Editor"
                case .tokenField: return "Field: Token"
                case .popUpTableViewArrows: return "Table View: Arrows Pop-Up"
                case .pullDownTableViewArrows: return "Table View: Arrows Pull-Down"
                case .comboBoxTableArrow: return "Table View: Arrows Combo Box"
                case .ruleEditorPopUp: return "Rule Editor: Button Pop-Up"
                case .ruleEditorStepper: return "Rule Editor: Stepper"
                case .ruleEditorComboBox: return "Rule Editor: Combo Box"
                case .ruleEditorActionButtons: return "Rule Editor: Action Buttons"
                case .colorSlider: return "Slider: Color"
                case .gradientControlGradient: return "Control: Gradient"
                case .gradientControlBezel: return "Bezel: Gradient"
                case .megaTrackball: return "Mega Trackball"
                case .levelIndicatorRelevancy: return "Level Indicator: Relevancy"
                case .toolbarRaisedEffect: return "Effect: Toolbar Raised"
                case .sidebarRaisedEffect: return "Effect: Sidebar Raised"
                case .loweredEmbossedEffect: return "Effect: Lowered Embossed"
                case .titlebarRaisedEffect: return "Effect: Full Screen/TAL Window Controls"
                case .segmentedControlRounded: return "Segmented Control: Rounded"
                case .segmentedControlTextured: return "Segmented Control: Textured"
                case .namedElement: return "Named Element"
                case .letterpressEffect: return "Effect: Letterpress Emboss"
                case .roundRectButton: return "Button: Rounded Rect"
                case .buttonRound: return "Button: Round"
                case .buttonRoundTextured: return "Button: Textured Round"
                case .buttonRoundHelp: return "Button: Round Help"
                case .scrollerOverlay: return "Scroll Bar Overlay"
                case .scrollViewFrame: return "Scroll View Frame"
                case .popover: return "Popover"
                case .lightContentEffect: return "Effect: Light Content"
                case .disclosureTriangleElement: return "Disclosure Triangle"
                case .sourceListElement: return "Source List"
                case .popUpButton: return "Button: Pop-Up"
                case .pullDownButton: return "Button: Pull-Down"
                case .textFieldTexturedElement: return "Field: Text Textured"
                case .comboBoxButtonTextured: return "Button: Combo Box Textured"
                case .structuredImageElement: return "Structured Image"
                case .popUpButtonInset: return "Button Inset: Pop-Up"
                case .pullDownButtonInset: return "Button Inset: Pull-Down"
                case .sheet: return "Sheet"
                case .bevelButtonSquare: return "Button: Bevel Square"
                case .bevelButtonPopUpArrow: return "Button: Bevel Pop-Up Arrow"
                case .recessedButton: return "Button: Recessed"
                case .segmentedControlSeparatedToolbar: return "Segmented Control: Separated Toolbar"
                case .lightEffect: return "Effect: Light"
                case .darkEffect: return "Effect: Dark"
                case .buttonRoundInset: return "Button Inset: Round"
                case .segmentedControlSeparated: return "Segmented Control: Separated"
                case .borderlessEffect: return "Effect: Borderless"
                case .menuBarEffect: return "Effect: Menu Bar"
                case .secondaryBox: return "Box: Secondary"
                case .dockBadge: return "Dock Badge"
                case .banner: return "Banner"
                case .pushButtonTextured: return "Button: Textured"
                case .segmentedControlInset: return "Segmented Control: Inset"
                case .hudWindow: return "Window: HUD"
                case .fullScreenWindow: return "Window: Full Screen"
                case .tableViewOpaqueElement: return "Table View: Opaque"
                case .tableViewTranslucentElement: return "Table View: Translucent"
                case .imageWellOpaque: return "Image Well: Opaque"
                case .stateTransformEffect: return "Effect: State Transform"
                case .lightMaterial: return "Material: Light"
                case .macLightMaterial: return "Material: Mac Light"
                case .ultralightMaterial: return "Material: Ultralight"
                case .macUltralightMaterial: return "Material: Mac Ultralight"
                case .macDarkMaterial: return "Material: Mac Dark"
                case .macMediumDarkMaterial: return "Material: Mac Medium Dark"
                case .macUltradarkMaterial: return "Material: Mac Ultra Dark"
                case .titlebarMaterial: return "Material: Titlebar"
                case .selectionMaterial: return "Material: Selection"
                case .emphasizedSelectionMaterial: return "Material: Emphasized Selection"
                case .headerMaterial: return "Material: Header"
                case .comboBoxButtonToolbar: return "Toolbar Button: Combo Box"
                case .popUpButtonToolbar: return "Toolbar Button: Pop-Up"
                case .pullDownButtonToolbar: return "Toolbar Button: Rounded Pull-Down"
                case .buttonRoundToolbar: return "Toolbar Button: Rounded"
                case .segmentedControlSeparatedTextured: return "Segmented Control: Separated Textured"
                case .segmentedControlToolbar: return "Segmented Control: Toolbar"
                case .segmentedControlSmallSquare: return "Segmented Control: Small Square"
                case .pushButtonToolbar: return "Toolbar Button"
                case .lightOpaqueMaterial: return "Material: Light Opaque"
                case .macLightOpaqueMaterial: return "Material: Mac Light Opaque"
                case .ultralightOpaqueMaterial: return "Material: Ultralight Opaque"
                case .macUltralightOpaqueMaterial: return "Material: Mac Ultralight Opaque"
                case .macDarkOpaqueMaterial: return "Material: Mac Dark Opaque"
                case .macMediumDarkOpaqueMaterial: return "Material: Mac Medium Dark Opaque"
                case .macUltradarkOpaqueMaterial: return "Material: Mac Ultra Dark Opaque"
                case .titlebarOpaqueMaterial: return "Material: Titlebar Opaque"
                case .selectionOpaqueMaterial: return "Material: Selection Opaque"
                case .emphasizedSelectionOpaqueMaterial: return "Material: Emphasized Selection Opaque"
                case .headerOpaqueMaterial: return "Material: Header Opaque"
                case .recessedPullDownButton: return "Button: Recessed Pull-Down"
                case .bezelTintEffect: return "Effect: Bezel Tint"
                case .defaultBezelTintEffect: return "Effect: Bezel Tint Default"
                case .onOffBezelTintEffect: return "Effect: Bezel Tint On-Off"
                case .macMediumLightMaterial: return "Material: Mac Medium Light"
                case .macMediumLightOpaqueMaterial: return "Material: Mac Medium Light Opaque"
                case .selectionOverlay: return "Selection Overlay"
                case .rangeSelector: return "Range Selector"
                case .modelAsset: return "Model Asset"
                case .levelIndicator: return "Level Indicator"
                case .menuMaterial: return "Material: Menu"
                case .menuBarMaterial: return "Material: Menu Bar"
                case .menuBarSelectionMaterial: return "Material: Menu Bar Selection"
                case .menuBarSelectionOpaqueMaterial: return "Material: Menu Bar Selection Opaque"
                case .popoverMaterial: return "Material: Popover"
                case .popoverLabelMaterial: return "Material: Popover Label"
                case .toolTipMaterial: return "Material: Tooltip"
                case .sidebarMaterial: return "Material: Sidebar"
                case .windowBackgroundMaterial: return "Material: Window Background"
                case .underWindowBackgroundMaterial: return "Material: Under Window Background"
                case .contentBackgroundMaterial: return "Material: Content Background"
                case .spotlightBackgroundMaterial: return "Material: Spotlight Background"
                case .notificationCenterBackgroundMaterial: return "Material: Notification Center Background"
                case .sheetMaterial: return "Material: Sheet"
                case .sheetUnderlayMaterial: return "Material: Sheet Underlay"
                case .sheetUnderlayOpaqueMaterial: return "Material: Sheet Underlay Opaque"
                case .alertMaterial: return "Material: Alert"
                case .alertOpaqueMaterial: return "Material: Alert Opaque"
                case .alertSheetMaterial: return "Material: Alert Sheet"
                case .alertSheetOpaqueMaterial: return "Material: Alert Sheet Opaque"
                case .hudWindowMaterial: return "Material: Window HUD"
                case .fullScreenUIMaterial: return "Material: Full Screen UI"
                case .menuOpaqueMaterial: return "Material: Menu Opaque"
                case .menuBarOpaqueMaterial: return "Material: Menu Bar Opaque"
                case .popoverOpaqueMaterial: return "Material: Popover Opaque"
                case .popoverLabelOpaqueMaterial: return "Material: Popover Label Opaque"
                case .toolTipOpaqueMaterial: return "Material: Tooltip Opaque"
                case .sidebarOpaqueMaterial: return "Material: Sidebar Opaque"
                case .windowBackgroundOpaqueMaterial: return "Material: Window Background Opaque"
                case .underWindowBackgroundOpaqueMaterial: return "Material: Under Window Background Opaque"
                case .contentBackgroundOpaqueMaterial: return "Material: Content Background Opaque"
                case .spotlightBackgroundOpaqueMaterial: return "Material: Spotlight Background Opaque"
                case .notificationCenterBackgroundOpaqueMaterial: return "Material: Notification Center Background Opaque"
                case .sheetOpaqueMaterial: return "Material: Sheet Opaque"
                case .hudWindowOpaqueMaterial: return "Material: Window HUD Opaque"
                case .fullScreenUIOpaqueMaterial: return "Material: Full Screen UI Opaque"
                case .focusRingEffect: return "Effect: Focus Rings Color"
                case .rowSelectionEffect: return "Effect: Selected Rows Color"
                case .textHighlightEffect: return "Effect: Text Highlights Color"
                case .boxSquare: return "Box: Square"
                case .selectionEffect: return "Effect: Selection Color"
                case .underPageBackgroundMaterial: return "Material: Under Page Background"
                case .underPageBackgroundOpaqueMaterial: return "Material: Under Page Background Opaque"
                case .inlineSidebarMaterial: return "Material: Inline Sidebar"
                case .inlineSidebarOpaqueMaterial: return "Material: Inline Sidebar Opaque"
                case .menuBarMenuMaterial: return "Material: Menu Bar Menu"
                case .menuBarMenuOpaqueMaterial: return "Material: Menu Bar Menu Opaque"
                case .hudControlsBackgroundMaterial: return "Material: HUD Controls Background"
                case .hudControlsBackgroundOpaqueMaterial: return "Material: HUD Controls Background Opaque"
                case .systemBezelMaterial: return "Material: System Bezel"
                case .systemBezelOpaqueMaterial: return "Material: System Bezel Opaque"
                case .loginWindowControlMaterial: return "Material: Window Login Control"
                case .loginWindowControlOpaqueMaterial: return "Material: Window Login Control Opaque"
                case .desktopStackMaterial: return "Material: Desktop Stack"
                case .desktopStackOpaqueMaterial: return "Material: Desktop Stack Opaque"
                case .detailAccentEffect: return "Effect: Detail Accent Color"
                case .toolbarStateTransformEffect: return "Effect: Toolbar State Transform"
                case .statefulColorsSystemEffect: return "Effect: Stateful Colors System"
                case .switchElement: return "Switch"
                case .inlineTitlebarMaterial: return "Material: Inline Titlebar"
                case .inlineTitlebarOpaqueMaterial: return "Material: Inline Titlebar Opaque"
                case .seamlessTitlebarMaterial: return "Material: Seamless Titlebar"
                case .seamlessTitlebarOpaqueMaterial: return "Material: Seamless Titlebar Opaque"
                case .seamlessWindowTitlebarMaterial: return "Material: Window Seamless Titlebar"
                case .seamlessWindowTitlebarOpaqueMaterial: return "Material: Window Seamless Titlebar Opaque"
                case .sliderModern: return "Slider: Modern"
                case .segmentedControlSlider: return "Segmented Control: Slider"
                case .segmentedControlSliderToolbar: return "Segmented Control: Slider Toolbar"
                case .overlayBackingMaterial: return "Material: Overlay Backing"
                case .overlayBackingOpaqueMaterial: return "Material: Overlay Backing Opaque"
                case .sliderModernToolbar: return "Slider: Modern Toolbar"
                case .discreteSelectionEffect: return "Effect: Discrete Selection Color"
                case .menuSelectionMaterial: return "Material: Menu Selection"
                case .menuSelectionOpaqueMaterial: return "Material: Menu Selection Opaque"
                case .contextMenuSelectionMaterial: return "Material: Contextual Menu Selection"
                case .contextMenuSelectionOpaqueMaterial: return "Material: Contextual Menu Selection Opaque"
                case .absoluteLightBezelEffect: return "Effect: Absolute Light Bezels"
                case .windowSharingSessionElement: return "Window: Sharing Session Element"
                case .colorWellComboButton: return "Button: Color Well Combo"
                case .colorWellPulldownButton: return "Button: Color Well Pull-Down"
                case .boxForm: return "Form: Box"
                case .popUpButtonForm: return "Form: Button Pop-Up"
                case .pullDownButtonForm: return "Form: Button Pull-Down"
                case .textFieldFormElement: return "Form: Text Field"
                case .comboBoxButtonForm: return "Form: Button Combo Box"
                case .stepperFormElement: return "Form: Stepper"
            }
        }
    }

}
