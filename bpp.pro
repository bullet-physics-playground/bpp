TARGET   = bpp

TEMPLATE = app

CONFIG  += c++11

CONFIG  += precompile_header
PRECOMPILED_HEADER = src/pch.h

CONFIG  += warn_on shared thread debug_and_release
QT      += core gui widgets network xml opengl
# Builds with Qt 5 or Qt 6. The distributions' Qt 5 libQGLViewer is
# QGLViewer-qt5; the Qt 6 one (libqglviewer-dev-qt6) is plain QGLViewer.
greaterThan(QT_MAJOR_VERSION, 5) {
  QT += openglwidgets
  QGLVIEWER_SUFFIX =
} else {
  QGLVIEWER_SUFFIX = -qt5
}

DEFINES += HAS_LIB_ASSIMP
DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
DEFINES += LUABIND_USE_CXX11
DEFINES += GLUT_DISABLE_ATEXIT_HACK

# POV-Ray VFE embedding: in-process F6 quick-render via POV-Ray's VFE API
# (see povray-mingw/ and src/povray/) instead of shelling out to a separate
# povray/pvengine process. Off by default -- enabling it requires a sibling
# povray/ source checkout and a prebuilt povray-mingw/povvfe static lib.
# Enable with `qmake "USE_VFE=1"`, or just change the 0 below.
isEmpty(USE_VFE): USE_VFE = 0
DEFINES += USE_VFE=$$USE_VFE

# Optional: libremidi MIDI input, for the v:onMIDIReceived script hook.
# Off by default so bpp builds and runs without libremidi. Enable with
#   qmake "USE_LIBREMIDI=1" [LIBREMIDI_PREFIX=/path/to/a-libremidi-checkout]
# Without it, v:onMIDIReceived can be set from a script but never fires.
isEmpty(USE_LIBREMIDI): USE_LIBREMIDI = 0
DEFINES += USE_LIBREMIDI=$$USE_LIBREMIDI
isEmpty(LIBREMIDI_PREFIX): LIBREMIDI_PREFIX = $$PWD/../libremidi
equals(USE_LIBREMIDI, 1) {
  !exists($$LIBREMIDI_PREFIX/include/libremidi/libremidi.hpp): \
    error("USE_LIBREMIDI=1: libremidi not found at $$LIBREMIDI_PREFIX (set LIBREMIDI_PREFIX=...)")
  INCLUDEPATH += $$LIBREMIDI_PREFIX/include
  DEFINES += LIBREMIDI_HEADER_ONLY
  # libremidi backend: pick the native MIDI API per platform.
  # Without any of these macros libremidi falls back to its dummy backend,
  # which finds no devices.
  win32 {
    DEFINES += LIBREMIDI_WINMM
    LIBS += -lwinmm
  }
  macx {
    DEFINES += LIBREMIDI_COREMIDI
    LIBS += -framework CoreMIDI -framework CoreFoundation
  }
  linux {
    DEFINES += LIBREMIDI_ALSA
    LIBS += -lasound
  }
  # libremidi is C++20.
  CONFIG -= c++11
  QMAKE_CXXFLAGS += -std=gnu++20
}

# QMAKE_CXXFLAGS += -Wno-attributes -Wno-deprecated -Wno-deprecated-copy -Wno-deprecated-declarations -Wno-reorder -Wno-parentheses -Wno-ignored-qualifiers -Wno-unused-local-typedefs -Wno-terminate
QMAKE_CXXFLAGS += -Wno-deprecated-copy
QMAKE_CXXFLAGS_RELEASE += -O3
QMAKE_CXXFLAGS_DEBUG   += -O0
QMAKE_CXXFLAGS_DEBUG   += -fno-sanitize=alignment

CONFIG(debug, debug|release) {
    DESTDIR = debug
}
CONFIG(release, debug|release) {
    DESTDIR = release
}

