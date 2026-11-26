// Parametric enclosure for the ESP32 APOD project.
// Units: millimetres. The display module is 66 x 40 x 5 mm (LaskaKit listing).
// Board and hole dimensions below use the measurements supplied for this build.

part = "assembly"; // [assembly, body, lid]

case_width = 78;
case_height = 54;
wall = 2.5;
front_wall = 2;

// Clear interior depth between the display front wall and rear lid.
internal_depth = 40;

display_pcb_width = 66;
display_pcb_height = 40;
display_module_thickness = 5;
display_opening_width = 55;
display_opening_height = 40;
display_hole_pitch_x = 61;
display_hole_pitch_y = 35;
display_hole_diameter = 3;
display_hole_inset_x = (display_pcb_width-display_hole_pitch_x)/2;
display_hole_inset_y = (display_pcb_height-display_hole_pitch_y)/2;
display_mount_diameter = 5;
display_mount_pilot_diameter = 2.1;

// ESP32 board dimensions from the supplied product image. Confirm hole spacing.
esp_board_length = 54; // along case X, USB connector at the -X end
esp_board_depth = 28; // along case Z after turning the board 90 degrees
esp_board_height = 10; // overall component/pin height; clearance reference
esp_hole_pitch_x = 47;
esp_hole_pitch_z = 23;
esp_hole_diameter = 3;
esp_hole_inset_x = (esp_board_length-esp_hole_pitch_x)/2;
esp_hole_inset_z = (esp_board_depth-esp_hole_pitch_z)/2;
board_mount_spacer = 5;
board_mount_diameter = 5;
board_mount_pilot_diameter = 2.1;
esp_board_z_start = display_module_thickness + 2;
esp_board_center_z = esp_board_z_start + esp_board_depth/2;
board_mount_y = case_height/2 - wall - board_mount_spacer;
case_depth = front_wall + internal_depth;

// USB-C opening in the -X side wall.
usb_opening_width = 6; // along Y: USB-C shell height
usb_opening_height = 12; // along Z: USB-C shell width with print clearance
// USB port aligns with the ESP32 board mounted beneath the top wall.
usb_center_y = board_mount_y + 1.5;
usb_center_z = esp_board_center_z;

// Back cover screws (M2.5 self-tapping screws recommended).
post_diameter = 6.5;
pilot_diameter = 2.1;
pilot_depth = 8;
lid_hole_diameter = 2.9;
lid_thickness = 2;
lid_gap = 6; // separation in assembly preview

corner_x = case_width / 2 - wall - post_diameter / 2 + 0.5;
corner_y = case_height / 2 - wall - post_diameter / 2 + 0.5;
// Move the upper-left screw boss away from the USB-C cutout and ESP32 board.
screw_points = [
    [-corner_x, -corner_y],
    [ corner_x, -corner_y],
    [ corner_x,  corner_y],
    [ case_width/2-15.5, case_height/2-3.25]
];
$fn = 48;

module screw_posts() {
    for (p = screw_points)
        translate([p[0], p[1], front_wall])
            cylinder(h=case_depth-front_wall, d=post_diameter);
}

module display_mounts() {
    // Posts end at the rear of the 5 mm display module; its screen face is
    // flush with the outside front. Hole pitches come from user measurements.
    for (x = [-1, 1], y = [-1, 1])
        translate([x*(display_pcb_width/2-display_hole_inset_x),
                   y*(display_pcb_height/2-display_hole_inset_y), front_wall])
            cylinder(h=display_module_thickness-front_wall, d=display_mount_diameter);
}

module esp_board_guides() {
    // The ESP32 PCB stands perpendicular to the display (XZ plane), attached
    // by four bosses to the inside of the +Y/top wall. Components face the
    // wall; header pins point into the enclosure. Boss axes are along Y.
    // The PCB USB end aligns with the inner side wall; the 2 mm connector
    // projection enters the 2.5 mm wall and leaves it nearly flush outside.
    board_center_x = -(case_width / 2 - wall - esp_board_length / 2);
    for (x = [-1, 1], z = [-1, 1])
        translate([board_center_x + x*(esp_board_length/2-esp_hole_inset_x),
                   case_height/2-wall+0.1,
                   esp_board_center_z + z*(esp_board_depth/2-esp_hole_inset_z)])
            rotate([90, 0, 0])
                cylinder(h=board_mount_spacer+0.1, d=board_mount_diameter);
}

module body() {
    difference() {
        union() {
            difference() {
                // Front is at Z=0; the rear is open at Z=case_depth.
                translate([-case_width/2, -case_height/2, 0])
                    cube([case_width, case_height, case_depth]);
                translate([-case_width/2+wall, -case_height/2+wall, front_wall])
                    cube([case_width-2*wall, case_height-2*wall, case_depth]);

                // Display aperture through the front.
                translate([-display_opening_width/2,
                           -display_opening_height/2, -0.1])
                    cube([display_opening_width, display_opening_height,
                          front_wall+0.2]);

                // USB-C connector faces -X; align this cutout to the real board.
                translate([-case_width/2-0.1,
                           usb_center_y-usb_opening_width/2,
                           usb_center_z-usb_opening_height/2])
                    cube([wall+0.2, usb_opening_width, usb_opening_height]);
            }
            screw_posts();
            display_mounts();
            esp_board_guides();
        }

        // Blind screw pilots entered from the open rear.
        for (p = screw_points)
            translate([p[0], p[1], case_depth-pilot_depth])
                cylinder(h=pilot_depth+0.1, d=pilot_diameter);

        // Display fastener pilots, entered from the rear through its PCB holes.
        for (x = [-1, 1], y = [-1, 1])
            translate([x*(display_pcb_width/2-display_hole_inset_x),
                       y*(display_pcb_height/2-display_hole_inset_y), front_wall])
                cylinder(h=display_module_thickness-front_wall+0.1,
                         d=display_mount_pilot_diameter);

        // Board fastener pilots run along Y through the perpendicular PCB holes.
        board_center_x = -(case_width / 2 - wall - esp_board_length / 2);
        for (x = [-1, 1], z = [-1, 1])
            translate([board_center_x + x*(esp_board_length/2-esp_hole_inset_x),
                       board_mount_y,
                       esp_board_center_z + z*(esp_board_depth/2-esp_hole_inset_z)])
                rotate([-90, 0, 0])
                    cylinder(h=board_mount_spacer+0.2, d=board_mount_pilot_diameter);
    }
}

module lid() {
    difference() {
        translate([-case_width/2, -case_height/2, 0])
            cube([case_width, case_height, lid_thickness]);
        for (p = screw_points)
            translate([p[0], p[1], -0.1])
                cylinder(h=lid_thickness+0.2, d=lid_hole_diameter);
    }
}

if (part == "body") {
    body();
} else if (part == "lid") {
    lid();
} else {
    body();
    translate([0, 0, case_depth+lid_gap]) lid();
}
