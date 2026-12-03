/* Internal boot configuration shared by the desktop driver and the runtime session layer. */
#ifndef RT_BOOT_H
#define RT_BOOT_H

#include <stdint.h>

#include "rt_frames.h"
#include "rt_host.h"

/* Host-independent configuration container. The pointed-to strings remain caller-owned. */
typedef struct {
    const char *image, *disc, *ms0;
    uint32_t max_hle, cpu_ms, wall_ms;
    FrameOptions frames;
    HostOptions host;
    int profile, cpu_set, wall_set;
    const char *wav;
    int mute, music_vol, sfx_vol;
} RtBootConfig;

#endif
