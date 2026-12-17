typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

static inline long sc6(long n, long a0, long a1, long a2, long a3, long a4, long a5) {
    register long x8 __asm__("x8") = n;
    register long x0 __asm__("x0") = a0;
    register long x1 __asm__("x1") = a1;
    register long x2 __asm__("x2") = a2;
    register long x3 __asm__("x3") = a3;
    register long x4 __asm__("x4") = a4;
    register long x5 __asm__("x5") = a5;
    __asm__ volatile("svc #0" : "+r"(x0) : "r"(x8),"r"(x1),"r"(x2),"r"(x3),"r"(x4),"r"(x5) : "memory");
    return x0;
}

static void puts1(const char *s) {
    long n = 0;
    while (s[n]) n++;
    sc6(64, 1, (long)s, n, 0, 0, 0);
}

struct sockaddr_qrtr { u16 sq_family; u16 pad; u32 sq_node; u32 sq_port; };
struct timeval_l { long sec; long usec; };
struct timespec_l { long sec; long nsec; };
struct qrtr_ctrl_pkt { u32 cmd; u32 service; u32 instance; u32 node; u32 port; };

static void sleep_ms(long ms) {
    struct timespec_l ts = { ms / 1000, (ms % 1000) * 1000000L };
    sc6(101, (long)&ts, 0, 0, 0, 0, 0);
}

static int lookup_qrtr(u32 *out_pdc_port, int *out_has_ims) {
    *out_pdc_port = 0;
    *out_has_ims = 0;
    int fd = (int)sc6(198, 42, 2, 0, 0, 0, 0);
    if (fd < 0) return -1;

    struct timeval_l tv = {1, 0};
    sc6(208, fd, 1, 20, (long)&tv, sizeof(tv), 0);

    struct sockaddr_qrtr addr = {0, 0, 0, 0};
    u32 alen = sizeof(addr);
    if (sc6(204, fd, (long)&addr, (long)&alen, 0, 0, 0) < 0 || addr.sq_family != 42) {
        sc6(57, fd, 0, 0, 0, 0, 0);
        return -1;
    }
    addr.sq_port = 0xfffffffeU; // QRTR_PORT_CTRL

    struct qrtr_ctrl_pkt pkt = {10U, 0U, 0U, 0U, 0U}; // QRTR_TYPE_NEW_LOOKUP
    if (sc6(206, fd, (long)&pkt, sizeof(pkt), 0, (long)&addr, sizeof(addr)) < 0) {
        sc6(57, fd, 0, 0, 0, 0, 0);
        return -1;
    }

    for (int i = 0; i < 256; i++) {
        struct qrtr_ctrl_pkt rx = {0, 0, 0, 0, 0};
        long n = sc6(207, fd, (long)&rx, sizeof(rx), 0, 0, 0);
        if (n < (long)sizeof(rx)) break;
        if (rx.cmd != 4U) continue; // QRTR_TYPE_NEW_SERVER
        if ((rx.service | rx.instance | rx.node | rx.port) == 0U) break;
        if (rx.node == 0U && rx.service == 36U) *out_pdc_port = rx.port;
        if (rx.node == 0U && rx.service == 18U) *out_has_ims = 1;
    }
    sc6(57, fd, 0, 0, 0, 0, 0);
    return 0;
}

static int qmi_send_wait_ind(int fd, struct sockaddr_qrtr *dst, u16 txn, u16 msg_id, const u8 *tlv, u16 tlv_len, int allow_no_effect) {
    u8 tx[512];
    tx[0] = 0x00;
    tx[1] = (u8)(txn & 0xff);
    tx[2] = (u8)(txn >> 8);
    tx[3] = (u8)(msg_id & 0xff);
    tx[4] = (u8)(msg_id >> 8);
    tx[5] = (u8)(tlv_len & 0xff);
    tx[6] = (u8)(tlv_len >> 8);
    for (int i = 0; i < tlv_len; i++) tx[7 + i] = tlv[i];
    if (sc6(206, fd, (long)tx, 7 + tlv_len, 0, (long)dst, sizeof(*dst)) < 0) return -1;

    u8 rx[1024];
    for (int k = 0; k < 6; k++) {
        struct sockaddr_qrtr src;
        u32 slen = sizeof(src);
        long n = sc6(207, fd, (long)rx, sizeof(rx), 0, (long)&src, (long)&slen);
        if (n <= 0) break;
        if (n >= 14 && rx[0] == 0x02 && (rx[3] | (rx[4] << 8)) == msg_id) {
            if (rx[7] == 0x02 && rx[8] == 0x04 && rx[9] == 0x00) {
                u16 res = (u16)(rx[10] | (rx[11] << 8));
                u16 err = (u16)(rx[12] | (rx[13] << 8));
                if (res != 0) {
                    if (allow_no_effect && err == 0x001a) return 0; // QMI_ERR_NO_EFFECT
                    return -3;
                }
            }
        }
        if (n >= 12 && rx[0] == 0x04 && (rx[3] | (rx[4] << 8)) == msg_id) {
            return (rx[10] == 0 && rx[11] == 0) ? 0 : -2;
        }
    }
    return -1;
}

