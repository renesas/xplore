#!/bin/bash
status=0
SUBMODULE_DIR="$1"
BASENAME="$(basename "$SUBMODULE_DIR")"

if [[ $# -ne 1 || ! -d "$1" ]]; then
  echo "Usage: $0 <existing-sbb-directory>" >&2
  exit 2
fi

INDEX_EXISTS="$(find "$SUBMODULE_DIR" -name "index.html" | wc -l)"
if [[ $INDEX_EXISTS == 0 ]]; then
  echo "$BASENAME doesn't have an index.html file."
  status=1
fi

if ! [[ -s "$SUBMODULE_DIR/LICENSE" ]]; then
  echo "$BASENAME doesn't have a license file with text in it."
  status=1
fi

if ! [[ -s "$SUBMODULE_DIR/metadata.r365.xml" ]]; then
  echo "$BASENAME doesn't have a metadata file."
  status=1
fi

if ! [[ -e "$SUBMODULE_DIR/doc" || -e $SUBMODULE_DIR/docs ]]; then
  echo "$BASENAME doesn't have a doc or docs directory."
  status=1
fi

if [[ -z "$(ls -A "$SUBMODULE_DIR/examples/vscode" 2>/dev/null)" ]]; then
  echo "$BASENAME doesn't have an examples/vscode directory with files in it."
  status=1
else
  # hex check
  HEX_EXISTS="$(find "$SUBMODULE_DIR/examples/vscode" -name '*.hex' | wc -l)"
  if [[ $HEX_EXISTS == 0 ]]; then
    echo "$BASENAME doesn't have hex files"
    status=1
  fi;

  # README check
  for PROJECT in "$SUBMODULE_DIR"/examples/vscode/*; do
    if [[ -s "$PROJECT/README.md" && -s "$SUBMODULE_DIR/README.md" ]]; then
      README_COMP=$(cmp --silent "$SUBMODULE_DIR"/README.md "$PROJECT"/README.md)
      if [[ $README_COMP != 0 ]]; then
        echo "$BASENAME has a README.md, but its example projects have a README with different content from the base README.md."
        status=1
        break
      fi;
    fi;
  done;
  
fi

HAS_PES_WORD="$(find "$SUBMODULE_DIR" \( -iname '*.md' -o -iname "*.txt" -o -iname "*.xml" \) -execdir grep "\bPES\b" {} + | wc -c)"

if ! [[ $HAS_PES_WORD -eq 0 ]]; then
  echo "$BASENAME uses PES nomenclature."
  status=1
fi

exit $status
