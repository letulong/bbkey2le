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
static void puthex8(u8 v) { const char *h = "0123456789abcdef"; char b[2] = {h[v>>4], h[v&15]}; sc6(64, 1, (long)b, 2, 0, 0, 0); }
static void putdec(long v) { char b[32]; int i = 0; if (v<0){putc1('-');v=-v;} if(!v){putc1('0');return;} while(v>0){b[i++]='0'+(v%10);v/=10;} while(i>0)putc1(b[--i]); }

struct sockaddr_qrtr { u16 sq_family; u16 pad; u32 sq_node; u32 sq_port; };
struct timeval_l { long sec; long usec; };

static void send_recv(int fd, struct sockaddr_qrtr *dst, u16 txn, u16 msg_id, u8 *tlv, u16 tlv_len) {
    u8 tx[256];
    tx[0] = 0x00; tx[1] = txn & 0xff; tx[2] = txn >> 8;
    tx[3] = msg_id & 0xff; tx[4] = msg_id >> 8;
    tx[5] = tlv_len & 0xff; tx[6] = tlv_len >> 8;
    for (int i = 0; i < tlv_len; i++) tx[7+i] = tlv[i];
    sc6(206, fd, (long)tx, 7 + tlv_len, 0, (long)dst, sizeof(*dst));
    u8 rx[512];
    for (int k = 0; k < 4; k++) {
        struct sockaddr_qrtr src; u32 slen = sizeof(src);
        long n = sc6(207, fd, (long)rx, sizeof(rx), 0, (long)&src, (long)&slen);
        if (n <= 0) break;
        puts1("RX cf="); puthex8(rx[0]); puts1(" msg=0x"); puthex8(rx[4]); puthex8(rx[3]); puts1(" hex=");
        for (int i = 0; i < n; i++) { puthex8(rx[i]); putc1(' '); }
        puts1("\n");
        if (n >= 7 && rx[0] == 0x04 && (rx[3]|(rx[4]<<8)) == msg_id) break;
    }
}

__asm__(".global _start\n_start:\n mov x0, sp\n b _main_sp\n");
void _main_sp(long *sp) {
    u32 port = 38;
    if (sp[0] >= 2) {
        u32 p = 0; for (const char *s = ((char**)(sp+1))[1]; *s>='0'&&*s<='9'; s++) p = p*10 + (u32)(*s-'0');
        if (p > 0) port = p;
    }
    int fd = (int)sc6(198, 42, 2, 0, 0, 0, 0);
    struct timeval_l tv = {1, 500000};
    sc6(208, fd, 1, 20, (long)&tv, sizeof(tv), 0);
    struct sockaddr_qrtr dst = {42, 0, 0, port};

    puts1("=== GET_FEATURE (0x002F) slot 0 ===\n");
    u8 gf[] = { 0x01, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00 };
    send_recv(fd, &dst, 1, 0x002F, gf, sizeof(gf));

    puts1("=== SET_FEATURE (0x002E) slot 0 selection_mode=0 ===\n");
    u8 sf[] = {
        0x01, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, // slot_id = 0
        0x10, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, // selection_mode = 0 (DISABLED)
        0x11, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00  // carrier = 0 (GENERIC)
    };
    send_recv(fd, &dst, 2, 0x002E, sf, sizeof(sf));

    puts1("=== GET_FEATURE (0x002F) slot 0 after ===\n");
    send_recv(fd, &dst, 3, 0x002F, gf, sizeof(gf));
    sc6(93, 0, 0, 0, 0, 0, 0);
}
