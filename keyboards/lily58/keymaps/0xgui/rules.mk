EXTRAKEY_ENABLE = yes

ifeq ($(strip $(OLED_ENABLE)), yes)
    SRC += lib/logo_reader.c
endif
