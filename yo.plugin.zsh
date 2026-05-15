# yo
#
# oh-my-zsh의 자동 업데이트 프롬프트("Would you like to update? [Y/n]")는
# `read -r -k 1 option`으로 한 글자만 받고 [yY$'\n']만 Y로 인정한다.
# 한글 입력 상태에서 Y 키를 누르면 'ㅛ'가 입력되어 업데이트가 건너뛰어진다.
# 이 플러그인은 그 read 호출만 가로채서 'ㅛ' -> 'Y'로 치환한다.

# tools/check_for_upgrade.sh가 플러그인 로드 이후 source되므로
# 여기서 read 함수를 정의해두면 그 안에서 사용된다.
function read() {
  # check_for_upgrade.sh의 정확한 호출 패턴에만 개입한다:
  #   read -r -k 1 option
  # 그 외의 read는 빌트인을 그대로 호출해 부작용을 만들지 않는다.
  if [[ "${@[-1]}" == "option" ]] && [[ "$*" == *"-k 1"* || "$*" == *"-k1"* ]]; then
    builtin read "$@"
    local rc=$?
    [[ "${option-}" == "ㅛ" ]] && option=Y
    return $rc
  fi
  builtin read "$@"
}

# 업데이트 체크는 셸 시작 시 한 번만 일어나므로, 첫 프롬프트 직전에
# read 래퍼를 제거해 이후 read 호출은 빌트인으로만 동작하게 한다.
autoload -Uz add-zsh-hook
_yo_cleanup() {
  unfunction read 2>/dev/null
  add-zsh-hook -d precmd _yo_cleanup
  unfunction _yo_cleanup 2>/dev/null
}
add-zsh-hook precmd _yo_cleanup
