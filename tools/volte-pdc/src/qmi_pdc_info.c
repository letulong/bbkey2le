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

struct sockaddr_qrtr { u16 sq_family; u16 pad; u32 sq_node; u32 sq_port; };
struct timeval_l { long sec; long usec; };

static int qmi_rpc_ind(int fd, struct sockaddr_qrtr *dst, u16 txn, u16 msg_id, u8 *tlv, u16 tlv_len, u8 *ind_out, int ind_cap) {
    u8 tx[512];
    tx[0] = 0x00; tx[1] = txn & 0xff; tx[2] = txn >> 8;
    tx[3] = msg_id & 0xff; tx[4] = msg_id >> 8;
    tx[5] = tlv_len & 0xff; tx[6] = tlv_len >> 8;
    for (int i = 0; i < tlv_len; i++) tx[7 + i] = tlv[i];
    if (sc6(206, fd, (long)tx, 7 + tlv_len, 0, (long)dst, sizeof(*dst)) < 0) return -1;
    u8 rx[2048];
    int ind_len = -1;
    for (int k = 0; k < 4; k++) {
        struct sockaddr_qrtr src; u32 slen = sizeof(src);
        long n = sc6(207, fd, (long)rx, sizeof(rx), 0, (long)&src, (long)&slen);
        if (n <= 0) break;
        if (n >= 7 && rx[0] == 0x04 && (rx[3] | (rx[4] << 8)) == msg_id) {
            ind_len = (int)n > ind_cap ? ind_cap : (int)n;
            for (int i = 0; i < ind_len; i++) ind_out[i] = rx[i];
            break;
        }
    }
    return ind_len;
}

static void parse_info_tlvs(u8 *pkt, int len) {
    int pos = 7;
    while (pos + 3 <= len) {
        u8 tag = pkt[pos];
        u16 tlen = pkt[pos + 1] | (pkt[pos + 2] << 8);
        pos += 3;
        if (pos + tlen > len) break;
        if (tag == 0x01 && tlen >= 2) {
            u16 err = pkt[pos] | (pkt[pos + 1] << 8);
            if (err) { puts1(" err="); putdec(err); }
        } else if (tag == 0x10 && tlen >= 4) {
            u32 ver = pkt[pos] | (pkt[pos+1]<<8) | (pkt[pos+2]<<16) | (pkt[pos+3]<<24);
            puts1(" qcver=0x"); puthex8(ver>>24); puthex8(ver>>16); puthex8(ver>>8); puthex8(ver);
        } else if (tag == 0x11 && tlen >= 4) {
            u32 ver = pkt[pos] | (pkt[pos+1]<<8) | (pkt[pos+2]<<16) | (pkt[pos+3]<<24);
            puts1(" oemver=0x"); puthex8(ver>>24); puthex8(ver>>16); puthex8(ver>>8); puthex8(ver);
        } else if (tag == 0x12) {
            puts1(" size="); putdec(pkt[pos] | (pkt[pos+1]<<8) | (pkt[pos+2]<<16) | (pkt[pos+3]<<24));
        } else if (tag == 0x13) {
            puts1(" desc=\"");
            for (int i = 0; i < tlen; i++) if (pkt[pos+i] >= 32 && pkt[pos+i] < 127) putc1((char)pkt[pos+i]);
            puts1("\"");
        } else {
            puts1(" t"); puthex8(tag); puts1("("); putdec(tlen); puts1(")");
        }
        pos += tlen;
    }
}

void _start(void) {
    int fd = (int)sc6(198, 42, 2, 0, 0, 0, 0);
    if (fd < 0) sc6(93, 1, 0, 0, 0, 0, 0);
    struct timeval_l tv = {1, 0};
    sc6(208, fd, 1, 20, (long)&tv, sizeof(tv), 0);
    struct sockaddr_qrtr dst = {42, 0, 0, 38};

    u8 ind[2048];
    int ilen = qmi_rpc_ind(fd, &dst, 1, 0x0024, 0, 0, ind, sizeof(ind));
    if (ilen < 7) { puts1("list failed\n"); sc6(93, 1, 0, 0, 0, 0, 0); }

    // Find TLV 0x11 in list_configs ind
    int pos = 7;
    u16 txn = 2;
    while (pos + 3 <= ilen) {
        u8 tag = ind[pos]; u16 tlen = ind[pos+1] | (ind[pos+2]<<8); pos += 3;
        if (tag == 0x11 && tlen >= 1) {
            int cnt = ind[pos];
            puts1("Total stored configs: "); putdec(cnt); puts1("\n");
            int p = pos + 1;
            for (int i = 0; i < cnt && p + 5 <= pos + tlen; i++) {
                u32 ctype = ind[p] | (ind[p+1]<<8) | (ind[p+2]<<16) | (ind[p+3]<<24);
                u8 idlen = ind[p + 4]; p += 5;
                if (p + idlen > pos + tlen) break;
                puts1("["); putdec(i); puts1("] type="); putdec(ctype); puts1(" id=");
                for (int j = 0; j < idlen; j++) puthex8(ind[p + j]);

                // Query GET_CONFIG_INFO (0x0028)
                u8 req[160];
                // TLV 0x01: config_type(4B) + idlen(1B) + id(idlen B)
                req[0] = 0x01;
                u16 vlen = 5 + idlen;
                req[1] = vlen & 0xff; req[2] = vlen >> 8;
                req[3] = ctype & 0xff; req[4] = (ctype>>8)&0xff; req[5] = (ctype>>16)&0xff; req[6] = (ctype>>24)&0xff;
                req[7] = idlen;
                for (int j = 0; j < idlen; j++) req[8 + j] = ind[p + j];

                u8 info[1024];
                int infolen = qmi_rpc_ind(fd, &dst, txn++, 0x0028, req, 3 + vlen, info, sizeof(info));
                if (infolen >= 7) parse_info_tlvs(info, infolen);
                puts1("\n");
                p += idlen;
            }
        }
        pos += tlen;
    }
    sc6(93, 0, 0, 0, 0, 0, 0);
}
