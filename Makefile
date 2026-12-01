export THEOS_PACKAGE_SCHEME = rootless
TARGET = iphone:clang:latest:15.0
ARCHS = arm64 arm64e
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = PhantomLocation
PhantomLocation_FILES = Tweak.x
PhantomLocation_CFLAGS = -fobjc-arc -Wall
PhantomLocation_FRAMEWORKS = Foundation CoreLocation
include $(THEOS_MAKE_PATH)/tweak.mk
SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
