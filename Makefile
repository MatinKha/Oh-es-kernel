ARCH := x86_64
TARGET_TRIPLE := $(ARCH)-elf
CC := clang
AS := clang
LD := ld.lld

UEFI_INC := \
  -I./uefi

ASFLAGS := \
  --target=$(TARGET_TRIPLE) \
  -ffreestanding \
  -mno-red-zone \
  -c -O0 -g

CFLAGS := \
  -ffreestanding \
  -fno-stack-protector \
  -fno-pie \
  -nostdlib \
  -target $(TARGET_TRIPLE) \
  -mno-red-zone \
  $(UEFI_INC) -g


LDFLAGS := \
  -nostdlib \
  -T linker.ld \
  -z max-page-size=0x1000

TARGET_EXEC := final_program

BUILD_DIR := ./build
SRC_DIRS := ./boot

# Find all the C and C++ files we want to compile
# Note the single quotes around the * expressions. The shell will incorrectly expand these otherwise, but we want to send the * directly to the find command.
SRCS := $(shell find $(SRC_DIRS) -name '*.cpp' -or -name '*.c' -or -name '*.S')

# Prepends BUILD_DIR and appends .o to every src file
# As an example, ./your_dir/hello.cpp turns into ./build/./your_dir/hello.cpp.o
OBJS := $(SRCS:%=$(BUILD_DIR)/%.o)

# String substitution (suffix version without %).
# As an example, ./build/hello.cpp.o turns into ./build/hello.cpp.d
DEPS := $(OBJS:.o=.d)

# Every folder in ./src will need to be passed to GCC so that it can find header files
INC_DIRS := $(shell find $(SRC_DIRS) -type d)
# Add a prefix to INC_DIRS. So moduleA would become -ImoduleA. GCC understands this -I flag
INC_FLAGS := $(addprefix -I,$(INC_DIRS))

# The -MMD and -MP flags together generate Makefiles for us!
# These files will have .d instead of .o as the output.
CPPFLAGS := $(INC_FLAGS) -MMD -MP

# The final build step.
$(BUILD_DIR)/$(TARGET_EXEC): $(OBJS)
	$(LD) \
	$(LDFLAGS) \
		$(filter-out boot.S.o, $(OBJS)) \
		-o $@

# Build step for C source
$(BUILD_DIR)/%.c.o: %.c
	mkdir -p $(dir $@)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

# Build step for C++ source
$(BUILD_DIR)/%.cpp.o: %.cpp
	mkdir -p $(dir $@)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

# Build step for assembly source
$(BUILD_DIR)/%.S.o: %.S
	mkdir -p $(dir $@)
	$(AS) $(ASFLAGS) $(CPPFLAGS) -c $< -o $@

.PHONY: clean
clean:
	rm -r $(BUILD_DIR)

.PHONY: iso
iso:
	mkdir -p isodir/boot/grub
	cp build/final_program isodir/boot/kernel.bin
	cp grub.cfg isodir/boot/grub/grub.cfg
	grub-mkrescue -o kernel.iso isodir


.PHONY: debug
debug: %.o
	

# Include the .d makefiles. The - at the front suppresses the errors of missing
# Makefiles. Initially, all the .d files will be missing, and we don't want those
# errors to show up.
-include $(DEPS)
