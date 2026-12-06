#!/system/bin/sh

for i in $(seq 1 20); do
    [ -e /dev/ntsync ] || { sleep 1; continue; }

    chmod 0666 /dev/ntsync
    chcon u:object_r:ntsync_device:s0 /dev/ntsync
    echo "ntsync-perm: service $(ls -lZ /dev/ntsync)" > /dev/kmsg
    exit 0
done

echo "ntsync-perm: /dev/ntsync not found in service" > /dev/kmsg
