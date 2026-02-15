ZeroFS Borg Container
=====================

Run borg with a mounted ZeroFS filesystem in the cloud.
- ZeroFS: https://github.com/Barre/ZeroFS
- Borg: https://borgbackup.readthedocs.io/en/latest

How this works:
- The docker container has builds of ZeroFS and borg
- The runit.sh script mounts the ZeroFS filesystem and then runs the command passed into `podman run`/`docker run`
- The ZeroFS filesystem mount and borg runs are driven by environment variables
- The doit script initializes the environment variables and runs the container, a sample `doit.sample` script is provided, edit this and rename to doit
- A small selection of commands is provided in the do-* scripts

Getting stated:
- Create a bucket in AWS S3 or a clone
- Edit `doit.sample` and add creds, paths, URLs as indicated
- Rename to `doit`
- Run `./do-info` and you should see a ton of ZeroFS messages and somewhere towards the end borg
  saying that there is no repo.
- Run `./doit mkdir $BORG_REPO`
- Run `./do-create`
- Run `./do-home` or an adaptation of the command therein to perform the first backup

The S3 variables describe how to access the storage bucket. The endpoint is optional
if using AWS S3 but required for other S3-compatible storage providers.

The `ZERO_*` variables describe where the ZeroFS filesystem is located in the bucket.
The `ZERO_URL` should be of the form `S3://bucket-name/path/to/filesystem`.
The `ZERO_PASS` is the encryption password for the filesystem.

The `BORG_REPO` is the path to the repo in the ZeroFS filesystem. Possibly `/` or
something like `borg_v200b20` to create borg version-specific repos as long
and upgrade compatibility is uncertain.
