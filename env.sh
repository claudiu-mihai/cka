# source env.sh  — mediul laboratorului CKA (kubeconfig izolat + mașina podman "cka")
export LAB_DIR="${LAB_DIR:-$HOME/devbox/cka}"
export KUBECONFIG="$LAB_DIR/.kube/config"
export KIND_EXPERIMENTAL_PROVIDER=podman
export CONTAINER_CONNECTION=cka-root
export K8S_VERSION=v1.35.8
export ETCD_VERSION=v3.6.6
export PATH="$LAB_DIR:$PATH"
# ca la examen
alias k=kubectl 2>/dev/null || true
export do="--dry-run=client -o yaml"
export now="--force --grace-period 0"
case $- in *i*) ;; *) return 0 2>/dev/null || true ;; esac

# Mod examen, implicit (`CKA_EXAM=0 source env.sh` îl oprește și rămâi în zsh):
#   - din zsh pornește un bash (≥4) curat, fără ~/.bashrc, ca terminalul de la examen; `exit` te întoarce în zsh
#   - history pornește gol, merge în sesiune (↑, Ctrl+R) și nu se salvează nicăieri
#   - `cka ssh` pe noduri nu salvează history (vezi cmd_ssh din ./cka)
#   - în timpul unui mock exam, prompt-ul arată timpul rămas; la final terminalul e închis (vezi cmd_exam din ./cka)
export CKA_EXAM="${CKA_EXAM:-1}"
export CKA_EXAM_MODE="$CKA_EXAM"   # rămâne setat și după `CKA_EXAM=0 source env.sh` (zsh restaurează CKA_EXAM); îl citește ./cka
if [ "$CKA_EXAM" = 1 ] && [ -n "${ZSH_VERSION:-}" ]; then
  _cka_bash=""
  # bash ≥4 cu readline (↑, Ctrl+R, Tab); bash-ul minimal din nix nu are `complete`, deci e sărit
  for _b in /opt/homebrew/bin/bash /usr/local/bin/bash $(type -ap bash); do
    [ -x "$_b" ] && "$_b" -c '[ "${BASH_VERSINFO[0]}" -ge 4 ] && type complete' >/dev/null 2>&1 && { _cka_bash=$_b; break; }
  done
  unset _b
  if [ -z "$_cka_bash" ]; then
    echo "CKA_EXAM: nu găsesc bash ≥4 cu readline (macOS /bin/bash e 3.2). Instalează: brew install bash  (sau: CKA_EXAM=0 source env.sh)" >&2
    unset _cka_bash; return 1
  fi
  echo "Mod examen: bash $("$_cka_bash" -c 'echo $BASH_VERSION'), fără history salvat. 'exit' = înapoi în zsh · CKA_EXAM=0 source env.sh = fără modul examen."
  CKA_EXAM=1 "$_cka_bash" --rcfile "$LAB_DIR/env.sh" -i
  unset _cka_bash
  return 0
fi

if [ "$CKA_EXAM" = 1 ] && [ -n "${BASH_VERSION:-}" ]; then
  unset HISTFILE          # nimic nu se scrie pe disc la ieșire
  history -c              # pornește gol
  HISTSIZE=2000
  # terminalul se înregistrează pentru mock exam: primește titlul cu timpul rămas și e închis la final
  mkdir -p "$LAB_DIR/.state/exam-shells" && tty >"$LAB_DIR/.state/exam-shells/$$" 2>/dev/null
  trap 'rm -f "$LAB_DIR/.state/exam-shells/$$"' EXIT
  # prompt cu timpul rămas cât un mock exam e în curs: verde, galben sub 30 min, roșu sub 10
  _cka_prompt() {
    local s="$LAB_DIR/.state" t="" left c
    if [ -f "$s/exam.deadline" ] && [ ! -f "$s/exam.finished" ]; then
      left=$(( $(<"$s/exam.deadline") - $(date +%s) ))
      if [ "$left" -gt 0 ]; then
        c='\[\e[32m\]'; [ "$left" -le 1800 ] && c='\[\e[33m\]'; [ "$left" -le 600 ] && c='\[\e[1;31m\]'
        t="${c}[⏱ $(( (left + 59) / 60 ))m]\[\e[0m\] "
      fi
    fi
    PS1="${t}candidate@cka:\w\$ "
  }
  PROMPT_COMMAND=_cka_prompt
fi

if [ -n "${ZSH_VERSION:-}" ]; then
  autoload -Uz compinit 2>/dev/null && compinit -i 2>/dev/null
  source <(kubectl completion zsh) 2>/dev/null && compdef k=kubectl 2>/dev/null
elif [ -n "${BASH_VERSION:-}" ]; then
  # `kubectl completion bash` folosește funcții din bash-completion (_get_comp_words_by_ref);
  # cu --rcfile nu se citește ~/.bashrc, deci îl încărcăm aici (pe examen e deja încărcat)
  if ! declare -F _get_comp_words_by_ref >/dev/null; then
    for _f in /opt/homebrew/etc/profile.d/bash_completion.sh /usr/local/etc/profile.d/bash_completion.sh \
              "$HOME/.nix-profile/share/bash-completion/bash_completion" \
              "/etc/profiles/per-user/$USER/share/bash-completion/bash_completion" \
              /run/current-system/sw/share/bash-completion/bash_completion \
              /usr/share/bash-completion/bash_completion; do
      [ -r "$_f" ] && { . "$_f"; break; }
    done
    unset _f
  fi
  declare -F _get_comp_words_by_ref >/dev/null \
    || echo "Tab pentru kubectl nu merge fără bash-completion. Instalează: brew install bash-completion@2" >&2
  source <(kubectl completion bash) 2>/dev/null && complete -o default -F __start_kubectl k
fi
