#!/usr/bin/env python3
"""Drives a QEMU test VM (runs inside the builder container).
  vm.py start NAME --iso F [--disk F] [--fw uefi|bios] [--mac] [--mem MB] [--res WxH]
  vm.py run NAME 'shell command' [timeout]     run as root in the guest
  vm.py shot NAME out.png | key NAME ctrl-alt-t ... | type NAME text | click NAME x y [n] | stop NAME
A root shell on the serial port is injected through SMBIOS credentials, so the
ISO under test is not modified."""
import argparse, base64, json, os, re, shutil, socket, subprocess, sys, time, uuid
D='/vm'
def sock(p, t=30):
    s=socket.socket(socket.AF_UNIX); s.settimeout(t); s.connect(p); return s
def qmp(n,*cmds):
    s=sock(f'{D}/{n}.qmp'); f=s.makefile('rw'); f.readline(); out=[]
    for c in ({'execute':'qmp_capabilities'},)+cmds:
        f.write(json.dumps(c)+'\n'); f.flush()
        while True:
            r=json.loads(f.readline())
            if 'return' in r or 'error' in r: break
        if 'error' in r: raise SystemExit(r['error'])
        out.append(r['return'])
    return out[1:]
def hmp(n,l): return qmp(n,{'execute':'human-monitor-command','arguments':{'command-line':l}})[0]
def start(a):
    os.makedirs(D,exist_ok=True); n=a.name
    unit='''[Unit]
DefaultDependencies=no
After=basic.target
[Service]
ExecStart=/bin/bash --norc --noprofile
Environment=HOME=/root TERM=dumb PS1=
StandardInput=tty-force
StandardOutput=tty
StandardError=tty
TTYPath=/dev/ttyS0
Restart=always
'''
    drop='[Unit]\nWants=vmtest.service\n'
    b=lambda s: base64.b64encode(s.encode()).decode()
    c=['qemu-system-x86_64','-name',n,'-machine','q35,accel=kvm:tcg','-cpu','host' if os.path.exists('/dev/kvm') else 'max',
       '-smp',str(a.cpus),'-m',str(a.mem),'-display','none','-daemonize','-pidfile',f'{D}/{n}.pid',
       '-device','qemu-xhci','-device','usb-tablet','-device','usb-kbd',
       '-device',f'virtio-vga,xres={a.res.split("x")[0]},yres={a.res.split("x")[1]}',
       '-nic','user,model=virtio-net-pci' if not a.offline else 'none',
       '-qmp',f'unix:{D}/{n}.qmp,server,nowait','-serial',f'unix:{D}/{n}.ser,server,nowait',
       '-smbios',f'type=11,value=io.systemd.credential.binary:systemd.extra-unit.vmtest.service={b(unit)}',
       '-smbios',f'type=11,value=io.systemd.credential.binary:systemd.unit-dropin.multi-user.target~vmtest={b(drop)}']
    if a.mac: c+=['-smbios','type=1,manufacturer=Apple Inc.,product=MacBookAir8,,1']
    if a.fw=='uefi':
        shutil.copy('/usr/share/OVMF/OVMF_VARS_4M.fd',f'{D}/{n}.vars') if not os.path.exists(f'{D}/{n}.vars') else None
        c+=['-drive','if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd','-drive',f'if=pflash,format=raw,file={D}/{n}.vars']
    if a.disk: c+=['-drive',f'file={a.disk},if=none,id=hd,format=qcow2,cache=unsafe','-device','nvme,drive=hd,serial=t1,bootindex=2']
    # The ISO is attached as a USB stick, the way it will really be used
    if a.iso: c+=['-drive',f'file={a.iso},if=none,id=cd,format=raw,readonly=on','-device','usb-storage,drive=cd,removable=on,bootindex=1']
    subprocess.run(c,check=True); print('started',n)
def run(n,cmd,t=60):
    m=uuid.uuid4().hex[:8]; s=sock(f'{D}/{n}.ser',2)
    enc=base64.b64encode(cmd.encode()).decode()
    s.sendall(f"stty -echo; echo {enc} | base64 -d >/run/c.sh; bash /run/c.sh </dev/null 2>&1; echo \"@@{m}:\"$?\"@@\"\n".encode())
    buf=b''; end=time.time()+t
    while time.time()<end:
        try: d=s.recv(65536)
        except socket.timeout: continue
        buf+=d
        k=re.search(rf'@@{m}:(\d+)@@'.encode(),buf)
        if k:
            o=buf[:k.start()].decode(errors='replace').replace('\r','')
            print(re.sub(r'^.*(base64 -d|/run/c\.sh).*\n','',o,flags=re.M).strip()); return int(k.group(1))
    print(buf.decode(errors='replace')[-3000:]); print('TIMEOUT'); return 124
def ready(n,delay=30,t=90):
    # Never write to the serial port while GRUB is up: it would land in its editor
    time.sleep(delay); sys.exit(run(n,"for i in $(seq 80); do pgrep xfce4-panel >/dev/null && break; sleep 1; done; sleep 6; echo desktop up at $(cut -d. -f1 /proc/uptime)s",t))
def shot(n,out):
    p=f'{D}/{n}.ppm'; hmp(n,f'screendump {p}'); time.sleep(.4); subprocess.run(['convert',p,'-resize','1280x>',out],check=True)
def key(n,ks):
    for k in ks: hmp(n,f'sendkey {k}'); time.sleep(.08)
KM={' ':'spc','-':'minus','.':'dot','/':'slash','\n':'ret','_':'shift-minus',':':'shift-semicolon','~':'shift-grave_accent','=':'equal',',':'comma'}
def typ(n,t): key(n,[KM.get(c,('shift-'+c.lower()) if c.isupper() else c) for c in t])
def click(n,x,y,k=1):
    w,h=map(int,open(f'{D}/{n}.res').read().split('x'))
    ev=lambda b: {'execute':'input-send-event','arguments':{'events':b}}
    qmp(n,ev([{'type':'abs','data':{'axis':'x','value':int(x*32767/w)}},{'type':'abs','data':{'axis':'y','value':int(y*32767/h)}}])); time.sleep(.15)
    for _ in range(k):
        for d in (True,False): qmp(n,ev([{'type':'btn','data':{'down':d,'button':'left'}}])); time.sleep(.05)
if __name__=='__main__':
    if sys.argv[1]=='start':
        p=argparse.ArgumentParser(); p.add_argument('x'); p.add_argument('name'); p.add_argument('--iso'); p.add_argument('--disk')
        p.add_argument('--fw',default='uefi'); p.add_argument('--mac',action='store_true'); p.add_argument('--mem',type=int,default=2048)
        p.add_argument('--cpus',type=int,default=2); p.add_argument('--res',default='1280x800'); p.add_argument('--offline',action='store_true')
        a=p.parse_args(); os.makedirs(D,exist_ok=True); open(f'{D}/{a.name}.res','w').write(a.res); start(a)
    else:
        c,n,*r=sys.argv[1:]
        if c=='run': sys.exit(run(n,open(r[0][1:]).read() if r[0][0]=='@' else r[0],int(r[1]) if len(r)>1 else 60))
        elif c=='ready': ready(n,*map(int,r))
        elif c=='shot': shot(n,r[0])
        elif c=='reset': hmp(n,'system_reset')
        elif c=='key': key(n,r)
        elif c=='type': typ(n,' '.join(r))
        elif c=='click': click(n,*map(int,r))
        elif c=='stop': hmp(n,'quit') if False else os.kill(int(open(f'{D}/{n}.pid').read()),15)
