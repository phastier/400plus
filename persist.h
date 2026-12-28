#ifndef PERSIST_H_
#define PERSIST_H_

#define PERSIST_FILENAME "PERSIST"
#define PERSIST_VERSION  0x01

#include <stdint.h>
#include "exposure.h"
#include "scripts.h"

typedef struct {
	ec_t      ev_comp;     // Exposure compensation for AutoISO + M
	int32_t   last_script; // PERSIST v1 stores a 32-bit script ID even with short enums
	int       last_page;   // Last page visited in main menu
	int       aeb;         // AEB being used
	int       last_aeb;    // Last AEB used
} persist_t;

extern persist_t persist;

extern int  persist_read (void);
extern void persist_write(void);

#endif
