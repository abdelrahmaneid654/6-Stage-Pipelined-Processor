"""Assemble the course ISA into ModelSim HEX and Quartus MIF."""

import argparse
from pathlib import Path
import re

DEPTH = 4096

OPCODE_SOURCE = Path(__file__).resolve().parent / "rtl" / "pkg_cpu.vhd"

REGISTER = re.compile(r"R([0-7])", re.IGNORECASE)

ADDRESS_OPERAND = re.compile(
    r"(.+)\(\s*(R[0-7])\s*\)",
    re.IGNORECASE
)

HEX_NUMBER = re.compile(r"[+-]?[0-9A-F]+", re.IGNORECASE)

NO_OPERANDS = {"NOP", "HLT", "SETC", "RET", "RTI"}
DEST_ONLY = {"NOT", "INC", "IN", "POP"}
SOURCE_ONLY = {"OUT", "PUSH"}
THREE_REGS = {"ADD", "SUB", "AND"}
TARGET_ONLY = {"JZ", "JN", "JC", "JMP", "CALL"}


def value_of(token):
    token = token.strip().upper()

    if not HEX_NUMBER.fullmatch(token):
        raise ValueError(
            f"invalid hexadecimal value: {token!r}"
        )

    return int(token, 16)


def bits(value, width, minimum=0):
    if not minimum <= value < 2**width:
        raise ValueError(
            f"{value:X} does not fit the {width}-bit field"
        )

    return value & (2**width - 1)


def register(token):
    match = REGISTER.fullmatch(token)

    if match is None:
        raise ValueError(
            f"expected R0 through R7, got {token!r}"
        )

    return int(match[1])


def encode(mnemonic, args, opcodes):

    dst = src1 = src2 = index = 0
    immediate = None

    if mnemonic == ".WORD":
        (word,) = args

        return [
            bits(value_of(word), 32, -(2**31))
        ]

    if mnemonic in NO_OPERANDS:

        if args:
            raise ValueError("unexpected operands")

    elif mnemonic in DEST_ONLY or mnemonic in SOURCE_ONLY:

        (dest,) = args

        dst = register(dest)

        if mnemonic in {"INC", "NOT"}:
            src1 = dst

    elif mnemonic in {"MOV", "SWAP"}:

        dest, source = args

        dst = register(dest)
        src1 = register(source)

    elif mnemonic == "CMP":

        src1, src2 = map(register, args)

    elif mnemonic in THREE_REGS:

        dst, src1, src2 = map(register, args)

    elif mnemonic in TARGET_ONLY:

        (immediate,) = args

    elif mnemonic in {"LDM", "SHL", "SHR"}:

        dest, immediate = args

        dst = register(dest)

        if mnemonic in {"SHL", "SHR"}:
            src1 = dst

    elif mnemonic == "IADD":

        dest, source, immediate = args

        dst = register(dest)
        src1 = register(source)

    elif mnemonic in {"LDD", "STD"}:

        reg, address = args

        match = ADDRESS_OPERAND.fullmatch(address)

        if match is None:
            raise ValueError("expected offset(Rsrc)")

        immediate, base = match.groups()

        if mnemonic == "LDD":

            dst = register(reg)
            src2 = register(base)

        else:

            src1 = register(reg)
            src2 = register(base)

    elif mnemonic == "INT":

        (vector,) = args

        index = bits(value_of(vector), 1)

    else:

        raise ValueError(
            f"unknown instruction {mnemonic!r}"
        )

    words = [
        opcodes[mnemonic] << 26
        | dst << 23
        | src1 << 20
        | src2 << 17
        | index << 16
    ]

    if immediate is not None:

        words.append(
            bits(
                value_of(immediate),
                16,
                -(2**15)
            )
        )

    return words


def assemble(source):

    opcodes = {
        name.upper(): int(code, 2)
        for name, code in re.findall(
            r'constant\s+OP_(\w+)\s*:[^;]+:=\s*"([01]{6})"',
            OPCODE_SOURCE.read_text(encoding="utf-8"),
            re.IGNORECASE
        )
    }

    image = {}
    address = 0

    for line_number, line in enumerate(
        source.splitlines(), 1
    ):

        # Remove comments.
        line = re.split(
            r";|#|//",
            line,
            maxsplit=1
        )[0].strip()

        # Ignore empty lines.
        if not line:
            continue

        try:

            parts = line.split(maxsplit=1)

            mnemonic = parts[0].upper()

            args = (
                [arg.strip() for arg in parts[1].split(",")]
                if len(parts) > 1
                else []
            )

            if any(not arg for arg in args):
                raise ValueError("empty operand")

            # Support raw hexadecimal words without .WORD.
            # Example: 200, FFFC, ABCD.
            if (
                not args
                and mnemonic not in opcodes
                and HEX_NUMBER.fullmatch(mnemonic)
            ):

                args = [mnemonic]
                mnemonic = ".WORD"

            # Change the current memory address.
            if mnemonic == ".ORG":

                (origin,) = args

                address = bits(
                    value_of(origin),
                    12
                )

                continue

            # Encode instruction or raw memory word.
            words = encode(
                mnemonic,
                args,
                opcodes
            )

            # Check RAM capacity.
            if address + len(words) > DEPTH:

                raise ValueError(
                    "instruction exceeds RAM depth"
                )

            # Store encoded words in memory.
            for location, word in enumerate(
                words,
                address
            ):

                if location in image:

                    raise ValueError(
                        f"overlapping word at address {location:03X}"
                    )

                image[location] = word

            address += len(words)

        except (ValueError, KeyError) as error:

            raise ValueError(
                f"line {line_number}: {error}"
            ) from None

    return image


def write_mem(path, image):

    path.write_text(

        "".join(
            f"{image.get(address, 0):08X}\n"
            for address in range(
                max(image, default=0) + 1
            )
        ),

        encoding="ascii"
    )


def write_mif(path, image):

    header = (
        "WIDTH=32;\n"
        "DEPTH=4096;\n"
        "ADDRESS_RADIX=HEX;\n"
        "DATA_RADIX=HEX;\n"
        "CONTENT BEGIN\n"
    )

    words = "".join(

        f"    {address:03X} : "
        f"{image.get(address, 0):08X};\n"

        for address in range(DEPTH)
    )

    path.write_text(
        header + words + "END;\n",
        encoding="ascii"
    )


def main():

    parser = argparse.ArgumentParser(
        description=__doc__
    )

    parser.add_argument(
        "assembly",
        type=Path
    )

    parser.add_argument(
        "--mem",
        type=Path,
        help="ModelSim hexadecimal image"
    )

    parser.add_argument(
        "--mif",
        type=Path,
        help="Quartus initialization image"
    )

    args = parser.parse_args()

    if args.mem is None and args.mif is None:

        parser.error(
            "give --mem, --mif, or both"
        )

    try:

        image = assemble(
            args.assembly.read_text(
                encoding="utf-8-sig"
            )
        )

        if args.mem is not None:

            write_mem(args.mem, image)

            print(f"MEM file created: {args.mem}")

        if args.mif is not None:

            write_mif(args.mif, image)

            print(f"MIF file created: {args.mif}")

    except (OSError, ValueError) as error:

        parser.exit(
            1,
            f"{args.assembly}: {error}\n"
        )


if __name__ == "__main__":
    main()