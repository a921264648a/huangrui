#!/bin/sh

set -eu

BASE_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
PROPS_FILE="$BASE_DIR/.mvn/wrapper/maven-wrapper.properties"

if [ ! -f "$PROPS_FILE" ]; then
  echo "Missing $PROPS_FILE" >&2
  exit 1
fi

DISTRIBUTION_URL=$(awk -F= '/^distributionUrl=/{print $2}' "$PROPS_FILE")
if [ -z "${DISTRIBUTION_URL:-}" ]; then
  echo "distributionUrl is not configured in $PROPS_FILE" >&2
  exit 1
fi

ARCHIVE_NAME=${DISTRIBUTION_URL##*/}
DIST_NAME=${ARCHIVE_NAME%-bin.zip}
MAVEN_USER_HOME=${MAVEN_USER_HOME:-"$HOME/.m2"}
INSTALL_ROOT="$MAVEN_USER_HOME/wrapper/dists/$DIST_NAME"
MAVEN_HOME="$INSTALL_ROOT/$DIST_NAME"
MVN_BIN="$MAVEN_HOME/bin/mvn"

download_with_tool() {
  target_file=$1
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$DISTRIBUTION_URL" -o "$target_file"
    return 0
  fi

  if command -v wget >/dev/null 2>&1; then
    wget -q "$DISTRIBUTION_URL" -O "$target_file"
    return 0
  fi

  echo "curl or wget is required to download Maven." >&2
  return 1
}

if [ ! -x "$MVN_BIN" ]; then
  TMP_DIR=$(mktemp -d)
  trap 'rm -rf "$TMP_DIR"' EXIT INT TERM HUP

  mkdir -p "$INSTALL_ROOT"
  ARCHIVE_PATH="$TMP_DIR/$ARCHIVE_NAME"

  download_with_tool "$ARCHIVE_PATH"

  if command -v unzip >/dev/null 2>&1; then
    unzip -q "$ARCHIVE_PATH" -d "$TMP_DIR"
  else
    echo "unzip is required to extract Maven." >&2
    exit 1
  fi

  rm -rf "$MAVEN_HOME"
  mv "$TMP_DIR/$DIST_NAME" "$MAVEN_HOME"
fi

exec "$MVN_BIN" "$@"
