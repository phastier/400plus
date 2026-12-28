#!/bin/sh
# Check the actual flat file as well as the linked ARM executable.
set -eu
export LC_ALL=C
prefix=$1
elf=AUTOEXEC.arm.elf
bin=AUTOEXEC.BIN
fail() { echo "Image check failed: $*" >&2; exit 1; }

header=$("${prefix}readelf" -hA "$elf")
for pattern in 'Class:.*ELF32' 'Data:.*little endian' 'Machine:.*ARM' \
               'Entry point address:.*0x7e0000$' 'Tag_CPU_arch: v5TE$' 'soft-float ABI'; do
    echo "$header" | grep -q "$pattern" || fail "$pattern"
done
undefined=$("${prefix}nm" -u "$elf")
test -z "$undefined" || fail "$undefined"
symbols=$("${prefix}nm" "$elf")
symbol() {
    value=$(echo "$symbols" | awk -v name="$1" '$3 == name {print $1}')
    test -n "$value" || fail "missing $1"
    echo "0x$value"
}
# Absolute RAM and ROM bindings from the 20160404-10 assembly stubs.
# A matching address proves link consistency, not camera compatibility.
binding() {
    actual=$(symbol "$1")
    test "$((actual))" -eq "$(($2))" || fail "$1 at $actual, expected $2"
}
binding DPData 0x16b60
binding LensID 0x5884
binding VramInfo 0xf490
binding CreateTask 0xffb106cc
binding CreateMessageQueue 0xffb0d068
binding ReceiveMessageQueue 0xffb0d71c
binding TryPostMessageQueue 0xffb0e45c
binding FIO_OpenFile 0xffa9ea34
binding FIO_ReadFile 0xffa9ea6c
binding FIO_WriteFile 0xffa9ea84
binding FIO_CloseFile 0xffa9ea90
binding taskSpawn 0xffb3f718
binding msgQSend 0xffb41b4c
binding msgQReceive 0xffb41814
start=$(symbol _start)
main=$(symbol main)
bss=$(symbol __bss_start)
end=$(symbol __image_end)
perl -e '
    my ($start, $main, $bss, $end) = map { hex } @ARGV;
    my $image = do { local $/; <STDIN> };
    my $size = length $image;
    die "Invalid memory layout\n" unless $start == 0x7e0000 &&
        $start < $main && $main < $bss && $bss <= $end &&
        $end <= 0x800000 && $size == $end - $start;
    die "Expected ARM branch to main\n" unless
        unpack("V", $image) == (0xea000000 | (($main - $start - 8) >> 2));
    die "Nonzero BSS\n" if substr($image, $bss - $start) =~ /[^\0]/;
    printf "AUTOEXEC.BIN: %d bytes, %d bytes free, %d zero-initialized bytes\n",
        $size, 131072 - $size, $end - $bss;
' "$start" "$main" "$bss" "$end" < "$bin"
reference=$(mktemp "${TMPDIR:-/tmp}/400plus.XXXXXXXX")
trap 'rm -f "$reference"' EXIT
"${prefix}objcopy" -O binary "$elf" "$reference"
cmp -s "$reference" "$bin" || fail "BIN differs from ELF"
