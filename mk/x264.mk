X264_VERSION=stable

build/inst/%/lib/pkgconfig/x264.pc: build/x264-$(X264_VERSION)/build-%/config.h
	cd build/x264-$(X264_VERSION)/build-$* && \
		emmake $(MAKE) install-lib-static

build/x264-$(X264_VERSION)/build-%/config.h: build/x264-$(X264_VERSION)/configure | build/inst/%/cflags.txt
	mkdir -p build/x264-$(X264_VERSION)/build-$*
	cd build/x264-$(X264_VERSION)/build-$* && \
		emconfigure ../../x264-$(X264_VERSION)/configure \
		--prefix="$(PWD)/build/inst/$*" \
		--host=mipsel-linux-gnu \
		--enable-static \
		--disable-cli \
		--disable-asm \
		--disable-thread \
		--disable-opencl \
		--disable-swscale \
		--disable-lavf \
		--disable-ffms \
		--disable-gpac \
		--disable-lsmash \
		--bit-depth=8 \
		--extra-cflags="$(OPTFLAGS) `cat $(PWD)/build/inst/$*/cflags.txt`"
	touch $@

extract: build/x264-$(X264_VERSION)/configure

build/x264-$(X264_VERSION)/configure: build/x264-$(X264_VERSION).tar.bz2
	cd build && tar jxf x264-$(X264_VERSION).tar.bz2
	touch $@

build/x264-$(X264_VERSION).tar.bz2:
	mkdir -p build
	curl https://code.videolan.org/videolan/x264/-/archive/$(X264_VERSION)/x264-$(X264_VERSION).tar.bz2 -L -o $@

x264-release:
	cp build/x264-$(X264_VERSION).tar.bz2 $(RELEASE_DIR)/libav.js-$(LIBAVJS_VERSION)$(RELEASE_SUFFIX)/sources/

.PRECIOUS: \
	build/inst/%/lib/pkgconfig/x264.pc \
	build/x264-$(X264_VERSION)/build-%/config.h \
	build/x264-$(X264_VERSION)/configure
