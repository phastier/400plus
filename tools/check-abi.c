/* Compile with the firmware flags. No code from this file enters AUTOEXEC. */
#include <vxworks.h>
#include "firmware.h"
#include "firmware/fio.h"
#include "main.h"
#include "cmodes.h"
#include "persist.h"

#define SIZE(type, n) _Static_assert(sizeof(type) == (n), "size of " #type)
#define OFFSET(type, field, n) \
    _Static_assert(__builtin_offsetof(type, field) == (n), #type "." #field)
#define SIGNATURE(name, type) \
    _Static_assert(__builtin_types_compatible_p(__typeof__(&name), type), #name)

#if !defined(__ARM_ARCH_5TE__) || !defined(__ARMEL__) || !defined(__SOFTFP__) || defined(__thumb__)
#error Expected ARMv5TE, ARM state, little-endian, software floating point
#endif

SIZE(int, 4);
SIZE(long, 4);
SIZE(void *, 4);
SIZE(action_t, 4);
SIZE(size_t, 4);
SIZE(STATUS, 4);
SIZE(FUNCPTR, 4);

/* Canon RAM layouts from firmware/camera.h. */
SIZE(vram_info_t, 0x14);
OFFSET(vram_info_t, pitch, 8);
SIZE(lens_info_t, 12);
OFFSET(lens_info_t, name, 8);
SIZE(dpr_data_t, 0x194);
OFFSET(dpr_data_t, ae, 0);
OFFSET(dpr_data_t, tv_val, 0x1c);
OFFSET(dpr_data_t, iso, 0x28);
OFFSET(dpr_data_t, language, 0x5c);
OFFSET(dpr_data_t, img_format, 0x74);
OFFSET(dpr_data_t, cf_emit_flash, 0xac);
OFFSET(dpr_data_t, status_busy_flag, 0x12c);
OFFSET(dpr_data_t, cf_tft_on_power_on, 0x188);
OFFSET(dpr_data_t, field_190, 0x190);

/* Pin the local declarations, not the unverified ROM implementations. */
SIGNATURE(CreateTask, int *(*)(const char *, int, int, action_t, long));
SIGNATURE(CreateMessageQueue, int *(*)(const char *, int));
SIGNATURE(ReceiveMessageQueue, int (*)(void *, void *, int));
SIGNATURE(TryPostMessageQueue, int (*)(void *, void *, int));
SIGNATURE(FIO_ReadFile, int (*)(int, void *, size_t));
SIGNATURE(FIO_WriteFile, int (*)(int, void *, size_t));

/* GCC 16 development baseline. Revisit alongside any file version change. */
_Static_assert(SETTINGS_VERSION == 0x4a && SNAPSHOT_VERSION == 6 &&
               PERSIST_VERSION == 1, "review saved file formats");
SIZE(settings_t, 276);
SIZE(menu_order_t, 268);
SIZE(named_temps_t, 1092);
SIZE(cmodes_config_t, 628);
OFFSET(cmodes_config_t, names, 88);
OFFSET(cmodes_config_t, assign, 600);
SIZE(snapshot_t, 948);
OFFSET(snapshot_t, settings, 404);
OFFSET(snapshot_t, menu_order, 680);
/* 20160404-10 writes a 4-byte version followed by this 20-byte payload. */
SIZE(persist_t, 20);
SIZE(((persist_t *)0)->last_script, 4);
OFFSET(persist_t, ev_comp, 0);
OFFSET(persist_t, last_script, 4);
OFFSET(persist_t, last_page, 8);
OFFSET(persist_t, aeb, 12);
OFFSET(persist_t, last_aeb, 16);
