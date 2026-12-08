# Minimal iOS dynamic-library build.
# GitHub Actions uses Xcode's iPhoneOS SDK to compile this target.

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
		-miphoneos-version-min=15.0 \
		-install_name @rpath/$(TARGET).dylib \
		-framework Foundation \
		-framework UIKit \
		$(SOURCE) \
		-o $(OUTPUT)
	codesign --force --sign - $(OUTPUT)

clean:
	rm -rf build
