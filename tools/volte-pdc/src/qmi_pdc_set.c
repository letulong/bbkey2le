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
static void putc1(char c) { sc6(64, 1, (long)&c, 1, 0, 0, 0); }
static void puts1(const char *s) { long n = 0; while (s[n]) n++; sc6(64, 1, (long)s, n, 0, 0, 0); }
static void puthex8(u8 v) {
    const char *h = "0123456789abcdef";
    char b[2] = {h[v >> 4], h[v & 15]};
    sc6(64, 1, (long)b, 2, 0, 0, 0);
}
static void putdec(long v) {
    char b[32]; int i = 0;
    if (v < 0) { putc1('-'); v = -v; }
    if (v == 0) { putc1('0'); return; }
    while (v > 0) { b[i++] = '0' + (v % 10); v /= 10; }
    while (i > 0) putc1(b[--i]);
}
static void dump(const char *tag, u8 *b, int n) {
    puts1(tag); puts1(" len="); putdec(n);
    if (n >= 7) {
        puts1(" cf="); puthex8(b[0]);
        u16 mid = b[3] | (b[4] << 8);
        puts1(" msg=0x"); puthex8(mid >> 8); puthex8(mid & 0xff);
    }
    puts1(" hex=");
    for (int i = 0; i < n; i++) { puthex8(b[i]); putc1(' '); }
    puts1("\n");
}

struct sockaddr_qrtr { u16 sq_family; u16 pad; u32 sq_node; u32 sq_port; };
struct timeval_l { long sec; long usec; };

static int qmi_send_and_recv(int fd, struct sockaddr_qrtr *dst, u16 txn, u16 msg_id, u8 *tlv, u16 tlv_len) {
    u8 tx[512];
    tx[0] = 0x00; tx[1] = txn & 0xff; tx[2] = txn >> 8;
    tx[3] = msg_id & 0xff; tx[4] = msg_id >> 8;
    tx[5] = tlv_len & 0xff; tx[6] = tlv_len >> 8;
    for (int i = 0; i < tlv_len; i++) tx[7 + i] = tlv[i];
    long r = sc6(206, fd, (long)tx, 7 + tlv_len, 0, (long)dst, sizeof(*dst));
    if (r < 0) { puts1("sendto err="); putdec(r); puts1("\n"); return -1; }
    u8 rx[1024];
    for (int k = 0; k < 5; k++) {
        struct sockaddr_qrtr src; u32 slen = sizeof(src);
        long n = sc6(207, fd, (long)rx, sizeof(rx), 0, (long)&src, (long)&slen);
        if (n <= 0) break;
        dump("RX", rx, (int)n);
        if (n >= 7 && rx[0] == 0x04 && (rx[3] | (rx[4] << 8)) == msg_id) break;
    }
    return 0;
}

void _start(void) {
    int fd = (int)sc6(198, 42, 2, 0, 0, 0, 0);
    struct timeval_l tv = {3, 0};
    sc6(208, fd, 1, 20, (long)&tv, sizeof(tv), 0);
    struct sockaddr_qrtr dst = {42, 0, 0, 38};

    // Digi_Commercial_Malaysia: b1d79cd2bfdbfb66f54b55316323d8d5b316fef7
    puts1("=== 1. SET_SELECTED_CONFIG (SW sub 0 -> Digi_Commercial_Malaysia) ===\n");
    u8 sel_req[] = {
        0x01, 0x19, 0x00,             // TLV 0x01 len=25
        0x01, 0x00, 0x00, 0x00,       // config_type = 1 (SW)
        0x14,                         // id_len = 20
        0xf2, 0x4e, 0x65, 0x4d, 0x65, 0xe9, 0x6c, 0xb3, 0xae, 0x0c,
        0x5f, 0x1e, 0xa9, 0xb1, 0xca, 0x9e, 0x1e, 0x9f, 0xda, 0xc9,
        0x10, 0x04, 0x00,             // TLV 0x10 len=4
        0x00, 0x00, 0x00, 0x00        // subscription_id = 0
    };
    qmi_send_and_recv(fd, &dst, 1, 0x0023, sel_req, sizeof(sel_req));

    puts1("=== 2. GET_SELECTED_CONFIG (SW sub 0) ===\n");
    u8 get_sel0[] = {
        0x01, 0x04, 0x00, 0x01, 0x00, 0x00, 0x00,
        0x10, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00
    };
    qmi_send_and_recv(fd, &dst, 2, 0x0022, get_sel0, sizeof(get_sel0));

    puts1("=== 3. ACTIVATE_CONFIG (SW sub 0) ===\n");
    u8 act_req[] = {
        0x01, 0x04, 0x00, 0x01, 0x00, 0x00, 0x00, // TLV 0x01: config_type = 1 (SW)
        0x10, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00  // TLV 0x10: subscription_id = 0
    };
    qmi_send_and_recv(fd, &dst, 3, 0x0027, act_req, sizeof(act_req));

    sc6(93, 0, 0, 0, 0, 0, 0);
}
