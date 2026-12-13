/* Unprivileged Arch Linux chroot runner using Linux user + mount namespaces.
 *
 * Enters $(B)/lab/arch via unshare(CLONE_NEWUSER | CLONE_NEWNS) + chroot(2)
 * without requiring sudo or mutating the CAS-backed rootfs:
 *   - mounts a private tmpfs on <root>/tmp
 *   - bind-mounts /dev/{null,zero,urandom}
 *   - optionally bind-mounts --work <host_dir> onto /work inside the chroot
 *   - optionally bind-mounts --preload <host_so> onto /tmp/preload.so and sets
 *     LD_PRELOAD=/tmp/preload.so
 *   - optionally pins CPU affinity via --cpu <id> before execve(2)
 *
 * Falls back to direct <root>/usr/lib/ld-linux-x86-64.so.2 invocation if the
 * host kernel forbids unprivileged user namespaces.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <unistd.h>

static void die(const char *what) {
    perror(what);
    _exit(127);
}

static int write_text(const char *path, const char *text) {
    int fd = open(path, O_WRONLY);

    if (fd < 0) {
        return -1;
    }

    size_t len = strlen(text);
    ssize_t n = write(fd, text, len);
    close(fd);
    return n == (ssize_t)len ? 0 : -1;
}

static void bind_file(const char *src, const char *dst) {
    if (access(dst, F_OK) != 0) {
        int fd = open(dst, O_CREAT | O_WRONLY, 0644);

        if (fd >= 0) {
            close(fd);
        }
    }

    if (mount(src, dst, NULL, MS_BIND, NULL) != 0) {
        die(dst);
    }
}

static void mkdir_p(const char *dir) {
    char tmp[PATH_MAX];
    size_t len = strlen(dir);

    if (len == 0 || len >= sizeof tmp) {
        return;
    }

    memcpy(tmp, dir, len + 1);

    for (char *p = tmp + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            mkdir(tmp, 0755);
            *p = '/';
        }
    }

    mkdir(tmp, 0755);
}

static void mount_cas_if_symlinked(const char *root_real) {
    char probe[PATH_MAX];
    char target[PATH_MAX];
    snprintf(probe, sizeof probe, "%s/usr/lib/ld-linux-x86-64.so.2", root_real);
    ssize_t n = readlink(probe, target, sizeof target - 1);

    if (n <= 0 || target[0] != '/') {
        return;
    }

    target[n] = '\0';

    /* Published ./build outputs symlink to <cas_dir>/<xx>/<sha256>. */
    for (int k = 0; k < 2; k++) {
        char *slash = strrchr(target, '/');

        if (!slash || slash == target) {
            return;
        }

        *slash = '\0';
    }

    struct stat st;

    if (stat(target, &st) != 0 || !S_ISDIR(st.st_mode)) {
        return;
    }

    const char *second = strchr(target + 1, '/');

    if (!second) {
        return;
    }

    size_t top_len = (size_t)(second - (target + 1));
    char top_mount[PATH_MAX];
    char dst_cas[PATH_MAX];

    if (snprintf(top_mount, sizeof top_mount, "%s/%.*s", root_real, (int)top_len, target + 1) >= (int)sizeof top_mount) {
        return;
    }

    if (snprintf(dst_cas, sizeof dst_cas, "%s%s", root_real, target) >= (int)sizeof dst_cas) {
        return;
    }

    mkdir(top_mount, 0755);

    if (mount("tmpfs", top_mount, "tmpfs", 0, "mode=0755") != 0) {
        die("mount(cas_tmpfs)");
    }

    mkdir_p(dst_cas);

    if (mount(target, dst_cas, NULL, MS_BIND | MS_REC, NULL) != 0) {
        die("mount(cas_bind)");
    }
}

static char *translate_fallback(const char *arg, const char *root, const char *work) {
    char buf[PATH_MAX];

    if (work && strncmp(arg, "/work/", 6) == 0) {
        snprintf(buf, sizeof buf, "%s/%s", work, arg + 6);
        return strdup(buf);
    }

    if (work && strcmp(arg, "/work") == 0) {
        return strdup(work);
    }

    if (strncmp(arg, "/usr/", 5) == 0 || strncmp(arg, "/bin/", 5) == 0 || strncmp(arg, "/etc/", 5) == 0) {
        snprintf(buf, sizeof buf, "%s%s", root, arg);
        return strdup(buf);
    }

    return strdup(arg);
}

