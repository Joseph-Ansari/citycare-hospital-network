import os, time
from netmiko import ConnectHandler

os.makedirs("backups", exist_ok=True)
for name, ip in [("core-sw", "10.0.2.101"), ("server", "10.0.2.102")]:
    c = ConnectHandler(device_type="linux", host=ip, username="ubuntu_root",
                       use_keys=True, key_file=os.path.expanduser("~/.ssh/id_ed25519"))
    cfg = c.send_command("cat /etc/ssh/sshd_config")
    c.disconnect()
    open(f"backups/{name}-{time.strftime('%Y%m%d-%H%M%S')}.conf", "w").write(cfg)
    ok = "PermitRootLogin no" in cfg.splitlines()
    print(name, "COMPLIANT" if ok else "DRIFT")
    os.makedirs("reports", exist_ok=True)
    open(time.strftime("reports/compliance-%Y%m%d.txt"), "a").write(time.strftime("%H:%M:%S ") + name + (" COMPLIANT\n" if ok else " DRIFT\n"))
