#ifndef FTLC_SOCKET_H
#define FTLC_SOCKET_H
#define HAVE_GETADDRINFO 1
#define HAVE_GETNAMEINFO 1
#define HAVE_TYPE_SOCKLEN_T 1
#define HAVE_TYPE_STRUCT_SOCKADDR_STORAGE 1
#define HAVE_TYPE_STRUCT_ADDRINFO 1
#define HAVE_SYS_UN_H 1
#define HAVE_TYPE_STRUCT_SOCKADDR_UN 1
#define HAVE_ARPA_INET_H 1
#define HAVE_INET_NTOP 1
#define HAVE_INET_PTON 1
#define HAVE_SOCKETPAIR 1
#define HAVE_GETHOSTNAME 1
#define ENABLE_IPV6 1
#define INET6 1
#define HAVE_NETINET_TCP_H 1
#define HAVE_TYPE_STRUCT_IP_MREQ 1
#define HAVE_TYPE_STRUCT_IPV6_MREQ 1
#define EAI_SYSTEM (-11)
#include <netdb.h>
#include <netinet/in.h>
struct sockaddr_ll { unsigned short sll_family, sll_protocol; int sll_ifindex; unsigned short sll_hatype; unsigned char sll_pkttype, sll_halen, sll_addr[8]; };
#define PACKET_HOST 0
#define PACKET_BROADCAST 1
#define PACKET_MULTICAST 2
#define PACKET_OTHERHOST 3
#define PACKET_OUTGOING 4
#ifndef IFNAMSIZ
#define IFNAMSIZ 16
#endif
#define IN6_IS_ADDR_V4COMPAT(a) (!memcmp((a)->s6_addr, (unsigned char[12]){0}, 12) && ((a)->s6_addr[12] || (a)->s6_addr[13] || (a)->s6_addr[14] || (a)->s6_addr[15] > 1))
#define FTLC_MC(a,n) ((a)->s6_addr[0] == 255 && ((a)->s6_addr[1] & 15) == (n))
#define IN6_IS_ADDR_MC_NODELOCAL(a) FTLC_MC(a,1)
#define IN6_IS_ADDR_MC_LINKLOCAL(a) FTLC_MC(a,2)
#define IN6_IS_ADDR_MC_SITELOCAL(a) FTLC_MC(a,5)
#define IN6_IS_ADDR_MC_ORGLOCAL(a) FTLC_MC(a,8)
#define IN6_IS_ADDR_MC_GLOBAL(a) FTLC_MC(a,14)
/* Reverse FTLC's built-in service table using the same protocol checks. */
static inline struct servent *getservbyport(int port, const char *proto) {
    static const char *names[] = {"ftp","ssh","telnet","smtp","domain","http","pop3","https"};
    for (unsigned i = 0; i < sizeof(names)/sizeof(*names); ++i) {
        struct servent *s = getservbyname(names[i], proto);
        if (s && s->s_port == port) return s;
    }
    return 0;
}
#endif
