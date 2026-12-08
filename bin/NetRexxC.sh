#!/bin/sh
#  BASH script to translate and compile a NetRexx program, and
#  optionally run the resulting class file
# -----------------------------------------------------------------
#  use as:  NetRexxC hello
#
#     which will use the NetRexx translator to translate the
#     source file hello.nrx to hello.java
#     then will use javac to compile hello.java
#
#  OPTIONS keywords may be added (with a -) before or after
#  the file specification, along with the extra flags known
#  to NetRexxC (such as -keep).   For example:
#
#     NetRexxC -keep -format -comments hello
#
#  Invoke with -help for a full list of flags.
#
#  To run the class after compilation, specify -run as the
#  first word of the command arguments and the name of the
#  class as the second word.  Note that the case of the
#  letters must be exactly correct for this to work, and do not
#  specify the .nrx extension.  For example:
#
#     NetRexxC -run hello
#
#  For a more flexible script for this, see NetRexxC.cmd
#  Reminder: to make this executable: chmod 751 NetRexxC.sh
# -----------------------------------------------------------------
#  2000.08.20 -- initial version derived from NetRexxC.bat
#  2011.09.29 -- add error message for -run with .nrx case
#  2023.03.03 -- set CLASSPATH relative to bin, if not set
#  2026.09.24 -- exit with the translator's return code when it fails
#  2026.09.24 -- quote arguments, so names with spaces survive
#  2026.12.08 -- find the installation through a symlink to this script
#  2026.12.08 -- put this installation's jar first on the classpath

# This script's own directory, following any symlink to the script (such as
# one in /usr/bin), so that ../lib below is the installation's.
self=$0
while test -h "$self"; do
  link=$(ls -l "$self")
  link=${link#*' -> '}
  case $link in
    /*) self=$link ;;
    *) self=$(dirname "$self")/$link ;;
  esac
done
thisdir=$(dirname "$self")
# This installation's jar goes first, even when CLASSPATH names another
# NetRexx jar, so that these scripts run their own version of NetRexx.
jar="$thisdir/../lib/NetRexxF.jar"
case "$CLASSPATH" in
  "$jar":*) ;;
  *) export CLASSPATH="$jar:.:$CLASSPATH" ;;
esac

if test $# -eq 0; then
  echo 'Usage:' "$0" '[-run] [other options] filename'
  echo ' '
  # Drop through to display flags list
fi

if test "$1"  = "-run"; then
  shift 1
  netrexx_run=yes
fi

java org.netrexx.process.NetRexxC "$@"
rc=$?
if test $rc -ne 0; then
  exit $rc
fi

if test "$netrexx_run" = "yes"; then
  echo "Running $1..."
  if [ ! -f "$1.class" ]; then
    echo "-run error: class file not found - do not add .nrx to name"
    exit 1
  fi
  java "$1"
fi
