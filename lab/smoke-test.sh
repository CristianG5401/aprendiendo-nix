#!/usr/bin/env sh
set -eu

echo "== Nix version =="
nix --version

echo

echo "== Eval basics.nix from lesson 0002 =="
nix-instantiate --eval --strict /workspace/lab/lesson-0002/basics.nix

echo

echo "== Eval operators.nix from lesson 0003 =="
nix-instantiate --eval --strict /workspace/lab/lesson-0003/operators.nix

echo

echo "== Eval evaluate.nix from lesson 0004 =="
expected_lesson_0004_output='{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }'
actual_lesson_0004_output="$(nix-instantiate --eval --strict /workspace/lab/lesson-0004/evaluate.nix)"

if [ "$actual_lesson_0004_output" != "$expected_lesson_0004_output" ]; then
  echo "Lesson 0004 output does not match the canonical result." >&2
  printf 'Expected: %s\n' "$expected_lesson_0004_output" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0004_output" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0004_output"

echo

echo "== Enter shell.nix from lesson 0001 and test tools =="
cd /workspace/lab/lesson-0001
nix-shell --run 'echo "LAB_NAME=$LAB_NAME"; command -v jq; jq --version; command -v curl; command -v git'

echo

echo "Smoke test OK: Nix evaluó las lecciones 0002, 0003 y 0004, y entró al shell.nix."
