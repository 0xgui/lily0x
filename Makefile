.DEFAULT_GOAL := build
.NOTPARALLEL:

keymap := keyboards/lily58/keymaps/0xgui
firmware := lily58_rev1_0xgui.hex
prepare := scripts/prepare-qmk.sh patches/avr-gcc.patch
cache_key := $(shell sha256sum $(prepare) | sha256sum | cut -c1-16)
qmk_dir := .build/qmk-$(cache_key)

.PHONY: build flash-left flash-right lily58/rev1\:0xgui lily58/rev1\:0xgui\:avrdude-split-left lily58/rev1\:0xgui\:avrdude-split-right

flash-left: flash_suffix = :avrdude-split-left
flash-right: flash_suffix = :avrdude-split-right

build flash-left flash-right: $(qmk_dir)/.ready
	mkdir -p $(qmk_dir)/$(keymap)
	set -e; for file in config.h keymap.c rules.mk; do \
		if ! cmp -s "$(keymap)/$$file" "$(qmk_dir)/$(keymap)/$$file"; then \
			cp "$(keymap)/$$file" "$(qmk_dir)/$(keymap)/$$file"; \
		fi; \
	done
	$(MAKE) -C $(qmk_dir) lily58/rev1:0xgui$(flash_suffix) SKIP_GIT=yes
	cp $(qmk_dir)/$(firmware) $(firmware)

lily58/rev1\:0xgui: build
lily58/rev1\:0xgui\:avrdude-split-left: flash-left
lily58/rev1\:0xgui\:avrdude-split-right: flash-right

$(qmk_dir)/.ready: $(prepare)
	sh scripts/prepare-qmk.sh $(qmk_dir)
