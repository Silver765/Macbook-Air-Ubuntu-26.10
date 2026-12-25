/* Live USB crash recorder: a sudden reset leaves no log, so write kernel messages, newly loaded modules and
 * a heartbeat to a raw area on the stick as they happen. The area is a partition of SLOTS slots that starts
 * with MAGIC; each start uses the next slot. It needs no filesystem, so it works before anything is mounted. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <glob.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#define SIZE (2 << 20)
#define SLOTS 7
#define MAGIC "T2-BOOTREC-AREA-1\n" /* first 1 MiB; slots follow */
#define BASE (1 << 20)
#define LIMIT 7200 /* seconds */
static char buf[SIZE], mods[1 << 17], seen[1 << 17];
static size_t len, done;
static double now(void) { struct timespec t; clock_gettime(CLOCK_BOOTTIME, &t); return t.tv_sec + t.tv_nsec / 1e9; }
/* the last 64 KiB are kept for heartbeats, so a flood of messages cannot hide the time of a reset */
static void add(const char *s, size_t n, size_t keep) { if (len + n + keep < SIZE) { memcpy(buf + len, s, n); len += n; } }
static int open_area(off_t *off) {
    glob_t g; int fd = -1;
    if (glob("/dev/sd*[0-9]", 0, 0, &g)) return -1;
    for (size_t i = 0; i < g.gl_pathc && fd < 0; i++) {
        char h[64] = "";
        int f = open(g.gl_pathv[i], O_RDWR | O_CLOEXEC);
        if (f < 0) continue;
        if (pread(f, h, sizeof h - 1, 0) > 0 && !strncmp(h, MAGIC, strlen(MAGIC))) fd = f; else close(f);
    }
    globfree(&g);
    if (fd < 0) return -1;
    long max = 0;
    for (int i = 0; i < SLOTS; i++) {
        char h[64] = ""; long n = 0;
        if (pread(fd, h, sizeof h - 1, BASE + (off_t)i * SIZE) > 0 && sscanf(h, "T2REC %ld\n", &n) == 1 && n > max) max = n;
    }
    *off = BASE + (off_t)(max % SLOTS) * SIZE;
    if (max >= SLOTS) { static char z[1 << 16]; for (off_t o = 0; o < SIZE; o += sizeof z) if (pwrite(fd, z, sizeof z, *off + o) < 0) break; }
    char h[32]; int n = snprintf(h, sizeof h, "T2REC %ld\n", max + 1);
    if (pwrite(fd, h, n, *off) != n) { close(fd); return -1; }
    *off += n;
    return fd;
}
int main(void) {
    int k = open("/dev/kmsg", O_RDONLY | O_NONBLOCK | O_CLOEXEC), m = open("/proc/modules", O_RDONLY | O_CLOEXEC), fd = -1;
    off_t off = 0; double beat = 0;
    if (daemon(1, 0)) return 1;
    while (now() < LIMIT) {
        char r[8192], line[256]; ssize_t n;
        for (int i = 0; i < 4000; i++) {
            n = read(k, r, sizeof r);
            if (n > 0) add(r, n, 1 << 17); else if (n < 0 && errno == EPIPE) continue; else break;
        }
        if (lseek(m, 0, SEEK_SET) == 0) {
            size_t t = 0; while (t < sizeof mods - 1 && (n = read(m, mods + t, sizeof mods - 1 - t)) > 0) t += n;
            mods[t] = 0;
            for (char *s = mods, *e; (e = strchr(s, '\n')); s = e + 1) {
                char w[80]; int c = strcspn(s, " "); if (c > 70) c = 70;
                snprintf(w, sizeof w, "\n%.*s ", c, s);
                if (!strstr(seen, w) && strlen(seen) + sizeof w < sizeof seen) {
                    strcat(seen, w); add(line, snprintf(line, sizeof line, "@%.2f module %.*s\n", now(), c, s), 1 << 16);
                }
            }
        }
        if (now() - beat > (now() < 600 ? 0.5 : 5)) { beat = now(); add(line, snprintf(line, sizeof line, "@%.2f alive\n", beat), 64); }
        if (fd < 0) fd = open_area(&off);
        if (fd >= 0 && len > done) { n = pwrite(fd, buf + done, len - done, off + done); if (n > 0) done += n; fdatasync(fd); }
        usleep(fd < 0 ? 20000 : 50000);
    }
    return 0;
}
