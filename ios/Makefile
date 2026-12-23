ARCHS = arm64
TARGET = iphone:clang:latest:13.0
include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = NexoLokuMenu
NexoLokuMenu_FILES = NexoLokuMenu.mm
NexoLokuMenu_CFLAGS = -I$(IMGUI_DIR) -fvisibility=default -fobjc-arc
NexoLokuMenu_CCFLAGS = -std=c++17
NexoLokuMenu_FRAMEWORKS = Foundation UIKit CoreFoundation
NexoLokuMenu_LDFLAGS = -undefined dynamic_lookup -Wl,-not_for_dyld_shared_cache
NexoLokuMenu_INSTALL_PATH = /usr/lib

include $(THEOS_MAKE_PATH)/library.mk
