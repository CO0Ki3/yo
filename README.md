# yo

한글 입력 상태에서 oh-my-zsh 자동 업데이트 프롬프트의 `ㅛ`를 `Y`로 받아주는 zsh 플러그인.

## 문제

터미널을 열었을 때 oh-my-zsh가 다음을 묻는 경우가 있다.

```
[oh-my-zsh] Would you like to update? [Y/n]
```

여기서 한글 입력이 켜져 있으면 `Y` 키를 눌러도 `ㅛ`가 입력된다. oh-my-zsh의 `tools/check_for_upgrade.sh`는 `[yY$'\n']`만 yes로 인정하므로 업데이트가 건너뛰어진다. 이 플러그인은 그 한 줄의 `read` 호출만 가로채서 `ㅛ`를 `Y`로 바꾼다.

## 설치

### oh-my-zsh custom plugin

```sh
git clone https://github.com/<USER>/yo ~/.oh-my-zsh/custom/plugins/yo
```

`~/.zshrc`의 `plugins=(...)`에 `yo` 추가:

```zsh
plugins=(git yo)
```

### zinit

```zsh
zinit light <USER>/yo
```

### antidote / antibody

```zsh
<USER>/yo
```

## 동작 원리

- 플러그인은 oh-my-zsh가 `tools/check_for_upgrade.sh`를 source 하기 *전에* 로드된다. 따라서 우리가 정의한 `read` 함수가 그 안의 `read -r -k 1 option` 호출에 우선한다.
- `read` 래퍼는 호출 패턴이 `-k 1` + 변수명 `option`일 때만 개입하고, 그 외에는 빌트인 `read`를 그대로 호출한다.
- 첫 프롬프트가 뜨기 직전 `precmd`에서 래퍼를 제거하므로, 셸 세션 동안 `read`의 일반 동작은 영향을 받지 않는다.

## 범위

- 한국어 두벌식 IME, `ㅛ → Y`만 처리한다.
- `ㅜ → N`은 별도 처리하지 않는다 — oh-my-zsh의 default case가 이미 "업데이트 안 함"으로 떨어뜨려서 의도와 일치한다.
- 일본어/중국어 IME 등 다른 입력 방식은 다루지 않는다.

## License

MIT
