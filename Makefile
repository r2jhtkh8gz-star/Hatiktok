ARCHS = arm64
TARGET := iphone:clang:latest:15.0
STRIP = 0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Hatiktok

Hatiktok_FILES = Tweak.x $(wildcard *.m) $(wildcard JGProgressHUD/*.m)
Hatiktok_FRAMEWORKS = UIKit Foundation CoreGraphics Photos CoreServices SystemConfiguration SafariServices Security QuartzCore LocalAuthentication
Hatiktok_CFLAGS = -fobjc-arc -fmodules -Wno-atimport-in-framework-header -Wno-unused-variable -Wno-unused-value -Wno-deprecated-declarations -Wno-nullability-completeness -Wno-unused-function -Wno-incompatible-pointer-types
Hatiktok_LDFLAGS = -fuse-ld=lld

include $(THEOS_MAKE_PATH)/tweak.mk

