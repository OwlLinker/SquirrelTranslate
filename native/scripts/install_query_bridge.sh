#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
project_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)
project_root=$(CDPATH= cd -- "$project_dir/.." && pwd)
squirrel_app=${SQUIRREL_APP:-/Library/Input Methods/Squirrel.app}
bridge="$project_dir/build/out/libsquirrel-query-bridge.dylib"
url_helper="$project_dir/build/out/squirrel-open-url"
url_helper_target="$HOME/Library/Rime/bin/squirrel-open-url"
plugin_dir="$squirrel_app/Contents/Frameworks/rime-plugins"
target="$plugin_dir/libsquirrel-query-bridge.dylib"
phone_data="$project_dir/resources/phone-region-phone.dat"
phone_license="$project_dir/resources/phone-region-LICENSE.txt"
identity_regions="$project_dir/resources/china-id-regions.tsv"
identity_regions_license="$project_dir/resources/china-id-regions-LICENSE.txt"
identity_regions_target="$plugin_dir/china-id-regions.tsv"
provider_config="$project_root/rime/translation.providers.public.yaml.example"
provider_config_target="$HOME/Library/Rime/translation.providers.yaml"
lua_filter_source="$project_root/lua/input_translation_filter.lua"
lua_processor_source="$project_root/lua/input_translation_processor.lua"
lua_help_source="$project_root/lua/input_translation_help.lua"
lua_state_source="$project_root/lua/input_translation_state.lua"
lua_waiting_source="$project_root/lua/input_translation_waiting.lua"
lua_dir="$HOME/Library/Rime/lua"
marker="$HOME/Library/Rime/input_translation.query_bridge.enabled"
restart_squirrel=${RESTART_SQUIRREL:-1}

if [ ! -x "$squirrel_app/Contents/MacOS/Squirrel" ]; then
  echo "Squirrel.app not found: $squirrel_app" >&2
  exit 1
fi
if [ ! -f "$bridge" ]; then
  echo "Build the extension first: $script_dir/build.sh" >&2
  exit 1
fi
if [ ! -x "$url_helper" ]; then
  echo "Build the URL helper first: $script_dir/build.sh" >&2
  exit 1
fi
if [ ! -f "$phone_data" ] || [ ! -f "$phone_license" ] ||
   [ ! -f "$identity_regions" ] || [ ! -f "$identity_regions_license" ]; then
  echo "Missing local region data required by the query bridge." >&2
  exit 1
fi
if [ ! -f "$provider_config" ]; then
  echo "Missing public provider configuration example: $provider_config" >&2
  exit 1
fi
for lua_source in \
  "$lua_filter_source" \
  "$lua_processor_source" \
  "$lua_help_source" \
  "$lua_state_source" \
  "$lua_waiting_source"; do
  if [ ! -f "$lua_source" ]; then
    echo "Missing Rime Lua integration file: $lua_source" >&2
    exit 1
  fi
done
"$script_dir/sign_squirrel.sh" --check "$squirrel_app"

sudo mkdir -p "$plugin_dir"
sudo install -m 755 "$bridge" "$target"
sudo install -m 644 "$phone_data" "$plugin_dir/phone-region-phone.dat"
sudo install -m 644 "$phone_license" "$plugin_dir/phone-region-LICENSE.txt"
sudo install -m 644 "$identity_regions" "$identity_regions_target"
sudo install -m 644 "$identity_regions_license" "$plugin_dir/china-id-regions-LICENSE.txt"
mkdir -p "$(dirname "$marker")"
touch "$marker"
mkdir -p "$(dirname "$provider_config_target")"
if [ ! -e "$provider_config_target" ]; then
  install -m 600 "$provider_config" "$provider_config_target"
fi
mkdir -p "$lua_dir"
install -m 644 "$lua_filter_source" "$lua_dir/input_translation_filter.lua"
install -m 644 "$lua_processor_source" "$lua_dir/input_translation_processor.lua"
install -m 644 "$lua_help_source" "$lua_dir/input_translation_help.lua"
install -m 644 "$lua_state_source" "$lua_dir/input_translation_state.lua"
install -m 644 "$lua_waiting_source" "$lua_dir/input_translation_waiting.lua"
mkdir -p "$(dirname "$url_helper_target")"
install -m 755 "$url_helper" "$url_helper_target"
"$script_dir/sign_squirrel.sh" "$squirrel_app"

if [ "$restart_squirrel" = "1" ]; then
  sh "$script_dir/restart_squirrel.sh" "$squirrel_app"
else
  echo "Restart Squirrel manually, or rerun with RESTART_SQUIRREL=1."
fi
echo "Installed and enabled the in-process query bridge."
echo "Updated: $lua_dir/input_translation_filter.lua"
echo "Updated: $lua_dir/input_translation_processor.lua"
echo "Updated: $lua_dir/input_translation_help.lua"
echo "Updated: $lua_dir/input_translation_state.lua"
echo "Updated: $lua_dir/input_translation_waiting.lua"
echo "Installed: $url_helper_target"
