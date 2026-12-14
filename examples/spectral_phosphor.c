/*
 * Spectral Phosphor syntax preview
 *
 * Open this file in Neovim with minmax-phosphor enabled.
 * It intentionally exercises common C syntax groups and Tree-sitter captures.
 */

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#define APP_NAME "spectral-phosphor"
#define MAX_SAMPLES 8U
#define SCALE_FACTOR 1.25

typedef enum {
    COLOR_GREEN,
    COLOR_CYAN,
    COLOR_VIOLET,
    COLOR_AMBER,
} Color;

typedef struct {
    const char *name;
    uint32_t value;
    bool enabled;
} Sample;

typedef struct {
    Sample samples[MAX_SAMPLES];
    size_t count;
    Color active_color;
} Palette;

static const char *color_name(Color color)
{
    switch (color) {
    case COLOR_GREEN:
        return "phosphor green";
    case COLOR_CYAN:
        return "spectral cyan";
    case COLOR_VIOLET:
        return "expressive violet";
    case COLOR_AMBER:
        return "warm amber";
    default:
        return "unknown";
    }
}

static uint32_t scale_value(uint32_t value, double scale)
{
    return (uint32_t)((double)value * scale);
}

static bool palette_add(Palette *palette, const char *name,
                        uint32_t value, bool enabled)
{
    if (palette == NULL || name == NULL) {
        return false;
    }

    if (palette->count >= MAX_SAMPLES) {
        return false;
    }

    palette->samples[palette->count++] = (Sample) {
        .name = name,
        .value = value,
        .enabled = enabled,
    };

    return true;
}

static void palette_print(const Palette *palette)
{
    if (palette == NULL) {
        return;
    }

    printf("%s | active: %s\n", APP_NAME,
           color_name(palette->active_color));

    for (size_t i = 0; i < palette->count; ++i) {
        const Sample *sample = &palette->samples[i];

        printf("  %-12s 0x%08X %s\n",
               sample->name,
               sample->value,
               sample->enabled ? "enabled" : "disabled");
    }
}

int main(void)
{
    Palette palette = {
        .count = 0,
        .active_color = COLOR_GREEN,
    };

    const uint32_t phosphor_green = UINT32_C(0xB8E49B);
    const uint32_t spectral_cyan = UINT32_C(0x83D9D0);
    const uint32_t expressive_violet = UINT32_C(0xBDA7F2);
    const uint32_t warm_amber = UINT32_C(0xF2AD72);

    (void)palette_add(&palette, "green", phosphor_green, true);
    (void)palette_add(&palette, "cyan", spectral_cyan, true);
    (void)palette_add(&palette, "violet", expressive_violet, true);
    (void)palette_add(&palette, "amber", warm_amber, false);

    const double scale = SCALE_FACTOR;
    const uint32_t preview_value = scale_value(phosphor_green, scale);

    // TODO: Compare the rendered syntax colors at normal and high contrast.
    // FIXME: Check whether muted comments remain readable on the base surface.
    // NOTE: The green signature should stand out without coloring every identifier.

    printf("Scaled preview value: 0x%08X\n", preview_value);
    printf("Escapes: newline=\\n tab=\\t quote=\\\"\n");

    palette_print(&palette);
    return 0;
}

/*
 * Documentation-style comment:
 * The primary foreground is neutral; spectral hues carry syntax meaning.
 */
