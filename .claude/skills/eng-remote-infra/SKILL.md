---
name: eng-remote-infra
description: >
  Use when work must be done on, or checked on, a remote Linux server over SSH: install, deploy, configure,
  inspect, troubleshoot, copy files or read logs (nginx, systemd, postgres, docker, firewall on Ubuntu or similar).
  Triggered by /eng-remote-infra, by requests such as "เข้า server", "ssh เข้าไป", "ติดตั้งบน server",
  "deploy ขึ้นเครื่อง", "เช็ค service บนเครื่อง", or when /eng-deploy or /eng-hotfix needs hands on a server.
  Covers: a password-authenticated SSH ControlMaster the user opens themselves (3 hours at most), a detailed
  explanation and a user approval before every ssh/scp/rsync call, one action per approval for changes,
  batched read-only checks, a temporary NOPASSWD sudo drop-in, and a closing summary with cleanup.
  Do NOT use for: CI/CD pipeline deploys (use /eng-deploy), cloud consoles or managed services with no SSH access,
  hosts that accept SSH keys only, or an AI tool that cannot be made to ask before every ssh command.
---

# eng-remote-infra — Remote Server Operations

ใช้สำหรับทำงานบน Linux server ผ่าน SSH (ติดตั้ง, deploy, ตั้งค่า, ตรวจ, แก้ปัญหา) โดย user ยังคุมทุกคำสั่งเอง:
login ด้วยรหัสผ่านเองครั้งเดียว อ่านคำอธิบายก่อน แล้วกดอนุมัติทีละคำสั่ง

## Usage

```
/eng-remote-infra <งานที่ต้องทำ> [<USER>@<HOST>]
```

ตัวอย่าง:

```
/eng-remote-infra ติดตั้ง nginx เป็น reverse proxy ไป port 3000 บน <USER>@<HOST>
/eng-remote-infra เช็คว่าทำไม service <svc> ไม่ขึ้นหลัง reboot
/eng-remote-infra copy build ขึ้น /opt/<app> แล้ว restart service
```

## ทำไมต้องทำแบบนี้

prompt อนุมัติแสดงแค่บรรทัดคำสั่ง เช่น `ssh … 'sudo bash -s' < script.sh` ซึ่งไม่บอกเลยว่าเครื่องจะเปลี่ยนอะไร
คำอธิบายก่อนคำสั่งจึงเป็นสิ่งที่ user ใช้ตัดสินใจว่าจะกดอนุมัติหรือไม่ การแก้ทีละขั้นทำให้หนึ่งการอนุมัติเท่ากับ
การเปลี่ยนแปลงหนึ่งอย่างที่เข้าใจได้ และถ้าขั้นไหนพัง งานก็หยุดก่อนถึงขั้นถัดไป

## สกิลนี้ทำอะไรบ้าง

- ตรวจว่าเครื่องมือ AI ถูกตั้งให้ขออนุมัติก่อนทุกคำสั่ง SSH แล้ว
- เก็บข้อมูลเครื่อง แล้วให้ user เปิด SSH master connection ด้วยรหัสผ่านใน terminal ของตัวเอง (อายุไม่เกิน 3 ชั่วโมง)
- ตรวจเครื่องแบบอ่านอย่างเดียว รวมเป็นชุดเพื่อลดจำนวนการอนุมัติ
- ทำงานที่เปลี่ยนเครื่องทีละ action พร้อมคำอธิบาย, backup และ verify
- ใช้ sudo ผ่าน NOPASSWD drop-in ชั่วคราว แล้วลบทิ้งเมื่อเสร็จ
- สรุปสิ่งที่เปลี่ยน ของที่ค้าง และวิธีปิด connection

## Acceptance Criteria

