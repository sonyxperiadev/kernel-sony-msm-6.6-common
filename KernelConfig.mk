# Copyright 2015 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Kernels built by build-kernels-kleaf.py: the GKI (kernel + system_dlkm
# modules) is shared by all platforms of a page size, the rest is per
# platform. The module lists of prebuilt.mk are in load order: they are
# both the modules of an image and its modules.load.
PLATFORM_KERNEL_OUT := $(KERNEL_PATH)/common-kernel/$(PRODUCT_PLATFORM)
include $(PLATFORM_KERNEL_OUT)/prebuilt.mk

ifeq ($(SOMC_KERNEL_PAGE_SIZE),16k)
GKI_KERNEL_OUT := $(KERNEL_PATH)/common-kernel/gki-16k
# Only the 16 KiB kernel; userspace ELFs are 16 KiB aligned by default
# (PRODUCT_MAX_PAGE_SIZE_SUPPORTED), prebuilt vendor blobs must be too.
TARGET_BOOTS_16K := true
else
GKI_KERNEL_OUT := $(KERNEL_PATH)/common-kernel/gki
endif
include $(GKI_KERNEL_OUT)/prebuilt.mk

PRODUCT_COPY_FILES += \
    $(GKI_KERNEL_OUT)/kernel:kernel

BOARD_PREBUILT_DTBIMAGE_DIR := $(PLATFORM_KERNEL_OUT)/dtb/
BOARD_PREBUILT_DTBOIMAGE := $(PLATFORM_KERNEL_OUT)/dtbo-$(TARGET_DEVICE).img

# Platform kernel cmdline and bootconfig (msm-kernel/somc/<platform>.bzl).
BOARD_KERNEL_CMDLINE += $(SOMC_KERNEL_CMDLINE)
BOARD_BOOTCONFIG += $(SOMC_KERNEL_BOOTCONFIG)

# First stage (vendor_boot ramdisk), loaded by first stage init; also in
# recovery (no modules.load.recovery, so init falls back to modules.load).
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := \
    $(addprefix $(PLATFORM_KERNEL_OUT)/vendor_ramdisk/,$(SOMC_KERNEL_VENDOR_RAMDISK_MODULES))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(SOMC_KERNEL_VENDOR_RAMDISK_MODULES)

# vendor_dlkm: all vendor modules, so depmod resolves the first stage ones
# too; only the second stage ones are loaded from there (vendor_modprobe.rc).
BOARD_VENDOR_KERNEL_MODULES := \
    $(addprefix $(PLATFORM_KERNEL_OUT)/vendor_dlkm/,$(SOMC_KERNEL_VENDOR_MODULES))
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(SOMC_KERNEL_VENDOR_MODULES)
BOARD_VENDOR_KERNEL_MODULES_BLOCKLIST_FILE := $(PLATFORM_KERNEL_OUT)/vendor_dlkm/modules.blocklist

# system_dlkm: GKI modules (vendor_modprobe.rc).
BOARD_SYSTEM_KERNEL_MODULES := \
    $(addprefix $(GKI_KERNEL_OUT)/system_dlkm/,$(SOMC_GKI_SYSTEM_MODULES))
BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(SOMC_GKI_SYSTEM_MODULES)
BOARD_SYSTEM_KERNEL_MODULES_BLOCKLIST_FILE := $(PLATFORM_KERNEL_OUT)/system_dlkm.modules.blocklist
