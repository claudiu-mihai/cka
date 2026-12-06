#!/usr/bin/env bash
source "$LAB_DIR/lib/check.sh"
W="$LAB_DIR/work/12-logs-top"
want=$(kubectl -n monitoring get pods -l app=collector -o jsonpath='{.items[0].metadata.name}')
eq "high-cpu.txt conține numele podului cu cel mai mare CPU" "$(tr -d ' \n' <"$W/high-cpu.txt" 2>/dev/null | sed 's#^pod/##')" "$want"
exp=$(kubectl -n monitoring logs logger -c app | grep ERROR)
eq "errors.txt conține exact liniile ERROR din containerul app" "$(grep -v '^\s*$' "$W/errors.txt" 2>/dev/null)" "$exp"
summary
