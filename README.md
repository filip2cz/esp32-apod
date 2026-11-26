# esp32-apod

## This project was vibecoded with Gemini Pro 3.1
https://share.gemini.google/rOalVXdOklmJ

## Hardware I used (it can work with other hardware tho)

### [ESP32-WROOM-32D USB-C](https://www.aliexpress.com/item/1005007160771703.html)
docs: [https://documentation.espressif.com/esp32-wroom-32d_esp32-wroom-32u_datasheet_en.pdf](https://documentation.espressif.com/esp32-wroom-32d_esp32-wroom-32u_datasheet_en.pdf)

### [LaskaKit_cz 2.2" 240x320 TFT display, ILI9341, SPI](https://www.laskakit.cz/240x320-barevny-lcd-tft-displej-2-2--spi/)

## 3D-printed enclosure

`display_case.scad` contains a parametric OpenSCAD enclosure for the display
and ESP32 board. The display opening is in the broad front face and the USB-C
cutout is in the left side wall. The rear is closed with a separate screw-on
lid. Open the file in OpenSCAD and set `part` to `"body"` or `"lid"` to export
each printable part; `"assembly"` shows both parts separated for preview.

The display module dimensions (66 x 40 x 5 mm) come from the LaskaKit product
listing. Measured display hole pitch is 61 x 35 mm (3 mm holes), and the full
front panel is 55 x 40 mm. The ESP32 mounts 5 mm behind the display module.
The supplied ESP32 image specifies a 54 x 28 x 10 mm,
30-pin CH340C USB-C board; its measured hole pitch is 47 x 23 mm (3 mm holes).
USB-C is centered on the short end and protrudes about 2 mm from the PCB. The
ESP32 board is turned 90 degrees behind the display and mounts to the inside
top wall, with USB-C exiting through the left side. Its 28 mm board dimension
runs along the enclosure depth; components face the wall and pin headers face
into the case. The internal depth is 40 mm.
The body is 42 mm deep; the rear lid adds 2 mm. Dimensions and hole pitches
are editable near the top of the SCAD file. Board mounting features derive
their positions from the measured pitches. One rear-lid screw boss is offset
from the corner to leave room for the USB-C opening and perpendicular ESP32.

## Wiring

| Display pin   | ESP32 pin |
| ------------- | --------- |
| VCC           | VIN       |
| GND           | GND       |
| CS            | D5        |
| RESET         | D22       |
| DC            | D21       |
| SDI(MOSI)     | D23       |
| SCK           | D18       |
| LED           | 3V3       |
| SDO(MISO)     | D19       |
