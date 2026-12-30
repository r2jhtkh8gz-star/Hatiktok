ARCHS = arm64
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Hatiktok

Hatiktok_FILES = Tweak.x $(filter-out SecurityViewController.m, $(wildcard *.m)) $(wildcard JGProgressHUD/*.m)
Hatiktok_FRAMEWORKS = UIKit Foundation CoreGraphics Photos CoreServices SystemConfiguration SafariServices Security QuartzCore
Hatiktok_CFLAGS = -fobjc-arc -Wno-unused-variable -Wno-unused-value -Wno-deprecated-declarations -Wno-nullability-completeness -Wno-unused-function -Wno-incompatible-pointer-types
Hatiktok_CFLAGS = -fobjc-arc -fmodules -Wno-unused-variable -Wno-unused-value -Wno-deprecated-declarations -Wno-nullability-completeness -Wno-unused-function -Wno-incompatible-pointer-types


include $(THEOS_MAKE_PATH)/tweak.mk
