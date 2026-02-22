# Nand2Tetris: Projects 4-5

A ZeroCourse project for Course 5.1: Nand2Tetris — CPU & Assembly (Week 2).

## What You'll Build

Continue the Nand2Tetris journey: write Hack assembly programs as machine code, then build a CPU simulator that can execute them.

### Project 4: Assembly Programs

Write methods that return arrays of Hack machine code (16-bit integers):

| Method | Description |
|--------|-------------|
| `mult_program` | Multiply R0 * R1, store in R2 |
| `abs_program` | Store \|R0\| in R1 |
| `max_program` | Store max(R0, R1) in R2 |

### Project 5: CPU and Computer

Build the Hack CPU simulator:

| Method | Description |
|--------|-------------|
| `decode_a_instruction(inst)` | Extract 15-bit value from A-instruction |
| `decode_c_instruction(inst)` | Extract comp/dest/jump fields from C-instruction |
| `alu_compute(comp, a, d, m)` | Compute ALU output for a comp field |
| `execute_instruction(state, inst)` | Execute one instruction, update state |
| `run(rom, ram_init:, max_cycles:)` | Run a full program to completion |

## Hack Instruction Format

```
A-instruction: 0vvvvvvvvvvvvvvv    (load 15-bit value into A register)
C-instruction: 111accccccdddjjj    (compute, store, jump)
```

**C-instruction fields:**
- `a` (1 bit): 0 = use A register, 1 = use M (RAM[A])
- `cccccc` (6 bits): what to compute (see comp table in skeleton)
- `ddd` (3 bits): where to store — d1=A, d2=D, d3=M
- `jjj` (3 bits): jump condition — 001=JGT, 010=JEQ, 011=JGE, 100=JLT, 101=JNE, 110=JLE, 111=JMP

## Getting Started

1. Install dependencies:
   ```bash
   bundle install
   ```

2. Run the tests (they will all fail initially):
   ```bash
   bundle exec rspec
   ```

3. Open `lib/hack_computer.rb` and implement each method.

4. Run the tests again to check your progress.

## Tips

- **Start with `decode_a_instruction`** — it's just masking off bit 15.
- Implement the CPU methods first (`decode_*`, `alu_compute`, `execute_instruction`, `run`), then write the assembly programs.
- For assembly programs, use the test helper `c_inst(comp:, dest:, jump:)` in the spec as a reference for building C-instructions.
- The ALU comp table has 28 entries — implement them all using a case statement.
- Remember: 16-bit signed values range from -32768 to 32767. Values wrap around.

## Running Tests

```bash
bundle exec rspec                        # Run all tests
bundle exec rspec --format doc           # Verbose output
bundle exec rspec spec/ -e "mult"        # Run only specific tests
```
