#!/usr/bin/env bash
# Kanagawa Dragon status line: <model> | <effort> | <context %>
in=$(cat)

e=$'\e[38;2;'
orange="${e}182;146;123m" sage="${e}138;154;123m" aqua="${e}142;164;162m"
yellow="${e}196;178;138m" red="${e}196;116;110m" muted="${e}98;94;90m"
r=$'\e[0m'

IFS=$'\t' read -r model effort ctx < <(jq -r '[
  (.model.display_name // "?"),
  ((.effort | if type == "object" then .level else . end) // .effort_level // "-"),
  ((.context_window.used_percentage // 0) | floor)
] | @tsv' <<<"$in")

c=$aqua; [ "$ctx" -ge 60 ] && c=$yellow; [ "$ctx" -ge 85 ] && c=$red
sep=" ${muted}|${r} "
printf '%s' "${orange}${model}${r}${sep}${sage}${effort}${r}${sep}"
printf '%s' "${c}${ctx}%${r}"
