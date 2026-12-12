#!/bin/sh
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 1
exec /bin/sh "$base/PlantsVsZombiesGPU-Test12/launch.sh"
