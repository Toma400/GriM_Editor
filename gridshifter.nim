import std/strformat
import std/strutils
import std/parsecfg
import nigui
import grid
import os

const credits = "Gridshifter 0.1.0 (by Toma400)"

app.init()

var window = newWindow("Gridshifter")

window.width  = 840.scaleToDpi
window.height = 530.scaleToDpi

# window.iconPath = "example_01_basic_app.png"
# The window icon can be specified this way.
# The default value is the name of the executable file without extension + ".png"

#------
#- ilość cellsów (w x h)
#- wielkość cellsów (domyślnie 40 x 40?)
#- grubość i kolor linii (domyślnie 1, #8d949e)
#- offset linii
#- tick czy robimy coordy
#  - startujące coordy (x . y)
#  - tick czy dziesiątkujemy
#    - kolor i transparencja "dziesiątek"
#    - wielkość fontu (regularny, boczny, duży boczny)
#    - kolor dodatni i ujemny

# ew. improvement - zrób też grid jeden cell *naokoło*, dzięki czemu można swobodnie używać offsetu i nie robi to pustych rejonów
# odstęp highlightów (default: 10)
# bool czy generować boczne numery (min. 5 x 5cells)
# multithreading
# presets

proc getPresetsList(): seq[string] =
    if not dirExists("grid_presets"):
        createDir("grid_presets")
        return newSeq[string]()
    for kind, path in walkDir("grid_presets"):
      if kind == pcFile and path.endsWith(".ini"):
        result.add(path.multireplace((r"grid_presets\", ""), (".ini", "")))

let over_cont  = newLayoutContainer(Layout_Vertical)
let main_cont  = newLayoutContainer(Layout_Horizontal)
let err_cont   = newLayoutContainer(Layout_Horizontal)
let butts      = newLayoutContainer(Layout_Vertical)
let genert     = newButton("Generate the grid")
let default    = newButton("Use PTR standard")
let minimal    = newButton("Set minimal values")

let pres_cont  = newLayoutContainer(Layout_Vertical)
let presets    = newComboBox(getPresetsList())
let preset_nm  = newTextArea("Preset name")
let preset_sv  = newButton("Save preset")
let pres_manag = newLayoutContainer(Layout_Horizontal)
let preset_ld  = newButton("Load preset")
let preset_rv  = newButton("X")

let errors     = newLabel("")

echo getPresetsList()

# GRID
let grid_sett  = newLayoutContainer(Layout_Vertical)

let cells_am   = newLayoutContainer(Layout_Horizontal)
let grid_w     = newTextArea("Width")
let grid_h     = newTextArea("Height")

let cells_size = newLayoutContainer(Layout_Horizontal)
let cells_w    = newTextArea("Width")
let cells_h    = newTextArea("Height")

let cells_sep  = newLayoutContainer(Layout_Horizontal)
let sep_size   = newTextArea("Size")
let sep_col    = newTextArea("Colour (hex)")

let cells_off  = newLayoutContainer(Layout_Horizontal)
let off_x      = newTextArea("Offset (x)")
let off_y      = newTextArea("Offset (y)")

# COORDS
let coord_sett  = newLayoutContainer(Layout_Vertical)
# Coordinates
let coord_base  = newLayoutContainer(Layout_Vertical)
let coord_on    = newCheckBox("Coordinates enabled?")
let coord_start = newLayoutContainer(Layout_Horizontal)
let coord_x     = newTextArea("X")
let coord_y     = newTextArea("Y")
# Highlight
let highl_base  = newLayoutContainer(Layout_Vertical)
let highl_on    = newCheckBox("Coordinates highlight enabled?")
let highl_sett  = newLayoutContainer(Layout_Horizontal)
let highl_bg    = newTextArea("Colour (hex)")
let highl_trsp  = newTextArea("Transparency (%)")
let highl_spac  = newTextArea("Spacing (cells)")
let highl_font  = newLayoutContainer(Layout_Horizontal)
let highl_freg  = newTextArea("Regular")
let highl_fsid  = newTextArea("Side")
let highl_fsib  = newTextArea("Side (big)")
let highl_col   = newLayoutContainer(Layout_Horizontal)
let highl_pos   = newTextArea("Positive")
let highl_neg   = newTextArea("Negative")

block Frames:
  err_cont.frame   = newFrame(credits)
  pres_cont.frame  = newFrame("Presets")

  grid_sett.frame  = newFrame("Grid settings")
  cells_am.frame   = newFrame("Grid size (in cells)")
  cells_size.frame = newFrame("Cells size (PTR standard: 40)")
  cells_sep.frame  = newFrame("Cells separator (PTR standard: 1, #8d949e)")
  cells_off.frame  = newFrame("Cells offset (in pixels)")

  coord_sett.frame  = newFrame("Coordinates settings")
  coord_start.frame = newFrame("Starting coordinates (from top left)")
  highl_base.frame  = newFrame("Highlights")
  highl_sett.frame  = newFrame("Highlight settings (PTR standard: #333333, 15%, 10)")
  highl_font.frame  = newFrame("Highlight font size (PTR standard: 10, 15, 23)")
  highl_col.frame   = newFrame("Highlight colours (PTR standard: #333333, #930909)")

block Sizes:
  block Widths:
    block Other:
      err_cont.width = 800
      errors.width   = 790
    block ManagementColumn:
      genert.width  = 140
      default.width = 140
      minimal.width = 140
      block PresetsSection:
        pres_cont.width = 120
        presets.width   = 100
        preset_nm.width = 100
        preset_sv.width = 100
        pres_manag.width = 100
        preset_ld.width  = 75
        preset_rv.width  = 15
    block GridColumn:
      grid_w.width    = 100
      grid_h.width    = 100
      cells_am.width  = 260
      cells_w.width    = 100
      cells_h.width    = 100
      cells_size.width = 260
      sep_size.width   = 100
      sep_col.width    = 100
      cells_sep.width  = 260
      off_x.width      = 100
      off_y.width      = 100
      cells_off.width  = 260
      grid_sett.width  = 270
    block CoordColumn:
      coord_x.width     = 100
      coord_y.width     = 100
      coord_start.width = 380
      highl_bg.width    = 100
      highl_trsp.width  = 130
      highl_spac.width  = 120
      highl_sett.width  = 370
      highl_freg.width  = 90
      highl_fsid.width  = 90
      highl_fsib.width  = 90
      highl_font.width  = 320
      highl_pos.width   = 100
      highl_neg.width   = 100
      highl_col.width   = 320
      highl_base.width  = 380
      coord_sett.width  = 390

  block Heights:
    block Other:
      errors.height   = 55
      err_cont.height = 60
    block PresetsSection:
      pres_cont.height = 150
      presets.height   = 25
      preset_nm.height = 25
      preset_sv.height = 25
      pres_manag.height = 30
      preset_ld.height  = 25
      preset_rv.height  = 25
    block GridColumn:
      grid_w.height    = 30
      grid_h.height    = 30
      cells_am.height  = 65
      cells_w.height    = 30
      cells_h.height    = 30
      cells_size.height = 65
      sep_col.height    = 30
      sep_size.height   = 30
      cells_sep.height  = 65
      off_x.height      = 30
      off_y.height      = 30
      cells_off.height  = 65
      grid_sett.height  = 290
    block CoordColumn:
      coord_x.height     = 30
      coord_y.height     = 30
      coord_start.height = 65
      coord_base.height  = 400
      highl_bg.height    = 30
      highl_trsp.height  = 30
      highl_spac.height  = 30
      highl_sett.height  = 65
      highl_freg.height  = 30
      highl_fsid.height  = 30
      highl_fsib.height  = 30
      highl_font.height  = 65
      highl_pos.height   = 30
      highl_neg.height   = 30
      highl_col.height   = 65
      highl_base.height  = 270
      coord_sett.height  = 410

block Formatting:
  err_cont.padding = 0
  err_cont.spacing = 0
  over_cont.xAlign = XAlign_Center
  over_cont.yAlign = YAlign_Center
  pres_cont.xAlign = XAlign_Center
  pres_cont.yAlign = YAlign_Center
  #pres_manag.xAlign = XAlign_Center
  #pres_manag.yAlign = YAlign_Center
  err_cont.xAlign  = XAlign_Center
  err_cont.yAlign  = YAlign_Center
  errors.xTextAlign = XTextAlign_Center
  errors.yTextAlign = YTextAlign_Center

block DefaultSettings:
  coord_on.checked = true
  highl_on.checked = true

block Registry:
  add(window, over_cont)
  add(over_cont, main_cont)
  add(over_cont, err_cont)
  block Errors:
    add(err_cont, errors)
  block Buttons:
    add(butts, genert)
    add(butts, default)
    add(butts, minimal)
    block Presets:
      add(pres_cont, presets)
      block PresetsManagement:
        add(pres_manag, preset_ld)
        add(pres_manag, preset_rv)
        add(pres_cont, pres_manag)
      add(pres_cont, preset_nm)
      add(pres_cont, preset_sv)
      add(butts, pres_cont)
    add(main_cont, butts)
  block GridSettings:
    block CellsAmount:
      add(cells_am,  grid_w)
      add(cells_am,  grid_h)
      add(grid_sett, cells_am)
    block CellsSize:
      add(cells_size, cells_w)
      add(cells_size, cells_h)
      add(grid_sett, cells_size)
    block CellsSeparator:
      add(cells_sep, sep_size)
      add(cells_sep, sep_col)
      add(grid_sett, cells_sep)
    block CellsSeparatorOffset:
      add(cells_off, off_x)
      add(cells_off, off_y)
      add(grid_sett, cells_off)
    add(main_cont, grid_sett)
  block CoordinatesSettings:
    block Coords:
      add(coord_base, coord_on)
      add(coord_sett, coord_base)
      block CoordStart:
        add(coord_start, coord_x)
        add(coord_start, coord_y)
        add(coord_base,  coord_start) # nesting
      block Highlights:
        add(highl_base, highl_on)
        add(coord_base, highl_base)
        block HighlightsGeneral:
          add(highl_sett, highl_bg)
          add(highl_sett, highl_trsp)
          add(highl_sett, highl_spac)
          add(highl_base, highl_sett)
        block HighlightsFont:
          add(highl_font, highl_freg)
          add(highl_font, highl_fsid)
          add(highl_font, highl_fsib)
          add(highl_base, highl_font)
        block HighlightsColours:
          add(highl_col, highl_pos)
          add(highl_col, highl_neg)
          add(highl_base, highl_col)
    add(main_cont, coord_sett)

# Create a multiline text box.
# By default, a text area is empty and editable.

#main_cont.add(textArea)
# Add the text area to the container.

preset_sv.onClick = proc(event: ClickEvent) =
    let output_str = fmt"""
    grid_w     : "{grid_w.text}"
    grid_h     : "{grid_h.text}"
    cells_w    : "{cells_w.text}"
    cells_h    : "{cells_h.text}"
    sep_size   : "{sep_size.text}"
    sep_col    : "{sep_col.text}"
    off_x      : "{off_x.text}"
    off_y      : "{off_y.text}"
    coord_on   : {coord_on.checked}
    coord_x    : "{coord_x.text}"
    coord_y    : "{coord_y.text}"
    highl_on   : {highl_on.checked}
    highl_bg   : "{highl_bg.text}"
    highl_trsp : "{highl_trsp.text}"
    highl_freg : "{highl_freg.text}"
    highl_fsid : "{highl_fsid.text}"
    highl_fsib : "{highl_fsib.text}"
    highl_pos  : "{highl_pos.text}"
    highl_neg  : "{highl_neg.text}"
    highl_spac : "{highl_spac.text}"
    """.unindent
    writeFile(fmt"grid_presets/{preset_nm.text}.ini", output_str)
    presets.options = getPresetsList()

preset_rv.onClick = proc(event: ClickEvent) =
    removeFile(fmt"grid_presets/{presets.value}.ini")

preset_ld.onClick = proc(event: ClickEvent) =
    block LoadingPreset:
      var p: Config

      try:
        p = loadConfig(fmt"grid_presets/{presets.value}.ini")
      except: break LoadingPreset # ends the procedure prematurely

      #reading the .ini file
      coord_on.checked = parseBool(p.getSectionValue("", "coord_on"))
      highl_on.checked = parseBool(p.getSectionValue("", "highl_on"))
      grid_w.text     = p.getSectionValue("", "grid_w")
      grid_h.text     = p.getSectionValue("", "grid_h")
      cells_w.text    = p.getSectionValue("", "cells_w")
      cells_h.text    = p.getSectionValue("", "cells_h")
      sep_size.text   = p.getSectionValue("", "sep_size")
      sep_col.text    = p.getSectionValue("", "sep_col")
      off_x.text      = p.getSectionValue("", "off_x")
      off_y.text      = p.getSectionValue("", "off_y")
      coord_x.text    = p.getSectionValue("", "coord_x")
      coord_y.text    = p.getSectionValue("", "coord_y")
      highl_bg.text   = p.getSectionValue("", "highl_bg")
      highl_trsp.text = p.getSectionValue("", "highl_trsp")
      highl_freg.text = p.getSectionValue("", "highl_freg")
      highl_fsid.text = p.getSectionValue("", "highl_fsid")
      highl_fsib.text = p.getSectionValue("", "highl_fsib")
      highl_pos.text  = p.getSectionValue("", "highl_pos")
      highl_neg.text  = p.getSectionValue("", "highl_neg")
      highl_spac.text = p.getSectionValue("", "highl_spac")

genert.onClick = proc(event: ClickEvent) =
    errors.text = ""
    block SanityChecks:
      try:
        if parseInt(grid_w.text) < 1 or parseInt(grid_h.text) < 1:
          errors.text = "Grid size must be at least 1 x 1 cell!"
        elif parseInt(cells_w.text) < 4 or parseInt(cells_h.text) < 4:
          errors.text = "Cell size must be at least 4 x 4 pixels!"
        elif parseInt(sep_size.text) < 1:
          errors.text = "Separator size must be at least 1 pixel!"
        elif parseInt(highl_trsp.text) < 0:
          errors.text = "Highlight transparency must not be negative number!"
        elif parseInt(highl_spac.text) < 1:
          errors.text = "Highlight spacing should be bigger than 0!"
        elif parseInt(highl_freg.text) < 3 or parseInt(highl_fsid.text) < 3 or parseInt(highl_fsib.text) < 3:
          errors.text = "Font size must be bigger than 3!"
      except ValueError:
        errors.text = "One of the settings has incorrect value!"
        break SanityChecks # skips the remaining part
      try:
        let ggrid = Grid(cell_count:    (parseInt(grid_w.text),
                                         parseInt(grid_h.text)),
                         cell_size:     (parseInt(cells_w.text),
                                         parseInt(cells_h.text)),
                         sep_thickness: parseInt(sep_size.text),
                         sep_col:       sep_col.text,
                         sep_offset:    (parseInt(off_x.text),
                                         parseInt(off_y.text)),
                         coords:        coord_on.checked,
                         coords_start:  (parseInt(coord_x.text),
                                         parseInt(coord_y.text)),
                         highl:         highl_on.checked,
                         highl_bg:      highl_bg.text,
                         highl_trsp:    parseInt(highl_trsp.text),
                         highl_font:    (parseInt(highl_freg.text),
                                         parseInt(highl_fsid.text),
                                         parseInt(highl_fsib.text)),
                         highl_cols:    (highl_pos.text,
                                         highl_neg.text),
                         highl_spacing: parseInt(highl_spac.text))
        generateGrid(ggrid)
      except ValueError:
        errors.text = "One of the settings has incorrect value!"

default.onClick = proc(event: ClickEvent) =
    cells_w.text  = "40"
    cells_h.text  = "40"
    sep_size.text = "1"
    sep_col.text  = "#8d949e"
    highl_bg.text   = "#333333"
    highl_trsp.text = "15"
    highl_spac.text = "10"
    highl_freg.text = "10"
    highl_fsid.text = "15"
    highl_fsib.text = "23"
    highl_pos.text  = "#333333"
    highl_neg.text  = "#930909"

minimal.onClick = proc(event: ClickEvent) =
    grid_w.text   = "1"
    grid_h.text   = "1"
    cells_w.text  = "4"
    cells_h.text  = "4"
    sep_size.text = "1"
    highl_trsp.text = "0"
    highl_spac.text = "1"
    highl_freg.text = "3"
    highl_fsid.text = "3"
    highl_fsib.text = "3"
    off_x.text   = "0"
    off_y.text   = "0"
    coord_x.text = "0"
    coord_y.text = "0"

coord_on.onToggle = proc(event: ToggleEvent) =
    if coord_on.checked:
      coord_x.editable = true
      coord_y.editable = true
      highl_on.enabled = true
    else:
      coord_x.editable = false
      coord_y.editable = false
      highl_on.checked = false
      highl_on.enabled = false
      block HighlightsToggle:
        highl_bg.editable   = false
        highl_trsp.editable = false
        highl_freg.editable = false
        highl_fsid.editable = false
        highl_fsib.editable = false
        highl_pos.editable  = false
        highl_neg.editable  = false

highl_on.onToggle = proc(event: ToggleEvent) =
    if highl_on.checked:
      highl_bg.editable   = true
      highl_trsp.editable = true
      highl_freg.editable = true
      highl_fsid.editable = true
      highl_fsib.editable = true
      highl_pos.editable  = true
      highl_neg.editable  = true
    else:
      highl_bg.editable   = false
      highl_trsp.editable = false
      highl_freg.editable = false
      highl_fsid.editable = false
      highl_fsib.editable = false
      highl_pos.editable  = false
      highl_neg.editable  = false

# Set an event handler for the "onClick" event (here as anonymous proc).

#  textArea.addLine("Button 1 clicked, message box opened.")
 # window.alert("This is a simple message box.")
 # textArea.addLine("Message box closed.")

window.show()
# Make the window visible on the screen.
# Controls (containers, buttons, ..) are visible by default.

app.run()
# At last, run the main loop.
# This processes incoming events until the application quits.
# To quit the application, dispose all windows or call "app.quit()".