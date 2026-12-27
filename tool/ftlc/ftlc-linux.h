#ifndef FTLC_RUBY_LINUX_H
#define FTLC_RUBY_LINUX_H
/* Use consistent C17 bool tokens and file-scope tags across translation units. */
#include <stdbool.h>
struct rb_thread_struct;
struct rb_vm_struct;
struct rb_ractor_struct;
struct rb_gc_mark_ctx;
struct gc_mark_func_data_struct;

/* Linux x86-64 definitions missing from FTLC 0.4.28's built-in headers. */
#define NGROUPS_MAX 65536
#define POLLRDNORM 0x040
#define POLLRDBAND 0x080
#define POLLWRNORM 0x100
#define POLLWRBAND 0x200
#define REG_RSP 15
#define REG_RBP 10
struct f_owner_ex { int type; int pid; };

/* FTLC reports this Prism builtin as available but cannot lower it. */
#define __builtin_stack_address() __builtin_frame_address(0)
#endif
