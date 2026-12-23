#define LOG_TAG "QTI PowerHAL"

#include <aidl/android/hardware/power/BnPower.h>
#include <android-base/logging.h>

#include <iterator>

#include "utils.h"

namespace aidl::android::hardware::power::impl {

bool isDeviceSpecificModeSupported(Mode type, bool* _aidl_return) {
    if (type == Mode::LAUNCH) {
        *_aidl_return = true;
        return true;
    }
    return false;
}

bool setDeviceSpecificMode(Mode type, bool enabled) {
    if (type == Mode::LAUNCH) {
        if (enabled) {
            int resources[] = {0x702, 0x20F, 0x30F};
            int handle = interaction_with_handle(0, 2000, std::size(resources), resources);
            if (handle == -1) {
                LOG(ERROR) << "Launch boost failed to acquire lock";
            }
        }
        return true;
    }
    return false;
}

}
