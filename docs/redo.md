---
title: "Discovering the redo Build System"
subtitle: "Although GNU make has become the standard, redo was developed as an alternative meant to fill the gaps of the original tool. This article shows how to use it."
author: "Thierry GAYET — http://www.nextinnovation.org"
date: "February 2014 (English translation, December 2026)"
lang: en-US
---

> **About this translation.** This document is a US English technical
> translation of the French article *« A la découverte du système de build
> redo »* by Thierry GAYET (14 pages, February 2014). The original PDF is kept
> in `docs/fr/redo.fr.pdf`. Command output, file names and paths are reproduced
> as in the original; compiler messages that were shown in a French locale are
> given in their English form. Section numbers were made sequential (the
> original had two sections numbered 4). Translator's notes are marked
> *[Translator's note]*.

# 1. Introduction

Written in shell and Python scripts, **redo** is yet another competitor to
GNU make, based on a design by Daniel J. Bernstein (djb). A rewrite in C is
under way to make it even faster.

The idea behind redo was to reimplement the core of make in only 250 lines of
shell script. A lightweight version (the minimal subset of redo) was even
written that checks dependencies in only 150 lines of code, about 3 KB.

The name "redo" comes from the fact that, in the community, some 75 different
versions of "make" coexist under the same name, all trying to do the same
thing. A distinct name makes it clear which tool is meant. The result is a
small build system with dependency management that can be shipped inside the
projects themselves.

redo is distributed under the LGPLv2 license. The minimal version is released
into the public domain.

# 2. Getting Started with redo

The theory behind redo is almost magical: it can do everything make can do.
The implementation, however, is much simpler because the syntax is cleaner,
and you can do even more flexible things without resorting to ugly hacks.

Far from the automation and templates offered by Autotools, CMake and others,
redo is designed as a minimal yet fully functional system.

For this example we will use the following source files.

First, we need a `main()` entry point, defined in the file `main.c`:

<!-- include-code: c ../examples/helloworld/main.c -->

We also need a header, `extension.h`, which provides an external declaration
used by `main.c`:

<!-- include-code: c ../examples/helloworld/extension.h -->

Finally, to show a concrete example of modular programming, we define a
second source file, `extension.c`:

<!-- include-code: c ../examples/helloworld/extension.c -->

All three files are used during compilation.

Let's start by checking which version of redo is installed:

```console
$ redo --version
0.11
```

To begin, create a file named `default.o.do` that defines the behavior of the
default rule for the compilation step:

```sh
redo-ifchange $2.c
gcc -MD -MF $2.d -c -o $3 $2.c
read DEPS <$2.d
redo-ifchange ${DEPS#*:}
```

Next, define the file `helloworld.do`, which describes how to build the main
target, in this case our `helloworld` binary. In addition to the
dependencies, it describes the link step:

```sh
DEPS="main.o extension.o"
redo-ifchange $DEPS
gcc -o $3 $DEPS
```

The base name of the file, `helloworld`, is used as the name of the binary to
build, so name the `.do` file after whatever you want to build.

The binary's dependencies are the two files `main.o` and `extension.o`. The
default rule for building them comes from `default.o.do`.

At this point the directory should contain the following files:

```console
$ ls -al
total 32
drwxrwxr-x 2 tgayet tgayet 4096 Feb  1 12:38 .
drwxrwxr-x 7 tgayet tgayet 4096 Feb  1 12:37 ..
-rw-rw-r-- 1 tgayet tgayet  119 Feb  1 12:17 clean.do
-rw-rw-r-- 1 tgayet tgayet   91 Feb  1 11:30 default.o.do
-rw-rw-r-- 1 tgayet tgayet   34 Feb  1 11:54 extension.c
-rw-rw-r-- 1 tgayet tgayet   21 Feb  1 12:29 extension.h
-rw-rw-r-- 1 tgayet tgayet   62 Feb  1 11:58 helloworld.do
-rw-rw-r-- 1 tgayet tgayet   91 Feb  1 11:55 main.c
```

Running the build gives the following result:

```console
$ redo helloworld
redo helloworld
redo       main.o
main.c: In function 'main':
main.c:7:2: warning: format not a string literal and no format arguments [-Wformat-security]
redo       extension.o
```

Once the build has run, dependency files with a `.d` extension appear:

```console
$ ls -al
total 60
drwxrwxr-x 2 tgayet tgayet 4096 Feb  1 12:41 .
drwxrwxr-x 7 tgayet tgayet 4096 Feb  1 12:37 ..
-rw-rw-r-- 1 tgayet tgayet  119 Feb  1 12:17 clean.do
-rw-rw-r-- 1 tgayet tgayet   91 Feb  1 11:30 default.o.do
-rw-rw-r-- 1 tgayet tgayet   34 Feb  1 11:54 extension.c
-rw-rw-r-- 1 tgayet tgayet   35 Feb  1 12:41 extension.d
-rw-rw-r-- 1 tgayet tgayet   21 Feb  1 12:29 extension.h
-rw-rw-r-- 1 tgayet tgayet 1184 Feb  1 12:41 extension.o
-rwxrwxr-x 1 tgayet tgayet 8453 Feb  1 12:41 helloworld
-rw-rw-r-- 1 tgayet tgayet   62 Feb  1 11:58 helloworld.do
-rw-rw-r-- 1 tgayet tgayet   91 Feb  1 11:55 main.c
-rw-rw-r-- 1 tgayet tgayet  693 Feb  1 12:41 main.d
-rw-rw-r-- 1 tgayet tgayet 1432 Feb  1 12:41 main.o
```

We can look at these two files, which redo uses for dependency tracking:

```console
$ cat extension.d
extension.o.redo2.tmp: extension.c
$ cat main.d
main.o.redo2.tmp: main.c /usr/include/stdio.h /usr/include/features.h \
 /usr/include/x86_64-linux-gnu/bits/predefs.h \
 /usr/include/x86_64-linux-gnu/sys/cdefs.h \
 /usr/include/x86_64-linux-gnu/bits/wordsize.h \
 /usr/include/x86_64-linux-gnu/gnu/stubs.h \
 /usr/include/x86_64-linux-gnu/gnu/stubs-64.h \
 /usr/lib/gcc/x86_64-linux-gnu/4.6/include/stddef.h \
 /usr/include/x86_64-linux-gnu/bits/types.h \
 /usr/include/x86_64-linux-gnu/bits/typesizes.h /usr/include/libio.h \
 /usr/include/_G_config.h /usr/include/wchar.h \
 /usr/lib/gcc/x86_64-linux-gnu/4.6/include/stdarg.h \
 /usr/include/x86_64-linux-gnu/bits/stdio_lim.h \
 /usr/include/x86_64-linux-gnu/bits/sys_errlist.h extension.h
```

Updating the timestamp of the header `extension.h` to simulate a change
rebuilds only what is affected:

```console
$ touch extension.h
$ redo helloworld
redo helloworld
redo   main.o
main.c: In function 'main':
main.c:7:2: warning: format not a string literal and no format arguments [-Wformat-security]
```

Likewise, after updating the timestamp of the source file `extension.c`:

```console
$ touch extension.c
$ redo helloworld
redo helloworld
redo     extension.o
```

The `helloworld` binary was built as expected:

```console
$ ls -al helloworld
-rwxrwxr-x 1 tgayet tgayet 8453 Feb  1 12:45 helloworld
$ file helloworld
helloworld: ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked (uses shared libs), for
GNU/Linux 2.6.24, BuildID[sha1]=0xade40be9e76eddf06173a5286339890faa0a821e, not stripped
```

However, the `helloworld` target has to be named explicitly; it is not
associated with a default target. Running redo with no argument therefore
prints the following message:

```console
$ redo
redo no rule to make 'all'
```

Without the definition of the default target we have just created, we would
have gotten the following error message:

```console
$ redo helloworld.do
redo helloworld.do: exists and not marked as generated; not redoing.
```

*[Translator's note]* This second message actually comes from passing the
`.do` script itself as a target: redo refuses to rebuild a source file that
it did not generate.

We fix this by creating an `all.do` file that acts as the
default target:

<!-- include-code: sh ../examples/helloworld/all.do -->

Now redo can be called with no argument, and it forwards to the `helloworld`
target:

```console
$ redo
redo all
redo     helloworld
redo       main.o
main.c: In function 'main':
main.c:7:2: warning: format not a string literal and no format arguments [-Wformat-security]
redo       extension.o
redo     helloworld
```

For convenience, we also need a `clean.do` file to clean up the working tree.
It contains:

<!-- include-code: sh ../examples/helloworld/clean.do -->

Running it is straightforward:

```console
$ redo clean
redo clean
```

# 3. The Variables \$1, \$2 and \$3

Inside `.do` files, redo provides the variables `$1`, `$2` and `$3`, which
deserve some explanation:

| Variable | Description |
|---|---|
| `$1` | Name of the target file |
| `$2` | Base name of the target, without its extension |
| `$3` | Name of a temporary file that is renamed to the target file (only if the `.do` script does not return an error) |

A common question from redo users is: why not name these variables `$FILE`,
`$EXT` and `$OUT` instead of `$1`, `$2` and `$3`?

That seems tempting and easy, but unfortunately it would break backward
compatibility with djb's original design of redo.

Besides, longer names are not necessarily better. Learning what the three
numbers mean does not take long, and remember that makefiles and Perl have
also had strange single-character variable names for a long time. It is not
at all obvious that removing them would be an improvement. Think of `$@` and
`$^` in makefiles, for example.

# 4. Compiler and Linker Flags

The `default.o.do` file, which is the basis of the redo rules, can come in
several variants, for example one that includes the flags used when compiling
C or C++ code:

<!-- include-code: sh ../examples/helloworld/default.o.do -->

Note that in this example `gcc` has been replaced by the environment variable
`$CC`, which allows the same rule to work for both native builds and
cross-compilation. For a native build, you must therefore first export `CC`
in your environment:

```console
$ export CC=gcc
```

As for `CFLAGS` and `CPPFLAGS`, an undefined shell variable expands to an
empty string, so leaving them unset causes no problem at run time.

For the link step, you can also change the link command in the target file
`helloworld.do` to:

```sh
$CC $LDFLAGS -o $3 $objs $libs $LDLIBS
```

Here too, exporting `CC` matters for native linking; otherwise the wrong
linker would be invoked.

The complete `helloworld.do` used in the rest of this article is:

<!-- include-code: sh ../examples/helloworld/helloworld.do -->

# 5. Examples of Other Targets

For each target (all, clean, documentation, install, test, and so on), a file
with the `.do` extension can be added to the project. Here are a few examples.

*[Translator's note]* The original scripts tested for tools with
`which TOOL &>/dev/null`. redo runs `.do` files with `sh`, and on systems
where `sh` is not bash (Debian and Ubuntu use dash) `&>` is not a redirection:
it puts the command in the background, so the test always succeeds. The
listings below use the portable `command -v TOOL >/dev/null 2>&1` instead, and
`find .` instead of `find` with no starting point.

## 5.1 `documentation.do`: Generating Documentation

<!-- include-code: sh ../examples/helloworld/documentation.do -->

It runs with `redo documentation`, or `make documentation` through the
wrapper (Section 6).

## 5.2 `ctags.do`: Indexing the Code

<!-- include-code: sh ../examples/helloworld/ctags.do -->

It runs with `redo ctags`, or `make ctags` through the wrapper.

## 5.3 `install.do`: Installing the Files

<!-- include-code: bash ../examples/helloworld/install.do -->

It runs with `redo install`, or `make install` through the wrapper.

Note the use of `exec >&2`, which redirects the script's standard output to
standard error. In redo, anything a `.do` script writes to standard output
becomes the content of the target file, so this redirection keeps scripts
that print messages from accidentally producing (or corrupting) a target.

# 6. A Makefile to Drive redo

As we have seen, everything is done by invoking the `redo` script: `redo` or
`redo all` with no argument, `redo clean` to clean the working tree, or
`redo helloworld` to build one specific target.

To connect GNU make to redo, a small makefile is provided. It simply acts as
a bridge between the two systems:

<!-- include-code: makefile ../examples/helloworld/Makefile -->

This lets you pass the same targets to make that you would pass to redo:

```console
$ make clean
redo clean
redo clean
$ make
redo all
redo all
redo   helloworld
redo       main.o
main.c: In function 'main':
main.c:7:2: warning: format not a string literal and no format arguments [-Wformat-security]
redo       extension.o
redo   helloworld
```

# 7. redo Command-Line Options

redo has a number of options that expose its internal steps in more detail.
You usually do not need them, but they can be very useful when something goes
wrong in the build chain:

| Option | Description |
|---|---|
| `-j N`, `--jobs=N` | Number of jobs to run in parallel |
| `-d`, `--debug` | Print debug information about dependency checks |
| `-v`, `--verbose` | Print everything read from the `.d` dependency files and the `.do` scripts (runs them with `sh -v`) |
| `-x`, `--xtrace` | Print commands as they are actually executed (runs `.do` scripts with `sh -x`) |
| `-k`, `--keep-going` | Keep going as long as possible even if a target fails |
| `--shuffle` | Randomize the build order to find dependency bugs |
| `--debug-locks` | Print messages about lock files (useful for debugging redo itself) |
| `--debug-pids` | Print process IDs (PIDs) in the trace output (useful for debugging) |
| `--version` | Print the current version of the redo script and exit |

Starting from our previous example, which produced the following output, we
will see how to get more useful information:

```console
$ redo clean && redo all
redo clean
redo all
redo   helloworld
redo       main.o
redo       extension.o
```

## 7.1 Verbose Mode

In verbose mode we get the following output, with detailed information about
redo's intermediate steps:

```console
$ redo clean --verbose ; redo all --verbose

redo clean
* sh -ev clean.do clean clean clean.redo2.tmp
rm -fR *.o
rm -fR *.d
rm -fR helloworld

find -depth '(' -name '.do_built*' -o -name '*.did' ')' -exec rm -rf "{}" \;
redo clean (done)

redo all
* sh -ev all.do all all all.redo2.tmp
redo-ifchange helloworld

redo    helloworld
* sh -ev helloworld.do helloworld helloworld helloworld.redo2.tmp
DEPS="main.o extension.o"
redo-ifchange $DEPS

redo       main.o
* sh -ev default.o.do main.o main main.o.redo2.tmp
redo-ifchange $2.c

$CC $CPPFLAGS $CFLAGS -MD -MF $2.d -c -o $3 $2.c

read DEPS <$2.d
redo-ifchange ${DEPS#*:}
redo       main.o (done)

redo       extension.o
* sh -ev default.o.do extension.o extension extension.o.redo2.tmp
redo-ifchange $2.c

$CC $CPPFLAGS $CFLAGS -MD -MF $2.d -c -o $3 $2.c

read DEPS <$2.d
redo-ifchange ${DEPS#*:}
redo       extension.o (done)

LDLIBS="$LDLIBS -lpthread"
$CC -o $3 $DEPS $objs $LOADLIBES $LDLIBS
redo    helloworld (done)

redo helloworld

redo    helloworld
* sh -ev helloworld.do helloworld helloworld helloworld.redo2.tmp
DEPS="main.o extension.o"
redo-ifchange $DEPS
LDLIBS="$LDLIBS -lpthread"
$CC -o $3 $DEPS $objs $LOADLIBES $LDLIBS
redo    helloworld (done)

redo all (done)
```

## 7.2 Debug Mode

The `--debug` option shows more information about dependencies:

```console
$ redo --debug clean && redo --debug all
redo clean
redo clean (done)

redo all
redo: ?helloworld
redo: -- DIRTY (missing)
redo    helloworld
redo:      ?main.o
redo:      -- DIRTY (missing)
redo       main.o
redo:       ?main.c
redo:       ?main.c
redo:       -- CLEAN (checked)
redo:       ?../../../../../../usr/include/stdio.h
redo:       ?../../../../../../usr/include/features.h
redo:       ?../../../../../../usr/include/bits/predefs.h
redo:       -- DIRTY (never built)
redo:       ?../../../../../../usr/include/sys/cdefs.h
redo:       -- DIRTY (never built)
redo:       ?../../../../../../usr/include/bits/wordsize.h
redo:       -- DIRTY (never built)
redo:     ?../../../../../../usr/include/gnu/stubs.h
redo:     -- DIRTY (never built)
redo:     ?../../../../../../usr/include/gnu/stubs-32.h
redo:     -- DIRTY (never built)
redo:     ?../../../../x-tools/arm-rpi-linux-gnueabi/lib/gcc/arm-rpi-linux-gnueabi/4.6.3/include/stddef.h
redo:     ?../../../../../../usr/include/bits/types.h
redo:     -- DIRTY (never built)
redo:     ?../../../../../../usr/include/bits/typesizes.h
redo:     -- DIRTY (never built)
redo:     ?../../../../../../usr/include/libio.h
redo:     ?../../../../../../usr/include/_G_config.h
redo:     ?../../../../../../usr/include/wchar.h
redo:     ?../../../../x-tools/arm-rpi-linux-gnueabi/lib/gcc/arm-rpi-linux-gnueabi/4.6.3/include/stdarg.h
redo:     ?../../../../../../usr/include/bits/stdio_lim.h
redo:     -- DIRTY (never built)
redo:     ?../../../../../../usr/include/bits/sys_errlist.h
redo:     -- DIRTY (never built)
redo:     ?../../../../../../usr/include/bits/stdio.h
redo:     -- DIRTY (never built)
redo:     ?extension.h
redo     main.o (done)

redo:    ?extension.o
redo:    -- DIRTY (missing)
redo     extension.o
redo:     ?extension.c
redo:     ?extension.c
redo:     -- CLEAN (checked)
redo     extension.o (done)

redo    helloworld (done)

redo    helloworld
redo:    ?main.o
redo:     ?../../../../../../usr/include/stdio.h
redo:     -- CLEAN (checked)
redo:     ?../../../../../../usr/include/features.h
redo:     -- CLEAN (checked)
redo:     ?../../../../../../usr/include/libio.h
redo:     -- CLEAN (checked)
redo:     ?../../../../../../usr/include/_G_config.h
redo:     -- CLEAN (checked)
redo:       ?../../../../../../usr/include/wchar.h
redo:       -- CLEAN (checked)
redo:       ?default.o.do
redo:       ?main.c
redo:       -- CLEAN (checked)
redo:       ?extension.h
redo:       -- CLEAN (checked)
redo:       ?../../../../x-tools/arm-rpi-linux-gnueabi/lib/gcc/arm-rpi-linux-gnueabi/4.6.3/include/stddef.h
redo:       -- CLEAN (checked)
redo:       ?../../../../x-tools/arm-rpi-linux-gnueabi/lib/gcc/arm-rpi-linux-gnueabi/4.6.3/include/stdarg.h
redo:       -- CLEAN (checked)
redo:       ?../../../../../../usr/include/bits/predefs.h
redo:       ?../../../../../../usr/include/sys/cdefs.h
redo:       ?../../../../../../usr/include/bits/wordsize.h
redo:       ?../../../../../../usr/include/gnu/stubs.h
redo:       ?../../../../../../usr/include/gnu/stubs-32.h
redo:       ?../../../../../../usr/include/bits/types.h
redo:       ?../../../../../../usr/include/bits/typesizes.h
redo:       ?../../../../../../usr/include/bits/stdio_lim.h
redo:       ?../../../../../../usr/include/bits/sys_errlist.h
redo:       ?../../../../../../usr/include/bits/stdio.h
redo:      ?extension.o
redo:       ?default.o.do
redo:       -- CLEAN (checked)
redo:       ?extension.c
redo:       -- CLEAN (checked)
redo    helloworld (done)

redo all (done)
```

## 7.3 Xtrace Mode

With the `--xtrace` option, we can see the commands exactly as redo runs
them:

```console
$ redo clean --xtrace && redo all --xtrace

redo clean
* sh -ex clean.do clean clean clean.redo2.tmp
+ rm -fR '*.o'
+ rm -fR '*.d'
+ rm -fR helloworld
+ find -depth '(' -name '.do_built*' -o -name '*.did' ')' -exec rm -rf '{}' ';'
redo clean (done)

redo all
* sh -ex all.do all all all.redo2.tmp
+ redo-ifchange helloworld

redo   helloworld
* sh -ex helloworld.do helloworld helloworld helloworld.redo2.tmp
+ DEPS='main.o extension.o'
+ redo-ifchange main.o extension.o

redo     main.o
* sh -ex default.o.do main.o main main.o.redo2.tmp
+ redo-ifchange main.c
+ /home/tgayet/x-tools/arm-rpi-linux-gnueabi/bin/arm-rpi-linux-gnueabi-gcc --sysroot= -I/usr/include -I/include
-I/android/bionic -DNDEBUG --sysroot= -I/usr/include -I/include -I/android/bionic -O2 -MD -MF main.d -c -o
main.o.redo2.tmp main.c
+ read DEPS
+ redo-ifchange main.c /usr/include/stdio.h /usr/include/features.h /usr/include/bits/predefs.h
/usr/include/sys/cdefs.h /usr/include/bits/wordsize.h /usr/include/gnu/stubs.h /usr/include/gnu/stubs-32.h
/home/tgayet/x-tools/arm-rpi-linux-gnueabi/lib/gcc/arm-rpi-linux-gnueabi/4.6.3/include/stddef.h
/usr/include/bits/types.h /usr/include/bits/typesizes.h /usr/include/libio.h /usr/include/_G_config.h
/usr/include/wchar.h /home/tgayet/x-tools/arm-rpi-linux-gnueabi/lib/gcc/arm-rpi-linux-gnueabi/4.6.3/include/stdarg.h
/usr/include/bits/stdio_lim.h /usr/include/bits/sys_errlist.h /usr/include/bits/stdio.h extension.h
redo     main.o (done)

redo     extension.o
* sh -ex default.o.do extension.o extension extension.o.redo2.tmp
+ redo-ifchange extension.c
+ /home/tgayet/x-tools/arm-rpi-linux-gnueabi/bin/arm-rpi-linux-gnueabi-gcc --sysroot= -I/usr/include -I/include
-I/android/bionic -DNDEBUG --sysroot= -I/usr/include -I/include -I/android/bionic -O2 -MD -MF extension.d -c
-o extension.o.redo2.tmp extension.c
+ read DEPS
+ redo-ifchange extension.c
redo     extension.o (done)

+ LDLIBS=' -lpthread'
+ /home/tgayet/x-tools/arm-rpi-linux-gnueabi/bin/arm-rpi-linux-gnueabi-gcc -o helloworld.redo2.tmp main.o
extension.o -lpthread
redo   helloworld (done)

+ redo helloworld

redo   helloworld
* sh -ex helloworld.do helloworld helloworld helloworld.redo2.tmp
+ DEPS='main.o extension.o'
+ redo-ifchange main.o extension.o
+ LDLIBS=' -lpthread'
+ /home/tgayet/x-tools/arm-rpi-linux-gnueabi/bin/arm-rpi-linux-gnueabi-gcc -o helloworld.redo2.tmp main.o
extension.o -lpthread
redo   helloworld (done)

redo all (done)
```

# 8. Driver Scripts

Just as with the makefile example, you can use bash scripts to make redo more
convenient to use. A `build.sh` bash script, for example, can forward the
arguments it receives to redo in each subdirectory that has its own `.do`
files.

# 9. Using redo for Cross-Compilation

For cross-compilation, the simplest approach is to define a configuration
script, `setenv-arm-rpi.sh`, which must be *sourced* before the build step.

Here is an example with the ARM toolchain for the Raspberry Pi:

<!-- include-code: sh ../examples/helloworld/setenv-arm-rpi.sh -->

The result is conclusive: the binary was built for the ARM architecture:

```console
$ source setenv-arm-rpi.sh
$ redo clean ; redo all
redo clean
redo all
redo    helloworld
redo       main.o
redo       extension.o
redo    helloworld
$ file * | grep ARM
extension.o:  ELF 32-bit LSB relocatable, ARM, version 1 (SYSV), not stripped
helloworld:   ELF 32-bit LSB executable, ARM, version 1 (SYSV), dynamically linked (uses shared libs),
for GNU/Linux 3.0.39, not stripped
main.o:       ELF 32-bit LSB relocatable, ARM, version 1 (SYSV), not stripped
```

# 10. Conclusion

You now know how to use redo, which you may come across in some open source
packages or use in your own development work. Either way, you now have one
more tool in your toolbox.

# 11. Links

- <https://github.com/apenwarr/redo>
- <http://grosskurth.ca/papers/mmath-thesis.pdf>
- <http://cr.yp.to/redo.html>
- <http://cr.yp.to/redo/atomic.html>
- <http://cr.yp.to/redo/honest-script.html>
- <http://cr.yp.to/redo/honest-nonfile.html>
- <http://cr.yp.to/redo/honest-crossdir.html>
- <http://miller.emu.id.au/pmiller/books/rmch/>
- <http://aegis.sourceforge.net/auug97.pdf>
- <http://www.xs4all.nl/~evbergen/nonrecursive-make.html>
- <http://cr.yp.to/data.html>
