#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
project_root=$(CDPATH= cd -- "$script_dir/.." && pwd)

echo "Delegating to the unified U panel and Rime Lua installer."
exec "$project_root/native/scripts/install_query_bridge.sh"
