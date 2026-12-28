.DEFAULT_GOAL := all
.DELETE_ON_ERROR:
CROSS_COMPILE ?= arm-none-eabi-
CC := $(CROSS_COMPILE)gcc
OBJCOPY := $(CROSS_COMPILE)objcopy
ARCH := -mcpu=arm946e-s -marm -mfloat-abi=soft
ifdef RELEASE
VERSION := VER-$(RELEASE)
RELNAME := 400plus-$(RELEASE)
CPPFLAGS += -DRELEASE
else
VERSION := REV-$(shell git rev-parse --short HEAD 2>/dev/null || echo unknown)
endif

CPPFLAGS += -DUSE_FONT_SMALL -DVERSION='"$(VERSION)"' -nostdinc -Ivxworks
CFLAGS += -std=gnu99 -Os -ffreestanding -fomit-frame-pointer -fno-strict-aliasing \
          -fdata-sections -ffunction-sections -Wall -Werror -Wmissing-prototypes \
          -Wno-char-subscripts
LDFLAGS += -nostdlib -T link.script -Wl,-Map,autoexec.map,--gc-sections,--build-id=none

ASM := $(wildcard *.S vxworks/*.S firmware/*.S)
SRC := $(wildcard *.c vxworks/*.c firmware/*.c)
OBJ := $(addprefix build/,$(ASM:.S=.o) $(SRC:.c=.o))
COMPILE := $(CC) $(ARCH) $(CPPFLAGS) -MMD -MP
.PHONY: all check check-abi clean install release template FORCE
all: check languages.ini

# Make 3.81 can miss timestamp changes within one second. Explicitly
# invalidate the whole chain when the previous build used different flags.
CONFIG := $(shell printf '%s\n' "$(COMPILE) $(CFLAGS) $(ASFLAGS) $(LDFLAGS)" | cksum | awk '{print $$1}')
ifneq ($(CONFIG),$(shell cat build/config 2>/dev/null))
$(OBJ) AUTOEXEC.arm.elf AUTOEXEC.BIN: FORCE
endif

build/prepare: FORCE
	@mkdir -p build/firmware build/vxworks
	@printf '%s\n' "$(CONFIG)" > build/config.tmp
	@cmp -s build/config.tmp build/config || rm -f build/config

build/%.o: %.c Makefile | build/prepare
	@$(COMPILE) $(CFLAGS) -c $< -o $@

build/%.o: %.S Makefile | build/prepare
	@$(COMPILE) $(ASFLAGS) -c $< -o $@

AUTOEXEC.arm.elf: $(OBJ) link.script
	@$(CC) $(ARCH) $(LDFLAGS) -o $@ $(OBJ) -lgcc
	@mv build/config.tmp build/config

AUTOEXEC.BIN: AUTOEXEC.arm.elf
	$(OBJCOPY) -O binary $< $@

check-abi:
	@$(CC) $(ARCH) $(CPPFLAGS) $(CFLAGS) -I. -fsyntax-only tools/check-abi.c

check: check-abi AUTOEXEC.BIN
	@sh tools/check-image.sh "$(CROSS_COMPILE)"

languages.ini: languages.h languages/lang_tool.pl $(filter-out languages/new_lang.ini,$(wildcard languages/*.ini))
	@./languages/lang_tool.pl -q -f languages -l languages.h -o $@

template:
	@./languages/lang_tool.pl -q -f languages -l languages.h -g

clean:
	rm -rf build
	rm -f AUTOEXEC.arm.elf AUTOEXEC.BIN autoexec.map languages.ini

-include $(OBJ:.o=.d)

install: all
ifdef INSTALL_HOST
	@curl -s http://$(INSTALL_HOST)/upload.cgi?UPDIR=/                                | fgrep -io SUCCESS
	@curl -s -F file=@AUTOEXEC.BIN -F submit=submit http://$(INSTALL_HOST)/upload.cgi | fgrep -io SUCCESS

	@curl -s http://$(INSTALL_HOST)/upload.cgi?UPDIR=/400PLUS                          | fgrep -io SUCCESS
	@curl -s -F file=@languages.ini -F submit=submit http://$(INSTALL_HOST)/upload.cgi | fgrep -io SUCCESS
endif
ifdef INSTALL_PATH
	@install -m 644 AUTOEXEC.BIN "$(INSTALL_PATH)/"
	@mkdir -p "$(INSTALL_PATH)/400PLUS"
	@install -m 644 languages.ini "$(INSTALL_PATH)/400PLUS/"
	@umount "$(INSTALL_PATH)"
endif

# Package the Git index in a private directory. Never run install from release.
release:
ifndef RELEASE
	@echo "Usage: make release RELEASE=YYYYMMDD-NN" >&2; exit 1
else
	@set -eu; \
	tmp=$$(mktemp -d "$$PWD/build-release.XXXXXXXX"); \
	trap 'rm -rf "$$tmp"' EXIT; \
	git checkout-index -a --prefix="$$tmp/$(RELNAME)/src/"; \
	cd "$$tmp"; \
	zip -qr "$(RELNAME).src.zip" "$(RELNAME)/src"; \
	$(MAKE) -C "$(RELNAME)/src" all RELEASE="$(RELEASE)"; \
	mkdir "$(RELNAME)/bin"; \
	cp "$(RELNAME)/src/AUTOEXEC.BIN" "$(RELNAME)/src/languages.ini" "$(RELNAME)/bin/"; \
	zip -qr "$(RELNAME).bin.zip" "$(RELNAME)/bin"; \
	mv "$(RELNAME).src.zip" "$(RELNAME).bin.zip" ..
endif
