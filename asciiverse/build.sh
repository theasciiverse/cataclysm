#!/bin/sh
# Builds cataclysm into out/ with upstream's Makefile. The compiler, flags
# and curses library come from the environment, so one script serves every
# target (see .github/workflows/release.yml):
#
#   asciiverse/build.sh                                         # Debian, Ubuntu
#   LIBS=-lncursesw LDFLAGS="-static -s" asciiverse/build.sh    # Alpine, static
#   CXXFLAGS="-O2 -arch arm64" LDFLAGS="-arch arm64" asciiverse/build.sh  # macOS
set -eu
cd "$(dirname "$0")/.."
CXX="${CXX:-c++}"
CXXFLAGS="${CXXFLAGS:--O2}"
LDFLAGS="${LDFLAGS:-}"
LIBS="${LIBS:--lncurses}"
rm -rf obj cataclysm
mkdir -p out
if [ -n "${MSYSTEM:-}" ]; then
  # Windows (MSYS2): the curses edition against PDCurses in the console,
  # linked statically. Upstream's Makefile builds catacurse.cpp, its own
  # Windows window, which is left out here (the sources ask for it only
  # under CATA_WINCURSE, never defined), so the files are compiled here.
  sh asciiverse/win-pdcurses.sh
  pdc=$(cygpath -m "$PWD/build/pdcurses")
  mkdir -p build/obj
  for f in *.cpp; do
    [ "$f" = catacurse.cpp ] && continue
    echo "$f"
  done | xargs -P"${JOBS:-4}" -I{} sh -c \
    "$CXX $CXXFLAGS -DPDC_WIDE -DPDC_FORCE_UTF8 -I'$pdc' -c {} -o build/obj/\$(basename {} .cpp).o"
  # nanosleep() is in winpthreads
  $CXX -static -o out/cataclysm.exe build/obj/*.o "$pdc/pdcurses.a" -lpthread
  strip out/cataclysm.exe
  echo "built cataclysm.exe"
  exit 0
fi
make -j"${JOBS:-2}" cataclysm \
  CXX="$CXX" WARNINGS= DEBUG= OTHERS="$CXXFLAGS" LDFLAGS="$LDFLAGS $LIBS"
mv cataclysm out/cataclysm
echo "built cataclysm"