- [ ] ทุกคำสั่ง ssh / scp / rsync เด้งให้ user กดอนุมัติ และมีคำอธิบายตาม [Output Template](#output-template) ก่อนส่ง
- [ ] ไม่มีการสร้างหรือใช้ SSH key และ AI ไม่เคยขอ พิมพ์ หรือเก็บรหัสผ่านของ user
- [ ] งานที่เปลี่ยนเครื่องทำครั้งละหนึ่ง action ต่อหนึ่งการอนุมัติ และไฟล์ที่ถูกแก้มี backup ก่อนแก้
- [ ] ทุก action มีผล verify แบบอ่านอย่างเดียว (เช่น `nginx -t`, `systemctl is-active`, checksum) และรายงานผลให้ user แล้ว
- [ ] ไม่มีคำสั่ง remote ใดถูกส่งหลัง master อายุเกิน 3 ชั่วโมง
- [ ] ถ้าสร้าง sudo drop-in: ลบแล้ว และ `sudo -n true` fail อีกครั้ง
- [ ] สรุปปิดงานครบทุกหัวข้อใน template สรุปปิดงาน

## Steps

### 1. ตั้งกฎอนุมัติคำสั่ง SSH (ก่อนคำสั่ง remote แรก)

ข้อความใน skill บังคับให้ prompt อนุมัติเด้งเองไม่ได้ ต้องตั้งในเครื่องมือ AI ที่ใช้ ให้คำสั่ง 9 ตัวนี้ต้องถาม user
ก่อนเสมอ แม้อยู่ในโหมดอนุมัติอัตโนมัติ: `ssh`, `scp`, `sftp`, `rsync`, `sshpass`, `ssh-copy-id`, `ssh-keygen`,
`ssh-keyscan`, `sshfs`

| เครื่องมือ AI | ตั้งที่ไหน |
|---|---|
| Claude Code | `permissions.ask` ใน `~/.claude/settings.json` หรือ `.claude/settings.json` ของ project (ดูตัวอย่างด้านล่าง) |
| เครื่องมืออื่น | ตั้งให้คำสั่ง shell 9 ตัวนี้ต้องขออนุมัติทุกครั้ง (ปิด auto-run / auto-approve สำหรับคำสั่งเหล่านี้) |

```json
{
  "permissions": {
    "ask": [
      "Bash(ssh:*)", "Bash(scp:*)", "Bash(sftp:*)", "Bash(rsync:*)",
      "Bash(sshpass:*)", "Bash(ssh-copy-id:*)", "Bash(ssh-keygen:*)",
      "Bash(ssh-keyscan:*)", "Bash(sshfs:*)"
    ]
  }
}
```

- ถ้ายังไม่มี ให้เพิ่มโดยรวมกับค่าเดิม ห้ามเขียนทับ settings เดิม แล้วบอก user ว่าเพิ่มอะไรไป บางเครื่องมือต้องเปิดใหม่
  กฎถึงจะมีผล
- ถ้าเครื่องมือที่ใช้บังคับการขออนุมัติไม่ได้ ให้หยุดแล้วบอก user ห้ามใช้ skill นี้ต่อ

### 2. เก็บข้อมูลเครื่อง

ถาม user ให้ครบก่อนเริ่ม:

- host / IP และ SSH user
- `sudo` ต้องใส่รหัสผ่านไหม
- เครื่องออก internet ได้ไหม และต้องผ่าน proxy หรือเปล่า
- อะไรที่ห้ามแตะ (service, port, data ที่มีอยู่แล้ว)

### 3. ให้ user เปิด master connection

ให้ user รันคำสั่งนี้ใน terminal ของตัวเอง ห้ามรันแทน เพราะ prompt รหัสผ่านต้องใช้คีย์บอร์ดของ user:

```bash
ssh -fN -o ControlMaster=yes -o ControlPath=~/.ssh/ri-<HOST>.sock -o ControlPersist=3h \
  -o ServerAliveInterval=15 -o ServerAliveCountMax=4 \
  -o PubkeyAuthentication=no -o PreferredAuthentications=password,keyboard-interactive \
  <USER>@<HOST>
```

- `ServerAliveInterval` กัน NAT หรือ firewall ตัด connection ที่ idle
- `PubkeyAuthentication=no` ตัด SSH key ออกจากการ login ทั้งหมด
- `ControlPersist=3h` จำกัดแค่เวลา idle ส่วนเพดาน 3 ชั่วโมงจริงบังคับด้วย `master-age.sh` ใน step 4
- บอกวิธีปิดไว้ตั้งแต่ตอนนี้: `ssh -S ~/.ssh/ri-<HOST>.sock -O exit <USER>@<HOST>`

### 4. ส่งคำสั่งผ่าน master เท่านั้น

ทุกคำสั่ง remote ใช้รูปแบบนี้:

```bash
ssh -S ~/.ssh/ri-<HOST>.sock -o ControlMaster=no -o BatchMode=yes <USER>@<HOST> '<command>'
scp -o ControlPath=~/.ssh/ri-<HOST>.sock -o ControlMaster=no -o BatchMode=yes <local> <USER>@<HOST>:<remote>
```

`BatchMode=yes` ทำให้คำสั่งเริ่ม login ใหม่เองไม่ได้ ถ้า master ไม่อยู่ คำสั่งจะ fail ทันทีแทนที่จะถามรหัสผ่าน

- ssh / scp ต้องเป็นคำสั่งบนสุดที่มองเห็นได้: รันตรงๆ หรือเป็นขั้นหนึ่งใน pipe เช่น `tar … | ssh …`
- ก่อนทุกคำสั่ง remote ให้ตรวจอายุ master ด้วย script ที่มากับ skill นี้ (ทำงานในเครื่อง ไม่ส่ง traffic SSH):

  ```bash
  sh .claude/skills/eng-remote-infra/scripts/master-age.sh ~/.ssh/ri-<HOST>.sock   # exit 0 ok · 1 NONE · 2 EXPIRED
  ```

  - **EXPIRED:** อธิบาย แล้วปิด master ด้วย `ssh -S … -O exit` (เป็นคำสั่ง ssh ที่ต้องขออนุมัติ) ถ้างานยังไม่จบ
    ขอให้ user เปิดใหม่
  - **NONE:** ขอให้ user เปิดใหม่ด้วยคำสั่งใน step 3 ห้าม retry ไปเรื่อยๆ เพราะ ssh ที่ไม่ผ่าน master จะ fallback
    ไปถามรหัสผ่าน แล้ว fail ด้วย `Permission denied`
  - **เหลือน้อยกว่า ~10 นาที:** แจ้ง user ก่อนเริ่มงานที่ใช้เวลานาน
- ถ้า connection หลุดกลางคำสั่ง ให้ถือว่าไม่รู้สถานะบนเครื่อง สิ่งแรกหลังต่อใหม่คือตรวจแบบอ่านอย่างเดียวว่าเกิดอะไรขึ้นจริง
  (process ยังรันอยู่ไหม, tail log, สถานะ package/dpkg, ไฟล์ที่ควรมี)

### 5. ตรวจเครื่องแบบอ่านอย่างเดียว (รวมเป็นชุด)

งานดู เช็ค หรือค้น รวมไว้ในคำสั่งเดียวได้ เพื่อลดจำนวนครั้งที่ต้องอนุมัติ:

- ใส่หัวข้อ เช่น `echo "== disk"` ให้ output อ่านง่าย
- ใส่ `|| true` / `2>/dev/null` เพื่อไม่ให้ tool ที่ไม่มีบนเครื่องตัวเดียวบังผลของรายการอื่น
- จำกัด output ยาวด้วย `head` / `tail` / `cut -c1-200`
- secret อ่านได้แค่ metadata (ขนาด, permission, owner) ห้ามอ่านเนื้อหา

ตัวอย่างคำสั่งแรกที่ดี (อ่านอย่างเดียว อนุมัติครั้งเดียว):

```bash
ssh -S ~/.ssh/ri-<HOST>.sock -o ControlMaster=no -o BatchMode=yes <USER>@<HOST> '
echo "== os"; . /etc/os-release; echo "$PRETTY_NAME"; uname -mr
echo "== me"; id; sudo -n true 2>/dev/null && echo SUDO_NOPASSWD || echo SUDO_NEEDS_PASSWORD
echo "== resources"; nproc; free -h | sed -n 2p; df -h / | tail -1
echo "== listening"; ss -ltnp 2>/dev/null | awk "NR>1{print \$4, \$6}" | sort -u | head -30
echo "== firewall"; sudo -n ufw status 2>/dev/null | head -5 || echo "ufw: needs sudo / absent"
echo "== internet"; curl -sS -m 6 -o /dev/null -w "%{http_code}\n" https://github.com 2>&1'
```

### 6. ทำงานที่เปลี่ยนเครื่อง ทีละ action

สร้าง / แก้ / ลบ / ติดตั้ง / restart / enable / chown / chmod / useradd / firewall: หนึ่ง action ต่อหนึ่งการอนุมัติ

- ก่อนเขียนทับหรือลบอะไร ให้ดูก่อน (`ls -l`, `cat`, `stat`) ในคำสั่งอ่านอย่างเดียว
- ใช้คำสั่งธรรมดาคำสั่งเดียวที่เห็นผลได้จาก prompt ดีกว่าการใช้ script
- config หนึ่งไฟล์ต่อหนึ่งคำสั่ง
- เขียน config, enable และ reload service นับเป็น 3 ขั้นแยกกัน
- ใส่สิ่งเหล่านี้ไว้ในคำสั่งเดียวกับ action ได้ เพราะทำให้ action นั้นปลอดภัยขึ้น ไม่ได้เพิ่ม action ใหม่:
  - guard ก่อนเปลี่ยน เช่น `test -e X && { echo exists; exit 1; }`, `sudo -n true`
  - backup ไฟล์ที่จะแก้ เช่น `cp -a f f.bak.$(date +%Y%m%d%H%M%S)`
  - verify แบบอ่านอย่างเดียวหลังเปลี่ยน เช่น `ls -l`, `nginx -t`, `systemctl is-active`, checksum
- เนื้อหาที่ส่งทาง stdin หรือส่งเป็นไฟล์ (`sudo -n bash -s < script.sh`, `sudo -n tee … < file`, ไฟล์ config):
  สร้างเป็นไฟล์ในเครื่องก่อน ให้เนื้อหาเต็มปรากฏในบทสนทนา แล้วอธิบายทีละส่วน เพราะ prompt อนุมัติไม่แสดงเนื้อหานั้น
- ถ้าขั้นไหน fail ให้หยุด อธิบาย แล้วเสนอขั้นถัดไปทีละขั้น

### 7. ใช้ sudo ผ่าน NOPASSWD drop-in ชั่วคราว

งานที่ต้องใช้ root ให้ใช้ NOPASSWD sudo เท่านั้น AI พิมพ์รหัส sudo แทน user ไม่ได้ และห้ามขอรหัส

1. **ตรวจก่อน:** คำสั่งอ่านอย่างเดียวชุดแรกพิมพ์ `SUDO_NOPASSWD` หรือ `SUDO_NEEDS_PASSWORD` ไว้แล้ว
   ถ้า NOPASSWD ใช้ได้อยู่แล้วจาก rule เดิมของเครื่อง ให้ใช้ได้เลย
2. **ถ้าต้องใส่รหัส:** อธิบายผลของ drop-in ก่อน คือ `<USER>` จะใช้ root ได้โดยไม่ต้องใส่รหัสจนกว่าจะลบไฟล์ ระหว่างนั้น
   ใครก็ตามที่ถือ session ของ account นี้ทำงานเป็น root ได้ จากนั้นให้ user รันเองใน terminal ของตัวเอง
   (ใส่รหัส sudo ครั้งเดียว):

   ```bash
   ssh -t -S ~/.ssh/ri-<HOST>.sock <USER>@<HOST> \
     'echo "<USER> ALL=(ALL) NOPASSWD:ALL" | sudo tee /etc/sudoers.d/90-ri-temp >/dev/null \
      && sudo chmod 440 /etc/sudoers.d/90-ri-temp && sudo visudo -c'
   ```

   - user ควรเห็น `parsed OK`
   - ยืนยันด้วย `sudo -n true` แบบอ่านอย่างเดียวก่อนขั้น root แรก
   - ถ้า user ไม่ยอมสร้าง ให้ทำแค่งานอ่านอย่างเดียว และบอกว่าขั้นไหนบ้างที่ทำต่อไม่ได้
3. **ทุกคำสั่ง root เขียนเป็น `sudo -n …`** (`sudo -n bash -s < script.sh`, `sudo -n tee …`, `sudo -n -u <svc> …`)
   ถ้า rule ไม่มีหรือถูกลบไปแล้ว คำสั่งจะ fail ทันที แทนที่จะค้างรอรหัสผ่านที่ AI ตอบไม่ได้
4. **ลบ drop-in เป็นขั้นแยกที่ต้องอธิบายและอนุมัติ** เมื่องาน root เสร็จ:

   ```bash
   sudo -n rm -f /etc/sudoers.d/90-ri-temp && sudo -k
   ```

   แล้วตรวจแบบอ่านอย่างเดียวว่า `sudo -n true` fail อีกครั้ง ระหว่างที่ยังไม่ลบ ให้ระบุว่าค้างอยู่ในทุกสรุป

### 8. ปิดงาน

- สรุปให้ user ตาม template สรุปปิดงาน
- เสนอ cleanup ของที่ค้าง โดยทุกขั้นของ cleanup ก็ทำทีละขั้น อธิบายก่อน และต้องอนุมัติเหมือนเดิม
- เตือนวิธีปิด master: `ssh -S ~/.ssh/ri-<HOST>.sock -O exit <USER>@<HOST>`

## ข้อควรระวัง (เคยทำให้พังมาแล้ว)

- **apt บน Ubuntu:** ใช้ `sudo -n env DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l apt-get …` เสมอ
  `NEEDRESTART_MODE=a` จะ restart `ssh.service` / `systemd-networkd` และ service อื่นหลังติดตั้ง ซึ่งเคยทำให้ master
  หลุดกลางงาน ส่วน `l` แค่แสดงรายการ ให้บอก user ว่า service ไหนรอ restart อยู่
- **งานที่ใช้เวลานาน** (apt install, `pnpm install`, build, migration, copy ไฟล์ใหญ่):
  - รันแบบ detach บน server เพื่อไม่ให้ SSH หลุดแล้วงานตายตาม:
    `setsid nohup bash -c '<job> >~/job.log 2>&1; echo $? >~/job.done' </dev/null >/dev/null 2>&1 &`
    หรือ `sudo -n systemd-run --unit=ri-<name> …`
  - ติดตามด้วยคำสั่งอ่านอย่างเดียว (tail log, ดูไฟล์ `.done`) หรือ loop ในคำสั่งเดียวที่พิมพ์ทุก ~20 วินาที
    บรรทัดที่พิมพ์ออกมาช่วยเป็น keepalive ไปด้วย
  - ถ้าเครื่องมือ AI มี timeout ต่อคำสั่ง ให้รันคำสั่งที่ใช้เวลานานแบบ background ของเครื่องมือนั้น
- **`systemctl reload nginx` คืนค่าก่อน worker ใหม่จะรับงาน:** รอสักวินาทีก่อนทดสอบ ไม่อย่างนั้น worker เก่าจะตอบแทน
  ซึ่งเคยทำให้เห็น 404 หลอก
- **ห้ามลบ directory ที่ตัวเอง `cd` อยู่:** `rm -rf "$W"` ขณะอยู่ใน `$W` เคยทำให้ npm พังด้วย `uv_cwd` ให้ `cd` ออกก่อน
- **ไฟล์ที่ service user เป็นเจ้าของ:** อ่านหรือทำ checksum ในฐานะ user นั้น (`sudo -n -u <svc> …`) เพราะ SSH user อาจได้
  `Permission denied` ทั้งที่ upload สำเร็จแล้ว
- **secret:**
  - สร้างบน server (`openssl rand …`) ด้วย `umask 077` / `027`
  - ห้ามพิมพ์ออกมา ห้ามใส่ใน argv (ใช้ stdin, ไฟล์ หรือ env file) และห้าม copy ไฟล์ secret ในเครื่องขึ้นไป
  - verify ด้วยขนาดและ permission เท่านั้น
- **ของที่ไม่ได้ติดตั้งเองบนเครื่อง** (port ที่ไม่รู้จัก, site เดิม, cron job, security agent): ปล่อยไว้ตามเดิม
- **upload:** สร้าง archive บน macOS ด้วย `COPYFILE_DISABLE=1 tar --no-xattrs` (ไม่อย่างนั้น tar บน Linux จะเตือน
  `LIBARCHIVE.xattr` เป็นพันบรรทัด) ไม่รวม secret และ build output แล้วเทียบ `sha256sum` ทั้งสองฝั่ง
- **output ยาว:** ให้ขั้นที่ output เยอะเขียนลง log บน server แล้วพิมพ์แค่ tail

## Output Template

ข้อความถึง user (คำอธิบาย คำถาม สรุป) ใช้ภาษาเดียวกับที่ user ใช้

### คำอธิบายก่อนทุกคำสั่ง

เขียนเป็นข้อความตอบปกติก่อนส่งคำสั่ง เพื่อให้ user อ่านก่อน prompt อนุมัติจะเด้ง:

```
### ขั้นที่ <N>: <ชื่อสั้นๆ>   — ประเภท: อ่านอย่างเดียว | สร้าง | แก้ไข | ลบ | รีสตาร์ต
คำสั่งที่จะเห็นใน prompt: `<คำสั่งตามที่จะแสดง>`
ทำอะไร:
  1. … (ทุก action ตามลำดับ ด้วยภาษาธรรมดา)
แตะอะไรบ้าง: <ไฟล์ / directory / service / port / user / package ที่เปลี่ยน>
ไม่แตะอะไร: <สิ่งที่ user สนใจและยังคงเดิม>
ความเสี่ยง: <อะไรพังได้ เช่น restart service แล้ว SSH หลุด, port ถูก block>
ย้อนกลับ: <วิธี undo ที่ชัดเจน>
```

- **ชุดอ่านอย่างเดียว:** บอกแต่ละรายการบรรทัดละหนึ่งรายการ และบอกชัดว่าไม่มีอะไรถูกเปลี่ยน
- **หลังรัน:** รายงานผลไม่กี่บรรทัด รวมสิ่งที่ผิดคาด ถ้าสิ่งที่คาดไว้ก่อนหน้าผิด ให้บอกตรงๆ

### สรุปปิดงาน

```
## สรุปงานบน <HOST>
เปลี่ยน / ติดตั้งอะไร: <อะไร อยู่ที่ไหน (path, service, port)>
เข้าถึงยังไง: <URL / port / คำสั่ง>
ไม่ได้แตะ: <สิ่งที่ตั้งใจปล่อยไว้>
ของค้าง:
  - sudo drop-in /etc/sudoers.d/90-ri-temp: ลบแล้ว | ยังอยู่ | ไม่ได้สร้าง
  - master connection: เหลือ <N> นาที — ปิดด้วย ssh -S ~/.ssh/ri-<HOST>.sock -O exit <USER>@<HOST>
  - ไฟล์ชั่วคราวใน /tmp: <รายการ หรือ ไม่มี>
  - งานต่อ: <TLS, DNS, backup ฯลฯ หรือ ไม่มี>
```

## Do Not

- NEVER สร้างหรือใช้ SSH key (`ssh-keygen`, `ssh-copy-id`, `-i` / `IdentityFile`, แก้ `authorized_keys`) **เพราะ** key
  ที่ค้างอยู่ทำให้เข้าเครื่องได้โดยไม่ผ่าน user และไม่มีวันหมดอายุ
- NEVER ขอ พิมพ์ เก็บ หรือส่งรหัสผ่านของ user (`sshpass`, `expect`, `SSH_ASKPASS`, `sudo -S`) **เพราะ** รหัสผ่านจะ
  ไปอยู่ในบทสนทนาและ log
- NEVER รันคำสั่งเปิด master หรือสร้าง sudo drop-in แทน user **เพราะ** สองขั้นนี้ต้องใช้รหัสผ่านที่ user พิมพ์เองเท่านั้น
- NEVER ซ่อน ssh / scp ไว้ใน `bash -c "…"`, script ในเครื่อง, Python / paramiko, workflow อัตโนมัติ หรือ agent ย่อย
  **เพราะ** กฎอนุมัติจับจากคำสั่งที่มองเห็น การซ่อนจะข้ามการอนุมัติของ user แบบเงียบๆ
- NEVER รวมหลาย action ที่เปลี่ยนเครื่องไว้ในคำสั่งเดียว หรือรันขั้นต่อไปหลังขั้นก่อนหน้า fail **เพราะ** user อนุมัติ
  สิ่งที่ตัวเองไม่เห็นครบ และความเสียหายจะลามต่อ
- NEVER ส่งคำสั่ง remote หลัง master อายุเกิน 3 ชั่วโมง **เพราะ** เพดานเวลาเป็นข้อตกลงด้านความปลอดภัยกับ user
- NEVER ลบ sudo rule ที่ไม่ได้สร้างเอง **เพราะ** อาจทำให้ admin หรือ service ของเครื่องใช้งานไม่ได้
- NEVER เปิด firewall, แทน default config หรือแตะ service / port / cron ที่ไม่ได้ติดตั้งเองโดยไม่ถาม user ก่อน **เพราะ**
  อาจตัด service ที่ระบบอื่นใช้อยู่
- NEVER พิมพ์ secret, ใส่ secret ใน argv หรือ copy ไฟล์ secret ในเครื่องขึ้น server **เพราะ** argv เห็นได้จาก `ps`
  และ output อยู่ในบทสนทนา

## Next

| สถานะ | Next Step |
|-------|-----------|
| งานเสร็จ verify ผ่าน | → สรุปปิดงาน → cleanup ที่ user อนุมัติ → ✅ done |
| ถูกเรียกระหว่าง `/eng-deploy` และ deploy ขึ้นเครื่องเสร็จ | → กลับ `/eng-deploy` ขั้นถัดไป (test บน staging หรือ sanity test บน prod) |
| ถูกเรียกระหว่าง `/eng-hotfix` | → กลับ `/eng-hotfix` |
| พบว่าต้นเหตุอยู่ใน code ของ project | → `/eng-code` |
| พบความเสี่ยงด้าน security (port เปิดเกิน, secret รั่ว, permission กว้างเกิน) | → `/eng-security` |
| master หมดอายุหรือหลุด และงานยังไม่จบ | → ขอให้ user เปิด master ใหม่ → ตรวจสถานะแบบอ่านอย่างเดียว → ทำต่อ |
| user ไม่ยอมสร้าง sudo drop-in | → ทำแค่งานอ่านอย่างเดียว → บอกขั้นที่ทำต่อไม่ได้ → ✅ done |