OBJECTS_DIR = $$DESTDIR/.obj
MOC_DIR = $$DESTDIR/.moc
RCC_DIR = $$DESTDIR/.qrc
UI_DIR = $$DESTDIR/.u

win32 {

  message(This is win32)

  CONFIG += build_with_msys2
  include(msys2.pri)

  RESOURCES   += res.qrc humanity.qrc

  RC_FILE      = bpp.rc

  tests.depends  = release
  tests.commands = make -C tests release
  tests.CONFIG   = phony
  QMAKE_EXTRA_TARGETS += tests

}

linux {

  CONFIG      += link_pkgconfig

  bpp-binary.path  = /usr/bin
  bpp-binary.files = release/bpp
  bpp-deskop.path  = /usr/share/applications
  bpp-deskop.files = bpp.desktop
  bpp-icons.path   = /usr/share/icons/hicolor/scalable/apps
  bpp-icons.files  = icons/bpp.svg
  bpp-man.path     = /usr/share/man/man1
  bpp-man.files    = bpp.1
  bpp-man.depends  = $(SOURCES)
  bpp-man.commands = help2man --no-discard-stderr -N -n \"Bullet Physics Playground\" -o bpp.1 release/bpp

  INSTALLS    += bpp-binary bpp-deskop bpp-icons bpp-man

  RESOURCES   += res.qrc humanity.qrc

  QMAKE_EXTRA_TARGETS += bpp-man

  gdb.depends  = debug
  gdb.commands = gdb -quiet -x gdb_commands.txt debug/bpp
  QMAKE_EXTRA_TARGETS += gdb

  export.commands = make -C export
  QMAKE_EXTRA_TARGETS += export

  tests.depends  = debug
  tests.commands = make -C tests debug
  tests.CONFIG   = phony
  QMAKE_EXTRA_TARGETS += tests

  # POV-Ray VFE embedding on Linux -- see povray-linux/README.md.
  # Linux twin of msys2.pri's WIN32_LINK_POVVFE block.
  equals(USE_VFE, 1) {
    LINUX_DIR_POVRAY = $$PWD/../povray

    POVRAY_INCDIRS = \
      $$LINUX_DIR_POVRAY/source \
      $$LINUX_DIR_POVRAY/vfe \
      $$LINUX_DIR_POVRAY/vfe/unix \
      $$LINUX_DIR_POVRAY/platform/unix \
      $$LINUX_DIR_POVRAY/platform \
      $$LINUX_DIR_POVRAY/unix \
      $$LINUX_DIR_POVRAY/unix/povconfig
    INCLUDEPATH += $$POVRAY_INCDIRS

    # POV-Ray's own headers trigger -Wmultichar, -Wreorder and similar
    # warnings under -Wall -Wextra. As for Bullet's below, re-adding their
    # dirs via -isystem marks them as system header directories, so the
    # compiler suppresses warnings from those headers.
    for(dir, POVRAY_INCDIRS): QMAKE_CXXFLAGS += -isystem $$dir

    DEFINES += HAVE_CONFIG_H
    DEFINES += BUILT_BY=\\\"bpp-povvfe-prototype\\\"

    LIBS += -L$$PWD/povray-linux/release -L$$PWD/povray-linux/debug -lpovvfe -lpthread
    PKGCONFIG += zlib libpng libjpeg libtiff-4
  }
}

