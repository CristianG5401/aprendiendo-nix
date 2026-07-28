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

echo "== Inspect the NixOS evaluator from lesson 0004 =="
expected_lesson_0004_import_type='"lambda"'
actual_lesson_0004_import_type="$(nix-instantiate --eval --strict --expr 'builtins.typeOf (import <nixpkgs/nixos>)')"

if [ "$actual_lesson_0004_import_type" != "$expected_lesson_0004_import_type" ]; then
  echo "Lesson 0004 import did not evaluate to a function." >&2
  printf 'Expected: %s\n' "$expected_lesson_0004_import_type" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0004_import_type" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0004_import_type"

echo

echo "== Observe the OpenSSH default from lesson 0004 =="
expected_lesson_0004_ssh_default='false'
actual_lesson_0004_ssh_default="$(nix-instantiate --eval --strict --expr '
  let
    evaluatedSystem = import <nixpkgs/nixos> {
      configuration = /workspace/lab/lesson-0004/configuration-default-ssh.nix;
    };
  in
  evaluatedSystem.config.services.openssh.enable
')"

if [ "$actual_lesson_0004_ssh_default" != "$expected_lesson_0004_ssh_default" ]; then
  echo "Lesson 0004 OpenSSH default does not match the expected value." >&2
  printf 'Expected: %s\n' "$expected_lesson_0004_ssh_default" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0004_ssh_default" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0004_ssh_default"

echo

echo "== Reject the invalid port from lesson 0004 =="
invalid_lesson_0004_port_output=''

if invalid_lesson_0004_port_output="$(nix-instantiate --eval --strict --expr '
  let
    evaluatedSystem = import <nixpkgs/nixos> {
      configuration = /workspace/lab/lesson-0004/configuration-invalid-port.nix;
    };
  in
  evaluatedSystem.config.networking.firewall.allowedTCPPorts
' 2>&1)"; then
  echo "Lesson 0004 invalid port unexpectedly evaluated successfully." >&2
  exit 1
fi

case "$invalid_lesson_0004_port_output" in
  *networking.firewall.allowedTCPPorts*)
    echo "Invalid port rejected at networking.firewall.allowedTCPPorts."
    ;;
  *)
    echo "Lesson 0004 invalid-port error did not identify the expected option." >&2
    printf '%s\n' "$invalid_lesson_0004_port_output" >&2
    exit 1
    ;;
esac

echo

echo "== Enter shell.nix from lesson 0001 and test tools =="
cd /workspace/lab/lesson-0001
nix-shell --run 'echo "LAB_NAME=$LAB_NAME"; command -v jq; jq --version; command -v curl; command -v git'

echo

echo "Smoke test OK: Nix evaluó las lecciones 0002, 0003 y 0004, verificó defaults y tipos, y entró al shell.nix."
