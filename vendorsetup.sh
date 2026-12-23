_hiphi_top="$(gettop 2>/dev/null || pwd)"
if [ "${HIPHI_SKIP_PATCHES:-0}" != "1" ]; then
    if [ -f "$_hiphi_top/device/motorola/hiphi/rom-patches/apply-patches.sh" ]; then
        bash "$_hiphi_top/device/motorola/hiphi/rom-patches/apply-patches.sh" "$_hiphi_top"
    fi
fi
unset _hiphi_top