mac {
  ICON         = icons/bpp.icns

  # qmake's generated Info.plist rule has no prerequisites, so an existing
  # bundle keeps its old icon after ICON changes. Regenerate it every build.
  QMAKE_EXTRA_TARGETS += info_plist
  info_plist.target   = $$DESTDIR/$${TARGET}.app/Contents/Info.plist
  info_plist.depends  = FORCE

  RESOURCES   += res.qrc humanity.qrc

  # Resolve Homebrew paths dynamically instead of hardcoding one
  # machine's Cellar version snapshot -- keeps this working across
  # Homebrew upgrades and across Intel (/usr/local) vs Apple Silicon
  # (/opt/homebrew) installs. qt@6 and lua are keg-only formulas (kept
  # out of the general prefix since other versions may coexist), so
  # look those up by name. libQGLViewer's qmake `make install` puts its
  # compiled framework in the standard /Library/Frameworks (independent
  # of Homebrew), but its Headers/ isn't reliably populated with the
  # individual .h files, so read those straight from a sibling source
  # checkout instead -- same idea as WIN32_DIR_QGLVIEWER in msys2.pri.
  BREW_PREFIX  = $$system(brew --prefix)
  QT6_PREFIX   = $$system(brew --prefix qt@6)
  LUA_PREFIX   = $$system(brew --prefix lua)
  LUA_INCLUDE  = $$system(ls -d $$LUA_PREFIX/include/lua5.* 2>/dev/null | head -1)

  INCLUDEPATH += $$BREW_PREFIX/include
  INCLUDEPATH += $$BREW_PREFIX/include/bullet
  INCLUDEPATH += $$PWD/../libQGLViewer
  INCLUDEPATH += $$LUA_INCLUDE

  LIBS += -F/Library/Frameworks
  LIBS += -F$$BREW_PREFIX/lib
  LIBS += -F$$QT6_PREFIX/lib
  LIBS += -L$$BREW_PREFIX/lib
  LIBS += -L$$QT6_PREFIX/lib
  LIBS += -L$$LUA_PREFIX/lib
  LIBS += -lluabind09
  LIBS += -llua
  LIBS += -lSDL2
  LIBS += -lSDL2_mixer
  LIBS += -lBulletSoftBody
  LIBS += -lBulletDynamics
  LIBS += -lBulletCollision
  LIBS += -lLinearMath
  LIBS += -lassimp
  LIBS += -framework QGLViewer

  export.commands = make -C export
  QMAKE_EXTRA_TARGETS += export

  tests.depends  = debug
  tests.commands = make -C tests debug
  tests.CONFIG   = phony
  QMAKE_EXTRA_TARGETS += tests

  # POV-Ray VFE embedding on macOS -- see povray-macos/README.md.
  equals(USE_VFE, 1) {
    MAC_DIR_POVRAY = $$PWD/../povray

    POVRAY_INCDIRS = \
      $$MAC_DIR_POVRAY/source \
      $$MAC_DIR_POVRAY/vfe \
      $$MAC_DIR_POVRAY/vfe/unix \
      $$MAC_DIR_POVRAY/platform/unix \
      $$MAC_DIR_POVRAY/platform \
      $$MAC_DIR_POVRAY/unix \
      $$MAC_DIR_POVRAY/unix/povconfig
    INCLUDEPATH += $$POVRAY_INCDIRS

    for(dir, POVRAY_INCDIRS): QMAKE_CXXFLAGS += -isystem $$dir

    DEFINES += HAVE_CONFIG_H
    DEFINES += BUILT_BY=\"bpp-povvfe-prototype\"

    CONFIG += link_pkgconfig
    PKGCONFIG += zlib libpng libjpeg libtiff-4

    LIBS += -L$$PWD/povray-macos/release -L$$PWD/povray-macos/debug -lpovvfe -lpthread
  }

  QMAKE_POST_LINK = $$PWD/scripts/deploy-mac.sh $$DESTDIR/$${TARGET}.app
}

win32 {
  DEFINES += BUILDTIME=\\\"$$system('echo %time%')\\\"
  DEFINES += BUILDDATE=\\\"$$system('powershell -NoProfile -Command Get-Date -Format yyyy-MM-dd')\\\"
  DEFINES += BULLET_VERSION=\\\"\\\"
} else {
  DEFINES += BUILDTIME=\\\"$$system(date '+%H:%M')\\\"
  DEFINES += BUILDDATE=\\\"$$system(date '+%Y-%m-%d')\\\"
  DEFINES += BULLET_VERSION=\\\"$$system(pkg-config bullet --modversion)\\\"
}

