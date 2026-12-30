#!/system/bin/sh

exec 2>/dev/null
umask 077

stream() {
    while [ ! -w /metadata ]; do
        sleep 1
    done
    cd /metadata || exit 0
    rm -f debugad-stream-*.txt
    printf 'stream start %s\n' "$(cat /proc/uptime)" > debugad-stream-capture.txt
    dmesg -w | head -c 524288 > debugad-stream-dmesg.txt &
    logcat -b all -v threadtime | grep -v -e adsprpcd -e sscrpcd | head -c 2097152 > debugad-stream-logcat.txt &
    while true; do
        sleep 30
        printf 'alive %s\n' "$(cat /proc/uptime)" >> debugad-stream-capture.txt
        dmesg > debugad-stream-dmesg-snapshot.txt
    done
}

tag=manual
case "$1" in
    stream)
        stream
        ;;
    earliest)
        tag=earliest
        ;;
    postfs)
        tag=postfs
        ;;
    early)
        tag=early
        ;;
    delay)
        sleep 45
        tag=boot
        ;;
    late)
        sleep 60
        tag=late
        ;;
    manual)
        ;;
esac

tries=0
while [ ! -w /metadata ] && [ "$tries" -lt 30 ]; do
    sleep 1
    tries=$((tries + 1))
done
cd /metadata || exit 0
summary=debugad-$tag-capture.txt

free_kb() {
    set -- $(stat -f -c '%a %S' .)
    [ "$#" = 2 ] || return 1
    echo $(( $1 * $2 / 1024 ))
}

before=$(free_kb) || exit 0
rm -f debugad-$tag-*.txt
free=$(free_kb) || free=$before
printf 'Free space: %s KB (%s KB before rotation)\n' "$free" "$before" > "$summary"
printf 'Uptime: %s\n' "$(cat /proc/uptime)" >> "$summary"
if [ "$free" -lt 2048 ]; then
    echo "Skipping capture: less than 2048 KB free on /metadata" >> "$summary"
    exit 0
fi

capture() {
    file=debugad-$tag-$1.txt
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
    timeout 15 logcat -d "$@" | grep -v -e adsprpcd -e sscrpcd | tail -c 262144
}

capture dmesg timeout 5 dmesg
capture props timeout 5 getprop
capture ps timeout 5 ps -A
capture logcat logcat_dump -b all
capture logcat-crash logcat_dump -b crash
capture services timeout 10 service list
capture tombstones tombstones
exit 0
