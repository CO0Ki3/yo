# yo
#
# 한글 입력 상태에서 oh-my-zsh의 자동 업데이트 프롬프트("Would you like to update?
# [Y/n]")는 Y 키 입력이 ㅛ로 들어가 `*)` case로 빠져 업데이트가 건너뛰어진다.
# 이 플러그인은 `read -r -k 1 option` 호출만 가로채서 ㅛ→Y로 번역한다.
# ㅜ는 일부러 매핑하지 않는다 — `*)`의 기본 동작이 이미 "스킵"이므로 의미상
# 차이가 없고, N으로 매핑하면 13일 쿨다운까지 강제하게 되어 과해진다.
#
# oh-my-zsh는 플러그인보다 먼저 check_for_upgrade.sh를 source한다(oh-my-zsh.sh:71).
# 따라서 최초 프롬프트에는 우리 래퍼가 이미 늦다. LAST_EPOCH가 오늘로 갱신되지
# 않았다면(= 첫 프롬프트가 ㅛ/ㅜ로 `*)`에 빠진 신호) check_for_upgrade.sh를 한 번
# 더 source해 래퍼가 활성된 상태로 다시 프롬프트한다. 정상 처리(Y/N/no-update)된
# 경우엔 LAST_EPOCH가 이미 오늘이라 두 번째 호출이 즉시 스킵된다.

function _yo_read() {
  # check_for_upgrade.sh의 정확한 호출 패턴(`read -r -k 1 option`)에만 개입한다.
  # 그 외 read는 빌트인을 그대로 호출해 부작용을 만들지 않는다.
  if [[ "${@[-1]}" == "option" ]] && [[ "$*" == *"-k 1"* || "$*" == *"-k1"* ]]; then
    builtin read "$@"
    local rc=$?
    [[ "${option-}" == "ㅛ" ]] && option=Y
    return $rc
  fi
  builtin read "$@"
}
# _yo_read가 없는 셸에서도 안전하게 빌트인으로 폴백한다 — 일부 환경(예: Claude Code의
# 셸 스냅샷)은 `_*` 함수를 걸러내서 래퍼만 남고 _yo_read가 사라진 상태가 될 수 있다.
function read() {
  if (( $+functions[_yo_read] )); then
    _yo_read "$@"
  else
    builtin read "$@"
  fi
}

() {
  emulate -L zsh

  local _yo_mode
  zstyle -s ':omz:update' mode _yo_mode || _yo_mode=prompt
  # auto / reminder / background-alpha / disabled 모드는 대화형 프롬프트가 없거나
  # 별도 hook에서 처리되므로 우리가 개입할 필요/여지가 없다.
  [[ "$_yo_mode" == prompt ]] || return 0
  [[ -f "$ZSH/tools/check_for_upgrade.sh" ]] || return 0

  local LAST_EPOCH=
  [[ -r "${ZSH_CACHE_DIR}/.zsh-update" ]] && \
    source "${ZSH_CACHE_DIR}/.zsh-update" 2>/dev/null

  zmodload zsh/datetime
  local today=$(( EPOCHSECONDS / 60 / 60 / 24 ))
  # LAST_EPOCH가 오늘 == 첫 호출이 정상 처리됨 → 재호출 불필요
  [[ -n "$LAST_EPOCH" && "$LAST_EPOCH" -eq "$today" ]] && return 0

  # 첫 프롬프트에서 사용자가 'ㅛ'+Enter를 쳤다면 Enter가 입력 버퍼에 남아 있다.
  # 그대로 두면 두 번째 handle_update의 has_typed_input이 발화해 reminder로
  # 빠지므로, 재source 전에 비워준다.
  while builtin read -t 0 -k 1 _ 2>/dev/null; do :; done

  source "$ZSH/tools/check_for_upgrade.sh"
}

# 첫 user 프롬프트가 뜨기 직전 래퍼를 제거 — 이후 read는 빌트인 그대로 동작한다.
autoload -Uz add-zsh-hook
_yo_cleanup() {
  unfunction read 2>/dev/null
  unfunction _yo_read 2>/dev/null
  add-zsh-hook -d precmd _yo_cleanup
  unfunction _yo_cleanup 2>/dev/null
}
add-zsh-hook precmd _yo_cleanup
