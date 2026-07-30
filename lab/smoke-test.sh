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

assert_invalid_port_error_contains() {
  invalid_port_expected_text="$1"
  invalid_port_evidence_name="$2"

  case "$invalid_lesson_0004_port_output" in
    *"$invalid_port_expected_text"*)
      ;;
    *)
      printf 'Lesson 0004 invalid-port error did not include the expected %s: %s\n' \
        "$invalid_port_evidence_name" "$invalid_port_expected_text" >&2
      printf '%s\n' "$invalid_lesson_0004_port_output" >&2
      exit 1
      ;;
  esac
}

assert_invalid_port_error_contains 'networking.firewall.allowedTCPPorts' 'option'
assert_invalid_port_error_contains '"22"' 'value'
assert_invalid_port_error_contains '16 bit unsigned integer' 'type'

echo "Invalid port rejected with option, value and expected type evidence."

echo

echo "== Eval modular configuration from lesson 0005 =="
expected_lesson_0005_output='{ allowedTCPPorts = [ 22 ]; hostName = "homeserver-lab"; sshEnabled = true; timeZone = "America/Bogota"; }'
actual_lesson_0005_output="$(nix-instantiate --eval --strict /workspace/lab/lesson-0005/evaluate.nix)"

if [ "$actual_lesson_0005_output" != "$expected_lesson_0005_output" ]; then
  echo "Lesson 0005 modular output does not match the canonical result." >&2
  printf 'Expected: %s\n' "$expected_lesson_0005_output" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0005_output" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0005_output"

echo

echo "== Observe defaults without the SSH import from lesson 0005 =="
expected_lesson_0005_without_ssh_output='{ allowedTCPPorts = [ ]; sshEnabled = false; }'
actual_lesson_0005_without_ssh_output="$(nix-instantiate --eval --strict /workspace/lab/lesson-0005/evaluate-without-ssh-import.nix)"

if [ "$actual_lesson_0005_without_ssh_output" != "$expected_lesson_0005_without_ssh_output" ]; then
  echo "Lesson 0005 output without the SSH import does not match the expected defaults." >&2
  printf 'Expected: %s\n' "$expected_lesson_0005_without_ssh_output" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0005_without_ssh_output" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0005_without_ssh_output"

echo

echo "== Build static /etc tree from lesson 0006 =="
nix-build --no-out-link /workspace/lab/lesson-0006/build-etc.nix

echo
echo "== Inspect static /etc tree from lesson 0006 =="
expected_lesson_0006_output='{ hostName = "homeserver-lab\n"; sshdConfigExists = true; }'
actual_lesson_0006_output="$(nix-instantiate --eval --strict /workspace/lab/lesson-0006/inspect-built-etc.nix)"

if [ "$actual_lesson_0006_output" != "$expected_lesson_0006_output" ]; then
  echo "Lesson 0006 /etc inspection does not match the canonical result." >&2
  printf 'Expected: %s\n' "$expected_lesson_0006_output" >&2
  printf 'Actual:   %s\n' "$actual_lesson_0006_output" >&2
  exit 1
fi

printf '%s\n' "$actual_lesson_0006_output"

echo

echo "== Enter shell.nix from lesson 0001 and test tools =="
cd /workspace/lab/lesson-0001
nix-shell --run 'echo "LAB_NAME=$LAB_NAME"; command -v jq; jq --version; command -v curl; command -v git'

echo

echo "Smoke test OK: Nix evaluó las lecciones 0002 a 0005, construyó e inspeccionó el /etc estático de la lección 0006 y entró al shell.nix."
