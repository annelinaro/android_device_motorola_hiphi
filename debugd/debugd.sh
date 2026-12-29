#!/system/bin/sh

exec 2>/dev/null
umask 077

tag=manual
case "$1" in
    early)
        sleep 30
        tag=early
        ;;
    delay)
        sleep 45
        tag=boot
        ;;
    manual)
        ;;
esac

cd /metadata || exit 0
summary=debugd-$tag-capture.txt

free_kb() {
    set -- $(stat -f -c '%a %S' .)
    [ "$#" = 2 ] || return 1
    echo $(( $1 * $2 / 1024 ))
}

before=$(free_kb) || exit 0
rm -f debugd-$tag-*.txt
free=$(free_kb) || free=$before
printf 'Free space: %s KB (%s KB before rotation)\n' "$free" "$before" > "$summary"
if [ "$free" -lt 5120 ]; then
    echo "Skipping capture: less than 5120 KB free on /metadata" >> "$summary"
    exit 0
fi

capture() {
    file=debugd-$tag-$1.txt
    shift
    "$@" > "$file"
    bytes=$(stat -c %s "$file") || bytes=0
    marker=
    [ "$bytes" -gt 0 ] || marker=' EMPTY'
    printf '%s %s B%s\n' "$file" "$bytes" "$marker" >> "$summary"
}

tombstones() {
    ls -l /data/tombstones
    for path in /data/tombstones/tombstone_*; do
        case "$path" in *.pb) continue ;; esac
        [ -f "$path" ] || continue
        printf '\n%s\n' "$path"
        cat "$path"
    done | head -c 1048576
}

logcat_dump() {
    timeout 15 logcat -d "$@" | tail -c 2097152
}

capture services timeout 10 service list
capture ps timeout 5 ps -A
capture props timeout 5 getprop
capture logcat-crash logcat_dump -b crash
capture tombstones tombstones
capture dmesg timeout 5 dmesg -S
capture logcat logcat_dump
exit 0
