# live system view: ov.sh up|down
R=/w/ovm
if [ "$1" = up ]; then mkdir -p /w/up /w/wk $R; mount -t overlay overlay -o lowerdir=/w/live:/w/root,upperdir=/w/up,workdir=/w/wk $R
 for d in dev proc sys; do mount --rbind /$d $R/$d; mount --make-rslave $R/$d; done
else for d in dev proc sys; do umount -Rl $R/$d; done; umount $R; fi
