#! /bin/bash -e
echo "Borg version: $(borg version)"
zerofs -V

[[ -z "$ZERO_URL" ]] && (echo NO ENV VARS; exit 1)

echo "Preparing zerofs config"
envsubst </root/zerofs.toml >/root/zerofs-borg.toml
#echo "=========="
#cat /root/zerofs-borg.toml
#echo "=========="

echo "Starting zerofs for $ZERO_URL"
umount -l -f /mnt/zerofs 2>/dev/null || true
if zerofs run -c /root/zerofs-borg.toml $ZERO_OPTS; then
  echo "Zerofs exited cleanly"
  #kill 1
else
  status=$?
  echo "Zerofs failed code=$status"
  kill 1
fi &

echo "Waiting for zerofs"
while ! ss -ltn | grep -q 5564; do echo "Waiting for ZeroFS"; sleep 4; done

function umountzerofs {
  sync
  umount -f -l /mnt/zerofs
  echo "Unmounted /mnt/zerofs"
  sleep 0.1
  pkill zerofs
  sleep 0.5
  while (( n++ < 20 )) && [[ "$(ps ax)" == *zerofs* ]]; do
    echo Waiting for ZeroFS to terminate
    sleep 4
  done
  while [[ "$(ps ax)" == *zerofs* ]]; do echo Killing ZeroFS; pkill -9 zerofs; sleep 2; done
  echo "=== all done with status $status"
  exit $status
}
trap umountzerofs EXIT

echo "Mounting zerofs"
mount -t 9p -o unix,trans=unix,version=9p2000.L,cache=loose,_netdev /tmp/zerofs.9p.sock /mnt/zerofs/

echo "Checking mount: ls /mnt/zerofs"
timeout -k 7 30 ls -a /mnt/zerofs/.
if [[ -z "$(timeout -k 7 30 ls /mnt/zerofs/.)" ]]; then echo "Mount is empty?"; exit 1; fi

echo "Preparing for borg"
export BORG_REPO=/mnt/zerofs/$BORG_PATH
#if ! [ -d $BORG_REPO ]; then echo "Borg repo $BORG_REPO not mounted"; exit 1; fi
echo "=== ls $BORG_REPO"
ls -a $BORG_REPO || true
echo "=== ls /data"
ls -a /data

echo "=== $@"
"$@"
status=$?
echo "=== exit code: $status $?"
exit $status
