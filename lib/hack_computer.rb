# frozen_string_literal: true

# Nand2Tetris Projects 4-5 — Assembly Programs + CPU/Computer.
#
# Project 4: Write Hack assembly programs (as Ruby methods that generate instruction arrays).
# Project 5: Build a CPU and Computer simulator that executes Hack machine code.
#
# The Hack computer has:
#   - 15-bit address space (32K words of RAM, 32K ROM)
#   - 16-bit data words
#   - A-register (address), D-register (data), M (RAM[A])
#   - Program Counter (PC)
#
# Instruction formats:
#   A-instruction: 0vvvvvvvvvvvvvvv  (15-bit value loaded into A)
#   C-instruction: 111accccccdddjjj
#     a: 0 = use A, 1 = use M
#     comp (7 bits): what to compute
#     dest (3 bits): where to store result (A, D, M or combinations)
#     jump (3 bits): when to jump (JGT, JEQ, JLT, etc.)
#
# Hint: Implement in order:
#   decode_a_instruction → decode_c_instruction → alu_compute
#   → execute_instruction → run → mult_program → fill_program
#
# All instructions are 16-bit integers (0..65535).

class HackComputer
  SCREEN_BASE = 16384  # Screen memory map starts here
  KBD_ADDR    = 24576  # Keyboard memory map

  # ══════════════════════════════════════════════
  # PROJECT 4: Assembly Programs
  # ══════════════════════════════════════════════
  #
  # Each method returns an Array of 16-bit integers (machine code).
  # These represent assembled Hack programs.

  # Multiply R0 * R1, store result in R2.
  # Assumes R0 >= 0 and R1 >= 0.
  # Sets R2 = 0 at start, then adds R0 to R2 exactly R1 times.
  # Ends with infinite loop.
  #
  # Equivalent assembly:
  #   @R2     // R2 = 0
  #   M=0
  #   @i      // i = 0 (loop counter, stored in R3)
  #   M=0
  #   (LOOP)
  #   @i      // if i >= R1, goto END
  #   D=M
  #   @R1
  #   D=D-M
  #   @END
  #   D;JGE
  #   @R0     // R2 = R2 + R0
  #   D=M
  #   @R2
  #   M=D+M
  #   @i      // i = i + 1
  #   M=M+1
  #   @LOOP   // goto LOOP
  #   0;JMP
  #   (END)
  #   @END    // infinite loop
  #   0;JMP
  #
  # @return [Array<Integer>] machine code instructions
  def mult_program
    raise NotImplementedError, "Implement mult_program"
  end

  # Absolute value: R1 = |R0|.
  # If R0 >= 0, R1 = R0. If R0 < 0, R1 = -R0.
  # Ends with infinite loop.
  #
  # @return [Array<Integer>] machine code instructions
  def abs_program
    raise NotImplementedError, "Implement abs_program"
  end

  # Max of R0 and R1, stored in R2.
  # Ends with infinite loop.
  #
  # @return [Array<Integer>] machine code instructions
  def max_program
    raise NotImplementedError, "Implement max_program"
  end

  # ══════════════════════════════════════════════
  # PROJECT 5: CPU and Computer
  # ══════════════════════════════════════════════

  # Decode an A-instruction (bit 15 = 0).
  # Returns the 15-bit value.
  #
  # @param instruction [Integer] 16-bit A-instruction
  # @return [Integer] value (0..32767)
  def decode_a_instruction(instruction)
    raise NotImplementedError, "Implement decode_a_instruction"
  end

  # Decode a C-instruction (bits 15-13 = 111).
  # Returns a hash with the decoded fields.
  #
  # @param instruction [Integer] 16-bit C-instruction
  # @return [Hash] { comp:, dest:, jump: }
  #   comp: 7-bit computation field (bits 12-6)
  #   dest: 3-bit destination field (bits 5-3)
  #   jump: 3-bit jump field (bits 2-0)
  def decode_c_instruction(instruction)
    raise NotImplementedError, "Implement decode_c_instruction"
  end

  # Compute the ALU output for a C-instruction's comp field.
  #
  # @param comp [Integer] 7-bit comp field (a + 6 cccccc bits)
  # @param a_reg [Integer] current A register value
  # @param d_reg [Integer] current D register value
  # @param m_val [Integer] current RAM[A] value
  # @return [Integer] 16-bit signed result (-32768..32767)
  #
  # Comp field mappings (a=0 uses A, a=1 uses M):
  #   0_101010 → 0        0_111111 → 1        0_111010 → -1
  #   0_001100 → D        0_110000 → A/M      0_001101 → !D
  #   0_110001 → !A/M     0_001111 → -D       0_110011 → -A/M
  #   0_011111 → D+1      0_110111 → A/M+1    0_001110 → D-1
  #   0_110010 → A/M-1    0_000010 → D+A/M    0_010011 → D-A/M
  #   0_000111 → A/M-D    0_000000 → D&A/M    0_010101 → D|A/M
  def alu_compute(comp, a_reg, d_reg, m_val)
    raise NotImplementedError, "Implement alu_compute"
  end

  # Execute a single instruction. Mutates the computer state.
  #
  # @param state [Hash] { a_reg:, d_reg:, pc:, ram: }
  #   a_reg: A register (Integer)
  #   d_reg: D register (Integer)
  #   pc: program counter (Integer)
  #   ram: Array of 32768 integers (the RAM)
  # @param instruction [Integer] 16-bit instruction
  # @return [Hash] updated state (same hash, mutated)
  #
  # For A-instructions: load value into A, increment PC.
  # For C-instructions: compute, store to dest, handle jump.
  #   Dest bits: d1=A, d2=D, d3=M (bit 5, 4, 3)
  #   Jump: 000=no, 001=JGT, 010=JEQ, 011=JGE,
  #         100=JLT, 101=JNE, 110=JLE, 111=JMP
  def execute_instruction(state, instruction)
    raise NotImplementedError, "Implement execute_instruction"
  end

  # Run a program on the Hack computer.
  #
  # @param rom [Array<Integer>] program (array of 16-bit instructions)
  # @param ram_init [Hash] initial RAM values { address => value }
  # @param max_cycles [Integer] maximum clock cycles before halting
  # @return [Hash] { ram:, a_reg:, d_reg:, pc:, cycles: }
  #
  # Stops when: PC goes out of ROM bounds, or max_cycles reached,
  # or an infinite loop is detected (same PC visited twice in a row
  # with no state change).
  def run(rom, ram_init: {}, max_cycles: 10_000)
    raise NotImplementedError, "Implement run"
  end
end
