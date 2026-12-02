#!/vendor/bin/sh

script_name=${0##*/}
script_name=${script_name%.*}
function log {
    echo "<6> $script_name: $*" > /dev/kmsg
}

vendor_list=('fpc' 'goodix')
kernel_so_list=("/vendor/lib/modules/fpc1020_mmi.ko" "/vendor/lib/modules/goodix_fod_mmi.ko")
kernel_so_name_list=("fpc1020_mmi.ko" "goodix_fod_mmi.ko")
hal_list=('fps_hal' 'vendor.goodix_hal')
last_vendor_index=`expr ${#vendor_list[@]} - 1`
vendor_list_size=${#vendor_list[@]}

if [ $vendor_list_size != ${#kernel_so_list[@]} ]; then
    log "error, vendor_list.size is not equal to kernel_so_list"
    return 255
fi

if [ $vendor_list_size != ${#kernel_so_name_list[@]} ]; then
    log "error, vendor_list.size is not equal to kernel_so_name_list"
    return 255
fi

if [ $vendor_list_size != ${#hal_list[@]} ]; then
    log "error, vendor_list.size is not equal to hal_list"
    return 255
fi

persist_fps_id=/mnt/vendor/persist/fps/vendor_id

persist_fps_id2=/mnt/vendor/persist/fps/last_vendor_id

FPS_VENDOR_NONE=none
MAX_TIMES=20

prop_fps_status=vendor.hw.fingerprint.status

prop_fps_ident=vendor.hw.fps.ident

prop_persist_fps=persist.vendor.hardware.fingerprint

FPS_STATUS_NONE=none
FPS_STATUS_OK=ok

function find_vendor_index() {
    for temp_vendor_index in $(seq 0 $last_vendor_index)
    do
        if [ "${vendor_list[temp_vendor_index]}" = "$1" ]; then
            return $temp_vendor_index
        fi
    done
    return 255
}

function start_hal_service(){
    setprop $prop_fps_status $FPS_STATUS_NONE
    setprop $prop_fps_ident $FPS_STATUS_NONE

    insmod ${kernel_so_list[$1]}
    sleep 1
    setprop $prop_fps_ident ${vendor_list[$1]}

    log "start ${hal_list[$1]}"
    start ${hal_list[$1]}

    for ii in $(seq 1 $MAX_TIMES)
    do
        sleep 0.1
        fps_status=$(getprop $prop_fps_status)
        if [ $fps_status != $FPS_STATUS_NONE ]; then
            break
        fi
    done

    fps_status=$(getprop $prop_fps_status)
    log "fingerprint HAL status: $fps_status"
    if [ "$fps_status" = "$FPS_STATUS_OK" ]; then
        log "start ${hal_list[$1]} hal success"
        setprop $prop_persist_fps ${vendor_list[$1]}
        return 0
    fi

    log "start ${hal_list[$1]} hal failed, "
    setprop ctl.stop ${hal_list[$1]}
    sleep 0.1
    log "start ${hal_list[$1]} hal failed, remove kernel so: ${kernel_so_name_list[$1]} "
    rmmod ${kernel_so_name_list[$1]}
    sleep 0.1
    return 255
}

fps_vendor=$(cat $persist_fps_id)
if [ -n "$fps_vendor" ] && [ "$fps_vendor" != $FPS_STATUS_NONE ]; then
    echo $fps_vendor > $persist_fps_id2
fi

fps_vendor2=$(cat $persist_fps_id2)
if [ -z $fps_vendor2 ]; then
    fps_vendor2=$FPS_VENDOR_NONE
fi
log "FPS vendor (last): $fps_vendor2"

fps_vendor=$(cat $persist_fps_id)
if [ -z $fps_vendor ]; then
    fps_vendor=$FPS_VENDOR_NONE
fi
log "FPS vendor (current): $fps_vendor"

vendor_index=255
if [ $fps_vendor != $FPS_STATUS_NONE ]; then
    find_vendor_index $fps_vendor
    vendor_index=$?
    if [ $vendor_index != 255 ]; then
        log "start $fps_vendor hal service"
        start_hal_service $vendor_index
        if [ $? != 255 ]; then
            return 0
        fi
    fi
fi

for temp_vendor_index in $(seq 0 $last_vendor_index)
do
    if [ $temp_vendor_index == $vendor_index ]; then
        continue
    fi

    if [ ! -e ${kernel_so_list[$temp_vendor_index]} ]; then
        log "does not exist ${kernel_so_list[$temp_vendor_index]},ignore this fingerprint sensor"
        continue
    fi

    start_hal_service $temp_vendor_index
    if [ $? != 255 ]; then
        echo ${vendor_list[$temp_vendor_index]} > $persist_fps_id
        return 0
    fi
done

log "error, no fingerprint sensor found"
setprop $prop_persist_fps $FPS_VENDOR_NONE
echo $FPS_VENDOR_NONE > $persist_fps_id
