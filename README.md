# 🖥️ 8086 Assembly Programs

Five small console programs written in 8086 assembly for the EMU8086 emulator, built for the Microprocessors and Applications course (4<sup>th</sup> year, Computer Engineering). Each program uses DOS interrupts (`INT 21h`) for input and output.

## 📦 Programs

| File | What it does |
|------|--------------|
| `src/guessing_game.asm` | Guess a random number from 1 to 9. Five tries, input validation, "too high" / "too low" hints, play again prompt. The number comes from the system timer (`INT 1Ah`). |
| `src/countdown_timer.asm` | Counts down from 255 to 000 with a delay between steps. Splits the value into hundreds, tens and ones with `DIV` and prints "Liftoff!" at the end. |
| `src/xor_cipher.asm` | XOR cipher. Reads a key and a message, encrypts it, shows the ciphertext in hex, then decrypts it back to the original text. |
| `src/calculator_single_digit.asm` | Single-digit calculator with `+ - * / %`, digit validation, division by zero check, signed results, remainder display and a repeat prompt. |
| `src/calculator.asm` | Calculator for numbers of 1 to 4 digits. Input validation, division by zero check, multiplication overflow check, negative results, remainder on division, `%` operator and a repeat prompt. |

## 🧠 Concepts used

- Data and code segments, procedures (`PROC` / `ENDP`), `CALL` / `RET`
- DOS services: character input (`01h`), buffered string input (`0Ah`), character output (`02h`), string output (`09h`), exit (`4Ch`)
- ASCII to number conversion and number to ASCII conversion
- Conditional jumps, loops, the stack (`PUSH` / `POP`), `MUL` / `DIV`, `XOR`, shifts and masks
- Input validation and error handling

## ▶️ Run

1. Open a `.asm` file in EMU8086.
2. Click `compile`, then `run`.

## 📸 Screenshots

The screenshots in `screenshots/` are runs of the original course versions of the programs in EMU8086. The versions in `src/` build on them with the extra features listed above.

| Guessing game | Countdown |
|---|---|
| ![Guessing game](screenshots/guessing_game_original_run.png) | ![Countdown](screenshots/countdown_timer_original_run.png) |

| XOR cipher | Calculator |
|---|---|
| ![XOR cipher](screenshots/xor_cipher_original_run.png) | ![Calculator](screenshots/calculator_original_run.png) |
