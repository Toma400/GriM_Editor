import chroma
import pixie/images
import pixie

type
  Grid* = object
    cell_count*    : (int, int)       # cells (w/h)
    cell_size*     : (int, int)       # px (w/h)
    sep_thickness* : int              # px
    sep_col*       : string           # hexcode
    sep_offset*    : (int, int)       # px (x/y)
    coords*        : bool
    coords_start*  : (int, int)       # x/y
    highl*         : bool
    highl_bg*      : string           # hexcode
    highl_trsp*    : int              # %
    highl_font*    : (int, int, int)  # px (regular, side, side big)
    highl_cols*    : (string, string) # hexcode (positive, negative)
    highl_spacing* : int              # number

proc generateGrid* (g: Grid) =
    let img = newImage(g.cell_count[0] * g.cell_size[0],
                       g.cell_count[1] * g.cell_size[1])
    if g.coords:
        var coord_x: int
        var coord_y: int
        var hl_col = parseHtmlColor(g.highl_bg).asRgbx()

        for cx in 1..g.cell_count[0]:
            for cy in 1..g.cell_count[1]:
                coord_x = g.coords_start[0] + cx - 1
                coord_y = g.coords_start[1] + cy - 1

                if g.highl:
                    if coord_x %% g.highl_spacing == 0 or coord_y %% g.highl_spacing == 0:
                        if coord_x %% g.highl_spacing == 0 xor coord_y %% g.highl_spacing == 0:
                            hl_col.a = uint8(255/100 * toFloat(g.highl_trsp))
                        else:
                            hl_col.a = uint8(toInt(255/100 * toFloat(g.highl_trsp)) * 2) # double

                        for xx in ((cx - 1) * g.cell_size[0] + 1)..cx * g.cell_size[0]:
                            for yy in ((cy - 1) * g.cell_size[1] + 1)..cy * g.cell_size[1]:
                                img[xx - 1 + g.sep_offset[0], yy - 1 + g.sep_offset[1]] = hl_col

    var col = parseHtmlColor(g.sep_col)
    for cx in 1..g.cell_count[0]:
        for cy in 1..g.cell_count[1]:
            for cx2 in ((cx - 1) * g.cell_size[0] + 1)..cx * g.cell_size[0]:
                for sep in 1..g.sep_thickness:
                    setColor(img, cx2 - 1 + g.sep_offset[0], cy * g.cell_size[1] - 1 * sep + g.sep_offset[1], col)
    for cy in 1..g.cell_count[1]:
        for cx in 1..g.cell_count[0]:
            for cy2 in ((cy - 1) * g.cell_size[1] + 1)..cy * g.cell_size[1]:
                for sep in 1..g.sep_thickness:
                    setColor(img, cx * g.cell_size[0] - 1 * sep + g.sep_offset[0], cy2 - 1 + g.sep_offset[1], col)
    echo g.cell_count
    echo g.cell_size
    echo g.sep_thickness
    echo g.sep_col
    echo g.sep_offset
    echo g.coords
    echo g.coords_start
    echo g.highl
    # var col = parseHexAlpha(g.sep_col).asRgbx()
    # col.a = 0-255 (uint8)
    # img[(0, 0)](col) # see pixies/images, `[]=` option with SomeColor
    echo g.highl_bg
    echo g.highl_trsp
    echo g.highl_font
    echo g.highl_cols
    writeFile(img, "grid.png")