# Practice Tempo Step List

Generate a rehearsal tempo progression with repeated checkpoints and a total practice duration.

![Synthetic sample run](docs/demo.webp)

## Run

Install PowerShell 7.5 or newer and run this from the project directory.

```sh
pwsh -NoProfile -File app.ps1 sample.json
```

Set the starting and goal tempos and a positive step in beats per minute. The last stage lands on the goal even when it falls between steps. Repetitions share a tempo. The optional duration between stages comes from restSeconds (set 0 for continuous practice).

Omit `restSeconds` for continuous practice. The report shows when work ends at each stage, the exercise duration per repetition, and total time spent resting.

## Verify

Run `python check.py` with Python 3.11 or newer to check the complete sample output and invalid input handling.
