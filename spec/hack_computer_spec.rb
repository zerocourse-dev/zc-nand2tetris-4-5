# frozen_string_literal: true

RSpec.describe HackComputer do
  subject(:computer) { described_class.new }

  # Helper to build a C-instruction from fields
  # dest: "A"=4, "D"=2, "M"=1, "AD"=6, "AM"=5, "DM"=3, "ADM"=7
  # jump: "JGT"=1, "JEQ"=2, "JGE"=3, "JLT"=4, "JNE"=5, "JLE"=6, "JMP"=7
  def c_inst(comp:, dest: 0, jump: 0)
    0b1110000000000000 | ((comp & 0x7F) << 6) | ((dest & 7) << 3) | (jump & 7)
  end

  # Common comp field values (a-bit + 6 cccccc bits)
  COMP_ZERO  = 0b0_101010  # 0
  COMP_ONE   = 0b0_111111  # 1
  COMP_NEG1  = 0b0_111010  # -1
  COMP_D     = 0b0_001100  # D
  COMP_A     = 0b0_110000  # A
  COMP_M     = 0b1_110000  # M (a=1)
  COMP_NOT_D = 0b0_001101  # !D
  COMP_NOT_A = 0b0_110001  # !A
  COMP_NEG_D = 0b0_001111  # -D
  COMP_NEG_A = 0b0_110011  # -A
  COMP_D_P1  = 0b0_011111  # D+1
  COMP_A_P1  = 0b0_110111  # A+1
  COMP_D_M1  = 0b0_001110  # D-1
  COMP_A_M1  = 0b0_110010  # A-1
  COMP_D_PA  = 0b0_000010  # D+A
  COMP_D_MA  = 0b0_010011  # D-A
  COMP_A_MD  = 0b0_000111  # A-D
  COMP_D_AND = 0b0_000000  # D&A
  COMP_D_OR  = 0b0_010101  # D|A
  COMP_D_PM  = 0b1_000010  # D+M (a=1)
  COMP_D_MM  = 0b1_010011  # D-M (a=1)

  DEST_A   = 4
  DEST_D   = 2
  DEST_M   = 1
  DEST_AD  = 6
  DEST_AM  = 5
  DEST_DM  = 3
  DEST_ADM = 7

  JUMP_JGT = 1
  JUMP_JEQ = 2
  JUMP_JGE = 3
  JUMP_JLT = 4
  JUMP_JNE = 5
  JUMP_JLE = 6
  JUMP_JMP = 7

  # ══════════════════════════════════════════════
  # PROJECT 5: CPU and Computer
  # ══════════════════════════════════════════════

  describe "#decode_a_instruction" do
    it "extracts the 15-bit value" do
      expect(computer.decode_a_instruction(0)).to eq(0)
      expect(computer.decode_a_instruction(42)).to eq(42)
      expect(computer.decode_a_instruction(32767)).to eq(32767)
    end
  end

  describe "#decode_c_instruction" do
    it "extracts comp, dest, and jump fields" do
      # 111_0_001100_010_000 = D -> dest=D(2), comp=D, jump=0
      inst = c_inst(comp: COMP_D, dest: DEST_D, jump: 0)
      result = computer.decode_c_instruction(inst)
      expect(result[:comp]).to eq(COMP_D)
      expect(result[:dest]).to eq(DEST_D)
      expect(result[:jump]).to eq(0)
    end

    it "decodes jump instructions" do
      inst = c_inst(comp: COMP_D, dest: 0, jump: JUMP_JGT)
      result = computer.decode_c_instruction(inst)
      expect(result[:jump]).to eq(JUMP_JGT)
    end

    it "decodes compound destinations" do
      inst = c_inst(comp: COMP_ZERO, dest: DEST_ADM, jump: 0)
      result = computer.decode_c_instruction(inst)
      expect(result[:dest]).to eq(DEST_ADM)
    end
  end

  describe "#alu_compute" do
    it "computes constant 0" do
      expect(computer.alu_compute(COMP_ZERO, 100, 200, 300)).to eq(0)
    end

    it "computes constant 1" do
      expect(computer.alu_compute(COMP_ONE, 100, 200, 300)).to eq(1)
    end

    it "computes constant -1" do
      expect(computer.alu_compute(COMP_NEG1, 100, 200, 300)).to eq(-1)
    end

    it "returns D register" do
      expect(computer.alu_compute(COMP_D, 100, 42, 300)).to eq(42)
    end

    it "returns A register" do
      expect(computer.alu_compute(COMP_A, 100, 200, 300)).to eq(100)
    end

    it "returns M (RAM[A]) when a-bit is set" do
      expect(computer.alu_compute(COMP_M, 100, 200, 55)).to eq(55)
    end

    it "computes D+A" do
      expect(computer.alu_compute(COMP_D_PA, 10, 20, 0)).to eq(30)
    end

    it "computes D-A" do
      expect(computer.alu_compute(COMP_D_MA, 10, 30, 0)).to eq(20)
    end

    it "computes D+M" do
      expect(computer.alu_compute(COMP_D_PM, 0, 10, 20)).to eq(30)
    end

    it "computes D&A" do
      expect(computer.alu_compute(COMP_D_AND, 0xFF, 0x0F, 0)).to eq(0x0F)
    end

    it "computes D|A" do
      expect(computer.alu_compute(COMP_D_OR, 0xF0, 0x0F, 0)).to eq(0xFF)
    end

    it "wraps to 16-bit signed range" do
      # 32767 + 1 should wrap to -32768
      expect(computer.alu_compute(COMP_D_PA, 1, 32767, 0)).to eq(-32768)
    end
  end

  describe "#execute_instruction" do
    let(:state) { { a_reg: 0, d_reg: 0, pc: 0, ram: Array.new(32768, 0) } }

    it "loads value into A for A-instruction" do
      computer.execute_instruction(state, 42)
      expect(state[:a_reg]).to eq(42)
      expect(state[:pc]).to eq(1)
    end

    it "stores computation result in D" do
      state[:a_reg] = 10
      inst = c_inst(comp: COMP_A, dest: DEST_D)
      computer.execute_instruction(state, inst)
      expect(state[:d_reg]).to eq(10)
    end

    it "stores computation result in M (RAM[A])" do
      state[:a_reg] = 5
      state[:d_reg] = 42
      inst = c_inst(comp: COMP_D, dest: DEST_M)
      computer.execute_instruction(state, inst)
      expect(state[:ram][5]).to eq(42)
    end

    it "stores to multiple destinations" do
      inst = c_inst(comp: COMP_ONE, dest: DEST_ADM)
      state[:a_reg] = 10
      computer.execute_instruction(state, inst)
      expect(state[:a_reg]).to eq(1)
      expect(state[:d_reg]).to eq(1)
      expect(state[:ram][10]).to eq(1)
    end

    it "jumps when condition is met (JGT with positive)" do
      state[:d_reg] = 5
      inst = c_inst(comp: COMP_D, dest: 0, jump: JUMP_JGT)
      state[:a_reg] = 100
      computer.execute_instruction(state, inst)
      expect(state[:pc]).to eq(100)
    end

    it "does not jump when condition fails (JGT with zero)" do
      state[:d_reg] = 0
      inst = c_inst(comp: COMP_D, dest: 0, jump: JUMP_JGT)
      state[:a_reg] = 100
      computer.execute_instruction(state, inst)
      expect(state[:pc]).to eq(1)  # PC incremented, not jumped
    end

    it "handles JEQ jump" do
      state[:d_reg] = 0
      state[:a_reg] = 50
      inst = c_inst(comp: COMP_D, dest: 0, jump: JUMP_JEQ)
      computer.execute_instruction(state, inst)
      expect(state[:pc]).to eq(50)
    end

    it "handles JLT jump" do
      state[:d_reg] = -5
      state[:a_reg] = 20
      inst = c_inst(comp: COMP_D, dest: 0, jump: JUMP_JLT)
      computer.execute_instruction(state, inst)
      expect(state[:pc]).to eq(20)
    end

    it "handles JMP (unconditional)" do
      state[:a_reg] = 75
      inst = c_inst(comp: COMP_ZERO, dest: 0, jump: JUMP_JMP)
      computer.execute_instruction(state, inst)
      expect(state[:pc]).to eq(75)
    end
  end

  describe "#run" do
    it "runs a simple program that sets RAM[0] = 5" do
      # @0; M=5 (via A=5, then A=0, M=A... actually let's do it properly)
      # @5  → load 5 into A
      # D=A → D = 5
      # @0  → load 0 into A
      # M=D → RAM[0] = 5
      rom = [
        5,                                          # @5
        c_inst(comp: COMP_A, dest: DEST_D),         # D=A
        0,                                          # @0
        c_inst(comp: COMP_D, dest: DEST_M),         # M=D
      ]
      result = computer.run(rom)
      expect(result[:ram][0]).to eq(5)
    end

    it "runs a counting loop" do
      # Count from 0 to 3 in RAM[0]:
      # @0     (addr 0)
      # M=0    (addr 1) - RAM[0] = 0
      # @0     (addr 2)
      # D=M    (addr 3) - D = RAM[0]
      # @3     (addr 4)
      # D=D-A  (addr 5) - D = D - 3
      # @10    (addr 6) - jump target (END)
      # D;JGE  (addr 7) - if D >= 0, done
      # @0     (addr 8)
      # M=M+1  (addr 9) - RAM[0]++
      # @2     (addr 10)
      # 0;JMP  (addr 11) - goto LOOP
      # @12    (addr 12) - END
      # 0;JMP  (addr 13) - infinite loop
      comp_m_p1 = 0b1_110111  # M+1
      rom = [
        0,                                                  # @0
        c_inst(comp: COMP_ZERO, dest: DEST_M),              # M=0
        0,                                                  # @0
        c_inst(comp: COMP_M, dest: DEST_D),                 # D=M
        3,                                                  # @3
        c_inst(comp: COMP_D_MA, dest: DEST_D),              # D=D-A
        12,                                                 # @12 (END)
        c_inst(comp: COMP_D, dest: 0, jump: JUMP_JGE),     # D;JGE
        0,                                                  # @0
        c_inst(comp: comp_m_p1, dest: DEST_M),              # M=M+1
        2,                                                  # @2 (LOOP)
        c_inst(comp: COMP_ZERO, dest: 0, jump: JUMP_JMP),  # 0;JMP
        12,                                                 # @12 (END)
        c_inst(comp: COMP_ZERO, dest: 0, jump: JUMP_JMP),  # 0;JMP
      ]
      result = computer.run(rom)
      expect(result[:ram][0]).to eq(3)
    end

    it "stops at max_cycles" do
      # Infinite loop: @0; 0;JMP
      rom = [
        0,
        c_inst(comp: COMP_ZERO, dest: 0, jump: JUMP_JMP),
      ]
      result = computer.run(rom, max_cycles: 100)
      expect(result[:cycles]).to be <= 100
    end

    it "initializes RAM from ram_init" do
      rom = [
        0,                                          # @0
        c_inst(comp: COMP_M, dest: DEST_D),         # D=M (D = RAM[0] = 42)
        1,                                          # @1
        c_inst(comp: COMP_D, dest: DEST_M),         # M=D (RAM[1] = 42)
      ]
      result = computer.run(rom, ram_init: { 0 => 42 })
      expect(result[:ram][1]).to eq(42)
    end
  end

  # ══════════════════════════════════════════════
  # PROJECT 4: Assembly Programs
  # ══════════════════════════════════════════════

  describe "#mult_program" do
    it "returns an array of integers" do
      prog = computer.mult_program
      expect(prog).to be_an(Array)
      expect(prog).to all(be_an(Integer))
    end

    it "computes 3 * 4 = 12" do
      rom = computer.mult_program
      result = computer.run(rom, ram_init: { 0 => 3, 1 => 4 })
      expect(result[:ram][2]).to eq(12)
    end

    it "computes 0 * 5 = 0" do
      rom = computer.mult_program
      result = computer.run(rom, ram_init: { 0 => 0, 1 => 5 })
      expect(result[:ram][2]).to eq(0)
    end

    it "computes 7 * 1 = 7" do
      rom = computer.mult_program
      result = computer.run(rom, ram_init: { 0 => 7, 1 => 1 })
      expect(result[:ram][2]).to eq(7)
    end

    it "computes 100 * 200 = 20000" do
      rom = computer.mult_program
      result = computer.run(rom, ram_init: { 0 => 100, 1 => 200 }, max_cycles: 50_000)
      expect(result[:ram][2]).to eq(20000)
    end
  end

  describe "#abs_program" do
    it "returns positive value unchanged" do
      rom = computer.abs_program
      result = computer.run(rom, ram_init: { 0 => 42 })
      expect(result[:ram][1]).to eq(42)
    end

    it "negates a negative value" do
      rom = computer.abs_program
      result = computer.run(rom, ram_init: { 0 => -7 })
      expect(result[:ram][1]).to eq(7)
    end

    it "handles zero" do
      rom = computer.abs_program
      result = computer.run(rom, ram_init: { 0 => 0 })
      expect(result[:ram][1]).to eq(0)
    end
  end

  describe "#max_program" do
    it "returns the larger of two positive values" do
      rom = computer.max_program
      result = computer.run(rom, ram_init: { 0 => 10, 1 => 20 })
      expect(result[:ram][2]).to eq(20)
    end

    it "returns the larger when first is bigger" do
      rom = computer.max_program
      result = computer.run(rom, ram_init: { 0 => 30, 1 => 15 })
      expect(result[:ram][2]).to eq(30)
    end

    it "handles equal values" do
      rom = computer.max_program
      result = computer.run(rom, ram_init: { 0 => 5, 1 => 5 })
      expect(result[:ram][2]).to eq(5)
    end
  end
end
