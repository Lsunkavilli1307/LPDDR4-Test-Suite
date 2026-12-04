# SPDX-License-Identifier: GPL-2.0-only
# Out-of-tree build of emctool. Run on the Jetson Nano (native build):
#   make                 # uses the running kernel's headers
#   make KDIR=/path      # or a specific kernel build tree
obj-m += emctool.o

KDIR ?= /lib/modules/$(shell uname -r)/build

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) clean

.PHONY: all clean
