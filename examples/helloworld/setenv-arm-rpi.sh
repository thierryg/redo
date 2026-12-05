#
# Settings for ARM support on the Raspberry Pi
#

export ARM_TOOLCHAIN_PATH="/home/tgayet/x-tools/arm-rpi-linux-gnueabi/bin"
export PREFIX="arm-rpi-linux-gnueabi"

# ------------------------------------------------------

# Define the cross-compilation toolchain tools
export CC="${ARM_TOOLCHAIN_PATH}/${PREFIX}-gcc"
export CPP="${ARM_TOOLCHAIN_PATH}/${PREFIX}-cpp"
export AR="${ARM_TOOLCHAIN_PATH}/${PREFIX}-ar"

# Update the compiler flags
export CFLAGS="${CFLAGS} --sysroot=${SYSROOT} -I${SYSROOT}/usr/include -I${ANDROID_PREFIX}/include -I${DEV_PREFIX}/android/bionic"
export CPPFLAGS="${CFLAGS}"
export LDFLAGS="${LDFLAGS} -L${SYSROOT}/usr/lib -L${ANDROID_PREFIX}/lib"
if test ${DEBUG}; then
    # Debug mode: include debug symbols
    export CFLAGS="$CFLAGS -g -Wall -Wfatal-errors -Werror -Wno-unused"
else
    # Release mode: strip debug symbols and optimize
    export CFLAGS="$CFLAGS -O2"
    export CPPFLAGS="$CPPFLAGS -DNDEBUG"
fi

# Update the prompt to show the current target architecture (zsh syntax)
label="[CC ARM]"
export ORIG_PS1=${ORIG_PS1:-$PS1}
export PS1="%F{yellow}$label%f$ORIG_PS1"
