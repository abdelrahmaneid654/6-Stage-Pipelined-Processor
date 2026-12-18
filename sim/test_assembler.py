import unittest

from assembler import assemble


class NumericAssemblerTests(unittest.TestCase):
    def test_numeric_branch_and_call_addresses(self):
        for mnemonic, opcode in (("JZ", 48), ("JN", 49), ("JC", 50), ("JMP", 51), ("CALL", 52)):
            with self.subTest(mnemonic=mnemonic):
                self.assertEqual(
                    assemble(f"{mnemonic} 0x123"),
                    {0: opcode << 26, 1: 0x123},
                )

    def test_origins_vectors_and_two_word_instructions(self):
        image = assemble(
            """.org 0
            .word 00016 ; reset vector: address sixteen
            .org 010h
            LDD R2, -1(R3) # signed offset
            HLT // last instruction
            .org 1
            .word 0x00010010
            """
        )
        self.assertEqual(
            image,
            {0: 16, 1: 0x00010010, 16: 0x8D060000, 17: 0xFFFF, 18: 0x04000000},
        )

    def test_rejects_symbolic_input(self):
        for source in ("start:", "start: NOP", "JMP start", "CALL start", ".org start",
                       ".word start", "LDM R1, start", "LDD R1, start(R2)"):
            with self.subTest(source=source), self.assertRaisesRegex(ValueError, r"line 1:"):
                assemble(source)

    def test_rejects_overlapping_and_out_of_range_words(self):
        with self.assertRaisesRegex(ValueError, "line 3: overlapping word"):
            assemble("NOP\n.org 0\nHLT")
        with self.assertRaisesRegex(ValueError, "line 2: instruction exceeds RAM depth"):
            assemble(".org 4095\nCALL 0")


if __name__ == "__main__":
    unittest.main()
