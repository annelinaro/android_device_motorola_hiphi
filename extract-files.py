#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3

from extract_utils.fixups_blob import (
    BlobFixupCtx,
    File,
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)
from extract_utils.tools import (
    llvm_objdump_path,
)
from extract_utils.utils import (
    run_cmd,
)

namespace_imports = [
    'device/motorola/hiphi',
    'hardware/motorola',
    'hardware/qcom/wlan/qcwcn',
    'vendor/qcom/common/vendor/adreno/s',
    'vendor/qcom/common/vendor/alarm',
    'vendor/qcom/common/vendor/display/5.10',
    'vendor/qcom/common/vendor/display',
    'vendor/qcom/common/vendor/dsprpcd',
    'vendor/qcom/common/vendor/gps-legacy',
    'vendor/qcom/common/vendor/keymaster',
    'vendor/qcom/common/vendor/media/5.10',
    'vendor/qcom/common/vendor/perf',
    'vendor/qcom/common/vendor/qseecomd',
    'vendor/qcom/common/system/audio',
    'vendor/qcom/common/system/display',
    'vendor/qcom/common/system/gps',
    'vendor/qcom/common/system/perf',
    'vendor/qcom/common/system/telephony',
]

def blob_fixup_graphic_buffer_size(
    ctx: BlobFixupCtx,
    file: File,
    file_path: str,
    *args,
    **kwargs,
):
    for line in run_cmd(
        [
            llvm_objdump_path,
            '--disassemble-all',
            file_path,
        ]
    ).splitlines():
        line = line.split(maxsplit=5)
        if len(line) != 6:
            continue

        offset, _, instruction, register, value, _ = line
        if instruction == 'mov' and register[:-1] == 'w0' and value == '#0x100':
            with open(file_path, 'rb+') as f:
                f.seek(int(offset[:-1], 16))
                f.write(b'\x00\xa6\x81\x52')  # AArch64 mov w0, #0xd30

lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
}

blob_fixups: blob_fixups_user_type = {
    (
        'vendor/lib64/camera/components/com.vidhance.node.ica.so',
        'vendor/lib64/camera/components/com.vidhance.node.processing.so',
    ): blob_fixup().call(
        blob_fixup_graphic_buffer_size,
        [
            '_ZN7android13GraphicBufferC1EjjijmNSt3__112basic_stringIcNS1_11char_traitsIcEENS1_9allocatorIcEEEE',
            '_ZN7android13GraphicBufferC1EPK13native_handleNS0_16HandleWrapMethodEjjijmj',
        ],
    ),
    'vendor/lib64/libcamximageformatutils.so': blob_fixup().replace_needed(
        'vendor.qti.hardware.display.config-V2-ndk_platform.so',
        'vendor.qti.hardware.display.config-V2-ndk.so',
    ),
    'vendor/lib64/libmot_chi_desktop_helper.so': blob_fixup()
        .add_needed('libgui_buffer_shim_vendor.so'),
    'vendor/lib64/nfc_nci.nqx.default.hw.so': blob_fixup().replace_needed(
        'libbase.so',
        'libbase-v33.so',
    ),
    (
        'vendor/bin/hw/vendor.qti.camera.provider@2.7-service_64',
        'vendor/lib64/camx.device@3.4-ext-impl.so',
        'vendor/lib64/camx.device@3.5-ext-impl.so',
        'vendor/lib64/camx.device@3.6-ext-impl.so',
        'vendor/lib64/camx.provider@2.4-external.so',
        'vendor/lib64/camx.provider@2.4-impl.so',
        'vendor/lib64/camx.provider@2.4-legacy.so',
        'vendor/lib64/camx.provider@2.5-external.so',
        'vendor/lib64/camx.provider@2.5-legacy.so',
        'vendor/lib64/camx.provider@2.6-legacy.so',
        'vendor/lib64/camx.provider@2.7-legacy.so',
    ): blob_fixup().replace_needed(
        'libtinyxml2.so', 'libtinyxml2-v34.so'
    ),
}

module = ExtractUtilsModule(
    'hiphi',
    'motorola',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
    add_generated_carriersettings=True,
)

if __name__ == '__main__':
    utils = ExtractUtils.device_with_common(
        module, 'hiphi', module.vendor
    )
    utils.run()