linux:link_pkgconfig {
#  message("Using pkg-config "$$system(pkg-config --version)".")

  LSB_RELEASE_ID  = $$system(. /etc/os-release; echo "$NAME")
  LSB_RELEASE_REL = $$system(. /etc/os-release; echo "$VERSION_ID")
  LSB_RELEASE_VER = $$system(. /etc/os-release; echo "$VERSION_CODENAME")

  message(This is $$LSB_RELEASE_ID $$LSB_RELEASE_REL $$LSB_RELEASE_VER)

  contains(LSB_RELEASE_ID, Ubuntu): {
    contains(LSB_RELEASE_REL, 21.04) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 21.10) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 22.04) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 22.10) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 23.04) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 23.10) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 24.04) : {
      PKGCONFIG += lua5.1
      PKGCONFIG -= luabind 
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 25.04) : {
      PKGCONFIG += lua5.1
      PKGCONFIG -= luabind 
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 25.10) : {
      PKGCONFIG += lua5.1
      PKGCONFIG -= luabind 
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 26.04) : {
      PKGCONFIG += lua5.1
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 26.10) : {
      PKGCONFIG += lua5.1
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 27.04) : {
      PKGCONFIG += lua5.1
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
  }

  contains(LSB_RELEASE_ID, Debian): {
     contains(LSB_RELEASE_REL, 11) : {
      PKGCONFIG += lua5.2
      PKGCONFIG -= luabind
      PKGCONFIG += bullet
      PKGCONFIG += sdl2
      PKGCONFIG += SDL2_mixer
      LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
      DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 12) : {
     PKGCONFIG += lua5.2
     PKGCONFIG -= luabind
     PKGCONFIG += bullet
     PKGCONFIG += sdl2
     PKGCONFIG += SDL2_mixer
     LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
     DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 13) : {
     PKGCONFIG += lua5.1
     PKGCONFIG -= luabind
     PKGCONFIG += bullet
     PKGCONFIG += sdl2
     PKGCONFIG += SDL2_mixer
     LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
     DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_VER, forky) : {
     PKGCONFIG += lua5.1
     PKGCONFIG -= luabind
     PKGCONFIG += bullet
     PKGCONFIG += sdl2
     PKGCONFIG += SDL2_mixer
     LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
     DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
  }
  contains(LSB_RELEASE_ID, Raspbian): {
    contains(LSB_RELEASE_REL, 12) : {
     PKGCONFIG += lua5.1
     PKGCONFIG -= luabind
     PKGCONFIG += bullet
     PKGCONFIG += sdl2
     PKGCONFIG += SDL2_mixer
     LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
     DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
    contains(LSB_RELEASE_REL, 13) : {
     PKGCONFIG += lua5.1
     PKGCONFIG -= luabind
     PKGCONFIG += bullet
     PKGCONFIG += sdl2
     PKGCONFIG += SDL2_mixer
     LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
     DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
    }
  }
  contains(LSB_RELEASE_ID, Mint): {
    PKGCONFIG += lua5.2
    PKGCONFIG -= luabind
    PKGCONFIG += bullet
    PKGCONFIG += sdl2
    PKGCONFIG += SDL2_mixer
    LIBS += -lQGLViewer$$QGLVIEWER_SUFFIX -lGLEW -lGLU -lGL -lGL -lluabind
    DEFINES += HAVE_btHingeAccumulatedAngleConstraint
    DEFINES += BOOST_BIND_GLOBAL_PLACEHOLDERS
  }
  contains(LSB_RELEASE_ID, FreeBSD): {
    PKGCONFIG += bullet lua-5.1 sdl2 SDL2_mixer
    LIBS += -lluabind -lQGLViewer -lGLEW -lGLU -lGL -lGL
  }

  contains(DEFINES, HAS_LIB_ASSIMP) {
    PKGCONFIG += assimp
  }

  # Bullet's own headers trigger -Wunused-parameter and similar warnings
  # under -Wall -Wextra. Re-adding its include dir via -isystem (on top of
  # the -I already added by PKGCONFIG) marks it as a system header
  # directory, so the compiler suppresses warnings from those headers.
  !bundled_bullet {
    BULLET_INCDIR = $$system(pkg-config --cflags-only-I bullet)
    QMAKE_CXXFLAGS += $$replace(BULLET_INCDIR, -I, -isystem )
  }
}

# Optional: Bullet 3.24 built with threads, for v:setThreads (more than one
# core). Build it first with scripts/bullet-threads.sh, then
#   qmake CONFIG+=bundled_bullet bpp.pro
# Without it bpp uses the system Bullet, as always.
bundled_bullet {
  BULLET_MT = $$PWD/lib/bullet-mt
  # CMake appends the build type to the installed .a names under MinGW
  # (libBulletDynamics_RelWithDebugInfo.a), so match either spelling.
  BULLET_MT_SOFTBODY_FILES   = $$files($$BULLET_MT/lib/libBulletSoftBody*.a)
  BULLET_MT_DYNAMICS_FILES   = $$files($$BULLET_MT/lib/libBulletDynamics*.a)
  BULLET_MT_COLLISION_FILES  = $$files($$BULLET_MT/lib/libBulletCollision*.a)
  BULLET_MT_LINEARMATH_FILES = $$files($$BULLET_MT/lib/libLinearMath*.a)
  BULLET_MT_SOFTBODY   = $$first(BULLET_MT_SOFTBODY_FILES)
  BULLET_MT_DYNAMICS   = $$first(BULLET_MT_DYNAMICS_FILES)
  BULLET_MT_COLLISION  = $$first(BULLET_MT_COLLISION_FILES)
  BULLET_MT_LINEARMATH = $$first(BULLET_MT_LINEARMATH_FILES)
  # ($$files lists only files that are there, so a missing one leaves its
  # name empty; isEmpty, not exists, which warns when given nothing.)
  isEmpty(BULLET_MT_DYNAMICS) | isEmpty(BULLET_MT_COLLISION) | \
  isEmpty(BULLET_MT_SOFTBODY) | isEmpty(BULLET_MT_LINEARMATH) {
    error("bundled_bullet: no Bullet with threads in $${BULLET_MT}. Run scripts/bullet-threads.sh once to build it (THREADS.md), or leave out CONFIG+=bundled_bullet to use the system Bullet. lib/ is not in git: a new checkout needs it built or copied again.")
  }
  message(Using Bullet with threads from $$BULLET_MT)
  PKGCONFIG -= bullet
  QMAKE_CXXFLAGS += -isystem $$BULLET_MT/include/bullet
  LIBS += $$BULLET_MT_SOFTBODY $$BULLET_MT_DYNAMICS $$BULLET_MT_COLLISION $$BULLET_MT_LINEARMATH
  DEFINES += BT_THREADSAFE=1
}

SOURCES     += $$files("src/*.cpp", true)
HEADERS     += $$files("src/*.h", true)
FORMS       += $$files("src/*.ui", true)

INCLUDEPATH += src
DEPENDPATH  += src

# macOS uses the .icns from the mac block above; Finder can't use an SVG.
!mac: ICON   = icons/bpp.svg

OTHER_FILES += README.md LICENSE

OTHER_FILES += $$files("icons/*.*", true)
OTHER_FILES += $$files("demo/*.*", true)
OTHER_FILES += $$files("includes/*.*", true)
OTHER_FILES += $$files("export/*.*", true)

win32:DISTFILES += msys2.pri
win32:OTHER_FILES += bpp.nsi

unix:OTHER_FILES += debian/changelog
