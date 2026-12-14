ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = Roblox

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Bloxstrap
Bloxstrap_FILES = Tweak.xm
Bloxstrap_FRAMEWORKS = UIKit
Bloxstrap_CFLAGS = -fobjc-arc
Bloxstrap_PRIVATE_FRAMEWORKS =

include $(THEOS_MAKE_PATH)/tweak.mk