int main(int argc, char **argv) {
    const char *root = NULL;
    const char *work = NULL;
    const char *preload = NULL;
    const char *cwd = "/";
    int cpu = -1;
    char *envs[64];
    int nenvs = 0;

    envs[nenvs++] = "PATH=/usr/bin:/bin";
    envs[nenvs++] = "LC_ALL=C";
    envs[nenvs++] = "HOME=/tmp";

    int i = 1;

    while (i < argc) {
        if (strcmp(argv[i], "--") == 0) {
            i++;
            break;
        } else if (strcmp(argv[i], "--root") == 0 && i + 1 < argc) {
            root = argv[++i];
        } else if (strcmp(argv[i], "--work") == 0 && i + 1 < argc) {
            work = argv[++i];
        } else if (strcmp(argv[i], "--preload") == 0 && i + 1 < argc) {
            preload = argv[++i];
        } else if (strcmp(argv[i], "--cwd") == 0 && i + 1 < argc) {
            cwd = argv[++i];
        } else if (strcmp(argv[i], "--cpu") == 0 && i + 1 < argc) {
            cpu = atoi(argv[++i]);
        } else if (strcmp(argv[i], "--env") == 0 && i + 1 < argc) {
            if (nenvs < 60) {
                envs[nenvs++] = argv[++i];
            } else {
                i++;
            }
        } else {
            break;
        }

        i++;
    }

    if (!root || i >= argc) {
        fprintf(stderr, "usage: arch_exec --root DIR [--work DIR] [--preload SO] [--cpu N] [--env K=V] -- PROG [ARGS...]\n");
        return 2;
    }

    if (cpu >= 0) {
        cpu_set_t set;
        CPU_ZERO(&set);
        CPU_SET(cpu, &set);

        if (sched_setaffinity(0, sizeof set, &set) != 0) {
            die("sched_setaffinity");
        }
    }

    char root_real[PATH_MAX];
    char work_real[PATH_MAX];
    char preload_real[PATH_MAX];

    if (!realpath(root, root_real)) {
        die("realpath(root)");
    }

    if (work && !realpath(work, work_real)) {
        die("realpath(work)");
    }

    if (preload && !realpath(preload, preload_real)) {
        die("realpath(preload)");
    }

    uid_t uid = getuid();
    gid_t gid = getgid();

    if (unshare(CLONE_NEWUSER | CLONE_NEWNS) == 0) {
        char map[64];
        write_text("/proc/self/setgroups", "deny\n");
        snprintf(map, sizeof map, "0 %u 1\n", (unsigned)uid);

        if (write_text("/proc/self/uid_map", map) != 0) {
            die("uid_map");
        }

        snprintf(map, sizeof map, "0 %u 1\n", (unsigned)gid);

        if (write_text("/proc/self/gid_map", map) != 0) {
            die("gid_map");
        }

        mount(NULL, "/", NULL, MS_REC | MS_PRIVATE, NULL);

        char path[PATH_MAX];
        snprintf(path, sizeof path, "%s/tmp", root_real);

        if (mount("tmpfs", path, "tmpfs", 0, "mode=1777") != 0) {
            die("mount(tmpfs)");
        }

        snprintf(path, sizeof path, "%s/dev/null", root_real);
        bind_file("/dev/null", path);
        snprintf(path, sizeof path, "%s/dev/zero", root_real);
        bind_file("/dev/zero", path);
        snprintf(path, sizeof path, "%s/dev/urandom", root_real);
        bind_file("/dev/urandom", path);
        mount_cas_if_symlinked(root_real);

        if (work) {
            snprintf(path, sizeof path, "%s/work", root_real);

            if (mount(work_real, path, NULL, MS_BIND | MS_REC, NULL) != 0) {
                die("mount(work)");
            }
        }

        if (preload) {
            snprintf(path, sizeof path, "%s/tmp/preload.so", root_real);
            bind_file(preload_real, path);
            envs[nenvs++] = "LD_PRELOAD=/tmp/preload.so";
        }

        envs[nenvs++] = "TMPDIR=/tmp";
        envs[nenvs] = NULL;

        if (chroot(root_real) != 0) {
            die("chroot");
        }

        if (chdir(cwd) != 0) {
            die("chdir");
        }

        execve(argv[i], &argv[i], envs);
        die(argv[i]);
    }

    /* Fallback when unprivileged user namespaces are unavailable. */
    char ld_path[PATH_MAX];
    char lib_path[PATH_MAX];
    char preload_env[PATH_MAX + 32];
    snprintf(ld_path, sizeof ld_path, "%s/usr/lib/ld-linux-x86-64.so.2", root_real);
    snprintf(lib_path, sizeof lib_path, "%s/usr/lib", root_real);

    if (preload) {
        snprintf(preload_env, sizeof preload_env, "LD_PRELOAD=%s", preload_real);
        envs[nenvs++] = preload_env;
    }

    envs[nenvs] = NULL;
    int rem = argc - i;
    char **fb_argv = calloc((size_t)rem + 4, sizeof(char *));

    if (!fb_argv) {
        die("calloc");
    }

    fb_argv[0] = ld_path;
    fb_argv[1] = "--library-path";
    fb_argv[2] = lib_path;

    for (int k = 0; k < rem; k++) {
        fb_argv[3 + k] = translate_fallback(argv[i + k], root_real, work ? work_real : NULL);
    }

    fb_argv[3 + rem] = NULL;
    execve(ld_path, fb_argv, envs);
    die(ld_path);
}
