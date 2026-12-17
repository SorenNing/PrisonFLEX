TARGET = iphone:clang:16.5:15.0
ARCHS = arm64e
THEOS_PACKAGE_SCHEME = roothide
FINALPACKAGE = 1
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = PrisonFLEX
PrisonFLEX_FILES = PrisonFLEXLoader.xm $(shell find FLEX/Classes -type f \( -name '*.m' -o -name '*.mm' -o -name '*.c' \) ! -path '*/Headers/*')
PrisonFLEX_CFLAGS = -IFLEX/Classes -IFLEX/Classes/Headers -IFLEX/Classes/Utility -IFLEX/Classes/ExplorerInterface -IFLEX/Classes/Manager -IFLEX/Classes/Toolbar -IFLEX/Classes/Core -IFLEX/Classes/Core/Controllers -IFLEX/Classes/Core/Views -IFLEX/Classes/GlobalStateExplorers -IFLEX/Classes/ObjectExplorers -IFLEX/Classes/ViewHierarchy -fobjc-arc -Wno-deprecated-declarations -Wno-unsupported-availability-guard
PrisonFLEX_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore ImageIO AVFoundation Security SceneKit UserNotifications WebKit
PrisonFLEX_LDFLAGS = -lz -lsqlite3
include $(THEOS_MAKE_PATH)/tweak.mk
