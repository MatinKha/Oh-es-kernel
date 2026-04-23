
#include "multiboot.h"
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <sys/types.h>
#if defined(__linux__)
#error "Linux is defined"
#endif

#if !defined(__x86_64__)
#error "needs x64"
#endif
/*  The number of columns. */
#define COLUMNS 80
/*  The number of lines. */
#define LINES 24
/*  The attribute of an character. */
#define ATTRIBUTE 7
/*  The video memory address. */
#define VIDEO 0xB8000

/*  Save the X position. */
static int xpos;
/*  Save the Y position. */
static int ypos;

/*  Point to the video memory. */
static volatile unsigned char *video;

struct framebuffer_multiboot_info {};

void kernel_main(u_int64_t magic, u_int64_t addr) {
  // cls();
  // printf("asdfasdfasd");
  struct multiboot_tag *tag;
  unsigned size;
  for (;;) {
    __asm__("hlt");
  }
  for (tag = (struct multiboot_tag *)(addr + 8);
       tag->type != MULTIBOOT_TAG_TYPE_END;
       tag = (struct multiboot_tag *)((multiboot_uint8_t *)tag +
                                      ((tag->size + 7) & ~7))) {
  }
}

