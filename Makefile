
# Prismatic iOS dynamic-library build

TARGET := Prismatic
SOURCE := Prismatic.m
OUTPUT := build/$(TARGET).dylib

SDK := $(shell xcrun --sdk iphoneos --show-sdk-path)
CLANG := xcrun --sdk iphoneos clang

.PHONY: all clean

all:
	mkdir -p build
	$(CLANG) -fobjc-arc -dynamiclib \
		-isysroot "$(SDK)" \
		-arch arm64 \
		-miphoneos-version-min=26.0 \
		-install_name @rpath/$(TARGET).dylib \
		-framework Foundation \
		-framework UIKit \
		-framework QuartzCore \
		$(SOURCE) \
		-o $(OUTPUT)
	codesign --force --sign - $(OUTPUT)

clean:
	rm -rf build