__asm__(
".global _start\n"
"_start:\n"
"  mov x0, sp\n"
"  b _main_sp\n"
);

static const u8 CMCC_HK_SEL[] = {
    0x01, 0x19, 0x00,
    0x01, 0x00, 0x00, 0x00,
    0x14,
    0xf2, 0x4e, 0x65, 0x4d, 0x65, 0xe9, 0x6c, 0xb3, 0xae, 0x0c,
    0x5f, 0x1e, 0xa9, 0xb1, 0xca, 0x9e, 0x1e, 0x9f, 0xda, 0xc9,
    0x10, 0x04, 0x00,
    0x00, 0x00, 0x00, 0x00
};

static const u8 CMCC_HK_ACT[] = {
    0x01, 0x04, 0x00, 0x01, 0x00, 0x00, 0x00,
    0x10, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00
};

void _main_sp(long *sp) {
    long argc = sp[0];
    char **argv = (char **)(sp + 1);
    u32 forced_port = 0;
    if (argc >= 2 && argv[1]) {
        u32 p = 0;
        for (const char *s = argv[1]; *s >= '0' && *s <= '9'; s++) p = p * 10 + (u32)(*s - '0');
        forced_port = p;
    }

    u32 pdc_port = forced_port;
    int has_ims = 0;
    if (pdc_port == 0) {
        for (int i = 0; i < 90; i++) {
            lookup_qrtr(&pdc_port, &has_ims);
            if (pdc_port != 0) break;
            sleep_ms(500);
        }
        if (pdc_port == 0) {
            puts1("PDC TIMEOUT\n");
            sc6(93, 1, 0, 0, 0, 0, 0);
        }
        if (has_ims) {
            puts1("IMS ALREADY UP\n");
            sc6(93, 0, 0, 0, 0, 0, 0);
        }
        sleep_ms(6000);
        lookup_qrtr(&pdc_port, &has_ims);
        if (has_ims) {
            puts1("IMS ALREADY UP\n");
            sc6(93, 0, 0, 0, 0, 0, 0);
        }
    }

    if (pdc_port == 0) {
        puts1("PDC PORT 0\n");
        sc6(93, 1, 0, 0, 0, 0, 0);
    }

    for (int attempt = 0; attempt < 3; attempt++) {
        int fd = (int)sc6(198, 42, 2, 0, 0, 0, 0);
        if (fd < 0) sc6(93, 1, 0, 0, 0, 0, 0);
        struct timeval_l tv = {3, 0};
        sc6(208, fd, 1, 20, (long)&tv, sizeof(tv), 0);
        struct sockaddr_qrtr dst = {42, 0, 0, pdc_port};

        int r1 = qmi_send_wait_ind(fd, &dst, (u16)(1 + attempt * 2), 0x0023, CMCC_HK_SEL, sizeof(CMCC_HK_SEL), 1);
        int r2 = -1;
        if (r1 == 0) {
            r2 = qmi_send_wait_ind(fd, &dst, (u16)(2 + attempt * 2), 0x0027, CMCC_HK_ACT, sizeof(CMCC_HK_ACT), 1);
        }
        sc6(57, fd, 0, 0, 0, 0, 0);
        if (r1 == 0 && r2 == 0) {
            puts1("PDC CMCC_HK OK\n");
            sc6(93, 0, 0, 0, 0, 0, 0);
        }
        sleep_ms(2000);
        if (forced_port == 0) lookup_qrtr(&pdc_port, &has_ims);
    }
    puts1("PDC FAIL\n");
    sc6(93, 1, 0, 0, 0, 0, 0);
}
